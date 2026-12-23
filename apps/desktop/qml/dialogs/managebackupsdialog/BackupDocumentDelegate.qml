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
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../../globals"
import "../../controls"

Item {
    id: root

    required property int index
    required property int checkState
    required property int backupCount
    required property int selectedCount
    required property int selectableCount
    required property bool originalExists
    required property real totalSize
    required property string folderPath
    required property string documentName
    required property string lastKnownPath
    required property string newestRelativeTime

    required property BackupLibrary library

    property bool expanded: false

    readonly property ListView view: ListView.view

    width: view.ScrollBar.vertical.needed ? view.width - 20 : view.width
    height: _layout.height

    ColumnLayout {
        id: _layout

        width: parent.width

        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: _headerLayout.height + 16

            color: root.expanded ? Runtime.colors.primary.c200.background : "transparent"

            RowLayout {
                id: _headerLayout

                width: parent.width - 20
                anchors.verticalCenter: parent.verticalCenter

                spacing: 10

                SctCheckBox {
                    id: _documentCheckBox

                    tristate: true
                    enabled: root.selectableCount > 0
                    checkState: root.checkState

                    nextCheckState: () => root.checkState

                    onClicked: root.library.setDocumentSelected(root.index, root.checkState !== Qt.Checked)
                }

                SctLabel {
                    text: root.expanded ? "\u25BE" : "\u25B8"
                    font.pointSize: Runtime.idealFontMetrics.font.pointSize + 2

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6

                        onClicked: root.expanded = !root.expanded
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true

                    spacing: 2

                    SctLabel {
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        text: root.documentName + (root.originalExists ? "" : "  <font color=\"#c62828\">Original file is missing</font>")
                        font.bold: true
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        elide: Text.ElideMiddle
                        text: root.lastKnownPath !== "" ? root.lastKnownPath : root.folderPath
                        opacity: 0.7
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize - 2
                    }
                }

                ColumnLayout {
                    spacing: 2

                    SctLabel {
                        Layout.alignment: Qt.AlignRight

                        text: root.backupCount + (root.backupCount === 1 ? " backup, " : " backups, ") + Scrite.backupStrategy.sizeText(root.totalSize)
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    SctLabel {
                        Layout.alignment: Qt.AlignRight

                        text: "newest " + root.newestRelativeTime
                        opacity: 0.7
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize - 2
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                z: -1

                onClicked: root.expanded = !root.expanded
            }
        }

        Repeater {
            model: root.expanded ? root.library.backupsOf(root.index) : []

            delegate: BackupEntryDelegate {
                library: root.library
                selectedCount: root.selectedCount
            }
        }
    }
}
