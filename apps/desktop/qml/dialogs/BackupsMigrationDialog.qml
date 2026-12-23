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
import "../controls"
import "../helpers"

DialogLauncher {
    id: root

    function launch() { return doLaunch() }

    name: "BackupsMigrationDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        title: Scrite.backupStrategy.migration.running ? (Scrite.backupStrategy.migration.deleting ? "Deleting Old Backups" : "Tidying Up Your Backups") : "Backups Tidied Up"
        titleBarCloseButtonVisible: false

        width: Math.min(620, Scrite.window.width * 0.85)
        height: Math.min(480, Scrite.window.height * 0.85)

        content: Item {
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 24
                spacing: 20

                SctLabel {
                    Layout.fillWidth: true

                    visible: Scrite.backupStrategy.migration.running && !Scrite.backupStrategy.migration.deleting
                    wrapMode: Text.WordWrap
                    text: "Scrite now keeps backups in one place and thins them out over time, so your folders stay clean and your disk space is not wasted. This is a one-time step. Please wait a moment. Your screenplay is safe, and your existing backups are only copied, never changed."
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 8
                    visible: Scrite.backupStrategy.migration.running

                    ProgressBar {
                        Layout.fillWidth: true

                        from: 0
                        to: 1
                        value: Scrite.backupStrategy.migration.progress
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        elide: Text.ElideMiddle
                        text: Scrite.backupStrategy.migration.message + " (" + Math.round(Scrite.backupStrategy.migration.progress * 100) + "%)"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 10
                    visible: !Scrite.backupStrategy.migration.running

                    SctLabel {
                        Layout.fillWidth: true

                        visible: Scrite.backupStrategy.migration.copiedCount > 0
                        wrapMode: Text.WordWrap
                        text: "\u2713  " + Scrite.backupStrategy.migration.copiedCount + " backups copied to <u>" + Scrite.backupStrategy.migration.folder + "</u>"
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        visible: Scrite.backupStrategy.migration.skippedCount > 0
                        wrapMode: Text.WordWrap
                        text: Scrite.backupStrategy.migration.skippedCount + " backups were not copied, because they are older than " + Scrite.backupStrategy.migration.windowLabel + ", or too close to another backup that was copied."
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        visible: Scrite.backupStrategy.migration.failedCount > 0
                        wrapMode: Text.WordWrap
                        text: Scrite.backupStrategy.migration.failedCount + " backups could not be copied. Your old backups folder has been left as it is."
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        visible: Scrite.backupStrategy.migration.oldFolders.length === 0 && Scrite.backupStrategy.migration.freedBytes > 0
                        wrapMode: Text.WordWrap
                        text: "\u2713  Old backups deleted, " + Scrite.backupStrategy.sizeText(Scrite.backupStrategy.migration.freedBytes) + " freed."
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 10

                        spacing: 6
                        visible: Scrite.backupStrategy.migration.oldFolders.length > 0

                        SctLabel {
                            Layout.fillWidth: true

                            wrapMode: Text.WordWrap
                            text: "Your old backups are still here:"
                        }

                        Link {
                            Layout.fillWidth: true

                            elide: Text.ElideMiddle
                            text: Scrite.backupStrategy.migration.oldFolders.length > 0 ? Scrite.backupStrategy.migration.oldFolders[0] + (Scrite.backupStrategy.migration.oldFolders.length > 1 ? " and " + (Scrite.backupStrategy.migration.oldFolders.length - 1) + " more" : "") : ""

                            onClicked: File.revealOnDesktop(Scrite.backupStrategy.migration.oldFolders[0])
                        }

                        SctLabel {
                            Layout.fillWidth: true

                            wrapMode: Text.WordWrap
                            text: "They will not be updated any more. You can keep them for reference, or delete them to free " + Scrite.backupStrategy.sizeText(Scrite.backupStrategy.migration.oldFoldersSize) + "."
                        }
                    }

                    SctLabel {
                        Layout.fillWidth: true
                        Layout.topMargin: 10

                        wrapMode: Text.WordWrap
                        text: "Backups are now kept for " + Scrite.backupStrategy.migration.windowLabel + ". You can change this using Backup Options, under Saving Files in the Application settings."
                    }
                }

                Item {
                    Layout.fillHeight: true
                }
            }
        }

        bottomBar: Component {
            Item {
                height: Scrite.backupStrategy.migration.running ? 0 : _buttons.height + 20
                visible: height > 0

                Row {
                    id: _buttons

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 16

                    spacing: 10

                    SctButton {
                        visible: Scrite.backupStrategy.migration.oldFolders.length > 0
                        enabled: Scrite.backupStrategy.migration.failedCount === 0
                        text: "Delete Old Backups (" + Scrite.backupStrategy.sizeText(Scrite.backupStrategy.migration.oldFoldersSize) + ")"

                        onClicked: Scrite.backupStrategy.migration.deleteOldFolders()
                    }

                    SctButton {
                        text: Scrite.backupStrategy.migration.oldFolders.length > 0 ? "Keep Old Backups" : "Continue"

                        onClicked: _dialog.close()
                    }
                }
            }
        }
    }
}
