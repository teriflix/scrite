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

#include "scrite.h"

#include "user.h"
#include "form.h"
#include "utils.h"
#include "quazip.h"
#include "appwindow.h"
#include "quazipfile.h"
#include "restapicall.h"
#include "application.h"
#include "backuplibrary.h"
#include "scritedocument.h"
#include "dialoguevariations.h"
#include "notificationmanager.h"
#include "scritedocumentvault.h"

#include <QFile>
#include <QJsonObject>
#include <QJsonValue>
#include <QProcess>
#include <QSettings>

Application *Scrite::app()
{
    return Application::instance();
}

QQuickWindow *Scrite::window()
{
    return AppWindow::instance();
}

User *Scrite::user()
{
    return User::instance();
}

RestApi *Scrite::restApi()
{
    return RestApi::instance();
}

ScriteDocument *Scrite::document()
{
    return ScriteDocument::instance();
}

Forms *Scrite::globalForms()
{
    return Forms::global();
}

NoteListModel *Scrite::noteListModel() const
{
    return NoteListModel::instance();
}

ScriteDocumentVault *Scrite::vault()
{
    return ScriteDocumentVault::instance();
}

BackupStrategy *Scrite::backupStrategy()
{
    return BackupStrategy::instance();
}

NotificationManager *Scrite::notifications()
{
    return NotificationManager::instance();
}

DialogueVariations *Scrite::dialogueVariations()
{
    return DialogueVariations::instance();
}

QString Scrite::m_fileNameToOpen;
void Scrite::setFileNameToOpen(const QString &val)
{
    if (m_fileNameToOpen.isEmpty())
        m_fileNameToOpen = val;
}

QStringList Scrite::defaultTransitions()
{
    return QStringList(
            { QStringLiteral("CUT TO"), QStringLiteral("DISSOLVE TO"), QStringLiteral("FADE IN"),
              QStringLiteral("FADE OUT"), QStringLiteral("FADE TO"), QStringLiteral("FLASHBACK"),
              QStringLiteral("FLASH CUT TO"), QStringLiteral("FREEZE FRAME"),
              QStringLiteral("IRIS IN"), QStringLiteral("IRIS OUT"), QStringLiteral("JUMP CUT TO"),
              QStringLiteral("MATCH CUT TO"), QStringLiteral("MATCH DISSOLVE TO"),
              QStringLiteral("SMASH CUT TO"), QStringLiteral("STOCK SHOT"),
              QStringLiteral("TIME CUT"), QStringLiteral("WIPE TO") });
}

QStringList Scrite::defaultShots()
{
    return QStringList({ QStringLiteral("AIR"), QStringLiteral("CLOSE ON"),
                         QStringLiteral("CLOSER ON"), QStringLiteral("CLOSEUP"),
                         QStringLiteral("ESTABLISHING"), QStringLiteral("EXTREME CLOSEUP"),
                         QStringLiteral("INSERT"), QStringLiteral("POV"), QStringLiteral("SURFACE"),
                         QStringLiteral("THREE SHOT"), QStringLiteral("TWO SHOT"),
                         QStringLiteral("UNDERWATER"), QStringLiteral("WIDE"),
                         QStringLiteral("WIDE ON"), QStringLiteral("WIDER ANGLE") });
}

Locale Scrite::locale()
{
    Locale ret;

    const QLocale locale = QLocale::system();

    ret.currency.code = locale.currencySymbol(QLocale::CurrencyIsoCode).toLower();
    ret.currency.symbol = locale.currencySymbol(QLocale::CurrencySymbol);
    ret.country.code = locale.territoryToString(locale.territory());
    ret.country.name = locale.nativeTerritoryName();

    return ret;
}

