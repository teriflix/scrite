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
import QtQuick.Controls.Material

import Scrite.App

import "../../globals"
import "../../helpers"
import "../../controls"

Item {
    id: root

    implicitHeight: _layout.height + 50

    Rectangle {
        anchors.fill: _flickable
        anchors.margins: -3

        color: Runtime.colors.primary.c10.background
        visible: _flickable.clip

        border.width: 1
        border.color: Runtime.colors.primary.borderColor
    }

    Flickable {
        id: _flickable

        anchors.fill: parent
        anchors.margins: 20

        ScrollBar.vertical: SctScrollBar { }

        FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

        clip: contentHeight > height
        interactive: clip
        contentWidth: _layout.width
        contentHeight: _layout.height

        ColumnLayout {
            id: _layout

            width: _flickable.width - (_flickable.clip ? 20 : 0)

            SctGroupBox {
                Layout.fillWidth: true

                title: "Visual Options"

                RowLayout {
                    width: parent.width

                    SctLabel {
                        text: "Color Intensity"
                    }

                    Slider {
                        orientation: Qt.Horizontal
                        to: 1
                        from: 0
                        value: Runtime.applicationSettings.colorIntensity
                        onMoved: Runtime.applicationSettings.colorIntensity = value
                    }
                }
            }

            SctGroupBox {
                Layout.fillWidth: true

                title: "Toggleable Options"

                Grid {
                    id: _grid

                    width: parent.width

                    columns: 2
                    flow: Grid.TopToBottom

                    Repeater {
                        model: ActionHub.screenplayEditorOptions.visibleActions

                        delegate: SctCheckBox {
                            id: _delegate

                            required property int index
                            required property var modelData

                            property var qmlAction: _delegate.modelData

                            width: (_grid.width-_grid.columnSpacing)/_grid.columns

                            action: qmlAction

                            ToolTipPopup {
                                text: {
                                    const sc = Gui.nativeShortcut(_delegate.qmlAction.shortcut)
                                    if(sc === "")
                                        return _delegate.qmlAction.tooltip !== undefined ? _delegate.qmlAction.tooltip : ""

                                    const tt = _delegate.qmlAction.tooltip !== undefined ? _delegate.qmlAction.tooltip : _delegate.qmlAction.text
                                    return tt + " (" + sc + " )"
                                }
                                visible: text !== "" && _delegate.hovered
                            }
                        }
                    }
                }
            }
        }
    }
}
