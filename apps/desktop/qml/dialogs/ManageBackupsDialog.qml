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

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../globals"
import "../helpers"
import "../controls"
import "./managebackupsdialog"

DialogLauncher {
    id: root

    function launch() { return doLaunch() }

    name: "ManageBackupsDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        title: contentInstance && contentInstance.library
               ? "Manage Backups: " + contentInstance.library.backupCount + " backups of "
                 + contentInstance.library.count + " screenplays, "
                 + Scrite.backupStrategy.sizeText(contentInstance.library.totalSize)
               : "Manage Backups"
        width: Math.min(Scrite.window.width - 80, 780)
        height: Math.min(Scrite.window.height - 80, 660)

        content: Item {
            id: _content

            readonly property alias library: _library

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 14

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        text: "Sort by"
                    }

                    SctComboBox {
                        id: _sortComboBox

                        Layout.preferredWidth: 160

                        model: [
                            { "label": "Size", "value": BackupLibrary.SortBySize },
                            { "label": "Name", "value": BackupLibrary.SortByName },
                            { "label": "Newest backup", "value": BackupLibrary.SortByNewest }
                        ]
                        textRole: "label"
                        currentIndex: _library.sortBy

                        onActivated: _library.sortBy = model[currentIndex].value
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    SctLabel {
                        text: "Older than"
                    }

                    SctComboBox {
                        id: _olderThanComboBox

                        Layout.preferredWidth: 140

                        model: Array.from(Scrite.backupStrategy.retentionChoices)
                        textRole: "label"
                        currentIndex: 0
                    }

                    FlatToolButton {
                        iconSource: Runtime.themedIcon("qrc:/icons/content/checklist.png")
                        toolTipText: "Select all backups older than the chosen age."
                        enabled: _library.count > 0

                        onClicked: _library.selectOlderThan(_olderThanComboBox.model[_olderThanComboBox.currentIndex].value)
                    }

                    FlatToolButton {
                        iconSource: Runtime.themedIcon("qrc:/icons/content/warning.png")
                        toolTipText: "Select backups of screenplays whose original file can no longer be found."
                        enabled: _library.count > 0

                        onClicked: _library.selectMissingOriginals()
                    }

                    FlatToolButton {
                        iconSource: Runtime.themedIcon("qrc:/icons/content/select_all.png")
                        toolTipText: "Select all backups, except the newest one of the screenplay you are working on."
                        enabled: _library.count > 0

                        onClicked: _library.selectAll(true)
                    }

                    FlatToolButton {
                        iconSource: Runtime.themedIcon("qrc:/icons/content/clear_all.png")
                        toolTipText: "Clear the selection."
                        enabled: _library.selectedBackupCount > 0

                        onClicked: _library.selectAll(false)
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    color: Runtime.colors.primary.c100.background
                    border.width: 1
                    border.color: Runtime.colors.primary.borderColor

                    ListView {
                        id: _documentsView

                        anchors.fill: parent
                        anchors.margins: 1

                        clip: true
                        model: _library

                        FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

                        ScrollBar.vertical: SctScrollBar { flickable: _documentsView }

                        delegate: BackupDocumentDelegate {
                            library: _library
                        }
                    }

                    SctLabel {
                        anchors.centerIn: parent

                        visible: !_library.loading && _library.count === 0
                        text: "No backups found in this folder."
                        opacity: 0.6
                    }

                    BusyIndicator {
                        anchors.centerIn: parent

                        running: _library.loading
                    }
                }
            }

            BackupLibrary {
                id: _library

                rootFolder: Scrite.backupStrategy.managedFolder
                protectedFolder: Scrite.document.backupFilesModel.backupsFolder
            }
        }

        bottomBar: Component {
            Item {
                id: _bottomBar

                readonly property BackupLibrary library: _dialog.contentInstance ? _dialog.contentInstance.library : null

                height: _deleteButton.height + 20

                SctLabel {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: _folderButton.right
                    anchors.leftMargin: 16
                    anchors.right: _deleteButton.left
                    anchors.rightMargin: 16

                    horizontalAlignment: Text.AlignRight
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight

                    text: _bottomBar.library && _bottomBar.library.selectedBackupCount > 0 ? "Selected: " + _bottomBar.library.selectedDocumentCount + " screenplays, " + _bottomBar.library.selectedBackupCount + " backups, " + Scrite.backupStrategy.sizeText(_bottomBar.library.selectedSize) : "Nothing selected"
                }

                FlatToolButton {
                    id: _folderButton

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 8

                    iconSource: Runtime.themedIcon("qrc:/icons/file/folder_open.png")
                    enabled: _bottomBar.library !== null
                    toolTipText: _bottomBar.library ? "Reveal the backups folder: " + _bottomBar.library.rootFolder : ""

                    onClicked: File.revealOnDesktop(_bottomBar.library.rootFolder)
                }

                SctButton {
                    id: _deleteButton

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 16

                    enabled: _bottomBar.library !== null && _bottomBar.library.selectedBackupCount > 0
                    text: enabled ? "Delete Selected (" + Scrite.backupStrategy.sizeText(_bottomBar.library.selectedSize) + ")" : "Delete Selected"

                    onClicked: _private.confirmDelete(_bottomBar.library)
                }

                QtObject {
                    id: _private

                    function confirmDelete(library) {
                        MessageBox.question("Delete Backups",
                                            "Delete " + library.selectedBackupCount + " backups (" + Scrite.backupStrategy.sizeText(library.selectedSize) + ")? This cannot be undone.",
                                            ["Delete", "Keep"], (answer) => {
                                                if(answer === "Delete")
                                                    library.deleteSelected()
                                            })
                    }
                }
            }
        }
    }
}
