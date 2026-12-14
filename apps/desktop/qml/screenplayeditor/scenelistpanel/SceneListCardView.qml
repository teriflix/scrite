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
import "../delegates"

ListView {
    id: root
    objectName: "SceneListCardView"

    required property bool readOnly
    required property bool tracksVisible
    required property SceneGroup sceneGroup
    required property ScreenplayAdapter screenplayAdapter

    readonly property bool hasTitleCard: Scrite.document.screenplay.subtitle !== "" ||
                                         Scrite.document.screenplay.author !== "" ||
                                         Scrite.document.screenplay.coverPagePhoto !== ""

    readonly property real insertZoneHeight: 4

    readonly property alias delegateCount: _private.delegateCount

    readonly property Action newSceneAction: ActionHub.screenplayOperations.find("newScene")
    readonly property Action actBreakAction: ActionHub.screenplayOperations.find("actBreak")
    readonly property Action episodeBreakAction: ActionHub.screenplayOperations.find("episodeBreak")
    readonly property Action editSceneSynopsisAction: ActionHub.sceneListPanelOptions.find("editSceneSynopsis")

    signal collapseSidePanelRequest()
    signal titlePageRequest()

    function updateCacheBuffer() { _private.updateCacheBuffer() }

    ScrollBar.vertical: SctScrollBar { flickable: root }

    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

    clip: true
    model: root.screenplayAdapter
    focus: true
    currentIndex: root.screenplayAdapter.currentIndex

    spacing: 0
    topMargin: root.hasTitleCard ? 0 : 16
    bottomMargin: 0

    header: _insertHeader

    boundsBehavior: ListView.StopAtBounds
    boundsMovement: ListView.StopAtBounds
    highlightMoveDuration: 0
    highlightResizeDuration: 0
    highlightFollowsCurrentItem: true
    highlightRangeMode: ListView.ApplyRange
    keyNavigationWraps: false
    keyNavigationEnabled: true
    preferredHighlightEnd: height*0.8
    preferredHighlightBegin: height*0.2

    footer: Column {
        width: root.width - (root.contentHeight > root.height ? 17 : 0)
        spacing: 8

        SceneListPanelFooter {
            width: parent.width

            dragDropMimeType: _private.dragDropMimeType

            onDropEntered: (drag) => {
                               root.forceActiveFocus()
                           }

            onDropExited: () => { } // Nothing to do here

            onDropRequest: (drop) => {
                               _moveElementTask.targetIndex = root.screenplayAdapter.elementCount
                           }
        }
    }

    Component {
        id: _insertHeader

        Item {
            readonly property real rightInset: root.contentHeight > root.height ? 17 : 0

            width: root.width
            height: _titleCard.height + root.insertZoneHeight
            z: 2

            Item {
                id: _titleCard

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: parent.rightInset

                height: root.hasTitleCard ? _titleCardLayout.height + 20 : 0
                visible: root.hasTitleCard

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2

                    radius: 4
                    color: Color.translucent(Runtime.colors.primary.editor.text, 0.07)
                    visible: _titleCardMouseArea.containsMouse
                }

                MouseArea {
                    id: _titleCardMouseArea

                    anchors.fill: parent

                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: root.titlePageRequest()
                }

                ColumnLayout {
                    id: _titleCardLayout

                    anchors.top: parent.top
                    anchors.topMargin: 12
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10

                    spacing: 6

                    Image {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredHeight: Runtime.idealFontMetrics.height * 5
                        Layout.preferredWidth: status === Image.Ready && sourceSize.height > 0 ? height * sourceSize.width / sourceSize.height : 0

                        cache: false
                        source: Scrite.document.screenplay.coverPagePhoto !== "" ? "file:///" + Scrite.document.screenplay.coverPagePhoto : ""
                        smooth: true; mipmap: true; asynchronous: true
                        visible: status === Image.Ready
                        fillMode: Image.PreserveAspectFit
                    }

                    SctText {
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        color: Runtime.colors.primary.editor.text
                        text: Scrite.document.screenplay.subtitle
                        visible: text !== ""

                        font.bold: true
                        font.family: Runtime.sceneEditorFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    SctText {
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        color: Runtime.colors.primary.editor.text
                        opacity: 0.75
                        text: Scrite.document.screenplay.author === "" ? "" : "by " + Scrite.document.screenplay.author
                        visible: text !== ""

                        font.family: Runtime.sceneEditorFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }
                }
            }

            Item {
                id: _insertStrip

                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.rightMargin: parent.rightInset

                height: root.insertZoneHeight

                MouseArea {
                    id: _headerInsertMouseArea

                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: _headerInsertPill.height

                    acceptedButtons: Qt.NoButton
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    enabled: root.screenplayAdapter.isSourceScreenplay && !root.readOnly && !_private.dragInProgress

                    onContainsMouseChanged: {
                        if(containsMouse)
                            _private.hoverInsertIndex = -1
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1

                    color: Runtime.colors.primary.editor.text
                    visible: _headerInsertMouseArea.containsMouse
                }

                Rectangle {
                    id: _headerInsertPill

                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter

                    width: _headerInsertButtons.width + 12
                    height: _headerInsertButtons.height + 8

                    color: Runtime.colors.primary.editor.background
                    border.width: 1
                    border.color: Runtime.colors.primary.editor.text

                    visible: _headerInsertMouseArea.containsMouse

                    Row {
                        id: _headerInsertButtons

                        anchors.centerIn: parent

                        spacing: 6

                        SceneListCardInsertButton {
                            insertAction: root.newSceneAction
                            label: "Add Scene"
                            onClicked: _private.insertSceneBefore(0)
                        }

                        SceneListCardInsertButton {
                            insertAction: root.actBreakAction
                            label: "Add Act Break"
                            onClicked: _private.insertBreakBefore(Screenplay.Act, 0)
                        }

                        SceneListCardInsertButton {
                            insertAction: root.episodeBreakAction
                            label: "Add Episode Break"
                            onClicked: _private.insertBreakBefore(Screenplay.Episode, 0)
                        }
                    }
                }
            }
        }
    }

    Item {
        id: _insertOverlay

        z: 10
        visible: _private.hoverInsertIndex >= 0 &&
                 root.itemAtIndex(_private.hoverInsertIndex) !== null &&
                 root.screenplayAdapter.isSourceScreenplay && !root.readOnly && !_private.dragInProgress

        width: root.width - (root.contentHeight > root.height ? 17 : 0)
        height: 30

        y: {
            if(!visible)
                return -height

            const item = root.itemAtIndex(_private.hoverInsertIndex)
            if(item === null)
                return -height

            const boundary = item.mapToItem(root, 0, item.height - root.insertZoneHeight/2).y
            root.contentY
            root.originY
            return boundary - 15
        }

        MouseArea {
            id: _overlayHoverMouseArea

            anchors.fill: parent

            acceptedButtons: Qt.NoButton
            hoverEnabled: true

            onContainsMouseChanged: {
                if(!containsMouse)
                    Qt.callLater(_private.clearHoverInsertIndex)
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1

            color: Runtime.colors.primary.editor.text
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter

            width: _overlayInsertButtons.width + 12
            height: _overlayInsertButtons.height + 8

            color: Runtime.colors.primary.editor.background
            border.width: 1
            border.color: Runtime.colors.primary.editor.text

            Row {
                id: _overlayInsertButtons

                anchors.centerIn: parent

                spacing: 6

                SceneListCardInsertButton {
                    insertAction: root.newSceneAction
                    label: "Add Scene"
                    onClicked: _private.insertElementAfter(_private.hoverInsertIndex, root.newSceneAction)
                }

                SceneListCardInsertButton {
                    insertAction: root.actBreakAction
                    label: "Add Act Break"
                    onClicked: _private.insertElementAfter(_private.hoverInsertIndex, root.actBreakAction)
                }

                SceneListCardInsertButton {
                    insertAction: root.episodeBreakAction
                    label: "Add Episode Break"
                    onClicked: _private.insertElementAfter(_private.hoverInsertIndex, root.episodeBreakAction)
                }
            }
        }
    }

    ScreenplayBreakElementsContextMenu {
        id: _breakElementContextMenu

        enabled: !root.readOnly
    }

    ScreenplaySceneElementsContextMenu {
        id: _sceneElementsContextMenu

        enabled: !root.readOnly
        sceneGroup: root.sceneGroup
    }

    TabSequenceManager {
        id: _tabSequence
    }

    ActionHandler {
        action: root.editSceneSynopsisAction
        enabled: root.visible && !root.readOnly && root.screenplayAdapter.isSourceScreenplay

        onTriggered: () => {
                         const item = root.itemAtIndex(root.currentIndex)
                         if(item)
                             item.focusEditor()
                     }
    }

    SceneListPanelMoveElementsTask {
        id: _moveElementTask

        sceneListView: root
    }

    Connections {
        target: root.screenplayAdapter.screenplay
        enabled: root.screenplayAdapter.isSourceScreenplay

        function onElementMoved(element, from, to) {
            Qt.callLater(root.forceLayout)
            Qt.callLater(_private.updateCacheBuffer)
        }

        function onRowsInserted() { Qt.callLater(_private.updateCacheBuffer) }
        function onRowsRemoved() { Qt.callLater(_private.updateCacheBuffer) }
        function onModelReset() { Qt.callLater(_private.updateCacheBuffer) }
    }

    onCountChanged: Qt.callLater(_private.updateCacheBuffer)
    onContentHeightChanged: Qt.callLater(_private.updateCacheBuffer)
    onDelegateChanged: Qt.callLater(_private.updateCacheBuffer)

    delegate: SceneListCardDelegate {
        id: _delegate

        Component.onCompleted: _private.delegateCount = _private.delegateCount+1
        Component.onDestruction: _private.delegateCount = _private.delegateCount-1

        width: root.width - (root.contentHeight > root.height ? 17 : 0)
        readOnly: root.readOnly
        viewHasFocus: root.FocusTracker.hasFocus
        dragInProgress: _private.dragInProgress
        dragDropMimeType: _private.dragDropMimeType
        screenplayAdapter: root.screenplayAdapter
        tabSequence: _tabSequence

        onInsertHoverRequested: (afterIndex) => {
                                    _private.hoverInsertIndex = afterIndex
                                }

        onDragStarted: () => {
                           _private.dragInProgress = true
                           _moveElementTask.draggedElement = _delegate.screenplayElement
                       }

        onDragFinished: (dropAction) => {
                            _private.dragInProgress = false
                            _private.hoverInsertIndex = -1
                            root.forceLayout()
                        }

        onDropEntered: (drag) => {
                           root.forceActiveFocus()
                       }

        onDropExited: () => { } // Nothing to do here

        onDropRequest: (drop) => {
                           _moveElementTask.targetIndex = _delegate.dropTargetIndex
                       }

        onEnsureVisibleRequest: (item, area) => {
                                    _private.ensureVisible(item, area)
                                }

        onContextMenuRequest: () => {
                                  if(screenplayElementType === ScreenplayElement.BreakElementType) {
                                      _breakElementContextMenu.element = _delegate.screenplayElement
                                      _breakElementContextMenu.popup(_delegate)
                                  } else {
                                      _sceneElementsContextMenu.element = _delegate.screenplayElement
                                      _sceneElementsContextMenu.popup(_delegate)
                                  }
                              }

        onCollapseSidePanelRequest: () => {
                                        root.collapseSidePanelRequest()
                                    }
    }

    QtObject {
        id: _private

        readonly property string dragDropMimeType: "sceneListView/sceneID"
        property bool dragInProgress: false
        property int hoverInsertIndex: -1
        property int delegateCount: 0

        function clearHoverInsertIndex() {
            if(!_overlayHoverMouseArea.containsMouse)
                _private.hoverInsertIndex = -1
        }

        function updateCacheBuffer() {
            if(root.tracksVisible) {
                const idealCacheBuffer = Math.round(root.contentHeight * 1.25)
                root.cacheBuffer = Math.max(idealCacheBuffer, root.cacheBuffer)
            } else
                root.cacheBuffer = 0
        }

        function ensureVisible(item, area) {
            const margin = 20
            const top = item.mapToItem(root.contentItem, area.x, area.y).y
            const bottom = top + area.height

            const minY = root.originY - root.topMargin
            const maxY = root.originY + root.contentHeight + root.bottomMargin - root.height

            if(top - margin < root.contentY)
                root.contentY = Math.max(minY, top - margin)
            else if(bottom + margin > root.contentY + root.height)
                root.contentY = Math.min(maxY, bottom + margin - root.height)
        }

        function insertSceneBefore(index) {
            if(root.readOnly || !root.screenplayAdapter.isSourceScreenplay)
                return

            if(index > 0)
                Scrite.document.createNewSceneAfter(index-1)
            else {
                Scrite.document.createNewSceneAfter(0)

                const screenplay = Scrite.document.screenplay
                const element = screenplay.elementAt(screenplay.currentElementIndex)
                screenplay.moveElement(element, 0)
            }
        }

        function insertElementAfter(index, action) {
            if(root.readOnly || !root.screenplayAdapter.isSourceScreenplay)
                return

            root.screenplayAdapter.currentIndex = index
            action.trigger()
        }

        function insertBreakBefore(breakType, index) {
            if(root.readOnly || !root.screenplayAdapter.isSourceScreenplay)
                return

            Scrite.document.screenplay.insertBreakElement(breakType, index)
        }
    }
}
