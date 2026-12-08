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

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes

import Scrite.App

import "../globals"
import "../helpers"
import "../controls"

Item {
    id: root

    // Public properties
    property real titleBarHeight: _titleBar.height
    property bool resizable: false
    property bool freeResize: true // When false, resizes are only reported via resizeRequest(), the dock decides its own size
    property real minimumWidth: 100
    property real minimumHeight: 60
    property string title: "Floating Dock"
    property Component content: Item { }

    // Public signals
    signal closeRequest()
    signal resizeRequest(real newWidth, real newHeight)

    // Public methods
    function open() { visible = true }
    function close() { visible = false }
    function toggle() { visible = !visible }
    function adjustedX(xVal) {
        const fallback = Scrite.window ? Scrite.window.width : 0
        const availableSpace = parent ? parent.width : fallback
        return Runtime.bounded(_private.margin, xVal, availableSpace-width-_private.margin)
    }
    function adjustedY(yVal) {
        const fallback = Scrite.window ? Scrite.window.height : 0
        const availableSpace = parent ? parent.height : fallback
        return Runtime.bounded(_private.margin, yVal, availableSpace-height-_private.margin)
    }

    // Implementation

    parent: FloatingDockLayer.item
    x: 20
    y: 20
    width: 200
    height: 100

    // Shadow Effect
    BoxShadow {
        anchors.fill: parent
    }

    // Background
    Rectangle {
        anchors.fill: parent

        color: Runtime.colors.primary.c100.background
    }

    // Titlebar
    Rectangle {
        id: _titleBar

        width: root.width
        height: _dialogHeaderLayout.height

        color: Runtime.colors.accent.c600.background

        MouseArea {
            id: _dragArea

            anchors.fill: parent

            drag.target: root
            drag.axis: Drag.XAndYAxis

            onPressed: _private.raise()
        }

        RowLayout {
            id: _dialogHeaderLayout

            width: parent.width

            spacing: 2

            SctLabel {
                id: _titleText

                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: true

                color: Runtime.colors.accent.c600.text
                padding: 4
                font.bold: true
                font.pointSize: Runtime.idealFontMetrics.font.pointSize

                text: root.title
            }

            Image {
                Layout.alignment: Qt.AlignVCenter

                Layout.preferredWidth: Runtime.idealFontMetrics.height + _titleText.padding*2
                Layout.preferredHeight: Runtime.idealFontMetrics.height + _titleText.padding*2

                source: Runtime.themedIcon("qrc:/icons/action/dialog_close_button.png")
                smooth: true
                mipmap: true

                MouseArea {
                    anchors.fill: parent

                    hoverEnabled: true

                    onEntered: parent.scale = 1.2
                    onExited: parent.scale = 1
                    onClicked: {
                        root.closeRequest()
                        Qt.callLater(root.close)
                    }
                }
            }
        }
    }

    // Content
    Loader {
        width: root.width
        height: root.height - _titleBar.height

        y: _titleBar.height

        active: root.visible
        clip: true
        sourceComponent: root.content
    }

    // Resize grip
    Shape {
        id: _resizeGrip

        visible: root.resizable

        x: root.width - width
        y: root.height - height
        z: 1

        width: Runtime.idealFontMetrics.height
        height: width

        opacity: _resizeArea.containsMouse || _resizeArea.pressed ? 1 : 0.5

        ShapePath {
            fillColor: Runtime.colors.primary.c100.text
            strokeColor: "transparent"
            strokeWidth: 0

            startX: _resizeGrip.width; startY: 0
            PathLine { x: _resizeGrip.width; y: _resizeGrip.height }
            PathLine { x: 0; y: _resizeGrip.height }
            PathLine { x: _resizeGrip.width; y: 0 }
        }

        MouseArea {
            id: _resizeArea

            property point startPoint
            property size startSize

            anchors.fill: parent

            enabled: root.resizable
            hoverEnabled: true
            cursorShape: Qt.SizeFDiagCursor

            onPressed: (mouse) => {
                _private.raise()
                startPoint = mapToItem(null, mouse.x, mouse.y)
                startSize = Qt.size(root.width, root.height)
            }

            onPositionChanged: (mouse) => {
                if(!pressed)
                    return
                const pt = mapToItem(null, mouse.x, mouse.y)
                const maxWidth = (root.parent ? root.parent.width : Scrite.window.width) - root.x - _private.margin
                const maxHeight = (root.parent ? root.parent.height : Scrite.window.height) - root.y - _private.margin
                const newWidth = Runtime.bounded(root.minimumWidth, startSize.width + pt.x - startPoint.x, Math.max(root.minimumWidth, maxWidth))
                const newHeight = Runtime.bounded(root.minimumHeight, startSize.height + pt.y - startPoint.y, Math.max(root.minimumHeight, maxHeight))
                if(root.freeResize) {
                    root.width = newWidth
                    root.height = newHeight
                }
                root.resizeRequest(newWidth, newHeight)
            }
        }
    }

    // Private section
    QtObject {
        id: _private

        readonly property real margin: 20

        function raise() {
            var docks = root.parent.children
            for(var i=0; i<docks.length; i++)
                docks[i].z = 0
            root.z = 1
        }
    }
}
