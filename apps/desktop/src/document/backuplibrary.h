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

#ifndef BACKUPLIBRARY_H
#define BACKUPLIBRARY_H

#include <QSet>
#include <QObject>
#include <QJsonArray>
#include <QQmlEngine>
#include <QJsonObject>
#include <QFileInfoList>
#include <QFutureWatcher>
#include <QAbstractListModel>

class DocumentBackupStorage
{
    Q_GADGET
    QML_ELEMENT
    QML_UNCREATABLE("Instantiation from QML not allowed.")

public:
    enum Location { SharedFolder, AppDataFolder, CustomFolder };
    Q_ENUM(Location)

    enum Tier { RecentTier, HourlyTier, DailyTier };
    Q_ENUM(Tier)

    struct PruneResult
    {
        int removed = 0;
        qint64 freedBytes = 0;
    };

    DocumentBackupStorage(int location = SharedFolder, const QString &customFolder = QString(),
                          int retentionDays = 30,
                          const QStringList &knownCustomFolders = QStringList());
    ~DocumentBackupStorage();

    QString rootFolder() const;
    QString folderFor(const QString &documentId, const QString &fileName) const;
    QStringList otherFolders(const QString &documentId, const QString &fileName) const;
    QStringList siblingFolders(const QString &fileName) const;
    QString folderForSibling(const QString &siblingFolder, const QString &fileName,
                             QString *siblingFileName, QString *siblingDocumentId) const;

    bool createBackup(const QString &documentId, const QString &fileName) const;
    QFileInfoList retained(const QFileInfoList &backups) const;
    PruneResult prune(const QString &folder) const;

    static QString appDataFolder();
    static QFileInfoList backupFiles(const QString &folder);
    static QFileInfoList mergedBackupFiles(const QStringList &folders);
    static qint64 epochOf(const QString &fileName);
    static int tierOf(qint64 epoch, qint64 now);
    static QString tierTitle(int tier);
    static QString windowLabel(int days);
    static QString describe(int days);
    static QJsonArray locationChoices();
    static QJsonArray retentionChoices();
    static QJsonObject readMarker(const QString &folder);
    static void writeMarker(const QString &folder, const QString &documentId,
                            const QString &fileName);
    static bool removeFile(const QString &path);
    static void removeFolderIfEmpty(const QString &folder);

private:
    int m_location = SharedFolder;
    int m_retentionDays = 30;
    QString m_customFolder;
    QStringList m_knownCustomFolders;
};

class DocumentBackupMigration : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Instantiation from QML not allowed.")

public:
    explicit DocumentBackupMigration(QObject *parent = nullptr);
    ~DocumentBackupMigration() override;

    // clang-format off
    Q_PROPERTY(bool running
               READ isRunning
               NOTIFY runningChanged)
    // clang-format on
    bool isRunning() const { return m_running; }
    Q_SIGNAL void runningChanged();

    // clang-format off
    Q_PROPERTY(qreal progress
               READ progress
               NOTIFY progressChanged)
    // clang-format on
    qreal progress() const { return m_progress; }
    Q_SIGNAL void progressChanged();

    // clang-format off
    Q_PROPERTY(QString message
               READ message
               NOTIFY messageChanged)
    // clang-format on
    QString message() const { return m_message; }
    Q_SIGNAL void messageChanged();

    // clang-format off
    Q_PROPERTY(bool deleting
               READ isDeleting
               NOTIFY deletingChanged)
    // clang-format on
    bool isDeleting() const { return m_deleting; }
    Q_SIGNAL void deletingChanged();

    // clang-format off
    Q_PROPERTY(int copiedCount
               READ copiedCount
               NOTIFY copiedCountChanged)
    // clang-format on
    int copiedCount() const { return m_copiedCount; }
    Q_SIGNAL void copiedCountChanged();

    // clang-format off
    Q_PROPERTY(int skippedCount
               READ skippedCount
               NOTIFY skippedCountChanged)
    // clang-format on
    int skippedCount() const { return m_skippedCount; }
    Q_SIGNAL void skippedCountChanged();

    // clang-format off
    Q_PROPERTY(QStringList oldFolders
               READ oldFolders
               NOTIFY oldFoldersChanged)
    // clang-format on
    QStringList oldFolders() const { return m_oldFolders; }
    Q_SIGNAL void oldFoldersChanged();

    // clang-format off
    Q_PROPERTY(qint64 oldFoldersSize
               READ oldFoldersSize
               NOTIFY oldFoldersSizeChanged)
    // clang-format on
    qint64 oldFoldersSize() const { return m_oldFoldersSize; }
    Q_SIGNAL void oldFoldersSizeChanged();

    // clang-format off
    Q_PROPERTY(int failedCount
               READ failedCount
               NOTIFY failedCountChanged)
    // clang-format on
    int failedCount() const { return m_failedCount; }
    Q_SIGNAL void failedCountChanged();

    // clang-format off
    Q_PROPERTY(qint64 freedBytes
               READ freedBytes
               NOTIFY freedBytesChanged)
    // clang-format on
    qint64 freedBytes() const { return m_freedBytes; }
    Q_SIGNAL void freedBytesChanged();

    // clang-format off
    Q_PROPERTY(QString folder
               READ folder
               NOTIFY folderChanged)
    // clang-format on
    QString folder() const { return m_folder; }
    Q_SIGNAL void folderChanged();

    // clang-format off
    Q_PROPERTY(QString windowLabel
               READ windowLabel
               NOTIFY windowLabelChanged)
    // clang-format on
    QString windowLabel() const { return m_windowLabel; }
    Q_SIGNAL void windowLabelChanged();

    bool start(const DocumentBackupStorage &storage, int retentionDays, const QString &documentId,
               const QString &fileName);
    Q_INVOKABLE void deleteOldFolders();

