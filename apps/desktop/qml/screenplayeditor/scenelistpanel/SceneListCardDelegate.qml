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

import QtQml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../../globals"
import "../../dialogs"
import "../../helpers"
import "../../controls"
import ".."

Item {
    id: root

    required property int index
    required property int breakType
    required property int screenplayElementType

    required property bool readOnly
    required property bool viewHasFocus
    required property bool dragInProgress

    required property var modelData

    required property Scene scene

    required property string dragDropMimeType

    required property ScreenplayAdapter screenplayAdapter
    required property ScreenplayElement screenplayElement

    readonly property int dropTargetIndex: root.index + (_private.dropPointY > _cardLayout.height/2 ? 1 : 0)

    readonly property real insertZoneHeight: 4

    signal clicked()
    signal insertHoverRequested(int afterIndex)
    signal dragStarted()
    signal doubleClicked()
    signal dragFinished(var dropAction) // Actually DropAction
    signal dropEntered(var drag) // Actually DragEvent
    signal dropExited()
    signal dropRequest(var drop) // Actually DragEvent
    signal contextMenuRequest()
    signal collapseSidePanelRequest()

    Drag.source: root.screenplayElement
    Drag.dragType: Drag.Automatic
    Drag.supportedActions: Qt.MoveAction
    Drag.mimeData: _private.dragMimeData
    Drag.onDragStarted: {
        if(!root.screenplayElement.selected &&
                root.screenplayAdapter.isSourceScreenplay)
            root.screenplayAdapter.screenplay.clearSelection()
        root.screenplayElement.selected = true
        if(root.screenplayElementType === ScreenplayElement.BreakElementType)
            root.screenplayAdapter.currentIndex = index
        root.dragStarted()
    }
    Drag.onDragFinished: (dropAction) => { root.dragFinished(dropAction) }

    height: _cardLayout.height + insertZoneHeight

    Rectangle {
        id: _cardBody

        anchors.left: parent.left
        anchors.right: parent.right
        height: _cardLayout.height

        color: _private.bodyColor
        opacity: _private.cardOpacity
    }

    ColumnLayout {
        id: _cardLayout

        width: parent.width
        opacity: _private.cardOpacity
        spacing: 0
        z: 1

        Loader {
            Layout.fillWidth: true

            active: root.screenplayElement.pageBreakBefore
            visible: active

            sourceComponent: PageBreakItem {
                fullSize: false
                placement: Qt.TopEdge
            }
        }

        Rectangle {
            id: _breakBanner

            Layout.fillWidth: true
            visible: _private.isBreak
            Layout.preferredHeight: visible ? _breakLayout.height : 0
            color: _private.color

            ColumnLayout {
                id: _breakLayout

                width: parent.width
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    Layout.topMargin: 10
                    Layout.bottomMargin: _breakSummary.visible ? 0 : 10

                    spacing: 8

                    Image {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: Runtime.idealFontMetrics.height
                        Layout.preferredHeight: Runtime.idealFontMetrics.height

                        source: {
                            const light = Color.isLight(_breakBanner.color)
                            const icon = _private.isEpisodeBreak ? "qrc:/icons/content/episode.png" : "qrc:/icons/content/act.png"
                            return light ? Runtime.themedIcon(icon) : "image://icon/dark/" + icon
                        }
                    }

                    SctText {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        elide: Text.ElideRight
                        color: Color.textColorFor(_breakBanner.color)
                        text: _private.breakTitle
                        font.bold: true
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    Image {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: Runtime.idealFontMetrics.height
                        Layout.preferredHeight: Runtime.idealFontMetrics.height

                        source: {
                            const icon = "qrc:/icons/navigation/menu.png"
                            return Color.isLight(_breakBanner.color) ? Runtime.themedIcon(icon) : "image://icon/dark/" + icon
                        }
                        visible: _private.isCurrent && !root.readOnly
                        opacity: _breakMenuMouseArea.containsMouse ? 1 : 0.7

                        MouseArea {
                            id: _breakMenuMouseArea

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.contextMenuRequest()
                        }
                    }
                }

                SctText {
                    id: _breakSummary

                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    Layout.topMargin: 4
                    Layout.bottomMargin: 10

                    visible: text !== ""
                    text: root.screenplayElement.breakSummary
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    elide: Text.ElideRight
                    maximumLineCount: 4
                    color: Color.textColorFor(_breakBanner.color)
                    opacity: 0.85
                    font.family: Runtime.idealFontMetrics.font.family
                    font.pointSize: Runtime.idealFontMetrics.font.pointSize
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: !_private.isBreak
            spacing: 0

            Rectangle {
                id: _headerBackground

                Layout.fillWidth: true
                Layout.preferredHeight: visible ? _headerLayout.height + 12 : 0

                color: _private.headerColor

                RowLayout {
                    id: _headerLayout

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    spacing: 8

                    SctText {
                        Layout.alignment: Qt.AlignVCenter

                        text: root.screenplayElement.resolvedSceneNumber
                        color: Color.textColorFor(_headerBackground.color)
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                        font.bold: true
                    }

                    SctLabel {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        text: _private.headingText
                        elide: Text.ElideRight
                        color: _private.noHeadingShown ? Color.translucent(Color.textColorFor(_headerBackground.color), 0.45)
                                                       : Color.textColorFor(_headerBackground.color)
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                        font.bold: true
                        font.capitalization: Font.AllUppercase
                    }

                    Image {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: Runtime.idealFontMetrics.height
                        Layout.preferredHeight: Runtime.idealFontMetrics.height

                        source: {
                            const icon = "qrc:/icons/navigation/menu.png"
                            return Color.isLight(_headerBackground.color) ? Runtime.themedIcon(icon) : "image://icon/dark/" + icon
                        }
                        visible: _private.isCurrent && !root.readOnly
                        opacity: _menuMouseArea.containsMouse ? 1 : 0.7

                        MouseArea {
                            id: _menuMouseArea

                            anchors.fill: parent

                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor

                            onClicked: root.contextMenuRequest()
                        }
                    }

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter

                        text: _private.sceneLengthWatcher.sceneLength
                        color: Color.textColorFor(_headerBackground.color)
                        opacity: 0.75
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize-2
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(_bodyLayout.height, Runtime.idealFontMetrics.lineSpacing * 4)

                ColumnLayout {
                    id: _bodyLayout

                    width: parent.width
                    spacing: 0

                    SctText {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 10

                        visible: text !== ""
                        text: _private.titleText
                        elide: Text.ElideRight
                        color: Color.textColorFor(_cardBody.color)
                        font.bold: true
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    SctText {
                        Layout.fillWidth: true
                        Layout.topMargin: _private.titleText === "" ? 8 : 0
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 10

                        visible: text !== ""
                        text: root.scene !== null && root.scene.hasSynopsis ? root.scene.synopsis : ""
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        elide: Text.ElideRight
                        maximumLineCount: 6
                        color: Color.textColorFor(_cardBody.color)
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }
                }
            }
        }

        Loader {
            Layout.fillWidth: true

            visible: active
            active: root.screenplayElement.pageBreakAfter

            sourceComponent: PageBreakItem {
                fullSize: false
                placement: Qt.BottomEdge
            }
        }
    }

    Rectangle {
        anchors.top: _cardLayout.top
        anchors.left: _cardLayout.left
        anchors.bottom: _cardLayout.bottom

        width: 8 * (_private.multiSelection ? (_private.isCurrent ? 0.85 : 0.5) : 0.5)
        color: Runtime.colors.accent.windowColor
        visible: _private.isSelection
    }

    Rectangle {
        anchors.fill: _cardLayout

        color: "transparent"
        border.width: 1
        border.color: _private.isCurrent && root.viewHasFocus ? Qt.darker(_private.color, 120) : Runtime.colors.accent.borderColor

        z: 1
        enabled: false
    }

    MouseArea {
        id: _mouseArea

        anchors.fill: _cardLayout

        preventStealing: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onPressed: (mouse) => {
                       if(mouse.button === Qt.LeftButton &&
                               root.screenplayAdapter.isSourceScreenplay && !root.readOnly)
                           _private.pressPoint = Qt.point(mouse.x, mouse.y)
                   }

        onPositionChanged: (mouse) => {
                               if(_private.pressPoint.x < 0 || root.Drag.active || !_mouseArea.pressed)
                                   return

                               const dx = mouse.x - _private.pressPoint.x
                               const dy = mouse.y - _private.pressPoint.y
                               const threshold = Scrite.app.styleHints.startDragDistance

                               if(Math.abs(dx) > threshold || Math.abs(dy) > threshold)
                                   Qt.callLater(_private.startDrag)
                           }

        onReleased: _private.pressPoint = Qt.point(-1, -1)

        onDoubleClicked: (mouse) => {
                             root.doubleClicked()

                             root.screenplayAdapter.screenplay.clearSelection()
                             root.screenplayElement.toggleSelection()
                             root.screenplayAdapter.currentIndex = root.index
                             root.collapseSidePanelRequest()
                         }

        onClicked: (mouse) => {
                       root.clicked()

                       if(mouse.button === Qt.RightButton) {
                           root.screenplayAdapter.currentIndex = root.index
                           root.contextMenuRequest()
                           return
                       }

                       if(root.screenplayAdapter.isSourceScreenplay) {
                           const isShiftPressed = mouse.modifiers & Qt.ShiftModifier
                           const isControlPressed = mouse.modifiers & Qt.ControlModifier
                           if(isControlPressed) {
                               root.screenplayElement.toggleSelection()
                           } else if(isShiftPressed) {
                               const fromIndex = Math.min(root.screenplayAdapter.currentIndex, root.index)
                               const toIndex = Math.max(root.screenplayAdapter.currentIndex, root.index)
                               if(fromIndex === toIndex) {
                                   root.screenplayElement.toggleSelection()
                               } else {
                                   for(let i=fromIndex; i<=toIndex; i++) {
                                       let element = root.screenplayAdapter.screenplay.elementAt(i)
                                       if(element.elementType === ScreenplayElement.SceneElementType) {
                                           element.selected = true
                                       }
                                   }
                               }
                           } else {
                               root.screenplayAdapter.screenplay.clearSelection()
                               root.screenplayElement.toggleSelection()
                           }
                       }

                       root.screenplayAdapter.currentIndex = root.index
                   }
    }

    MouseArea {
        id: _insertZoneMouseArea

        anchors.top: _cardBody.bottom
        anchors.topMargin: -15
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.insertZoneHeight + 15

        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 2
        enabled: root.screenplayAdapter.isSourceScreenplay && !root.readOnly && !root.screenplayElement.omitted && !root.dragInProgress && !_mouseArea.pressed

        onContainsMouseChanged: {
            if(containsMouse)
                root.insertHoverRequested(root.index)
        }
    }

    MouseArea {
        anchors.top: _cardBody.top
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.right: parent.right
        height: 11
        visible: root.index > 0

        acceptedButtons: Qt.NoButton
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 2
        enabled: root.screenplayAdapter.isSourceScreenplay && !root.readOnly && !root.screenplayElement.omitted && !root.dragInProgress && !_mouseArea.pressed

        onContainsMouseChanged: {
            if(containsMouse && root.index > 0)
                root.insertHoverRequested(root.index - 1)
        }
    }

    DropArea {
        id: _dropArea

        anchors.fill: parent

        keys: [root.dragDropMimeType]
        enabled: !root.screenplayElement.selected && !root.readOnly

        onEntered: (drag) => {
                       _private.dropPointY = drag.y
                       drag.acceptProposedAction()
                       root.dropEntered(drag)
                   }

        onPositionChanged: (drag) => { _private.dropPointY = drag.y }

        onExited: root.dropExited()

        onDropped: (drop) => {
                       _private.dropPointY = drop.y
                       root.dropRequest(drop)
                       drop.acceptProposedAction()
                   }
    }

    Rectangle {
        id: _dropIndicator

        z: 1
        anchors.top: _cardLayout.top
        anchors.topMargin: _private.dropPointY > _cardLayout.height/2 ? _cardLayout.height + root.insertZoneHeight/2 - 1.5
                                                                     : -10.5
        anchors.left: _cardLayout.left
        anchors.right: _cardLayout.right
        height: 3

        color: Runtime.colors.primary.highlight.background
        visible: _dropArea.containsDrag
    }

    QtObject {
        id: _private

        property point pressPoint: Qt.point(-1, -1)
        property real dropPointY: 0

        property bool dragging: root.dragInProgress && root.screenplayElement.selected

        property real cardOpacity: dragging ? 0.4 : (multiSelection ? (isSelection ? 1 : 0.85) : 1)

        property bool multiSelection: root.screenplayAdapter.screenplay.selectedElementsCount > 1

        property bool isBreak: root.screenplayElementType === ScreenplayElement.BreakElementType
        property bool isCurrent: root.screenplayAdapter.currentIndex === root.index
        property bool isSelection: (isCurrent || root.screenplayElement.selected)
        property bool isEpisodeBreak: root.screenplayElementType === ScreenplayElement.BreakElementType && root.breakType === Screenplay.Episode

        property color color: isSelection ? selectedColor : normalColor
        property color normalColor: root.scene ? Runtime.colors.tintTx(delegateColor, Runtime.colors.sceneHeadingTint) : Qt.lighter(delegateColor, 1.25)
        property color selectedColor: root.scene ? Runtime.colors.tintTx(delegateColor, Runtime.colors.selectedSceneHeadingTint) : delegateColor

        property color bodyColor: root.scene ? Runtime.colors.tintTx(delegateColor, isSelection ? Runtime.colors.selectedSceneControlTint : Runtime.colors.sceneControlTint)
                                             : Runtime.colors.primary.c100.background
        property color headerColor: Qt.darker(bodyColor, isSelection ? 1.25 : 1.1)

        property color delegateColor: {
            if(root.scene)
                return root.scene.color
            if(isEpisodeBreak)
                return Runtime.colors.accent.c300.background
            return Runtime.colors.accent.c200.background
        }

        readonly property SceneHeading sceneHeading: root.scene ? root.scene.heading : null

        property bool noHeadingShown: sceneHeading !== null && !sceneHeading.enabled && !root.screenplayElement.omitted

        property string headingText: {
            if(_private.sceneHeading === null)
                return ""

            const sceneHeading = _private.sceneHeading
            if(!sceneHeading.enabled) {
                if(root.screenplayElement.omitted)
                    return "[OMITTED]"
                return "NO SCENE HEADING"
            }
            if(root.screenplayElement.omitted)
                return "[OMITTED] " + sceneHeading.text
            return sceneHeading.displayText
        }

        property string titleText: root.scene && root.scene.structureElement !== null ? root.scene.structureElement.nativeTitle : ""

        property string breakTitle: {
            let ret = root.screenplayElement.breakTitle
            if(isEpisodeBreak && root.screenplayAdapter.isSourceScreenplay &&
                    root.screenplayAdapter.screenplay.episodeCount > 1)
                ret = "Ep " + (root.screenplayElement.episodeIndex+1) + ": " + ret
            if(root.screenplayElement.breakSubtitle !== "")
                ret += ": " + root.screenplayElement.breakSubtitle
            return ret
        }

        property var dragMimeData: {
            let ret = {}
            ret[root.dragDropMimeType] = root.screenplayElement.sceneID
            return ret
        }

        readonly property ScreenplayPaginatorWatcher sceneLengthWatcher: ScreenplayPaginatorWatcher {
            property string sceneLength: {
                if(paginator === null || element === null || !hasValidRecord)
                    return ""

                if(Runtime.sceneListPanelSettings.displaySceneLength === "TIME")
                    return TMath.timeLengthString(timeLength)

                if(Runtime.sceneListPanelSettings.displaySceneLength === "PAGE")
                    return pageLength.toFixed(2)

                if(Runtime.sceneListPanelSettings.displaySceneLength === "PAGE_1_8")
                    return pageLength1_8

                return ""
            }

            paginator: Runtime.paginator.paused || Runtime.sceneListPanelSettings.displaySceneLength === "NO" ? null : Runtime.paginator
            element: root.screenplayElement
        }

        function startDrag() {
            if(_private.pressPoint.x < 0 || root.Drag.active)
                return
            _private.pressPoint = Qt.point(-1, -1)
            root.Drag.active = true
        }
    }
}
