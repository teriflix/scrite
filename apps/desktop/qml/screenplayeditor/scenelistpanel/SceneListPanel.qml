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
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import Scrite.App

import "../../globals"
import "../../dialogs"
import "../../helpers"
import "../../controls"
import ".."

ListView {
    id: root
    objectName: "SceneListPanel"

    required property bool readOnly
    required property bool tracksVisible
    required property SceneGroup sceneGroup
    required property ScreenplayAdapter screenplayAdapter

    readonly property alias delegateCount: _private.delegateCount

    signal collapseSidePanelRequest()

    function updateCacheBuffer() { _private.updateCacheBuffer() }

    ScrollBar.vertical: SctScrollBar { flickable: root }

    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

    clip: true
    model: root.screenplayAdapter
    focus: true
    currentIndex: root.screenplayAdapter.currentIndex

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

    footer: SceneListPanelFooter {
        width: root.width

        dragDropMimeType: _private.dragDropMimeType

        onDropEntered: (drag) => {
                           root.forceActiveFocus()
                       }

        onDropExited: () => { } // Nothing to do here

        onDropRequest: (drop) => {
                           _moveElementTask.targetIndex = root.screenplayAdapter.elementCount
                       }
    }

    delegate: SceneListPanelDelegate {
        id: _delegate

        Component.onCompleted: _private.delegateCount = _private.delegateCount+1
        Component.onDestruction: _private.delegateCount = _private.delegateCount-1

        width: root.width

        readOnly: root.readOnly
        viewHasFocus: root.FocusTracker.hasFocus
        leftPadding: root.__leftPadding
        rightPadding: root.__rightPadding
        sceneIconSize: _private.sceneIconSize
        leftPaddingRatio: root.__leftPaddingRatio
        sceneIconPadding: _private.sceneIconPadding
        dragDropMimeType: _private.dragDropMimeType
        screenplayAdapter: root.screenplayAdapter

        onDragStarted: () => {
                           _moveElementTask.draggedElement = _delegate.screenplayElement
                       }

        onDragFinished: (dropAction) => {
                            root.forceLayout()
                        }

        onDropEntered: (drag) => {
                            root.forceActiveFocus()
                       }

        onDropExited: () => { } // Nothing to do here

        onDropRequest: (drop) => {
                           _moveElementTask.targetIndex = _delegate.index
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

        onCollapseSideListPanelRequest: () => {
                                            root.collapseSidePanelRequest()
                                        }
    }

    property real __leftPadding: Math.max(2*_private.sceneIconPadding, (_private.sceneIconSize + 2*_private.sceneIconPadding)*__leftPaddingRatio)
    property real __rightPadding: (root.contentHeight > root.height) ? 17 : 5
    property real __leftPaddingRatio: root.screenplayAdapter.hasNonStandardScenes ? 1 : 0

    Behavior on __leftPaddingRatio {
        enabled: Runtime.applicationSettings.enableAnimations
        NumberAnimation { duration: Runtime.stdAnimationDuration }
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

    QtObject {
        id: _private

        readonly property FontMetrics fontMetrics: FontMetrics {
            font.family: Runtime.sceneEditorFontMetrics.font.family
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
        }

        readonly property string dragDropMimeType: "sceneListView/sceneID"
        readonly property real sceneIconSize: fontMetrics.height
        readonly property real sceneIconPadding: 8

        property int delegateCount: 0

        function updateCacheBuffer() {
            if(root.tracksVisible) {
                const idealCacheBuffer = Math.round(root.contentHeight * 1.25)
                root.cacheBuffer = Math.max(idealCacheBuffer, root.cacheBuffer)
            } else
                root.cacheBuffer = 0
        }
    }
}

