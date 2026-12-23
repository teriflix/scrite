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
import QtQuick.Controls.Material

import Scrite.App

import "../tasks"

import "../globals"
import "../helpers"
import "../controls"
import "./backupsdialog"

DialogLauncher {
    id: root

    function launch() { return doLaunch() }

    name: "BackupsDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        title: "Select a Backup to Load"
        width: 640
        height: Math.min(Scrite.window.height*0.9, 620)

        content: Item {
            ColumnLayout {
                spacing: 16
                anchors.fill: parent
                anchors.margins: 20

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 4

                    SctLabel {
                        Layout.fillWidth: true

                        wrapMode: Text.WordWrap
                        text: Scrite.backupStrategy.retentionDescription
                    }

                    Link {
                        text: "Change backup options"

                        onClicked: BackupOptionsDialog.launch()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    color: Runtime.colors.primary.c200.background
                    border.width: 1
                    border.color: Runtime.colors.primary.borderColor

                    ListView {
                        id: _backupFilesView

                        anchors.fill: parent
                        anchors.margins: 1

                        clip: true
                        model: Scrite.document.backupFilesModel
                        currentIndex: -1
                        highlightMoveDuration: 0
                        highlightResizeDuration: 0

                        FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

                        ScrollBar.vertical: SctScrollBar { flickable: _backupFilesView }

                        highlight: Rectangle {
                            color: Runtime.colors.primary.highlight.background
                        }

                        section.property: "tierTitle"
                        section.criteria: ViewSection.FullString
                        section.delegate: Rectangle {
                            id: _sectionDelegate

                            required property string section

                            width: _backupFilesView.ScrollBar.vertical.needed ? _backupFilesView.width - 20 : _backupFilesView.width
                            height: _sectionLabel.height
                            color: Runtime.colors.primary.c300.background

                            SctLabel {
                                id: _sectionLabel

                                width: parent.width

                                text: _sectionDelegate.section
                                padding: 6
                                leftPadding: 12
                                font.bold: true
                                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                                color: Runtime.colors.primary.c300.text
                            }
                        }

                        delegate: BackupFileDelegate { }
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 2

                    SctLabel {
                        Layout.fillWidth: true

                        wrapMode: Text.WordWrap
                        text: Scrite.document.backupFilesModel.count + " backups, " + Scrite.backupStrategy.sizeText(Scrite.document.backupFilesModel.totalSize) + " in"
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize - 2
                    }

                    Link {
                        Layout.fillWidth: true

                        wrapMode: Text.WrapAnywhere
                        text: Scrite.document.backupFilesModel.backupsFolder
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize - 2

                        onClicked: File.revealOnDesktop(Scrite.document.backupFilesModel.backupsFolder)
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 20

                    SctButton {
                        text: "Open in This Window"
                        enabled: _backupFilesView.currentIndex >= 0
                        hoverEnabled: true
                        toolTipText: "Closes the current document and loads the selected backup."

                        onClicked: {
                            var task = OpenFileTask.openAnonymously(_backupFilesView.currentItem.filePath)
                            task.finished.connect(_dialog.close)
                        }
                    }

                    SctButton {
                        text: "Open in New Window"
                        enabled: _backupFilesView.currentIndex >= 0
                        hoverEnabled: true
                        toolTipText: "Loads the selected backup in a new window."

                        onClicked: {
                            const filePath = _backupFilesView.currentItem.filePath

                            var waitDialog = WaitDialog.launch()
                            Scrite.app.launchNewInstanceAndOpenAnonymously(Scrite.window, filePath)
                            Runtime.execLater(_dialog, 1500, () => {
                                                Qt.callLater(_dialog.close)
                                                if(waitDialog)
                                                waitDialog.close()
                                            } )
                        }
                    }
                }
            }
        }
    }
}
