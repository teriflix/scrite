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
import "../controls"

Flickable {
    id: root

    required property ListView listView
    required property Screenplay screenplay

    readonly property alias model: _private.model
    readonly property alias trackCount: _trackRepeater.count

    function reload() { _private.reload() }

    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

    EventFilter.events: [EventFilter.Wheel]
    EventFilter.onFilter: (object,event,result) => {
        EventFilter.forwardEventTo(listView)
        result.filter = true
        result.accepted = true
    }


    clip: true
    contentX: _private.isHorizontalTrack && root.listView !== null ? root.listView.contentX - root.listView.originX : 0
    contentY: !_private.isHorizontalTrack && root.listView !== null ? root.listView.contentY - root.listView.originY : 0
    interactive: false
    topMargin: !_private.isHorizontalTrack && root.listView !== null ? root.listView.topMargin : 0
    bottomMargin: !_private.isHorizontalTrack && root.listView !== null ? root.listView.bottomMargin : 0
    contentWidth: _content.width
    contentHeight: _content.height

    Item {
        id: _content

        width: _private.isHorizontalTrack && root.listView !== null ? root.listView.contentItem.width : _private.totalTracksSize
        height: !_private.isHorizontalTrack && root.listView !== null ? root.listView.contentItem.height : _private.totalTracksSize

        Repeater {
            id: _trackRepeater

            model: _private.model

            delegate: Rectangle {
                id: _track

                required property int index
                required property scriteScreenplayTrack track

                property var items: track.items
                property string name: track.name

                property int offset: _track.index * _private.trackSize

                x: _private.isHorizontalTrack ? 0 : offset
                y: _private.isHorizontalTrack ? offset : 0

                width: _private.isHorizontalTrack ? _content.width : _private.trackSize
                height: _private.isHorizontalTrack ? _private.trackSize : _content.height

                color: Runtime.colors.primary.c100.background

                border.color: Runtime.colors.primary.borderColor
                border.width: 0.5

                MouseArea {
                    id: _trackMouseArea

                    anchors.fill: parent

                    hoverEnabled: true

                    onMouseXChanged: maybeTooltip()
                    onMouseYChanged: maybeTooltip()
                    onContainsMouseChanged: maybeTooltip()

                    function maybeTooltip() {
                        if(containsMouse) {
                            _toolTip.set(mouseX, mouseY, _track.name + " Track", _trackMouseArea)
                        } else if(_toolTip.source === _trackMouseArea) {
                            _toolTip.unset(_trackMouseArea)
                        }
                    }
                }

                Repeater {
                    model: _track.items

                    delegate: Rectangle {
                        id: _trackItem

                        required property int index
                        required property scriteScreenplayTrackItem modelData

                        property Extents extents: Extents {
                            from: {
                                if(_trackItem.startItem === null || _trackItem.endItem === null)
                                    return 0

                                return (_private.isHorizontalTrack ? _trackItem.startItem.x - root.listView.originX :
                                                                     _trackItem.startItem.y - root.listView.originY)
                            }
                            to: {
                                if(_trackItem.startItem === null || _trackItem.endItem === null)
                                    return 0

                                return (_private.isHorizontalTrack ? _trackItem.endItem.x + _trackItem.endItem.width - root.listView.originX :
                                                                     _trackItem.endItem.y + _trackItem.endItem.height - root.listView.originY)
                            }
                        }

                        property int startIndex: root.screenplay.indexOfElement(root.screenplay.elementWithIndex(modelData.startIndex))
                        property int endIndex: modelData.startIndex === modelData.endIndex ? startIndex : root.screenplay.indexOfElement(root.screenplay.elementWithIndex(modelData.endIndex))

                        property Item startItem: root.listView !== null ? root.listView.itemAtIndex(startIndex) : null
                        property Item endItem: root.listView !== null ? root.listView.itemAtIndex(endIndex) : null

                        property string name: modelData.name

                        property rect itemRect: Qt.rect(x, y, width, height)

                        readonly property real itemSize: _private.isHorizontalTrack ? width : height
                        readonly property real visibleFrom: Math.max(0, _private.isHorizontalTrack ? _private.viewportRect.x - x : _private.viewportRect.y - y)
                        readonly property real visibleTo: Math.min(itemSize, _private.isHorizontalTrack ? _private.viewportRect.right - x : _private.viewportRect.bottom - y)

                        function lookupItems() {
                            if(!startItem)
                                startItem = root.listView.itemAtIndex(startIndex)
                            if(!endItem)
                                endItem = root.listView.itemAtIndex(endIndex)
                            if(!startItem || !endItem)
                                Qt.callLater(lookupItems)
                        }

                        x: _private.isHorizontalTrack ? extents.from : 0
                        y: _private.isHorizontalTrack ? 0 : extents.from

                        width: _private.isHorizontalTrack ? extents.to - extents.from : _private.trackSize
                        height: _private.isHorizontalTrack ? _private.trackSize : extents.to - extents.from

                        color: Runtime.colors.tintTx(modelData.color, Runtime.colors.screenplayTracksTint)
                        visible: GMath.doRectanglesIntersect(itemRect, _private.viewportRect)

                        border.color: Qt.darker(modelData.color, 1.2)
                        border.width: 0.5

                        SctLabel {
                            anchors.centerIn: parent
                            anchors.horizontalCenterOffset: _private.isHorizontalTrack ? (_trackItem.visibleFrom + _trackItem.visibleTo - _trackItem.itemSize)/2 : 0
                            anchors.verticalCenterOffset: _private.isHorizontalTrack ? 0 : (_trackItem.visibleFrom + _trackItem.visibleTo - _trackItem.itemSize)/2

                            width: Math.max(0, _trackItem.visibleTo - _trackItem.visibleFrom - 10)

                            rotation: _private.isHorizontalTrack ? 0 : -90
                            transformOrigin: Item.Center

                            font: Runtime.minimumFontMetrics.font
                            elide: Text.ElideMiddle
                            color: Color.textColorFor(Color.stacked(_trackItem.color,_track.color))
                            horizontalAlignment: Text.AlignHCenter

                            text: _trackItem.name
                        }

                        MouseArea {
                            id: _trackItemMouseArea

                            anchors.fill: parent

                            acceptedButtons: Qt.LeftButton|Qt.RightButton
                            hoverEnabled: true

                            onClicked: (mouse) => {
                                           root.screenplay.currentElementIndex = _trackItem.startItem.index
                                       }

                            onMouseXChanged: maybeTooltip()
                            onMouseYChanged: maybeTooltip()
                            onContainsMouseChanged: maybeTooltip()

                            function maybeTooltip() {
                                if(containsMouse) {
                                    _toolTip.set(mouseX + _trackItem.x, mouseY + _trackItem.y, toolTipText(), _trackItemMouseArea)
                                } else if(_toolTip.source === _trackItemMouseArea) {
                                    _toolTip.unset(_trackItemMouseArea)
                                }
                            }

                            function toolTipText() {
                                const isKeywordsTrack = _track.name === ""
                                let ret = "<b>" + (isKeywordsTrack ? "" : _track.name + " &gt; ") + _trackItem.name + "</b>, "
                                if(_trackItem.modelData.endIndex === _trackItem.modelData.startIndex)
                                    ret += "1 Scene"
                                else
                                    ret += (1 + _trackItem.modelData.endIndex - _trackItem.modelData.startIndex) + " Scenes"
                                if(!Runtime.paginator.paused && Runtime.paginator.screenplay === root.screenplay) {
                                    let from = root.screenplay.elementAt(_trackItem.startIndex)
                                    let to = root.screenplay.elementAt(_trackItem.endIndex)
                                    ret += ", Duration: " + TMath.timeLengthString(Runtime.paginator.timeLength(from, to))
                                }
                                return ret
                            }
                        }
                    }
                }
            }
        }

        Item {
            id: _toolTip

            property MouseArea source: null

            width: _private.isHorizontalTrack ? 1 : root.contentWidth
            height: _private.isHorizontalTrack ? 1 : root.contentHeight

            function set(_x, _y, _text, _source) {
                if((_text === "" || _text === undefined) && source === _source) {
                    unset(_source)
                    return
                }

                x = _private.isHorizontalTrack ? _x : root.width
                y = _private.isHorizontalTrack ? 0 : _y
                source = _source
                _tooltipPopup.text = _text
                _tooltipPopup.visible = true
            }

            function unset(_source) {
                if(source === _source) {
                    _tooltipPopup.visible = false
                    source = null
                }
            }

            ToolTipPopup {
                id: _tooltipPopup

                x: _private.isHorizontalTrack ? 0 : Runtime.minimumFontMetrics.lineSpacing
                y: _private.isHorizontalTrack ? -height - 15 : 0

                container: _toolTip
                parseShortcutInText: false
            }
        }
    }

    Connections {
        target: root.listView

        ignoreUnknownSignals: true

        function onHeaderItemChanged() {
            Qt.callLater(_private.reload)
        }

        function onDelegateCountChanged() {
            Qt.callLater(_private.reload)
        }

        function onCountChanged() {
            Qt.callLater(_private.reload)
        }

        function onCacheBufferChanged() {
            Qt.callLater(_private.reload)
        }

        function onContentWidthChanged() {
            if(_private.isHorizontalTrack)
                Qt.callLater(_private.reload)
        }

        function onContentHeightChanged() {
            if(!_private.isHorizontalTrack)
                Qt.callLater(_private.reload)
        }
    }

    component Extents : QtObject {
        property real from
        property real to
    }

    QtObject {
        id: _private

        property int trackSize: Math.ceil(Runtime.minimumFontMetrics.lineSpacing) + 8
        property int totalTracksSize: _private.model.trackCount * _private.trackSize
        property bool isHorizontalTrack: root.listView !== null && root.listView.orientation === Qt.Horizontal

        property rect viewportRect: Qt.rect( root.visibleArea.xPosition * root.contentWidth,
                                            root.visibleArea.yPosition * root.contentHeight,
                                            root.visibleArea.widthRatio * root.contentWidth,
                                            root.visibleArea.heightRatio * root.contentHeight )

        property ScreenplayTracks model: ScreenplayTracks {
            property bool enabled: root.enabled && Runtime.screenplayTracksSettings.displayTracks && Runtime.appFeatures.structure.enabled

            structure: Scrite.document.structure
            screenplay: Scrite.document.screenplay
            includeStacks: enabled && Runtime.screenplayTracksSettings.displayStacks
            includeOpenTags: enabled && Runtime.screenplayTracksSettings.displayKeywordsTracks
            includeStructureTags: enabled && Runtime.screenplayTracksSettings.displayStructureTracks

            allowedOpenTags: {
                if(enabled) {
                    const userData = Scrite.document.userData || {}
                    if(userData && userData.allowedOpenTagsInTracks !== undefined && userData.allowedOpenTagsInTracks.length > 0)
                        return userData.allowedOpenTagsInTracks
                }
                return []
            }

            onModelReset: {
                root.implicitWidth = _private.isHorizontalTrack ? 0 : _private.model.trackCount * _private.trackSize
                root.implicitHeight = _private.isHorizontalTrack ? _private.model.trackCount * _private.trackSize : 0
            }
        }

        function reload() {
            model.reload()
        }
    }
}
