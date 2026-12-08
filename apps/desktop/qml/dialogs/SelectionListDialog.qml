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
pragma Singleton

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../controls"
import "../helpers"

DialogLauncher {
    id: root

    function launch(title, list, callback) {
        const props = {
            "title": title,
            "list": list
        }
        let dlg = doLaunch(props)
        if(dlg)
            dlg.itemSelected.connect(callback)
        return dlg
    }

    name: "SelectionListDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        required property var list

        signal itemSelected(string item)

        // Short lists get a shorter dialog. 240 is the space needed by everything other than the list.
        readonly property real listRowHeight: Runtime.idealFontMetrics.height + 8

        width: 640
        height: Math.min(480, 240 + list.length * listRowHeight)

        content: Item {
            Component.onCompleted: {
                _listView.model.filter()
                Qt.callLater(_textField.forceActiveFocus)
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                SctTextField {
                    id: _textField

                    Layout.fillWidth: true

                    Keys.onUpPressed: _listView.currentIndex = Math.max(_listView.currentIndex-1, 0)
                    Keys.onDownPressed: _listView.currentIndex = Math.min(_listView.currentIndex+1, _listView.count-1)

                    onTextEdited: {
                        _listView.model.filter()
                        _listView.currentIndex = 0
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    color: Runtime.colors.transparent
                    border.color: Runtime.colors.primary.borderColor
                    border.width: 1

                    ListView {
                        id: _listView

                        ScrollBar.vertical: SctScrollBar { }

                        anchors.fill: parent
                        anchors.margins: 1

                        clip: true

                        highlight: Rectangle {
                            color: Runtime.colors.primary.highlight.background
                        }
                        highlightMoveDuration: 0
                        highlightResizeDuration: 0

                        keyNavigationWraps: false
                        keyNavigationEnabled: true

                        boundsBehavior: ListView.StopAtBounds
                        boundsMovement: ListView.StopAtBounds

                        model: ListModel {
                            function filter() {
                                const text = _textField.text.toLowerCase()
                                clear()

                                const list = _dialog.list
                                for(let i=0; i<list.length; i++) {
                                    const item = list[i].toLowerCase()
                                    if(item.startsWith(text)) {
                                        append({"item": list[i]})
                                    }
                                }
                            }
                        }

                        delegate: SctLabel {
                            id: _delegate

                            required property int index
                            required property string item

                            width: _listView.width
                            padding: 4
                            text: item

                            MouseArea {
                                anchors.fill: parent
                                onClicked: _listView.currentIndex = _delegate.index
                                onDoubleClicked: {
                                    _listView.currentIndex = _delegate.index
                                    _dialog.acceptAction.trigger()
                                }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true

                        text: _listView.count + " item(s)"
                    }

                    SctButton {
                        text: "Select"

                        onClicked: _dialog.acceptAction.trigger()
                    }
                }
            }

            ActionHandler {
                action: _dialog.acceptAction
                enabled: _listView.count > 0 && _listView.currentIndex >= 0

                onTriggered: () => {
                    const text = _listView.currentItem ? _listView.currentItem.text : ""
                    _dialog.itemSelected(text)
                    _dialog.close()
                }
            }
        }
    }
}
