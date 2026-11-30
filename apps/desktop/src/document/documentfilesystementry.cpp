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

#include "documentfilesystementry.h"
#include "documentfilesystem.h"
#include "scritedocument.h"

#include <QDir>

static const QString extensionsFolder = QStringLiteral("extensions/");

DocumentFileSystemEntry::DocumentFileSystemEntry(QObject *parent) : QObject(parent)
{
    ScriteDocument *doc = ScriteDocument::instance();
    connect(doc->fileSystem(), &DocumentFileSystem::auction, this,
            &DocumentFileSystemEntry::onDfsAuction);
    connect(doc, &ScriteDocument::justReset, this,
            &DocumentFileSystemEntry::absoluteFilePathChanged);
    connect(doc, &ScriteDocument::justLoaded, this,
            &DocumentFileSystemEntry::absoluteFilePathChanged);
    connect(doc, &ScriteDocument::justReset, this, &DocumentFileSystemEntry::registerPath);
    connect(doc, &ScriteDocument::justLoaded, this, &DocumentFileSystemEntry::registerPath);
    connect(doc, &ScriteDocument::aboutToSave, this, &DocumentFileSystemEntry::aboutToSave);
    connect(doc, &ScriteDocument::justSaved, this, &DocumentFileSystemEntry::justSaved);
    connect(doc, &ScriteDocument::aboutToReset, this, &DocumentFileSystemEntry::aboutToReset);
}

DocumentFileSystemEntry::~DocumentFileSystemEntry() { }

void DocumentFileSystemEntry::setPath(const QString &val)
{
    const QString val1 = QDir::fromNativeSeparators(val.trimmed());
    QString val2 = QDir::cleanPath(val1);
    if (val2 == QStringLiteral(".") || QDir::isAbsolutePath(val2) || val2 == QStringLiteral("..")
        || val2.startsWith(QStringLiteral("../")))
        val2.clear();
    else if (val1.endsWith(QLatin1Char('/')))
        val2 += QLatin1Char('/');

    if (m_path == val2)
        return;

    m_path = val2;
    this->registerPath();
    emit pathChanged();
    emit absoluteFilePathChanged();
}

QString DocumentFileSystemEntry::absoluteFilePath() const
{
    if (m_path.isEmpty())
        return QString();

    return ScriteDocument::instance()->fileSystem()->absolutePath(this->dfsPath(), true);
}

bool DocumentFileSystemEntry::exists() const
{
    if (m_path.isEmpty())
        return false;

    DocumentFileSystem *fileSystem = ScriteDocument::instance()->fileSystem();
    if (this->isFolder())
        return QDir(fileSystem->absolutePath(this->dfsPath())).exists();

    return fileSystem->exists(this->dfsPath());
}

bool DocumentFileSystemEntry::remove()
{
    if (m_path.isEmpty())
        return false;

    DocumentFileSystem *fileSystem = ScriteDocument::instance()->fileSystem();
    if (this->isFolder()) {
        fileSystem->remove(this->dfsPath());
        return QDir(fileSystem->absolutePath(this->dfsPath())).removeRecursively();
    }

    return fileSystem->remove(this->dfsPath());
}

void DocumentFileSystemEntry::markModified()
{
    ScriteDocument::instance()->markAsModified();
}

QString DocumentFileSystemEntry::dfsPath() const
{
    return extensionsFolder + m_path;
}

// The document file system forgets its entries when the document is reset or loaded, so
// an entry registers its path again then.
void DocumentFileSystemEntry::registerPath()
{
    if (!m_path.isEmpty())
        ScriteDocument::instance()->fileSystem()->registerEntry(this->dfsPath());
}

void DocumentFileSystemEntry::onDfsAuction(const QString &filePath, int *claims)
{
    if (!m_path.isEmpty() && filePath == this->dfsPath())
        *claims = *claims + 1;
}
