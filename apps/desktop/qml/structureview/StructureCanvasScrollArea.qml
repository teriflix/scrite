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

import QtQml
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../globals"
import "../controls"
import "../helpers"
import "../dialogs"
import "../overlays"

ScrollArea {
    id: root

    required property bool canvasPreviewUpdatingThumbnail
    required property bool canvasPreviewInteracting

    property alias newSceneColor: _canvas.newSceneColor

    property bool isZoomFit: false
    property rect viewportRect: Qt.rect( visibleArea.xPosition * contentWidth / _canvas.scale,
                                        visibleArea.yPosition * contentHeight / _canvas.scale,
                                        visibleArea.widthRatio * contentWidth / _canvas.scale,
                                        visibleArea.heightRatio * contentHeight / _canvas.scale )

    readonly property alias canvas: _canvas
    readonly property alias selection: _canvas.selection
    readonly property alias rubberband: _canvas.rubberband
    readonly property alias canvasScale: _canvas.scale
    readonly property alias tabSequence: _canvas.tabSequence
    readonly property alias elementLayer: _canvas.elementLayer
    readonly property alias groupCategory: _canvas.groupCategory
    readonly property alias annotationGrip: _canvas.annotationGrip
    readonly property alias annotationLayer: _canvas.annotationLayer
    readonly property alias editElementItem: _canvas.editElementItem
    readonly property alias itemsBoundingBox: _canvas.itemsBoundingBox
    readonly property alias currentAnnotation: _canvas.currentAnnotation
    readonly property alias currentElementItem: _canvas.currentElementItem
    readonly property alias draggedElementItem: _canvas.draggedElementItem
    readonly property alias canvasGroupBoxCount: _canvas.groupBoxCount
    readonly property alias canvasEpisodeBoxCount: _canvas.episodeBoxCount
    readonly property alias interactiveCreationMode: _canvas.interactiveCreationMode
    readonly property alias availableAnnotationKeys: _canvas.availableAnnotationKeys

    signal editorRequest()
    signal releaseEditorRequest()
    signal selectionModeOffRequest()
    signal denyCanvasPreviewRequest()
    signal allowCanvasPreviewRequest()

    function createNewAnnotation(annotationType) {
        _canvas.newSceneColor = "white"
        _canvas.createItemMode = annotationType
    }

    function createNewScene(sceneColor) {
        _canvas.newSceneColor = sceneColor
        _canvas.createItemMode = "element"
    }

    function switchGroupCategory(groupCategory) {
        Scrite.document.structure.preferredGroupCategory = groupCategory
    }

    function selectAllElements() {
        _canvas.selectAllElements()
    }

    function layoutElementSelection(layout) {
        _canvas.layoutElementSelection(layout)
    }

    function confirmAndDeleteElement(element) {
        if(element) {
            if(Scrite.document.structure.canvasUIMode === Structure.IndexCardUI && element.follow)
                element.follow.confirmAndDeleteSelf()
            else
                _private.deleteElement(element)
        }
    }

    function enablePanAndZoomAnimation(delay) {
        _private.enablePanAndZoomAnimation(delay)
    }

    function zoomOneMiddleArea() {
        _private.zoomOneMiddleArea()
    }

    function zoomOneToItem(item) {
        _private.zoomOneToItem(item)
    }

    clip: true

    contentWidth: _canvas.width * _canvas.scale
    contentHeight: _canvas.height * _canvas.scale
    initialContentWidth: _canvas.width
    initialContentHeight: _canvas.height

    interactive: _private.interactive
    minimumScale: _canvas.itemsBoundingBox.itemCount > 0 ? Math.min(0.25, width/_canvas.itemsBoundingBox.width, height/_canvas.itemsBoundingBox.height) : 0.25
    zoomOnScroll: Runtime.workspaceSettings.mouseWheelZoomsInStructureCanvas
    showScrollBars: Scrite.document.structure.elementCount >= 1
    animatePanAndZoom: false

    StructureCanvas {
        id: _canvas

        canvasScrollMoving: root.moving
        canvasScrollHeight: root.height
        canvasScrollFlicking: root.flicking
        canvasScrollInteractive: root.interactive
        canvasScrollViewportRect: root.viewportRect
        canvasScrollSuggestedScale: root.suggestedScale
        canvasPreviewUpdatingThumbnail: root.canvasPreviewUpdatingThumbnail

        onScaleIsLessForEditChanged: {
            if(scaleIsLessForEdit && _private.releaseFocusAction.enabled) {
                _private.releaseFocusAction.trigger()
            }
        }

        onEditElementItemChanged: {
            if(editElementItem && _canvas.scaleIsLessForEdit && Runtime.structureCanvasSettings.zoomOneDuringEditFocus) {
                Runtime.execLater(root, 500, function() { _private.zoomOneToItem(editElementItem) })
            }
        }

        onZoomOneRequest: () => { _private.zoomOneToCurrentItem() }
        onZoomOneToItemRequest: (item) => { _private.zoomOneToItem(item) }
        onEditorRequest: () => { root.editorRequest() }
        onDeleteElementRequest: (element) => { Qt.callLater(_private.deleteElement, element) }
        onDeleteElementsRequest: (elementList) => { Qt.callLater(_private.deleteElements, elementList) }
        onSelectionModeOffRequest: () => { root.selectionModeOffRequest() }
        onDenyCanvasPreviewRequest: () => { root.denyCanvasPreviewRequest() }
        onAllowCanvasPreviewRequest: () => { root.allowCanvasPreviewRequest() }
        onEnsureItemVisibleRequest: (item) => { root.ensureItemVisible(item) }
        onEnsureAreaVisibleRequest: (area) => { root.ensureAreaVisible(area, root.suggestedScale, 0) }
    }

    Connections {
        target: Scrite.document

        function onAboutToSave() { _private.saveViewport() }
    }

    QtObject {
        id: _private

        readonly property bool ready: root.width > 0 && root.height > 0 &&
                                      _canvas.width >= _canvas.itemsBoundingBox.right + root.width &&
                                      _canvas.height >= _canvas.itemsBoundingBox.bottom + root.height &&
                                      (Scrite.document.structure.elementCount === 0 ||
                                       (_canvas.itemsBoundingBox.itemCount > 0 && _canvas.itemsBoundingBox.width > 0))

        readonly property Action releaseFocusAction: Action {
            shortcut: Gui.shortcut(Qt.Key_Escape)
            enabled: _canvas.editElementItem !== null

            onTriggered: () => {
                             _canvas.tabSequence.releaseFocus()
                         }
        }

        property bool initialized: false

        property bool interactive: {
            const canvasInteractionGoingOn =  (_canvas.rubberband.active ||
                                               _canvas.selection.active ||
                                               root.canvasPreviewInteracting /*||
                                               _canvas.annotationGrip*/)
            const canvasItemInteractionGoingOn = (/*_canvas.currentElementItem ||*/
                                                  _canvas.editElementItem ||
                                                  _canvas.draggedElementItem)

            return !canvasInteractionGoingOn && !canvasItemInteractionGoingOn
        }

        function enablePanAndZoomAnimation(delay) {
            if(root.animatePanAndZoom === true)
                return

            if(delay === undefined || delay === null)
                root.animatePanAndZoom = true
            else
                Runtime.execLater(root, delay, () => { root.animatePanAndZoom = true })
        }

        onReadyChanged: Qt.callLater(initialize)

        Component.onCompleted: Qt.callLater(initialize)

        function initialize() {
            if(initialized || !ready)
                return

            initialized = true

            if(Scrite.document.structure.forceBeatBoardLayout)
                Scrite.document.structure.placeElementsInBeatBoardLayout(Scrite.document.screenplay)
            _canvas.itemsBoundingBox.markPreviewDirty()
            _canvas.itemsBoundingBox.recomputeBoundingBox()

            if(!restoreViewport()) {
                if(Scrite.document.structure.elementCount > 0) {
                    _private.zoomOneToCurrentItem()
                } else {
                    root.zoomOne()
                    root.ensureAreaVisible(Qt.rect(4950, 4950, root.width, root.height))
                }
            }
            root.animatePanAndZoom = true

            if(FocusInspector.hasFocus(root)) {
                Scrite.window.activeFocusItem.focus = false
            }
        }

        function saveViewport() {
            if(!initialized || Scrite.document.readOnly || root.animatingPanOrZoom)
                return

            const zoomScale = root.zoomScale
            const area = Qt.rect(root.contentX / zoomScale, root.contentY / zoomScale,
                                 root.width / zoomScale, root.height / zoomScale)
            if(!showsAnyCard(area))
                return

            const bbox = _canvas.itemsBoundingBox.boundingBox
            const showsAllItems = _canvas.itemsBoundingBox.itemCount > 0 &&
                                bbox.left >= area.left && bbox.right <= area.right &&
                                bbox.top >= area.top && bbox.bottom <= area.bottom

            let userData = Scrite.document.userData
            userData["StructureCanvasScrollArea"] = {
                "version": 1,
                "centerX": area.x + area.width / 2,
                "centerY": area.y + area.height / 2,
                "zoomScale": zoomScale,
                "showsAllItems": showsAllItems
            }
            Scrite.document.userData = userData
        }

        function restoreViewport() {
            const data = Scrite.document.userData["StructureCanvasScrollArea"]
            if(!data || data.version !== 1)
                return false

            if(data.showsAllItems === true && _canvas.itemsBoundingBox.itemCount > 0) {
                root.zoomFit(_canvas.itemsBoundingBox.boundingBox)
                return true
            }

            if(!Number.isFinite(data.centerX) || !Number.isFinite(data.centerY) || !(data.zoomScale > 0))
                return false

            const width = root.width / data.zoomScale
            const height = root.height / data.zoomScale
            const area = Qt.rect(data.centerX - width / 2, data.centerY - height / 2, width, height)
            if(!showsAnyCard(area))
                return false

            root.zoomFit(area)
            return true
        }

        function showsAnyCard(area) {
            if(Scrite.document.structure.elementCount === 0)
                return true

            return GMath.doRectanglesIntersect(Scrite.document.structure.elementsBoundingBox, area)
        }

        function zoomSanityCheck() {
            if( !GMath.doRectanglesIntersect(_canvas.itemsBoundingBox.boundingBox, root.viewportRect) ) {
                let item = _canvas.currentElementItem
                if(item === null)
                    item = _canvas.elementItemAt(0)
                root.ensureItemVisible(item)
            }
        }

        function zoomOneToCurrentItem() {
            let item = _canvas.currentElementItem
            if(item === null) {
                item = _canvas.elementItemAt(Scrite.document.structure.currentElementIndex)
            }

            if(item) {
                zoomOneToItem(item)
            } else {
                zoomOneMiddleArea()
            }
        }

        function zoomOneMiddleArea() {
            if(_canvas.itemsBoundingBox.itemCount > 0) {
                const bbox = _canvas.itemsBoundingBox.boundingBox
                if(bbox.width < root.width && bbox.height < root.height) {
                    root.ensureAreaVisible(bbox)
                } else {
                    const areaSize = Qt.size(root.width*0.5, root.height*0.5)
                    const bboxCenter = Qt.point(bbox.x + bbox.width/2, bbox.y + bbox.height/2)
                    const middleArea = Qt.rect(bboxCenter.x - areaSize.width/2, bboxCenter.y - areaSize.height/2, areaSize.width, areaSize.height)
                    root.ensureAreaVisible(middleArea)
                }
            } else {
                const middleArea = Qt.rect((_canvas.width-root.width)/2,
                                         (_canvas.height-root.height)/2,
                                         root.width,
                                         root.height)
                root.ensureAreaVisible(middleArea)
            }
        }

        function zoomOneToItem(item) {
            if(item === null)
                return
            let bbox = _canvas.itemsBoundingBox.boundingBox
            let itemRect = Qt.rect(item.x, item.y, item.width, item.height)
            let atBest = Qt.size(root.width, root.height)
            let visibleArea = GMath.querySubRectangle(bbox, itemRect, atBest)
            root.zoomFit(visibleArea)
        }

        function deleteElement(element) {
            if(element === null)
                return

            let undoStack = UndoHub.active

            root.releaseEditorRequest()
            if(undoStack)
                undoStack.active = false
            Scrite.document.structure.removeElements([element])
            if(undoStack)
                undoStack.active = true
            root.editorRequest()
        }

        function deleteElements(elementList) {
            if(elementList === undefined || elementList.length === undefined || elementList === 0)
                return

            let undoStack = UndoHub.active

            root.releaseEditorRequest()
            if(undoStack)
                undoStack.active = false
            Scrite.document.structure.removeElements(elementList)
            if(undoStack)
                undoStack.active = true
            root.editorRequest()
        }
    }
}
