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
import QtQuick.Shapes
import QtQuick.Controls

import Scrite.App

import "../globals"
import "../dialogs"
import "../helpers"
import "../controls"

ListView {
    id: root

    required property int visibleTrackCount
    required property bool dragDropEnabled
    required property real zoomLevel
    required property DropArea mainDropArea

    readonly property real omittedDelegateWidth: 34
    readonly property real breakDelegateWidth: minimumDelegateWidthForTextVisibility
    readonly property real perElementWidth: 2.5
    readonly property real minimumDelegateWidthForTextVisibility: 50

    property bool showCursor: true
    property bool moveMode: false
    property bool mutiSelectionMode: false
    property bool scrollBarRequired: root.width < root.contentWidth
    property real minimumDelegateWidth: {
        var treshold = Math.floor(width / 100)
        if(Scrite.document.screenplay.elementCount < treshold)
            return 100

        var pc = Scrite.document.screenplay.maximumParagraphCount
        if(pc < 4)
            return 100
        if(pc >= 5 && pc < 10)
            return 50
        return 34
    }
    property color dropAreaHighlightColor: Runtime.colors.accent.highlight.background

    function updateCacheBuffer() { _private.updateCacheBuffer() }

    signal editorRequest()
    signal dropSceneAtRequest(QtObject source, int index)

    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

    Keys.onRightPressed: Scrite.document.screenplay.currentElementIndex = Scrite.document.screenplay.currentElementIndex+1
    Keys.onLeftPressed: Scrite.document.screenplay.currentElementIndex = Scrite.document.screenplay.currentElementIndex-1
    Keys.onPressed: (event) => {
        event.accepted = false
        if(event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
            if(event.isAutoRepeat)
                return
            if(event.modifiers !== Qt.NoModifier)
                return
            Qt.callLater(_private.removeCurrentElement)
            event.accepted = true
        }
    }

    EventFilter.active: Platform.isWindowsDesktop || Platform.isLinuxDesktop
    EventFilter.events: [EventFilter.Wheel]
    EventFilter.onFilter: (watched, event, result) => {
        if(event.delta < 0)
            contentX = Math.min(contentX+Runtime.workspaceSettings.wheelScrollLines*24, contentWidth-width)
        else
            contentX = Math.max(contentX-Runtime.workspaceSettings.wheelScrollLines*24, 0)
        result.acceptEvent = true
        result.filter = true
    }

    ScrollBar.horizontal: SctScrollBar {
        flickable: root
        opacity: 1
    }

    Behavior on minimumDelegateWidth {
        enabled: Runtime.applicationSettings.enableAnimations
        NumberAnimation { duration: Runtime.stdAnimationDuration }
    }

    clip: true
    model: Scrite.document.loading ? null : Scrite.document.screenplay

    orientation: Qt.Horizontal
    currentIndex: Scrite.document.screenplay.currentElementIndex

    move: _moveAndDisplace
    moveDisplaced: _moveAndDisplace

    boundsBehavior: Flickable.StopAtBounds
    boundsMovement: Flickable.StopAtBounds

    preferredHighlightEnd: width*0.6
    preferredHighlightBegin: width*0.2

    highlightRangeMode: FocusTracker.hasFocus ? ListView.NoHighlightRange : ListView.ApplyRange
    highlightMoveDuration: 0
    highlightResizeDuration: 0
    highlightFollowsCurrentItem: true

    footer: TimelineViewFooter {
        mainDropArea: root.mainDropArea
        screenplayElementList: root
        dropAreaHighlightColor: root.dropAreaHighlightColor
        dragDropEnabled: root.dragDropEnabled

        onDropSceneAtRequest: (source, index) => { root.dropSceneAtRequest(source,index) }
    }

    delegate: TimelineViewDelegate {
        showCursor: root.showCursor
        screenplayElementList: root
        zoomLevel: root.zoomLevel

        onEditorRequest: root.editorRequest()
        onDropSceneAtRequest: (source, index) => { root.dropSceneAtRequest(source,index) }
    }

    onCountChanged: updateCacheBuffer()

    Transition {
        id: _moveAndDisplace
        NumberAnimation { properties: "x,y"; duration: 250 }
    }

    QtObject {
        id: _private

        function removeCurrentElement() {
            if(Scrite.document.loading)
                return
            let cidx = root.currentIndex
            if(cidx < 0)
                return
            let celement = Scrite.document.screenplay.elementAt(cidx)
            if(celement)
                Scrite.document.screenplay.removeElement(celement)
        }

        function updateCacheBuffer() {
            if(root.visibleTrackCount > 0)
                root.cacheBuffer = root.contentWidth
            else
                root.cacheBuffer = 0
        }

        property real contentOffset: 0
    }
}

