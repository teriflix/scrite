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

#ifndef DOCUMENTFILESYSTEMENTRY_H
#define DOCUMENTFILESYSTEMENTRY_H

#include <QObject>
#include <QQmlEngine>

/**
 * Claims one file in the current document's file system, so that it survives the
 * cleanup that happens before every save, and is packed into the .scrite file.
 *
 * The file always lives under the "extensions/" folder of the document file system.
 * When no live entry claims a file there, it is removed before the next save, unless an entry
 * was ever registered on its path, in which case the document remembers the path (entries.json)
 * and keeps the file, so that the work of an extension that is not enabled is not lost.
 * Call remove() to delete such a file.
 *
 * A path that ends with "/" claims a folder, and every file under it, in the same way. The folder
 * is created when absoluteFilePath is read, and absoluteFilePath ends with "/". exists() tells
 * whether the folder exists, and remove() deletes the folder with everything in it.
 */
class DocumentFileSystemEntry : public QObject
{
    Q_OBJECT
    QML_ELEMENT

public:
    explicit DocumentFileSystemEntry(QObject *parent = nullptr);
    ~DocumentFileSystemEntry() override;

    // Relative to "extensions/". Absolute paths and paths that climb out with ".." are rejected.
    // clang-format off
    Q_PROPERTY(QString path
               READ path
               WRITE setPath
               NOTIFY pathChanged)
    // clang-format on
    void setPath(const QString &val);
    QString path() const { return m_path; }
    Q_SIGNAL void pathChanged();

    // Changes when path changes, and whenever the document is reset or loaded,
    // because each document gets its own temporary folder.
    // clang-format off
    Q_PROPERTY(QString absoluteFilePath
               READ absoluteFilePath
               NOTIFY absoluteFilePathChanged)
    // clang-format on
    QString absoluteFilePath() const;
    Q_SIGNAL void absoluteFilePathChanged();

    Q_INVOKABLE bool exists() const;
    Q_INVOKABLE bool remove();

    Q_INVOKABLE void markModified();

signals:
    // Relayed from ScriteDocument. Close any open handle on the file in response to
    // aboutToSave() and aboutToReset(); it is safe to reopen it after justSaved().
    void aboutToSave();
    void justSaved();
    void aboutToReset();

private:
    QString dfsPath() const;
    // Whether the path was declared as a folder, by ending with "/". QFileInfo::isDir() can't tell,
    // because it only knows what is on disk now. The folder doesn't exist when the path is
    // registered, which happens before anything is written to it, and it doesn't exist again after
    // the document is reopened with the folder empty, since only files are saved. The entry would
    // then change from a folder to a file, and the cleanup before a save would delete its files.
    bool isFolder() const { return m_path.endsWith(QLatin1Char('/')); }
    void registerPath();
    void onDfsAuction(const QString &filePath, int *claims);

private:
    QString m_path;
};

#endif // DOCUMENTFILESYSTEMENTRY_H
