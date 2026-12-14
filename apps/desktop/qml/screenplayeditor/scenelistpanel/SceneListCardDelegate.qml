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

    required property TabSequenceManager tabSequence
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
    signal ensureVisibleRequest(Item item, rect area)
    signal contextMenuRequest()
    signal collapseSidePanelRequest()

    function focusEditor() {
        if(_private.isBreak)
            _breakSummaryLoader.TabSequenceItem.assumeFocus()
        else
            _synopsisFieldLoader.TabSequenceItem.assumeFocus()
    }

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
            Layout.preferredHeight: visible ? (_private.isEditable ? Math.max(_breakLayout.implicitHeight, Runtime.idealFontMetrics.lineSpacing * 6) : _breakLayout.implicitHeight) : 0
            color: _private.color

            ColumnLayout {
                id: _breakLayout

                width: parent.width
                height: parent.height
                spacing: 0

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    Layout.topMargin: 10
                    Layout.bottomMargin: _breakSummary.visible || _private.isEditable ? 0 : 10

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

                Loader {
                    id: _breakSubtitleLoader

                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10

                    active: _private.isEditable && _private.isBreak
                    visible: active

                    TabSequenceItem.enabled: _private.isBreak && _private.canEdit
                    TabSequenceItem.manager: root.tabSequence
                    TabSequenceItem.sequence: root.index * 2
                    TabSequenceItem.onAboutToReceiveFocus: {
                        root.screenplayAdapter.currentIndex = root.index
                        Qt.callLater(maybeAssumeFocus)
                    }

                    onItemChanged: Qt.callLater(maybeAssumeFocus)

                    function maybeAssumeFocus() {
                        if(focus && item)
                            item.forceActiveFocus()
                    }

                    sourceComponent: SctTextField {
                        focus: true

                        text: root.screenplayElement.breakSubtitle
                        label: ""
                        color: Color.textColorFor(_breakBanner.color)
                        maximumLength: 140
                        placeholderText: text === "" ? "Name" : ""
                        enableTransliteration: true

                        topPadding: 4
                        leftPadding: 4
                        rightPadding: 4
                        bottomPadding: 4

                        font.bold: true
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize

                        onTextEdited: root.screenplayElement.breakSubtitle = text
                    }
                }

                SctText {
                    id: _breakSummary

                    Layout.fillWidth: true
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    Layout.topMargin: 4
                    Layout.bottomMargin: 10

                    visible: text !== "" && !_private.isEditable
                    text: root.screenplayElement.breakSummary
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    elide: Text.ElideRight
                    maximumLineCount: 4
                    color: Color.textColorFor(_breakBanner.color)
                    opacity: 0.85
                    font.family: Runtime.idealFontMetrics.font.family
                    font.pointSize: Runtime.idealFontMetrics.font.pointSize
                }

                Loader {
                    id: _breakSummaryLoader

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.topMargin: 4
                    Layout.leftMargin: 10
                    Layout.rightMargin: 10
                    Layout.bottomMargin: 10

                    active: _private.isEditable && _private.isBreak
                    visible: active

                    TabSequenceItem.enabled: _private.isBreak && _private.canEdit
                    TabSequenceItem.manager: root.tabSequence
                    TabSequenceItem.sequence: root.index * 2 + 1
                    TabSequenceItem.onAboutToReceiveFocus: {
                        root.screenplayAdapter.currentIndex = root.index
                        Qt.callLater(maybeAssumeFocus)
                    }

                    onItemChanged: Qt.callLater(maybeAssumeFocus)

                    function maybeAssumeFocus() {
                        if(focus && item)
                            item.forceActiveFocus()
                    }

                    sourceComponent: TextArea {
                        id: _summaryField

                        focus: true

                        text: root.screenplayElement.breakSummary
                        color: Color.textColorFor(_breakBanner.color)
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        selectByMouse: true

                        topPadding: 4
                        leftPadding: 4
                        rightPadding: 4
                        bottomPadding: 4

                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize

                        background: Rectangle {
                            color: _private.synopsisBackgroundColor
                        }

                        cursorDelegate: TextEditCursorDelegate {
                            color: Color.textColorFor(_breakBanner.color)
                            textEdit: _summaryField
                        }

                        onTextEdited: root.screenplayElement.breakSummary = text

                        Keys.onUpPressed: (event) => { _private.handleVerticalKey(_summaryField, event, false) }
                        Keys.onDownPressed: (event) => { _private.handleVerticalKey(_summaryField, event, true) }

                        onCursorRectangleChanged: Qt.callLater(_private.ensureCursorVisible, _summaryField)

                        onActiveFocusChanged: {
                            if(activeFocus)
                                Qt.callLater(_private.ensureCursorVisible, _summaryField)
                        }
                    }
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
                    anchors.leftMargin: 12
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
                Layout.preferredHeight: Math.max(_bodyLayout.implicitHeight, Runtime.idealFontMetrics.lineSpacing * 6)

                ColumnLayout {
                    id: _bodyLayout

                    width: parent.width
                    height: _private.isEditable ? parent.height : implicitHeight
                    spacing: 0

                    SctText {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 10

                        visible: text !== "" && !_private.isEditable
                        text: _private.titleText
                        elide: Text.ElideRight
                        color: Color.textColorFor(_cardBody.color)
                        font.bold: true
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    Loader {
                        id: _titleFieldLoader

                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 4

                        active: _private.isEditable && _private.hasStructureElement
                        visible: active

                        TabSequenceItem.enabled: !_private.isBreak && _private.canEdit && _private.hasStructureElement
                        TabSequenceItem.manager: root.tabSequence
                        TabSequenceItem.sequence: root.index * 2
                        TabSequenceItem.onAboutToReceiveFocus: {
                            root.screenplayAdapter.currentIndex = root.index
                            Qt.callLater(maybeAssumeFocus)
                        }

                        onItemChanged: Qt.callLater(maybeAssumeFocus)

                        function maybeAssumeFocus() {
                            if(focus && item)
                                item.forceActiveFocus()
                        }

                        sourceComponent: SctTextField {
                            focus: true

                            text: _private.titleText
                            label: ""
                            color: Color.textColorFor(_cardBody.color)
                            maximumLength: 140
                            placeholderText: text === "" ? "Scene Title" : ""
                            enableTransliteration: true

                            topPadding: 4
                            leftPadding: 4
                            rightPadding: 4
                            bottomPadding: 4

                            font.bold: true
                            font.family: Runtime.idealFontMetrics.font.family
                            font.pointSize: Runtime.idealFontMetrics.font.pointSize

                            onTextEdited: root.scene.structureElement.title = text
                        }
                    }

                    SctText {
                        Layout.fillWidth: true
                        Layout.topMargin: _private.titleText === "" ? 8 : 0
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 10

                        visible: text !== "" && !_private.isEditable
                        text: root.scene !== null && root.scene.hasSynopsis ? root.scene.synopsis : ""
                        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                        elide: Text.ElideRight
                        maximumLineCount: 6
                        color: Color.textColorFor(_cardBody.color)
                        font.family: Runtime.idealFontMetrics.font.family
                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }

                    Loader {
                        id: _synopsisFieldLoader

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.leftMargin: 10
                        Layout.rightMargin: 10
                        Layout.bottomMargin: 10

                        active: _private.isEditable && !_private.isBreak
                        visible: active

                        TabSequenceItem.enabled: !_private.isBreak && _private.canEdit
                        TabSequenceItem.manager: root.tabSequence
                        TabSequenceItem.sequence: root.index * 2 + 1
                        TabSequenceItem.onAboutToReceiveFocus: {
                            root.screenplayAdapter.currentIndex = root.index
                            Qt.callLater(maybeAssumeFocus)
                        }

                        onItemChanged: Qt.callLater(maybeAssumeFocus)

                        function maybeAssumeFocus() {
                            if(focus && item)
                                item.forceActiveFocus()
                        }

                        sourceComponent: TextArea {
                            id: _synopsisField

                            focus: true

                            text: root.scene.synopsis
                            color: Color.textColorFor(_cardBody.color)
                            wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                            selectByMouse: true

                            topPadding: 4
                            leftPadding: 4
                            rightPadding: 4
                            bottomPadding: 4

                            font.family: Runtime.idealFontMetrics.font.family
                            font.pointSize: Runtime.idealFontMetrics.font.pointSize

                            background: Rectangle {
                                color: _private.synopsisBackgroundColor
                            }

                            cursorDelegate: TextEditCursorDelegate {
                                color: Color.textColorFor(_cardBody.color)
                                textEdit: _synopsisField
                            }

                            onTextEdited: root.scene.setSynopsisDirectly(text)

                            Keys.onUpPressed: (event) => { _private.handleVerticalKey(_synopsisField, event, false) }
                            Keys.onDownPressed: (event) => { _private.handleVerticalKey(_synopsisField, event, true) }

                            onCursorRectangleChanged: Qt.callLater(_private.ensureCursorVisible, _synopsisField)

                            onActiveFocusChanged: {
                                if(activeFocus)
                                    Qt.callLater(_private.ensureCursorVisible, _synopsisField)
                                else
                                    root.scene.trimSynopsis()
                            }
                        }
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

        width: 8 * (_private.multiSelection && !_private.isCurrent ? 0.5 : 1)
        color: Runtime.colors.tx(Runtime.colors.accent.windowColor)
        visible: _private.isSelection
        z: 1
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
        property bool canEdit: !root.readOnly && root.screenplayAdapter.isSourceScreenplay
        property bool isEditable: canEdit && isCurrent && !dragging
        property bool hasStructureElement: root.scene !== null && root.scene.structureElement !== null
        property bool isSelection: (isCurrent || root.screenplayElement.selected)
        property bool isEpisodeBreak: root.screenplayElementType === ScreenplayElement.BreakElementType && root.breakType === Screenplay.Episode

        property color color: isSelection ? selectedColor : normalColor
        property color normalColor: root.scene ? Runtime.colors.tintTx(delegateColor, Runtime.colors.sceneHeadingTint) : Qt.lighter(delegateColor, 1.25)
        property color selectedColor: root.scene ? Runtime.colors.tintTx(delegateColor, Runtime.colors.selectedSceneHeadingTint) : delegateColor

        property color bodyColor: root.scene ? Runtime.colors.tintTx(delegateColor, isSelection ? Runtime.colors.selectedSceneControlTint : Runtime.colors.sceneControlTint)
                                             : Runtime.colors.primary.c100.background
        property color headerColor: Qt.darker(bodyColor, isSelection ? 1.25 : 1.1)
        property color synopsisBackgroundColor: Color.translucent(Runtime.colors.scheme === Qt.ColorScheme.Light ? "white" : "black", 0.15)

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
            if(!isEditable && root.screenplayElement.breakSubtitle !== "")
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

        function handleVerticalKey(editor, event, down) {
            const rect = editor.cursorRectangle
            const atEdge = down ? rect.y + rect.height >= editor.topPadding + editor.contentHeight - 1
                                : rect.y <= editor.topPadding + 1
            if(!atEdge) {
                event.accepted = false
                return
            }

            event.accepted = true

            const position = down ? editor.length : 0
            if(event.modifiers & Qt.ShiftModifier)
                editor.moveCursorSelection(position)
            else
                editor.cursorPosition = position
        }

        function ensureCursorVisible(editor) {
            if(editor && editor.activeFocus)
                root.ensureVisibleRequest(editor, editor.cursorRectangle)
        }

        function startDrag() {
            if(_private.pressPoint.x < 0 || root.Drag.active)
                return
            _private.pressPoint = Qt.point(-1, -1)
            root.Drag.active = true
        }
    }
}