QJsonValue Scrite::prelaunchChecks()
{
#if defined(Q_OS_WIN) && defined(SCRITE_PRODUCTION_BUILD)
    // Returns a QJsonObject with "uninstaller" and "version" keys if a legacy NSIS-installed
    // version of Scrite is present. "uninstaller" is the path from UninstallString (or "YES"
    // if the key exists but is empty). Returns QJsonValue() (undefined) when no legacy install
    // is found, including on non-Windows platforms.
    const char *const nsisRegPaths[] = {
        "HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\Scrite",
        "HKEY_LOCAL_MACHINE\\SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion"
        "\\Uninstall\\Scrite",
    };
    for (const char *regPath : nsisRegPaths) {
        const QSettings reg(QLatin1String(regPath), QSettings::NativeFormat);
        if (!reg.contains(QStringLiteral("UninstallString")))
            continue;
        const QString uninstaller = reg.value(QStringLiteral("UninstallString")).toString();
        const QString version = reg.value(QStringLiteral("DisplayVersion")).toString();
        return QJsonObject { { QStringLiteral("uninstaller"),
                               uninstaller.isEmpty() ? QStringLiteral("YES") : uninstaller },
                             { QStringLiteral("version"), version } };
    }
#endif
    return QJsonValue();
}

void Scrite::launchLegacyUninstaller(const QString &path)
{
#if defined(Q_OS_WIN)
    if (path.isEmpty() || path == QStringLiteral("YES"))
        return;
    // NSIS UninstallString may be unquoted ("C:\Prog Files\uninst.exe") or quoted with
    // args ("C:\Prog Files\uninst.exe" /S). splitCommand splits on spaces, so only use
    // it when the string starts with a quote; otherwise the whole string is the program.
    QString program;
    QStringList arguments;
    if (path.startsWith(QLatin1Char('"'))) {
        const QStringList parts = QProcess::splitCommand(path);
        if (!parts.isEmpty()) {
            program = parts.first();
            arguments = parts.mid(1);
        }
    } else {
        program = path;
    }
    if (!program.isEmpty())
        QProcess::startDetached(program, arguments);
#else
    Q_UNUSED(path)
#endif
}

static QString licenseAcceptedKey()
{
    QString key = QStringLiteral("LicenseAccepted/") + QStringLiteral(SCRITE_VERSION);
#ifdef SCRITE_VARIATION
    key += QStringLiteral("/") + QStringLiteral(SCRITE_VARIATION);
#endif
    return key;
}

bool Scrite::isLicenseAccepted()
{
    return Application::instance()->settings()->value(licenseAcceptedKey(), false).toBool();
}

void Scrite::acceptLicense()
{
    Application::instance()->settings()->setValue(licenseAcceptedKey(), true);
}

