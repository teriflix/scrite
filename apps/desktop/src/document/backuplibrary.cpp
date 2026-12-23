/****************************************************************************
**
** Copyright (C) 2020 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com,
**                            prashanth@vcreatelogic.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

#include "backuplibrary.h"

#include "utils.h"
#include "application.h"
#include "scritefileinfo.h"

#include <QDir>
#include <QFile>
#include <QLocale>
#include <QSettings>
#include <QDateTime>
#include <QFileInfo>
#include <QMultiMap>
#include <QJsonDocument>
#include <QStandardPaths>
#include <QtConcurrentRun>
#include <QCryptographicHash>
#include <QRegularExpression>

static const int RecentTierSeconds = 3 * 60 * 60;
static const int HourlyTierSeconds = 24 * 60 * 60;
static const int MinimumGapSeconds = 5 * 60;

static QString sharedFolderName()
{
    return QStringLiteral("Scrite Backups");
}
static QString markerFileName()
{
    return QStringLiteral("backup.json");
}

static QString migratedMarkerFileName()
{
    return QStringLiteral("migrated.json");
}

static bool isMigrated(const QString &folder)
{
    return QFileInfo::exists(folder + QStringLiteral("/") + migratedMarkerFileName());
}

static void writeMigratedMarker(const QString &folder, const QString &newFolder)
{
    QJsonObject json;
    json.insert(QStringLiteral("migratedTo"), newFolder);

    QFile file(folder + QStringLiteral("/") + migratedMarkerFileName());
    if (file.open(QFile::WriteOnly | QFile::Truncate))
        file.write(QJsonDocument(json).toJson());
}

static QString documentIdPrefix(const QString &documentId)
{
    return QString(documentId).remove(QLatin1Char('{')).left(8);
}

static QByteArray fileHash(const QString &path)
{
    QFile file(path);
    if (!file.open(QFile::ReadOnly))
        return QByteArray();

    QCryptographicHash hash(QCryptographicHash::Sha1);
    hash.addData(&file);
    return hash.result();
}

DocumentBackupStorage::DocumentBackupStorage(int location, const QString &customFolder,
                                             int retentionDays,
                                             const QStringList &knownCustomFolders)
    : m_location(location),
      m_retentionDays(retentionDays),
      m_customFolder(customFolder),
      m_knownCustomFolders(knownCustomFolders)
{
}

DocumentBackupStorage::~DocumentBackupStorage() { }

QString DocumentBackupStorage::rootFolder() const
{
    if (m_location == SharedFolder)
        return QString();

    if (m_location == CustomFolder && !m_customFolder.isEmpty())
        return QDir::cleanPath(m_customFolder);

    return DocumentBackupStorage::appDataFolder();
}

QString DocumentBackupStorage::folderFor(const QString &documentId, const QString &fileName) const
{
    const QFileInfo fi(fileName);
    const QString root = this->rootFolder();
    if (root.isEmpty())
        return fi.absolutePath() + QStringLiteral("/") + sharedFolderName() + QStringLiteral("/")
                + fi.completeBaseName();

    return root + QStringLiteral("/") + fi.completeBaseName() + QStringLiteral(" (")
            + documentIdPrefix(documentId) + QStringLiteral(")");
}

QStringList DocumentBackupStorage::otherFolders(const QString &documentId,
                                                const QString &fileName) const
{
    const QFileInfo fi(fileName);
    const QString name = fi.completeBaseName();
    const QString suffix =
            QStringLiteral(" (") + documentIdPrefix(documentId) + QStringLiteral(")");

    QStringList candidates;
    candidates << fi.absolutePath() + QStringLiteral("/") + name + QStringLiteral(" Backups");
    candidates << fi.absolutePath() + QStringLiteral("/") + sharedFolderName() + QStringLiteral("/")
                    + name;
    candidates << DocumentBackupStorage::appDataFolder() + QStringLiteral("/") + name + suffix;

    QStringList customFolders = m_knownCustomFolders;
    if (!m_customFolder.isEmpty())
        customFolders << m_customFolder;
    for (const QString &customFolder : std::as_const(customFolders))
        candidates << QDir::cleanPath(customFolder) + QStringLiteral("/") + name + suffix;

    const QString target = QDir::cleanPath(this->folderFor(documentId, fileName));

    QStringList ret;
    for (const QString &candidate : std::as_const(candidates)) {
        const QString path = QDir::cleanPath(candidate);
        if (path != target && !ret.contains(path) && QFileInfo(path).isDir() && !isMigrated(path))
            ret.append(path);
    }
    return ret;
}

QStringList DocumentBackupStorage::siblingFolders(const QString &fileName) const
{
    const QFileInfo fi(fileName);
    const QString ownFolder = QDir::cleanPath(fi.absolutePath() + QStringLiteral("/")
                                              + fi.completeBaseName() + QStringLiteral(" Backups"));
    const QString suffix = QStringLiteral(" Backups");

    const QFileInfoList dirs = QDir(fi.absolutePath())
                                       .entryInfoList(QStringList() << QStringLiteral("* Backups"),
                                                      QDir::Dirs | QDir::NoDotAndDotDot);

    const bool needsOriginal = !this->rootFolder().isEmpty();

    QStringList ret;
    for (const QFileInfo &dir : dirs) {
        const QString path = QDir::cleanPath(dir.absoluteFilePath());
        if (path == ownFolder || dir.fileName() == sharedFolderName() || isMigrated(path)
            || DocumentBackupStorage::backupFiles(path).isEmpty())
            continue;

        const QString name = dir.fileName().left(dir.fileName().size() - suffix.size());
        if (needsOriginal
            && !QFileInfo::exists(fi.absolutePath() + QStringLiteral("/") + name
                                  + QStringLiteral(".scrite")))
            continue;

        ret.append(path);
    }
    return ret;
}

QString DocumentBackupStorage::folderForSibling(const QString &siblingFolder,
                                                const QString &fileName, QString *siblingFileName,
                                                QString *siblingDocumentId) const
{
    const QString folderName = QFileInfo(siblingFolder).fileName();
    const QString name = folderName.left(folderName.size() - QStringLiteral(" Backups").size());
    const QString siblingFile = QFileInfo(fileName).absolutePath() + QStringLiteral("/") + name
            + QStringLiteral(".scrite");

    QString documentId;
    if (!this->rootFolder().isEmpty()) {
        documentId = ScriteFileInfo::load(siblingFile).documentId;
        if (documentId.isEmpty())
            return QString();
    }

    if (siblingFileName)
        *siblingFileName = siblingFile;
    if (siblingDocumentId)
        *siblingDocumentId = documentId;

    return this->folderFor(documentId, siblingFile);
}

bool DocumentBackupStorage::createBackup(const QString &documentId, const QString &fileName) const
{
    const QFileInfo fi(fileName);
    if (!fi.exists())
        return false;

    const QString folder = this->folderFor(documentId, fileName);
    if (!QDir().mkpath(folder))
        return false;

    const qint64 now = QDateTime::currentSecsSinceEpoch();
    QString backupFileName = folder + QStringLiteral("/") + fi.completeBaseName()
            + QStringLiteral(" [") + QString::number(now) + QStringLiteral("].scrite");

    const QFileInfoList backups = DocumentBackupStorage::backupFiles(folder);
    if (!backups.isEmpty()) {
        const QFileInfo newest = backups.first();
        if (newest.size() == fi.size()
            && fileHash(newest.absoluteFilePath()) == fileHash(fi.absoluteFilePath())) {
            DocumentBackupStorage::writeMarker(folder, documentId, fileName);
            this->prune(folder);
            return true;
        }

        if (now - DocumentBackupStorage::epochOf(newest.fileName()) < MinimumGapSeconds) {
            backupFileName = newest.absoluteFilePath();
            DocumentBackupStorage::removeFile(backupFileName);
        }
    }

    if (!QFile::copy(fileName, backupFileName))
        return false;

    QFile::setPermissions(backupFileName, QFileDevice::ReadOwner | QFileDevice::ReadUser);

    DocumentBackupStorage::writeMarker(folder, documentId, fileName);
    this->prune(folder);
    return true;
}

DocumentBackupStorage::PruneResult DocumentBackupStorage::prune(const QString &folder) const
{
    PruneResult ret;

    const QFileInfoList backups = DocumentBackupStorage::backupFiles(folder);

    QSet<QString> keptPaths;
    const QFileInfoList kept = this->retained(backups);
    for (const QFileInfo &backup : kept)
        keptPaths.insert(backup.absoluteFilePath());

    for (const QFileInfo &backup : backups) {
        if (keptPaths.contains(backup.absoluteFilePath()))
            continue;

        const qint64 size = backup.size();
        if (DocumentBackupStorage::removeFile(backup.absoluteFilePath())) {
            ret.removed++;
            ret.freedBytes += size;
        }
    }

    return ret;
}

QFileInfoList DocumentBackupStorage::retained(const QFileInfoList &backups) const
{
    QFileInfoList ret;

    const qint64 now = QDateTime::currentSecsSinceEpoch();
    const qint64 windowSeconds = qint64(m_retentionDays) * 24 * 60 * 60;

    QSet<QString> seenBuckets;
    auto isFirstInBucket = [&seenBuckets](const QString &bucket) {
        if (seenBuckets.contains(bucket))
            return false;
        seenBuckets.insert(bucket);
        return true;
    };

    for (int i = 0; i < backups.size(); i++) {
        const QFileInfo &backup = backups.at(i);
        const qint64 epoch = DocumentBackupStorage::epochOf(backup.fileName());
        const qint64 age = now - epoch;

        bool keep = false;
        if (age < RecentTierSeconds)
            keep = true;
        else if (age < HourlyTierSeconds)
            keep = isFirstInBucket(QStringLiteral("h") + QString::number(epoch / 3600));
        else if (age < windowSeconds)
            keep = isFirstInBucket(
                    QStringLiteral("d")
                    + QString::number(QDateTime::fromSecsSinceEpoch(epoch).date().toJulianDay()));

        if (i == 0)
            keep = true;

        if (keep)
            ret.append(backup);
    }

    return ret;
}

QString DocumentBackupStorage::appDataFolder()
{
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
            + QStringLiteral("/Backups");
}

QFileInfoList DocumentBackupStorage::backupFiles(const QString &folder)
{
    return DocumentBackupStorage::mergedBackupFiles(QStringList() << folder);
}

QFileInfoList DocumentBackupStorage::mergedBackupFiles(const QStringList &folders)
{
    QSet<QString> fileNames;
    QMultiMap<qint64, QFileInfo> byEpoch;
    for (const QString &folder : folders) {
        const QFileInfoList entries =
                QDir(folder).entryInfoList({ QStringLiteral("*.scrite") }, QDir::Files);
        for (const QFileInfo &entry : entries) {
            const qint64 epoch = DocumentBackupStorage::epochOf(entry.fileName());
            if (epoch > 0 && !fileNames.contains(entry.fileName())) {
                fileNames.insert(entry.fileName());
                byEpoch.insert(epoch, entry);
            }
        }
    }

    QFileInfoList ret;
    for (auto it = byEpoch.constEnd(); it != byEpoch.constBegin();) {
        --it;
        ret.append(it.value());
    }
    return ret;
}

qint64 DocumentBackupStorage::epochOf(const QString &fileName)
{
    const QString baseName = QFileInfo(fileName).completeBaseName();
    const int openIndex = baseName.lastIndexOf(QLatin1Char('['));
    const int closeIndex = baseName.lastIndexOf(QLatin1Char(']'));
    if (openIndex < 0 || closeIndex < openIndex)
        return 0;

    return baseName.mid(openIndex + 1, closeIndex - openIndex - 1).toLongLong();
}

int DocumentBackupStorage::tierOf(qint64 epoch, qint64 now)
{
    const qint64 age = now - epoch;
    if (age < RecentTierSeconds)
        return RecentTier;
    if (age < HourlyTierSeconds)
        return HourlyTier;
    return DailyTier;
}

QString DocumentBackupStorage::tierTitle(int tier)
{
    switch (tier) {
    case RecentTier:
        return QStringLiteral("Last 3 hours - every backup");
    case HourlyTier:
        return QStringLiteral("Last 24 hours - one per hour");
    default:
        break;
    }
    return QStringLiteral("Earlier - one per day");
}

QString DocumentBackupStorage::windowLabel(int days)
{
    switch (days) {
    case 7:
        return QStringLiteral("1 week");
    case 14:
        return QStringLiteral("2 weeks");
    case 30:
        return QStringLiteral("1 month");
    case 60:
        return QStringLiteral("2 months");
    case 90:
        return QStringLiteral("3 months");
    default:
        break;
    }
    return QString::number(days) + QStringLiteral(" days");
}

QString DocumentBackupStorage::describe(int days)
{
    return QStringLiteral("Backups from the last 3 hours are all kept, at least 5 minutes apart. "
                          "Going further back, we keep one backup per hour for the first day, "
                          "and one per day after that, up to %1 ago. Older backups are removed "
                          "automatically, so your disk space is never wasted.")
            .arg(DocumentBackupStorage::windowLabel(days));
}

QJsonArray DocumentBackupStorage::locationChoices()
{
    const QList<QPair<int, QString>> choices = {
        { SharedFolder, QStringLiteral("Next to my screenplays, in a \"Scrite Backups\" folder") },
        { AppDataFolder, QStringLiteral("In Scrite's own data folder") },
        { CustomFolder, QStringLiteral("In a folder I choose") }
    };

    QJsonArray ret;
    for (const QPair<int, QString> &choice : choices) {
        QJsonObject item;
        item.insert(QStringLiteral("value"), choice.first);
        item.insert(QStringLiteral("label"), choice.second);
        ret.append(item);
    }
    return ret;
}

QJsonArray DocumentBackupStorage::retentionChoices()
{
    QJsonArray ret;
    const QList<int> days = { 7, 14, 30, 60, 90 };
    for (int value : days) {
        QJsonObject item;
        item.insert(QStringLiteral("value"), value);
        item.insert(QStringLiteral("label"), DocumentBackupStorage::windowLabel(value));
        ret.append(item);
    }
    return ret;
}

QJsonObject DocumentBackupStorage::readMarker(const QString &folder)
{
    QFile file(folder + QStringLiteral("/") + markerFileName());
    if (!file.open(QFile::ReadOnly))
        return QJsonObject();

    return QJsonDocument::fromJson(file.readAll()).object();
}

void DocumentBackupStorage::writeMarker(const QString &folder, const QString &documentId,
                                        const QString &fileName)
{
    const QFileInfo fi(fileName);

    QJsonObject json;
    json.insert(QStringLiteral("documentName"), fi.completeBaseName());
    json.insert(QStringLiteral("documentId"), documentId);
    json.insert(QStringLiteral("lastKnownPath"), fi.absoluteFilePath());
    const QByteArray bytes = QJsonDocument(json).toJson();

    QFile file(folder + QStringLiteral("/") + markerFileName());
    if (file.open(QFile::ReadOnly) && file.readAll() == bytes)
        return;
    file.close();

    if (file.open(QFile::WriteOnly | QFile::Truncate))
        file.write(bytes);
}

bool DocumentBackupStorage::removeFile(const QString &path)
{
    QFile::setPermissions(path, QFile::permissions(path) | QFileDevice::WriteOwner);
    return QFile::remove(path);
}

void DocumentBackupStorage::removeFolderIfEmpty(const QString &folder)
{
    const QDir dir(folder);
    if (!dir.exists())
        return;

    QStringList entries =
            dir.entryList(QDir::Files | QDir::Dirs | QDir::NoDotAndDotDot | QDir::Hidden);
    entries.removeAll(markerFileName());
    entries.removeAll(migratedMarkerFileName());
    if (!entries.isEmpty())
        return;

    QFile::remove(folder + QStringLiteral("/") + markerFileName());
    QFile::remove(folder + QStringLiteral("/") + migratedMarkerFileName());
    QDir().rmdir(folder);

    const QFileInfo parent(QFileInfo(folder).absolutePath());
    if (parent.fileName() == sharedFolderName())
        QDir().rmdir(parent.absoluteFilePath());
}

DocumentBackupMigration::DocumentBackupMigration(QObject *parent) : QObject(parent) { }

DocumentBackupMigration::~DocumentBackupMigration() { }

bool DocumentBackupMigration::start(const DocumentBackupStorage &storage, int retentionDays,
                                    const QString &documentId, const QString &fileName)
{
    if (m_running)
        return false;

    const QString target = storage.folderFor(documentId, fileName);
    const QStringList sources = storage.otherFolders(documentId, fileName);

    const QStringList siblings = storage.siblingFolders(fileName);

    int sourceFileCount = 0;
    for (const QString &source : sources)
        sourceFileCount += DocumentBackupStorage::backupFiles(source).size();

    int siblingFileCount = 0;
    for (const QString &sibling : siblings)
        siblingFileCount += DocumentBackupStorage::backupFiles(sibling).size();

    if (sourceFileCount + siblingFileCount == 0) {
        for (const QString &source : sources)
            DocumentBackupStorage::removeFolderIfEmpty(source);
        return false;
    }

    const QString windowLabel = DocumentBackupStorage::windowLabel(retentionDays);

    this->setOldFolders(QStringList(), 0);
    this->setFreedBytes(0);
    this->update(0, QStringLiteral("Getting ready ..."), 0, 0, 0);
    if (m_folder != target) {
        m_folder = target;
        emit folderChanged();
    }
    if (m_windowLabel != windowLabel) {
        m_windowLabel = windowLabel;
        emit windowLabelChanged();
    }
    this->setRunning(true);
    emit started();

    QFutureWatcher<void> *futureWatcher = new QFutureWatcher<void>(this);
    connect(futureWatcher, &QFutureWatcher<void>::finished, this, [=]() {
        futureWatcher->deleteLater();
        this->setRunning(false);
        emit finished();
    });

    futureWatcher->setFuture(QtConcurrent::run([=]() {
        int copied = 0;
        int skipped = 0;
        int failed = 0;
        int done = 0;
        QStringList oldFolders;
        const int total = sourceFileCount + siblingFileCount + 1 + siblings.size();

        auto publish = [&](const QString &message, qreal progress) {
            QMetaObject::invokeMethod(
                    this, [=]() { this->update(progress, message, copied, skipped, failed); },
                    Qt::QueuedConnection);
        };

        auto copyInto = [&](const QStringList &folders, const QString &destinationFolder) {
            QDir().mkpath(destinationFolder);
            QFile::remove(destinationFolder + QStringLiteral("/") + migratedMarkerFileName());

            QSet<QString> keptNames;
            const QFileInfoList kept = storage.retained(DocumentBackupStorage::mergedBackupFiles(
                    QStringList() << destinationFolder << folders));
            for (const QFileInfo &file : kept)
                keptNames.insert(file.fileName());

            for (const QString &source : folders) {
                const QString message = QStringLiteral("Copying backups from \"%1\"")
                                                .arg(QFileInfo(source).fileName());
                bool sourceFailed = false;

                const QFileInfoList files = DocumentBackupStorage::backupFiles(source);
                for (const QFileInfo &file : files) {
                    publish(message, qreal(done) / total);

                    const QString destination =
                            destinationFolder + QStringLiteral("/") + file.fileName();
                    const bool alreadyThere = QFileInfo::exists(destination);
                    if (!alreadyThere && !keptNames.contains(file.fileName())) {
                        skipped++;
                    } else if (!alreadyThere) {
                        if (QFile::copy(file.absoluteFilePath(), destination)) {
                            QFile::setPermissions(destination,
                                                  QFileDevice::ReadOwner | QFileDevice::ReadUser);
                            copied++;
                        } else {
                            failed++;
                            sourceFailed = true;
                        }
                    }

                    done++;
                }

                if (!sourceFailed)
                    writeMigratedMarker(source, destinationFolder);
                oldFolders.append(source);
            }
        };

        copyInto(sources, target);
        DocumentBackupStorage::writeMarker(target, documentId, fileName);

        publish(QStringLiteral("Removing backups older than %1").arg(windowLabel),
                qreal(done) / total);

        storage.prune(target);
        done++;

        for (const QString &sibling : siblings) {
            QString siblingFileName;
            QString siblingDocumentId;
            const QString siblingTarget = storage.folderForSibling(
                    sibling, fileName, &siblingFileName, &siblingDocumentId);
            if (siblingTarget.isEmpty()) {
                done += DocumentBackupStorage::backupFiles(sibling).size() + 1;
                continue;
            }

            copyInto(QStringList() << sibling, siblingTarget);
            DocumentBackupStorage::writeMarker(siblingTarget, siblingDocumentId, siblingFileName);

            storage.prune(siblingTarget);
            done++;
        }

        qint64 oldFoldersSize = 0;
        for (const QString &oldFolder : std::as_const(oldFolders)) {
            const QFileInfoList files = DocumentBackupStorage::backupFiles(oldFolder);
            for (const QFileInfo &file : files)
                oldFoldersSize += file.size();
        }

        QMetaObject::invokeMethod(
                this, [=]() { this->setOldFolders(oldFolders, oldFoldersSize); },
                Qt::QueuedConnection);
        publish(QStringLiteral("All done"), 1);
    }));

    return true;
}

void DocumentBackupMigration::deleteOldFolders()
{
    if (m_running || m_failedCount > 0 || m_oldFolders.isEmpty())
        return;

    const QStringList folders = m_oldFolders;

    this->update(0, QStringLiteral("Deleting old backups ..."), m_copiedCount, m_skippedCount,
                 m_failedCount);
    this->setDeleting(true);
    this->setRunning(true);

    QFutureWatcher<qint64> *futureWatcher = new QFutureWatcher<qint64>(this);
    connect(futureWatcher, &QFutureWatcher<qint64>::finished, this, [=]() {
        const qint64 freed = futureWatcher->result();
        futureWatcher->deleteLater();

        this->setFreedBytes(freed);
        this->setOldFolders(QStringList(), 0);
        this->update(1, QStringLiteral("All done"), m_copiedCount, m_skippedCount, m_failedCount);
        this->setDeleting(false);
        this->setRunning(false);
        emit finished();
    });

    futureWatcher->setFuture(QtConcurrent::run([=]() -> qint64 {
        int done = 0;
        int total = 0;
        qint64 freed = 0;

        for (const QString &folder : folders)
            total += DocumentBackupStorage::backupFiles(folder).size();

        for (const QString &folder : folders) {
            const QString message =
                    QStringLiteral("Deleting \"%1\"").arg(QFileInfo(folder).fileName());
            const QFileInfoList files = DocumentBackupStorage::backupFiles(folder);
            for (const QFileInfo &file : files) {
                QMetaObject::invokeMethod(
                        this,
                        [=]() {
                            this->update(qreal(done) / qMax(total, 1), message, m_copiedCount,
                                         m_skippedCount, m_failedCount);
                        },
                        Qt::QueuedConnection);

                const qint64 size = file.size();
                if (DocumentBackupStorage::removeFile(file.absoluteFilePath()))
                    freed += size;
                done++;
            }

            DocumentBackupStorage::removeFolderIfEmpty(folder);
        }

        return freed;
    }));
}

void DocumentBackupMigration::update(qreal progress, const QString &message, int copied,
                                     int skipped, int failed)
{
    if (m_progress != progress) {
        m_progress = progress;
        emit progressChanged();
    }

    if (m_message != message) {
        m_message = message;
        emit messageChanged();
    }

    if (m_copiedCount != copied) {
        m_copiedCount = copied;
        emit copiedCountChanged();
    }

    if (m_skippedCount != skipped) {
        m_skippedCount = skipped;
        emit skippedCountChanged();
    }

    if (m_failedCount != failed) {
        m_failedCount = failed;
        emit failedCountChanged();
    }
}

void DocumentBackupMigration::setOldFolders(const QStringList &folders, qint64 size)
{
    if (m_oldFolders != folders) {
        m_oldFolders = folders;
        emit oldFoldersChanged();
    }

    if (m_oldFoldersSize != size) {
        m_oldFoldersSize = size;
        emit oldFoldersSizeChanged();
    }
}

void DocumentBackupMigration::setFreedBytes(qint64 val)
{
    if (m_freedBytes == val)
        return;

    m_freedBytes = val;
    emit freedBytesChanged();
}

void DocumentBackupMigration::setDeleting(bool val)
{
    if (m_deleting == val)
        return;

    m_deleting = val;
    emit deletingChanged();
}

void DocumentBackupMigration::setRunning(bool val)
{
    if (m_running == val)
        return;

    m_running = val;
    emit runningChanged();
}

BackupStrategy *BackupStrategy::instance()
{
    static BackupStrategy *theInstance = new BackupStrategy(Application::instance());
    return theInstance;
}

BackupStrategy::BackupStrategy(QObject *parent) : QObject(parent)
{
    QSettings *settings = Application::instance()->settings();
    m_location = settings->value(QStringLiteral("Backups/location"), m_location).toInt();
    m_retentionDays =
            settings->value(QStringLiteral("Backups/retentionDays"), m_retentionDays).toInt();
    m_customFolder = settings->value(QStringLiteral("Backups/customFolder")).toString();
    m_knownCustomFolders =
            settings->value(QStringLiteral("Backups/knownCustomFolders")).toStringList();
}

BackupStrategy::~BackupStrategy() { }

void BackupStrategy::setLocation(int val)
{
    if (val < DocumentBackupStorage::SharedFolder || val > DocumentBackupStorage::CustomFolder
        || m_location == val)
        return;

    m_location = val;
    emit locationChanged();
    emit rootFolderChanged();
    emit managedFolderChanged();

    QSettings *settings = Application::instance()->settings();
    settings->setValue(QStringLiteral("Backups/location"), m_location);

    emit storageChanged();
}

void BackupStrategy::setCustomFolder(const QString &val)
{
    if (m_customFolder == val)
        return;

    if (!m_customFolder.isEmpty() && !m_knownCustomFolders.contains(m_customFolder))
        m_knownCustomFolders.append(m_customFolder);

    m_customFolder = val;
    emit customFolderChanged();
    emit rootFolderChanged();
    emit managedFolderChanged();

    QSettings *settings = Application::instance()->settings();
    settings->setValue(QStringLiteral("Backups/customFolder"), m_customFolder);
    settings->setValue(QStringLiteral("Backups/knownCustomFolders"), m_knownCustomFolders);

    if (m_location == DocumentBackupStorage::CustomFolder)
        emit storageChanged();
}

void BackupStrategy::setRetentionDays(int val)
{
    if (val < 1 || m_retentionDays == val)
        return;

    m_retentionDays = val;
    emit retentionDaysChanged();
    emit retentionDescriptionChanged();

    QSettings *settings = Application::instance()->settings();
    settings->setValue(QStringLiteral("Backups/retentionDays"), m_retentionDays);
}

QString BackupStrategy::retentionDescription() const
{
    return DocumentBackupStorage::describe(m_retentionDays);
}

QString BackupStrategy::rootFolder() const
{
    return this->storage().rootFolder();
}

QString BackupStrategy::managedFolder() const
{
    const QString root = this->rootFolder();
    return root.isEmpty() ? DocumentBackupStorage::appDataFolder() : root;
}

QJsonArray BackupStrategy::locationChoices() const
{
    return DocumentBackupStorage::locationChoices();
}

QJsonArray BackupStrategy::retentionChoices() const
{
    return DocumentBackupStorage::retentionChoices();
}

QString BackupStrategy::sizeText(qint64 bytes) const
{
    return QLocale().formattedDataSize(bytes, 1);
}

DocumentBackupStorage BackupStrategy::storage() const
{
    return DocumentBackupStorage(m_location, m_customFolder, m_retentionDays, m_knownCustomFolders);
}

BackupLibrary::BackupLibrary(QObject *parent) : QAbstractListModel(parent)
{
    connect(&m_scanWatcher, &QFutureWatcher<QList<Entry>>::finished, this, [=]() {
        this->applyScanResult(m_scanWatcher.result());

        m_loading = false;
        emit loadingChanged();

        if (m_reloadAgain) {
            m_reloadAgain = false;
            this->startReload();
        }
    });
}

BackupLibrary::~BackupLibrary()
{
    m_scanWatcher.waitForFinished();
}

void BackupLibrary::setRootFolder(const QString &val)
{
    if (m_rootFolder == val)
        return;

    m_rootFolder = val;
    emit rootFolderChanged();

    this->reload();
}

void BackupLibrary::setProtectedFolder(const QString &val)
{
    if (m_protectedFolder == val)
        return;

    m_protectedFolder = val;
    emit protectedFolderChanged();
}

void BackupLibrary::setSortBy(int val)
{
    if (m_sortBy == val)
        return;

    m_sortBy = val;
    emit sortByChanged();

    this->beginResetModel();
    this->sortEntries(m_entries);
    this->endResetModel();
}

int BackupLibrary::selectedDocumentCount() const
{
    int ret = 0;
    for (const Entry &entry : m_entries) {
        if (this->selectedCountOf(entry) > 0)
            ret++;
    }
    return ret;
}

void BackupLibrary::reload()
{
    this->startReload();
}

QJsonArray BackupLibrary::backupsOf(int row) const
{
    QJsonArray ret;
    if (row < 0 || row >= m_entries.size())
        return ret;

    const Entry &entry = m_entries.at(row);
    const qint64 now = QDateTime::currentSecsSinceEpoch();
    for (const QFileInfo &backup : entry.backups) {
        const qint64 epoch = DocumentBackupStorage::epochOf(backup.fileName());
        const QDateTime dateTime = QDateTime::fromSecsSinceEpoch(epoch);

        QJsonObject item;
        item.insert(QStringLiteral("filePath"), backup.absoluteFilePath());
        item.insert(QStringLiteral("timestampAsString"), dateTime.toString());
        item.insert(QStringLiteral("relativeTime"), Utils::TMath::relativeTime(dateTime));
        item.insert(QStringLiteral("fileSize"), backup.size());
        item.insert(QStringLiteral("tier"), DocumentBackupStorage::tierOf(epoch, now));
        item.insert(QStringLiteral("isProtected"), this->isProtectedFile(entry, backup));
        ret.append(item);
    }
    return ret;
}

bool BackupLibrary::isBackupSelected(const QString &filePath) const
{
    return m_selected.contains(filePath);
}

bool BackupLibrary::isBackupProtected(const QString &filePath) const
{
    for (const Entry &entry : m_entries) {
        for (const QFileInfo &backup : entry.backups) {
            if (backup.absoluteFilePath() == filePath)
                return this->isProtectedFile(entry, backup);
        }
    }
    return false;
}

void BackupLibrary::setBackupSelected(const QString &filePath, bool selected)
{
    if (selected && this->isBackupProtected(filePath))
        return;

    const QSet<QString> previous = m_selected;
    if (selected)
        m_selected.insert(filePath);
    else
        m_selected.remove(filePath);
    this->selectionUpdated(previous);
}

void BackupLibrary::setDocumentSelected(int row, bool selected)
{
    if (row < 0 || row >= m_entries.size())
        return;

    const QSet<QString> previous = m_selected;
    const Entry &entry = m_entries.at(row);
    for (const QFileInfo &backup : entry.backups) {
        if (!selected)
            m_selected.remove(backup.absoluteFilePath());
        else if (!this->isProtectedFile(entry, backup))
            m_selected.insert(backup.absoluteFilePath());
    }
    this->selectionUpdated(previous);
}

void BackupLibrary::selectAll(bool selected)
{
    const QSet<QString> previous = m_selected;
    m_selected.clear();
    if (selected) {
        for (const Entry &entry : m_entries) {
            for (const QFileInfo &backup : entry.backups) {
                if (!this->isProtectedFile(entry, backup))
                    m_selected.insert(backup.absoluteFilePath());
            }
        }
    }
    this->selectionUpdated(previous);
}

void BackupLibrary::selectMissingOriginals()
{
    const QSet<QString> previous = m_selected;
    for (const Entry &entry : m_entries) {
        if (entry.originalExists)
            continue;

        for (const QFileInfo &backup : entry.backups) {
            if (!this->isProtectedFile(entry, backup))
                m_selected.insert(backup.absoluteFilePath());
        }
    }
    this->selectionUpdated(previous);
}

void BackupLibrary::selectOlderThan(int days)
{
    const QSet<QString> previous = m_selected;
    const qint64 cutoff = QDateTime::currentSecsSinceEpoch() - qint64(days) * 24 * 60 * 60;
    for (const Entry &entry : m_entries) {
        for (const QFileInfo &backup : entry.backups) {
            if (DocumentBackupStorage::epochOf(backup.fileName()) < cutoff
                && !this->isProtectedFile(entry, backup))
                m_selected.insert(backup.absoluteFilePath());
        }
    }
    this->selectionUpdated(previous);
}

int BackupLibrary::deleteSelected()
{
    int deleted = 0;
    for (const Entry &entry : std::as_const(m_entries)) {
        for (const QFileInfo &backup : entry.backups) {
            if (!m_selected.contains(backup.absoluteFilePath())
                || this->isProtectedFile(entry, backup))
                continue;

            if (DocumentBackupStorage::removeFile(backup.absoluteFilePath()))
                deleted++;
        }

        if (DocumentBackupStorage::backupFiles(entry.folder).isEmpty())
            DocumentBackupStorage::removeFolderIfEmpty(entry.folder);
    }

    const QSet<QString> previous = m_selected;
    m_selected.clear();
    this->selectionUpdated(previous);

    this->reload();
    return deleted;
}

int BackupLibrary::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_entries.size();
}

QVariant BackupLibrary::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_entries.size())
        return QVariant();

    const Entry &entry = m_entries.at(index.row());
    switch (role) {
    case Qt::DisplayRole:
    case DocumentNameRole:
        return entry.documentName;
    case FolderPathRole:
        return entry.folder;
    case LastKnownPathRole:
        return entry.lastKnownPath;
    case OriginalExistsRole:
        return entry.originalExists;
    case BackupCountRole:
        return entry.backups.size();
    case TotalSizeRole:
        return entry.totalSize;
    case NewestRelativeTimeRole:
        return Utils::TMath::relativeTime(QDateTime::fromSecsSinceEpoch(entry.newestEpoch));
    case SelectedCountRole:
        return this->selectedCountOf(entry);
    case SelectableCountRole:
        return this->selectableCountOf(entry);
    case CheckStateRole: {
        const int selected = this->selectedCountOf(entry);
        if (selected == 0)
            return int(Qt::Unchecked);
        return selected >= this->selectableCountOf(entry) ? int(Qt::Checked)
                                                          : int(Qt::PartiallyChecked);
    }
    }

    return QVariant();
}

QHash<int, QByteArray> BackupLibrary::roleNames() const
{
    return { { FolderPathRole, QByteArrayLiteral("folderPath") },
             { DocumentNameRole, QByteArrayLiteral("documentName") },
             { LastKnownPathRole, QByteArrayLiteral("lastKnownPath") },
             { OriginalExistsRole, QByteArrayLiteral("originalExists") },
             { BackupCountRole, QByteArrayLiteral("backupCount") },
             { TotalSizeRole, QByteArrayLiteral("totalSize") },
             { NewestRelativeTimeRole, QByteArrayLiteral("newestRelativeTime") },
             { SelectedCountRole, QByteArrayLiteral("selectedCount") },
             { SelectableCountRole, QByteArrayLiteral("selectableCount") },
             { CheckStateRole, QByteArrayLiteral("checkState") } };
}

void BackupLibrary::startReload()
{
    if (m_loading) {
        m_reloadAgain = true;
        return;
    }

    m_loading = true;
    emit loadingChanged();

    m_scanWatcher.setFuture(QtConcurrent::run(&BackupLibrary::scan, m_rootFolder));
}

void BackupLibrary::applyScanResult(const QList<Entry> &scanned)
{
    QList<Entry> entries = scanned;
    this->sortEntries(entries);

    int backupCount = 0;
    qint64 totalSize = 0;
    QSet<QString> allPaths;
    for (const Entry &entry : entries) {
        backupCount += entry.backups.size();
        totalSize += entry.totalSize;
        for (const QFileInfo &backup : entry.backups)
            allPaths.insert(backup.absoluteFilePath());
    }

    const QSet<QString> previous = m_selected;

    this->beginResetModel();
    m_entries = entries;
    m_backupCount = backupCount;
    m_totalSize = totalSize;
    m_selected.intersect(allPaths);
    this->endResetModel();

    emit countChanged();
    emit backupCountChanged();
    emit totalSizeChanged();

    this->selectionUpdated(previous);
}

void BackupLibrary::sortEntries(QList<Entry> &entries) const
{
    auto isBefore = [this](const Entry &a, const Entry &b) {
        if (m_sortBy == SortByName)
            return QString::compare(a.documentName, b.documentName, Qt::CaseInsensitive) < 0;
        if (m_sortBy == SortByNewest)
            return a.newestEpoch > b.newestEpoch;
        return a.totalSize > b.totalSize;
    };

    for (int i = 0; i < entries.size(); i++) {
        int best = i;
        for (int j = i + 1; j < entries.size(); j++) {
            if (isBefore(entries.at(j), entries.at(best)))
                best = j;
        }
        if (best != i)
            qSwap(entries[i], entries[best]);
    }
}

bool BackupLibrary::isProtectedFile(const Entry &entry, const QFileInfo &backup) const
{
    if (m_protectedFolder.isEmpty()
        || QDir::cleanPath(entry.folder) != QDir::cleanPath(m_protectedFolder)
        || entry.backups.isEmpty())
        return false;

    return entry.backups.first().absoluteFilePath() == backup.absoluteFilePath();
}

int BackupLibrary::selectedCountOf(const Entry &entry) const
{
    int ret = 0;
    for (const QFileInfo &backup : entry.backups) {
        if (m_selected.contains(backup.absoluteFilePath()))
            ret++;
    }
    return ret;
}

int BackupLibrary::selectableCountOf(const Entry &entry) const
{
    int ret = 0;
    for (const QFileInfo &backup : entry.backups) {
        if (!this->isProtectedFile(entry, backup))
            ret++;
    }
    return ret;
}

void BackupLibrary::selectionUpdated(const QSet<QString> &previous)
{
    if (previous == m_selected)
        return;

    qint64 selectedSize = 0;
    for (const Entry &entry : std::as_const(m_entries)) {
        for (const QFileInfo &backup : entry.backups) {
            if (m_selected.contains(backup.absoluteFilePath()))
                selectedSize += backup.size();
        }
    }
    m_selectedSize = selectedSize;

    if (!m_entries.isEmpty())
        emit dataChanged(this->index(0), this->index(m_entries.size() - 1),
                         { SelectedCountRole, CheckStateRole });

    emit selectedBackupCountChanged();
    emit selectedSizeChanged();
    emit selectedDocumentCountChanged();
}

QList<BackupLibrary::Entry> BackupLibrary::scan(const QString &rootFolder)
{
    QList<Entry> ret;
    if (rootFolder.isEmpty())
        return ret;

    static const QRegularExpression idSuffix(QStringLiteral(R"(\s\([0-9a-fA-F]{8}\)$)"));

    const QFileInfoList folders =
            QDir(rootFolder).entryInfoList(QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    for (const QFileInfo &folder : folders) {
        const QFileInfoList backups = DocumentBackupStorage::backupFiles(folder.absoluteFilePath());
        if (backups.isEmpty())
            continue;

        const QJsonObject marker = DocumentBackupStorage::readMarker(folder.absoluteFilePath());

        Entry entry;
        entry.folder = folder.absoluteFilePath();
        entry.backups = backups;
        entry.newestEpoch = DocumentBackupStorage::epochOf(backups.first().fileName());
        entry.documentName = marker.value(QStringLiteral("documentName")).toString();
        if (entry.documentName.isEmpty())
            entry.documentName = folder.fileName().remove(idSuffix);
        entry.lastKnownPath = marker.value(QStringLiteral("lastKnownPath")).toString();
        entry.originalExists =
                entry.lastKnownPath.isEmpty() || QFileInfo::exists(entry.lastKnownPath);
        for (const QFileInfo &backup : backups)
            entry.totalSize += backup.size();

        ret.append(entry);
    }
    return ret;
}
