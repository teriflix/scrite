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

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../"
import "../../globals"
import "../../helpers"
import "../../controls"

Item {
    id: root

    property real scrollBarWidth: 0

    implicitHeight: _layout.height + 50

    GridLayout {
        id: _layout

        x: 10
        y: 10
        width: parent.width - 20 - root.scrollBarWidth
        columns: 2
        rowSpacing: 20
        columnSpacing: 20

        SctGroupBox {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: (_layout.width - _layout.columnSpacing) / 2
            Layout.fillHeight: true

            title: "Where to store backups"

            ColumnLayout {
                width: parent.width

                spacing: 0

                Repeater {
                    model: Scrite.backupStrategy.locationChoices

                    delegate: SctRadioButton {
                        id: _locationChoice

                        required property int index
                        required property var modelData

                        Layout.fillWidth: true

                        text: modelData.label
                        checked: Scrite.backupStrategy.location === modelData.value

                        onClicked: _private.chooseLocation(modelData.value)
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 40

                    spacing: 10
                    visible: Scrite.backupStrategy.location === DocumentBackupStorage.CustomFolder

                    SctTextField {
                        Layout.fillWidth: true

                        readOnly: true
                        text: Scrite.backupStrategy.customFolder
                        placeholderText: text === "" ? "No folder chosen yet" : ""
                    }

                    SctButton {
                        text: "Browse ..."

                        onClicked: _folderDialog.open()
                    }
                }

                SctLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: 10

                    wrapMode: Text.WordWrap
                    text: _private.locationHint
                    opacity: 0.75
                    font.pointSize: Runtime.idealFontMetrics.font.pointSize - 1
                }
            }
        }

        SctGroupBox {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: (_layout.width - _layout.columnSpacing) / 2
            Layout.fillHeight: true

            title: "How long to keep them"

            ColumnLayout {
                width: parent.width

                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        text: "Keep backups for"
                    }

                    SctComboBox {
                        id: _retentionComboBox

                        Layout.preferredWidth: 220

                        model: Array.from(Scrite.backupStrategy.retentionChoices)
                        textRole: "label"
                        currentIndex: _private.retentionIndex

                        onActivated: Scrite.backupStrategy.retentionDays = model[currentIndex].value
                    }
                }

                SctLabel {
                    Layout.fillWidth: true

                    wrapMode: Text.WordWrap
                    text: Scrite.backupStrategy.retentionDescription
                }
            }
        }

        SctGroupBox {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: (_layout.width - _layout.columnSpacing) / 2
            Layout.fillHeight: true

            title: "This screenplay"

            ColumnLayout {
                width: parent.width

                spacing: 10

                SctLabel {
                    Layout.fillWidth: true

                    wrapMode: Text.WrapAnywhere
                    text: _private.thisScreenplayText
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctButton {
                        text: "Reveal Folder"
                        enabled: Scrite.document.backupFilesModel.count > 0

                        onClicked: File.revealOnDesktop(Scrite.document.backupFilesModel.backupsFolder)
                    }

                    SctButton {
                        text: "Delete These Backups"
                        enabled: Scrite.document.backupFilesModel.count > 0

                        onClicked: _private.confirmDeleteBackupsOfThisDocument()
                    }
                }
            }
        }

        SctGroupBox {
            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: (_layout.width - _layout.columnSpacing) / 2
            Layout.fillHeight: true

            title: "All screenplays"

            ColumnLayout {
                width: parent.width

                spacing: 10

                SctLabel {
                    Layout.fillWidth: true

                    wrapMode: Text.WordWrap
                    text: _private.allScreenplaysText
                }

                SctButton {
                    text: "Manage All Backups ..."

                    onClicked: ManageBackupsDialog.launch()
                }
            }
        }
    }

    BackupLibrary {
        id: _library

        rootFolder: Scrite.backupStrategy.rootFolder
    }

    FolderDialog {
        id: _folderDialog

        currentFolder: Url.fromPath(Scrite.backupStrategy.customFolder !== "" ? Scrite.backupStrategy.customFolder : StandardPaths.writableLocation(StandardPaths.DocumentsLocation))

        onAccepted: Scrite.backupStrategy.customFolder = Url.toPath(selectedFolder)
    }

    QtObject {
        id: _private

        readonly property int retentionIndex: {
            const choices = Scrite.backupStrategy.retentionChoices
            for(let i = 0; i < choices.length; i++) {
                if(choices[i].value === Scrite.backupStrategy.retentionDays)
                    return i
            }
            return 0
        }

        readonly property string locationHint: {
            switch(Scrite.backupStrategy.location) {
            case DocumentBackupStorage.SharedFolder:
                return "Each folder that has screenplays gets one visible folder named \"Scrite Backups\". Delete it any time to reclaim disk space."
            case DocumentBackupStorage.AppDataFolder:
                return "Your folders stay clean. Backups live in Scrite's own data folder, which you can manage using the button below."
            }
            return "Your folders stay clean. Backups live in the folder you chose, which you can manage using the button below."
        }

        readonly property string thisScreenplayText: {
            const model = Scrite.document.backupFilesModel
            if(model.count === 0)
                return "No backups yet. They are made whenever you save."
            return model.count + " backups, " + Scrite.backupStrategy.sizeText(model.totalSize) + " in " + model.backupsFolder
        }

        readonly property string allScreenplaysText: {
            if(Scrite.backupStrategy.location === DocumentBackupStorage.SharedFolder)
                return "Backups are kept in a visible \"Scrite Backups\" folder next to your screenplays, so you can see and delete them using your file manager. Backups saved earlier in Scrite's own data folder can be managed below."
            return _library.backupCount + " backups of " + _library.count + " screenplays, " + Scrite.backupStrategy.sizeText(_library.totalSize) + " in " + Scrite.backupStrategy.rootFolder
        }

        function chooseLocation(location) {
            Scrite.backupStrategy.location = location
            if(location === DocumentBackupStorage.CustomFolder && Scrite.backupStrategy.customFolder === "")
                _folderDialog.open()
        }

        function confirmDeleteBackupsOfThisDocument() {
            MessageBox.question("Delete Backups",
                                "Delete all " + Scrite.document.backupFilesModel.count + " backups of this screenplay? This cannot be undone.",
                                ["Delete", "Keep"], (answer) => {
                                    if(answer === "Delete")
                                        Scrite.document.deleteBackupsOfThisDocument()
                                })
        }
    }
}