QString Scrite::licenseText()
{
    QFile file(QStringLiteral(":/LICENSE.txt"));
    if (file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QString::fromUtf8(file.readAll());
    return QString();
}

bool Scrite::hasAdditionalLicense()
{
    return QFile::exists(QStringLiteral(":/ADDITIONAL_LICENSE.txt"));
}

QString Scrite::additionalLicenseText()
{
    QFile file(QStringLiteral(":/ADDITIONAL_LICENSE.txt"));
    if (file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QString::fromUtf8(file.readAll());
    return QString();
}

QString Scrite::currencySymbol(const QString &code)
{
    const QString code2 = code.toLower();
    static const QMap<QString, QString> knownValues = { { "inr", RUPEE_SYMBOL }, { "usd", "$" } };
    if (knownValues.contains(code2))
        return knownValues.value(code2);

    for (int i = 1; i <= QLocale::LastCountry; i++) {
        const QLocale locale(QLocale::AnyLanguage, QLocale::Country(i));
        if (locale.currencySymbol(QLocale::CurrencyIsoCode).toLower() == code2)
            return locale.currencySymbol(QLocale::CurrencySymbol);
    }

    return code.toUpper() + " ";
}

bool Scrite::isFeatureEnabled(AppFeature feature, const QStringList &features)
{
    static const QMap<AppFeature, QString> featureNameMap = {
        { Scrite::ScreenplayFeature, "screenplay" },
        { Scrite::StructureFeature, "structure" },
        { Scrite::NotebookFeature, "notebook" },
        { Scrite::RelationshipGraphFeature, "relationshipgraph" },
        { Scrite::ScriptalayFeature, "scriptalay" },
        { Scrite::TemplateFeature, "template" },
        { Scrite::ReportFeature, "report" },
        { Scrite::ImportFeature, "import" },
        { Scrite::ExportFeature, "export" },
        { Scrite::ScritedFeature, "scrited" },
        { Scrite::WatermarkFeature, "watermark" },
        { Scrite::RecentFilesFeature, "recentfiles" },
        { Scrite::VaultFilesFeature, "vaultfiles" },
        { Scrite::ExtensionsFeature, "extensions" }
    };

    return Scrite::isFeatureNameEnabled(featureNameMap.value(feature), features);
}

bool Scrite::isFeatureNameEnabled(const QString &featureName, const QStringList &features)
{
    const QString lfeatureName = featureName.toLower();
    const auto featurePredicate = [lfeatureName](const QJsonValue &item) -> bool {
        const QString istring = item.toString().toLower();
        return (istring == lfeatureName);
    };
    const auto wildCardPredicate = [](const QJsonValue &item) -> bool {
        return item.toString() == QStringLiteral("*");
    };
    const auto notFeaturePredicate = [lfeatureName](const QJsonValue &item) -> bool {
        const QString istring = item.toString().toLower();
        return istring.startsWith(QChar('!')) && (istring.mid(1) == lfeatureName);
    };

    const bool featureEnabled =
            std::find_if(features.constBegin(), features.constEnd(), featurePredicate)
            != features.constEnd();
    const bool allFeaturesEnabled =
            std::find_if(features.constBegin(), features.constEnd(), wildCardPredicate)
            != features.constEnd();
    const bool featureDisabled =
            std::find_if(features.constBegin(), features.constEnd(), notFeaturePredicate)
            != features.constEnd();
    return (allFeaturesEnabled || featureEnabled) && !featureDisabled;
}

void Scrite::scheduleFreshSpellCheck()
{
    SpellCheckService::scheduleUpdateAll();
}

void doZipRecursively(const QDir &dir, const QDir &rootDir, QuaZip &qzip)
{
    const QFileInfoList entries = dir.entryInfoList(QDir::NoDotAndDotDot | QDir::Files | QDir::Dirs,
                                                    QDir::Name | QDir::DirsLast);
    for (const QFileInfo &entry : entries) {
        if (entry.isDir()) {
            doZipRecursively(entry.absoluteFilePath(), rootDir, qzip);
            continue;
        }

        const QString srcFilePath = entry.absoluteFilePath();
        const QString dstFilePath = rootDir.relativeFilePath(srcFilePath);

        QFile srcFile(srcFilePath);
        if (!srcFile.open(QFile::ReadOnly)) {
            qInfo("Could not open '%s' for reading.", qPrintable(srcFilePath));
            continue;
        }

        QuaZipFile dstFile(&qzip);
        if (!dstFile.open(QFile::WriteOnly, QuaZipNewInfo(dstFilePath, srcFilePath))) {
            qInfo("Could not open '%s' for writing.", qPrintable(srcFilePath));
            continue;
        }

        const int bufferLength = 65535;
        char buffer[bufferLength];
        while (!srcFile.atEnd()) {
            const int nrBytes = srcFile.read(buffer, bufferLength);
            dstFile.write(buffer, nrBytes);
            if (nrBytes < bufferLength)
                break;
        }

        dstFile.close();
        srcFile.close();
    }
}

bool Scrite::doZip(const QFileInfo &zipFileInfo, const QDir &sourceDir,
                   const QList<QPair<QString, int>> &files)
{
    const QString zipFileName = zipFileInfo.absoluteFilePath();

    QuaZip qzip(zipFileName);
    qzip.setFileNameCodec("UTF-8");
    if (!qzip.open(QuaZip::mdCreate)) {
        qInfo("Could not create %s", qPrintable(zipFileName));
        return false;
    }

    for (const QPair<QString, int> &file : files) {
        const QString srcFilePath = sourceDir.absoluteFilePath(file.first);
        const QFileInfo srcFileInfo(srcFilePath);
        const QString dstFilePath = file.first;

        QFile srcFile(srcFilePath);
        if (!srcFile.open(QFile::ReadOnly)) {
            qInfo("Could not open '%s' for reading.", qPrintable(srcFilePath));
            continue;
        }

        QuaZipNewInfo newInfo(dstFilePath);
        newInfo.uncompressedSize = srcFileInfo.size();

        QuaZipFile dstFile(&qzip);
        if (!dstFile.open(QFile::WriteOnly, newInfo, nullptr, 0, Z_DEFLATED,
                          file.second < 0 ? Z_DEFAULT_COMPRESSION : file.second)) {
            qInfo("Could not open '%s' for writing.", qPrintable(dstFilePath));
            continue;
        }

        const int bufferLength = 65535;
        char buffer[bufferLength];
        while (!srcFile.atEnd()) {
            const int nrBytes = srcFile.read(buffer, bufferLength);
            dstFile.write(buffer, nrBytes);
            if (nrBytes < bufferLength)
                break;
        }

        dstFile.close();
        srcFile.close();
    }

    qzip.close();

    return true;
}

bool Scrite::doZip(const QFileInfo &zipFileInfo, const QDir &rootDir)
{
    const QString zipFileName = zipFileInfo.absoluteFilePath();

    QuaZip qzip(zipFileName);
    qzip.setUtf8Enabled(true);
    if (!qzip.open(QuaZip::mdCreate)) {
        qInfo("Could not create %s", qPrintable(zipFileName));
        return false;
    }

    doZipRecursively(rootDir, rootDir, qzip);

    qzip.close();

    return true;
}

bool Scrite::doUnzip(const QFileInfo &zipFileInfo, const QTemporaryDir &dstDir)
{
    const QString zipFileName = zipFileInfo.absoluteFilePath();

    QuaZip qzip(zipFileName);
    qzip.setUtf8Enabled(true);
    if (!qzip.open(QuaZip::mdUnzip)) {
        qInfo("Could not open %s", qPrintable(zipFileName));
        return false;
    }

    const QDir destDirectory(dstDir.path());

    qzip.goToFirstFile();

    while (1) {
        QuaZipFileInfo qfileInfo;
        if (!qzip.getCurrentFileInfo(&qfileInfo))
            break;

        const QFileInfo dstFileInfo(dstDir.filePath(qfileInfo.name));
        const QString dstFileName = dstFileInfo.absoluteFilePath();
        const QString cleanedPath = QDir::cleanPath(dstFileName);

        const QString relPath = destDirectory.relativeFilePath(cleanedPath);
        if (relPath.startsWith("..")) {
            // Security: reject entries with path traversal sequences (e.g., "../../etc/passwd")
            // that would escape the destination directory. relativeFilePath() returns ".."
            // for files outside the destination, allowing us to detect and block such attempts.
            qInfo("Attempted path traversal in ZIP file: %s", qPrintable(qfileInfo.name));
            qzip.goToNextFile();
            continue;
        }

        QDir().mkpath(dstFileInfo.absolutePath());

        QuaZipFile srcFile(&qzip);
        if (!srcFile.open(QFile::ReadOnly)) {
            qInfo("Could not open '%s' for reading.", qPrintable(qfileInfo.name));
            qzip.goToNextFile();
            continue;
        }

        QFile dstFile(dstFileName);
        if (!dstFile.open(QFile::WriteOnly)) {
            qInfo("Could not open '%s' for writing.", qPrintable(dstFileName));
            qzip.goToNextFile();
            continue;
        }

        const int bufferLength = 65535;
        char buffer[bufferLength];
        while (!srcFile.atEnd()) {
            const int nrBytes = srcFile.read(buffer, bufferLength);
            dstFile.write(buffer, nrBytes);
            if (nrBytes < bufferLength)
                break;
        }

        dstFile.close();
        srcFile.close();

        // Files that went into the archive without write permissions (read-only attachments) come
        // out without them. The permissions are in the high 16 bits of the external attributes,
        // as Unix mode bits, and are not there for archives that don't have them.
        const quint32 unixMode = qfileInfo.externalAttr >> 16;
        if (unixMode != 0 && (unixMode & 0222) == 0) {
            const QFileDevice::Permissions writeFlags = QFileDevice::WriteOwner
                    | QFileDevice::WriteUser | QFileDevice::WriteGroup | QFileDevice::WriteOther;
            dstFile.setPermissions(dstFile.permissions() & ~writeFlags);
        }

        qzip.goToNextFile();
    }

    qzip.close();

    return true;
}