signals:
    void started();
    void finished();

private:
    void update(qreal progress, const QString &message, int copied, int skipped, int failed);
    void setOldFolders(const QStringList &folders, qint64 size);
    void setFreedBytes(qint64 val);
    void setRunning(bool val);
    void setDeleting(bool val);

private:
    int m_copiedCount = 0;
    int m_skippedCount = 0;
    int m_failedCount = 0;
    bool m_running = false;
    bool m_deleting = false;
    qreal m_progress = 0;
    qint64 m_freedBytes = 0;
    qint64 m_oldFoldersSize = 0;
    QString m_message;
    QString m_folder;
    QString m_windowLabel;
    QStringList m_oldFolders;
};

class BackupStrategy : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_UNCREATABLE("Instantiation from QML not allowed.")

public:
    static BackupStrategy *instance();
    ~BackupStrategy() override;

    // clang-format off
    Q_PROPERTY(int location
               READ location
               WRITE setLocation
               NOTIFY locationChanged)
    // clang-format on
    void setLocation(int val);
    int location() const { return m_location; }
    Q_SIGNAL void locationChanged();

    // clang-format off
    Q_PROPERTY(QString customFolder
               READ customFolder
               WRITE setCustomFolder
               NOTIFY customFolderChanged)
    // clang-format on
    void setCustomFolder(const QString &val);
    QString customFolder() const { return m_customFolder; }
    Q_SIGNAL void customFolderChanged();

    // clang-format off
    Q_PROPERTY(int retentionDays
               READ retentionDays
               WRITE setRetentionDays
               NOTIFY retentionDaysChanged)
    // clang-format on
    void setRetentionDays(int val);
    int retentionDays() const { return m_retentionDays; }
    Q_SIGNAL void retentionDaysChanged();

    // clang-format off
    Q_PROPERTY(QString retentionDescription
               READ retentionDescription
               NOTIFY retentionDescriptionChanged)
    // clang-format on
    QString retentionDescription() const;
    Q_SIGNAL void retentionDescriptionChanged();

    // clang-format off
    Q_PROPERTY(QString rootFolder
               READ rootFolder
               NOTIFY rootFolderChanged)
    // clang-format on
    QString rootFolder() const;
    Q_SIGNAL void rootFolderChanged();

    // clang-format off
    Q_PROPERTY(QString managedFolder
               READ managedFolder
               NOTIFY managedFolderChanged)
    // clang-format on
    QString managedFolder() const;
    Q_SIGNAL void managedFolderChanged();

    // clang-format off
    Q_PROPERTY(QJsonArray locationChoices
               READ locationChoices
               CONSTANT)
    // clang-format on
    QJsonArray locationChoices() const;

    // clang-format off
    Q_PROPERTY(QJsonArray retentionChoices
               READ retentionChoices
               CONSTANT)
    // clang-format on
    QJsonArray retentionChoices() const;

    // clang-format off
    Q_PROPERTY(DocumentBackupMigration *migration
               READ migration
               CONSTANT)
    // clang-format on
    DocumentBackupMigration *migration() { return &m_migration; }

    Q_INVOKABLE QString sizeText(qint64 bytes) const;

    DocumentBackupStorage storage() const;

signals:
    void storageChanged();

private:
    explicit BackupStrategy(QObject *parent = nullptr);

private:
    int m_location = DocumentBackupStorage::SharedFolder;
    int m_retentionDays = 30;
    QString m_customFolder;
    QStringList m_knownCustomFolders;
    DocumentBackupMigration m_migration;
};

