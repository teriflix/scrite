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

    name: "LicenseDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        readonly property string _versionString: Scrite.app.versionAsString +
            (Scrite.app.versionType !== "" ? "-" + Scrite.app.versionType : "")

        readonly property bool _hasAdditionalLicense: Scrite.hasAdditionalLicense()

        title: ""
        titleBarCloseButtonVisible: false

        width: Math.min(880, Scrite.window.width * 0.85)
        height: Math.min(680,Scrite.window.height * 0.85)

        content: Item {
            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                Item {
                    Layout.fillWidth: true
                    implicitHeight: 80

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 1
                        color: Runtime.colors.tx("black")
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 12

                        Image {
                            Layout.preferredWidth: 48
                            Layout.preferredHeight: 48
                            Layout.alignment: Qt.AlignVCenter
                            source: "qrc:/images/appicon.png"
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        ColumnLayout {
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 2

                            SctLabel {
                                text: "Welcome to Scrite"
                                font.bold: true
                                font.pointSize: Runtime.idealFontMetrics.font.pointSize + 2
                            }

                            SctLabel {
                                text: "Version " + _dialog._versionString
                                color: Runtime.colors.tx("#5d208e")
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }
                }

                // Body — instruction + scrollable license text
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.topMargin: 12
                    Layout.leftMargin: 16
                    Layout.rightMargin: 16
                    Layout.bottomMargin: 12
                    spacing: 8

                    SctLabel {
                        Layout.fillWidth: true
                        text: _dialog._hasAdditionalLicense
                              ? "Please read and accept both of the following license agreements to use Scrite:"
                              : "Please read and accept the following license agreement to use Scrite:"
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 2 * 32 + 2
                        visible: _dialog._hasAdditionalLicense

                        color: "transparent"
                        border.width: 1
                        border.color: Runtime.colors.primary.borderColor

                        ListView {
                            id: _licenseList

                            anchors.fill: parent
                            anchors.margins: 1

                            interactive: false
                            currentIndex: 0
                            model: ["Scrite Core", "Additional Components"]

                            delegate: Rectangle {
                                id: _licenseDelegate

                                required property int index
                                required property string modelData

                                width: ListView.view.width
                                height: 32
                                color: ListView.isCurrentItem ? Runtime.colors.primary.highlight.background : "transparent"

                                SctLabel {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: _licenseDelegate.modelData
                                    font.bold: _licenseDelegate.ListView.isCurrentItem
                                    color: _licenseDelegate.ListView.isCurrentItem ? Runtime.colors.primary.highlight.text : Runtime.colors.primary.c300.text
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: _licenseList.currentIndex = _licenseDelegate.index
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        color: "transparent"
                        border.width: 1
                        border.color: Runtime.colors.primary.borderColor

                        Flickable {
                            id: _licenseFlick

                            anchors.fill: parent
                            anchors.margins: 1

                            clip: true
                            contentWidth: width
                            contentHeight: _licenseText.height
                            boundsBehavior: Flickable.StopAtBounds

                            FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

                            ScrollBar.vertical: SctScrollBar { flickable: _licenseFlick }

                            TextArea {
                                id: _licenseText

                                width: _licenseFlick.width
                                text: _licenseList.currentIndex === 1 ? Scrite.additionalLicenseText() : Scrite.licenseText()
                                readOnly: true
                                selectByMouse: true
                                wrapMode: TextEdit.NoWrap
                                verticalAlignment: Text.AlignTop
                                font.family: "Courier Prime"
                                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                                background: Item { }

                                onTextChanged: _licenseFlick.contentY = 0
                            }
                        }
                    }
                }
            }
        }

        bottomBar: Component {
            Item {
                height: _buttons.height + 20

                RowLayout {
                    id: _buttons
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    spacing: 12

                    SctButton {
                        text: "Decline"
                        onClicked: _dialog.reject()
                    }

                    SctButton {
                        text: "Accept"
                        onClicked: {
                            Scrite.acceptLicense()
                            _dialog.accept()
                        }
                    }
                }
            }
        }
    }
}