class BackupLibrary : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit BackupLibrary(QObject *parent = nullptr);
    ~BackupLibrary() override;

    enum SortBy { SortBySize, SortByName, SortByNewest };
    Q_ENUM(SortBy)

    // clang-format off
    Q_PROPERTY(QString rootFolder
               READ rootFolder
               WRITE setRootFolder
               NOTIFY rootFolderChanged)
    // clang-format on
    void setRootFolder(const QString &val);
    QString rootFolder() const { return m_rootFolder; }
    Q_SIGNAL void rootFolderChanged();

    // clang-format off
    Q_PROPERTY(QString protectedFolder
               READ protectedFolder
               WRITE setProtectedFolder
               NOTIFY protectedFolderChanged)
    // clang-format on
    void setProtectedFolder(const QString &val);
    QString protectedFolder() const { return m_protectedFolder; }
    Q_SIGNAL void protectedFolderChanged();

    // clang-format off
    Q_PROPERTY(int sortBy
               READ sortBy
               WRITE setSortBy
               NOTIFY sortByChanged)
    // clang-format on
    void setSortBy(int val);
    int sortBy() const { return m_sortBy; }
    Q_SIGNAL void sortByChanged();

    // clang-format off
    Q_PROPERTY(bool loading
               READ isLoading
               NOTIFY loadingChanged)
    // clang-format on
    bool isLoading() const { return m_loading; }
    Q_SIGNAL void loadingChanged();

    // clang-format off
    Q_PROPERTY(int count
               READ count
               NOTIFY countChanged)
    // clang-format on
    int count() const { return m_entries.size(); }
    Q_SIGNAL void countChanged();

    // clang-format off
    Q_PROPERTY(int backupCount
               READ backupCount
               NOTIFY backupCountChanged)
    // clang-format on
    int backupCount() const { return m_backupCount; }
    Q_SIGNAL void backupCountChanged();

    // clang-format off
    Q_PROPERTY(qint64 totalSize
               READ totalSize
               NOTIFY totalSizeChanged)
    // clang-format on
    qint64 totalSize() const { return m_totalSize; }
    Q_SIGNAL void totalSizeChanged();

    // clang-format off
    Q_PROPERTY(int selectedBackupCount
               READ selectedBackupCount
               NOTIFY selectedBackupCountChanged)
    // clang-format on
    int selectedBackupCount() const { return m_selected.size(); }
    Q_SIGNAL void selectedBackupCountChanged();

    // clang-format off
    Q_PROPERTY(qint64 selectedSize
               READ selectedSize
               NOTIFY selectedSizeChanged)
    // clang-format on
    qint64 selectedSize() const { return m_selectedSize; }
    Q_SIGNAL void selectedSizeChanged();

    // clang-format off
    Q_PROPERTY(int selectedDocumentCount
               READ selectedDocumentCount
               NOTIFY selectedDocumentCountChanged)
    // clang-format on
    int selectedDocumentCount() const;
    Q_SIGNAL void selectedDocumentCountChanged();

    Q_INVOKABLE void reload();
    Q_INVOKABLE QJsonArray backupsOf(int row) const;
    Q_INVOKABLE bool isBackupSelected(const QString &filePath) const;
    Q_INVOKABLE bool isBackupProtected(const QString &filePath) const;
    Q_INVOKABLE void setBackupSelected(const QString &filePath, bool selected);
    Q_INVOKABLE void setDocumentSelected(int row, bool selected);
    Q_INVOKABLE void selectAll(bool selected);
    Q_INVOKABLE void selectMissingOriginals();
    Q_INVOKABLE void selectOlderThan(int days);
    Q_INVOKABLE int deleteSelected();

    enum Roles {
        FolderPathRole = Qt::UserRole,
        DocumentNameRole,
        LastKnownPathRole,
        OriginalExistsRole,
        BackupCountRole,
        TotalSizeRole,
        NewestRelativeTimeRole,
        SelectedCountRole,
        SelectableCountRole,
        CheckStateRole
    };
    int rowCount(const QModelIndex &parent) const override;
    QVariant data(const QModelIndex &index, int role) const override;
    QHash<int, QByteArray> roleNames() const override;

    struct Entry
    {
        bool originalExists = true;
        qint64 totalSize = 0;
        qint64 newestEpoch = 0;
        QString folder;
        QString documentName;
        QString lastKnownPath;
        QFileInfoList backups;
    };

private:
    void startReload();
    void applyScanResult(const QList<Entry> &entries);
    void sortEntries(QList<Entry> &entries) const;
    bool isProtectedFile(const Entry &entry, const QFileInfo &backup) const;
    int selectedCountOf(const Entry &entry) const;
    int selectableCountOf(const Entry &entry) const;
    void selectionUpdated(const QSet<QString> &previous);
    static QList<Entry> scan(const QString &rootFolder);

private:
    int m_sortBy = SortBySize;
    int m_backupCount = 0;
    bool m_loading = false;
    bool m_reloadAgain = false;
    qint64 m_totalSize = 0;
    qint64 m_selectedSize = 0;
    QString m_rootFolder;
    QString m_protectedFolder;
    QSet<QString> m_selected;
    QList<Entry> m_entries;
    QFutureWatcher<QList<Entry>> m_scanWatcher;
};

#endif // BACKUPLIBRARY_H
