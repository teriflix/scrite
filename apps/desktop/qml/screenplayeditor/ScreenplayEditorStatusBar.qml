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
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../dialogs"
import "../helpers"
import "../controls"

Rectangle {
    id: root

    required property int screenplayEditorLastItemIndex
    required property int screenplayEditorFirstItemIndex

    required property var pageMargins

    required property ListView screenplayEditorListView
    required property FontMetrics sceneHeadingFontMetrics

    readonly property alias zoomLevel: _zoomSlider.zoomLevel
    readonly property alias zoomSlider: _zoomSlider

    property int zoomLevelModifier: 0

    property ScreenplayFormat screenplayFormat: Scrite.document.displayFormat

    signal zoomLevelJustChanged()
    signal zoomLevelIsAboutToChange()

    function zoomLevelModifierToApply() {
        return _zoomSlider.zoomLevelModifierToApply()
    }

    height: Math.max(_metricsDisplay.height, _taggingOptions.height, _zoomSlider.height) + 8

    color: Runtime.colors.primary.windowColor
    border.width: 1
    border.color: Runtime.colors.primary.borderColor

    clip: true
    enabled: (width > (_metricsDisplay.width + _zoomSlider.width + 40))
    opacity: enabled ? 1 : 0

    Item {
        anchors.fill: _metricsDisplay

        ToolTipPopup {
            text: "Page count and time estimates are approximate, assuming " + Scrite.document.printFormat.secondsPerPage + "s per page."
            visible: _metricsDisplayOverlayMouseArea.containsMouse
        }

        MouseArea {
            id: _metricsDisplayOverlayMouseArea

            anchors.fill: parent

            hoverEnabled: true
        }
    }

    RowLayout {
        id: _metricsDisplay

        anchors.left: parent.left
        anchors.leftMargin: 20
        anchors.verticalCenter: parent.verticalCenter

        spacing: 6

        IconButton {
            readonly property Action shieldAction: ActionHub.fileOperations.find("shield") as Action

            enabled: !Scrite.document.readOnly
            tooltipText: shieldAction.tooltip
            source: Runtime.themedIcon(shieldAction.icon.source)

            onClicked: shieldAction.trigger()
        }

        IconButton {
            source: Runtime.themedIcon("qrc:/icons/navigation/refresh.png")
            visible: Runtime.mainWindowTab === Runtime.MainWindowTab.ScreenplayTab
            tooltipText: "Computes page layout from scratch, thereby reevaluating page count and time."

            onClicked: Runtime.paginator.reset()
        }

        Separator {
            visible: Runtime.mainWindowTab === Runtime.MainWindowTab.ScreenplayTab
        }

        Image {
            Layout.preferredWidth: Runtime.idealFontMetrics.height
            Layout.preferredHeight: Runtime.idealFontMetrics.height

            source: Runtime.themedIcon("qrc:/icons/content/page_count.png")
            enabled: !Runtime.paginator.paused
            opacity: enabled ? 1 : 0.5
        }

        SctText {
            text: {
                if(Runtime.paginator.paused)
                    return ""

                if(Runtime.paginator.cursorPosition >= 0)
                    return Runtime.paginator.cursorPage + " of " + Runtime.paginator.pageCount

                return Runtime.paginator.pageCount
            }
            opacity: Runtime.paginator.paused ? 0.5 : 1
            font.pointSize: Runtime.minimumFontMetrics.font.pointSize
        }

        Separator { }


        Item {
            Layout.preferredWidth: Runtime.idealFontMetrics.height
            Layout.preferredHeight: Runtime.idealFontMetrics.height

            BusyIcon {
                anchors.fill: parent

                visible: Runtime.paginator.busy
            }

            Image {
                anchors.fill: parent

                enabled: !Runtime.paginator.paused
                opacity: enabled ? 1 : 0.5
                source: Runtime.themedIcon("qrc:/icons/content/time.png")
                visible: !Runtime.paginator.busy
            }
        }

        SctText {
            text: {
                if(Runtime.paginator.paused)
                    return ""

                if(Runtime.paginator.cursorPosition >= 0)
                    return TMath.timeLengthString(Runtime.paginator.cursorTime) + " of " + TMath.timeLengthString(Runtime.paginator.totalTime)

                return TMath.timeLengthString(Runtime.paginator.totalTime)
            }
            opacity: Runtime.paginator.paused ? 0.5 : 1
            font.pointSize: Runtime.minimumFontMetrics.font.pointSize
        }

        Separator {
            visible: _wordCountLabel.visible
        }

        SctText {
            id: _wordCountLabel

            visible: _taggingOptionsPosMapper.mappedPosition.x > width

            text: {
                const currentScene = Runtime.screenplayAdapter.currentScene
                const currentSceneWordCount = currentScene ? currentScene.wordCount + " / " : ""
                const totalWordCount = Runtime.screenplayAdapter.wordCount + (Runtime.screenplayAdapter.wordCount !== 1 ? " words" : " word")
                return currentSceneWordCount + totalWordCount
            }
            font.pointSize: Runtime.minimumFontMetrics.font.pointSize

            ItemPositionMapper {
                id: _taggingOptionsPosMapper

                to: _wordCountLabel
                from: _taggingOptions
                position: Qt.point(0,0)
            }

            MouseArea {
                ToolTip.text: "Displays 'current scene word count' / 'whole screenplay word count'."
                ToolTip.delay: Scrite.app.styleHints.mousePressAndHoldInterval
                ToolTip.visible: containsMouse

                anchors.fill: parent

                hoverEnabled: true
            }
        }
    }

    Item {
        id: _headingTextAreaOnStatusBar

        anchors.left: _metricsDisplay.right
        anchors.right: _taggingOptions.left
        anchors.margins: 5

        height: parent.height

        clip: true

        ItemPositionMapper {
            id: _contentViewPositionMapper

            to: _headingTextAreaOnStatusBar
            from: root.screenplayEditorListView
            position: Qt.point(0,0)
        }

        Item {
            width: root.screenplayEditorListView.width
            height: parent.height

            x: _contentViewPositionMapper.mappedPosition.x

            visible: x > 0

            SctLabel {
                id: _currentSceneNumber

                property real recommendedMargin: root.sceneHeadingFontMetrics.averageCharacterWidth*5 + root.pageMargins.left*0.075

                anchors.left: _currentSceneHeadingText.left
                anchors.leftMargin: Math.min(-recommendedMargin, -contentWidth)
                anchors.verticalCenter: _currentSceneHeadingText.verticalCenter

                font.family: root.sceneHeadingFontMetrics.font.family
                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                text: _private.currentSceneHeading ? _private.currentSceneElement.resolvedSceneNumber + ". " : ''
            }

            SctText {
                id: _currentSceneHeadingText

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: root.pageMargins.left
                anchors.rightMargin: root.pageMargins.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: height*0.1

                text: _private.currentSceneHeading ? _private.currentSceneHeading.text : ''
                elide: Text.ElideRight
                font.family: root.sceneHeadingFontMetrics.font.family
                font.pointSize: Runtime.idealFontMetrics.font.pointSize
            }
        }
    }

    RowLayout {
        id: _taggingOptions

        anchors.right: _zoomSlider.left
        anchors.rightMargin: spacing
        anchors.verticalCenter: parent.verticalCenter

        spacing: 6

        IconButton {
            readonly property Action switchVariationsAction: ActionHub.editOptions.find("switchVariations") as Action

            visible: Runtime.screenplayEditorSettings.allowDialogueVariations &&
                     Runtime.mainWindowTab === Runtime.MainWindowTab.ScreenplayTab
            tooltipText: switchVariationsAction.tooltip
            source: Runtime.themedIcon(switchVariationsAction.icon.source)

            onClicked: _variationsMenu.show()

            MenuLoader {
                id: _variationsMenu

                anchors.left: parent.left
                anchors.bottom: parent.top

                menu: SctMenu {
                    width: 250

                    // The menu must not take focus away from the text editor.
                    focus: false

                    Repeater {
                        model: Scrite.document.structure.sceneElementVariationNames

                        delegate: SctMenuItem {
                            required property string modelData

                            text: modelData
                            focusPolicy: Qt.NoFocus

                            onTriggered: Scrite.document.structure.switchSceneElementVariation(modelData)
                        }
                    }

                    MenuSeparator { }

                    SctMenuItem {
                        text: "Create Dialogue Variations"
                        focusPolicy: Qt.NoFocus
                        enabled: ActionHub.editOptions.find("createDialogueVariations").enabled

                        onTriggered: CreateDialogueVariationsDialog.launch()
                    }

                    SctMenuItem {
                        text: "Remove Dialogue Variations"
                        focusPolicy: Qt.NoFocus
                        enabled: ActionHub.editOptions.find("removeDialogueVariations").enabled

                        onTriggered: {
                            const names = Scrite.document.structure.sceneElementVariationNames.filter(
                                (name) => name.toLowerCase() !== "default")

                            SelectionListDialog.launch("Remove dialogue variation", names, (name) => {
                                Scrite.dialogueVariations.removeDialogueVariations(name)

                                const errorReport = Scrite.dialogueVariations.errorReport
                                if(errorReport.hasError)
                                    MessageBox.information("Remove Dialogue Variations", errorReport.errorMessage)
                            })
                        }
                    }
                }
            }
        }

        IconButton {
            source: Runtime.themedIcon("qrc:/icons/action/layout_grouping.png")
            visible: Runtime.screenplayEditorSettings.allowTaggingOfScenes && Runtime.mainWindowTab === Runtime.MainWindowTab.ScreenplayTab
            tooltipText: "Grouping Options"

            onClicked: _taggingMenu.show()

            MenuLoader {
                id: _taggingMenu

                anchors.left: parent.left
                anchors.bottom: parent.top

                menu: SctMenu {
                    width: 350

                    SctMenuItem {
                        text: "None"
                        font.bold: Scrite.document.structure.preferredGroupCategory === ""
                        icon.source: font.bold ? Runtime.themedIcon("qrc:/icons/navigation/check.png") : Runtime.themedIcon("qrc:/icons/content/blank.png")

                        onTriggered: Scrite.document.structure.preferredGroupCategory = ""
                    }

                    MenuSeparator { }

                    Repeater {
                        model: Scrite.document.structure.groupCategories

                        delegate: SctMenuItem {
                            required property int index
                            required property string modelData

                            text: SMath.titleCased(modelData)
                            font.bold: Scrite.document.structure.preferredGroupCategory === modelData
                            icon.source: font.bold ? Runtime.themedIcon("qrc:/icons/navigation/check.png") : Runtime.themedIcon("qrc:/icons/content/blank.png")

                            onTriggered: Scrite.document.structure.preferredGroupCategory = modelData
                        }
                    }
                }
            }
        }

        Separator { }
    }

    ZoomSlider {
        id: _zoomSlider

        property var zoomLevels: root.screenplayFormat.fontZoomLevels
        property int savedZoomValue: -1

        function zoomLevelModifierToApply() {
            var zls = zoomLevels
            var oneLevel = value
            for(var i=0; i<zls.length; i++) {
                if(zls[i] === 1) {
                    oneLevel = i
                    break
                }
            }
            return value - oneLevel
        }

        function reset() {
            var zls = zoomLevels
            for(var i=0; i<zls.length; i++) {
                if(zls[i] === 1) {
                    value = i
                    return
                }
            }
        }

        Component.onCompleted: {
            reset()
            value = value + root.zoomLevelModifier
            zoomLevel = zoomLevels[value]
            root.screenplayFormat.fontZoomLevelIndex = value
        }

        Announcement.onIncoming: (type, data) => {
                                     const stype = "" + type
                                     const sdata = "" + data
                                     if(stype === "DF77A452-FDB2-405C-8A0F-E48982012D36") {
                                         if(sdata === "save") {
                                             _zoomSlider.savedZoomValue = _zoomSlider.value
                                             _zoomSlider.reset()
                                         } else if(sdata === "restore") {
                                             if(_zoomSlider.savedZoomValue >= 0)
                                                _zoomSlider.value = _zoomSlider.savedZoomValue
                                             _zoomSlider.savedZoomValue = -1
                                         }
                                     }
                                 }

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        to: zoomLevels.length-1
        from: 0
        stepSize: 1
        zoomInTooltip: Runtime.tooltipText("Zoom In", _zoomInHandler.action.shortcut)
        zoomOutTooltip: Runtime.tooltipText("Zoom Out", _zoomOutHandler.action.shortcut)

        ActionHandler {
            id: _zoomInHandler

            enabled: _zoomSlider.value < _zoomSlider.to
            action: ActionHub.screenplayEditorOptions.find("zoomIn")

            onTriggered: _zoomSlider.zoomIn()
        }

        ActionHandler {
            id: _zoomOutHandler

            enabled: _zoomSlider.value > _zoomSlider.from
            action: ActionHub.screenplayEditorOptions.find("zoomOut")

            onTriggered: _zoomSlider.zoomOut()
        }

        Connections {
            target: root.screenplayFormat

            function onFontZoomLevelIndexChanged() {
                if(!Scrite.document.empty)
                    _zoomSlider.value = root.screenplayFormat.fontZoomLevelIndex
            }
        }

        Connections {
            target: Runtime.language.engine

            function onScriptFontFamilyChanged() {
                const oldValue = _zoomSlider.value
                _zoomSlider.value = root.screenplayFormat.fontZoomLevelIndex
                Qt.callLater( (val) => { _zoomSlider.value = val }, oldValue )
            }
        }

        onValueChanged: {
            root.screenplayFormat.fontZoomLevelIndex = value

            root.zoomLevelIsAboutToChange()
            zoomLevel = zoomLevels[value]
            root.zoomLevelJustChanged()
        }
    }

    component Separator : Rectangle {
        Layout.fillHeight: true

        width: 1

        color: Runtime.colors.primary.borderColor
    }

    component IconButton : Image {
        id: _iconButton

        property string tooltipText

        signal clicked()

        Layout.preferredWidth: Runtime.idealFontMetrics.height
        Layout.preferredHeight: Runtime.idealFontMetrics.height

        scale: _iconButtonMouseArea.containsMouse ? (_iconButtonMouseArea.pressed ? 1 : 1.5) : 1
        mipmap: true

        Behavior on scale { NumberAnimation { duration: Runtime.stdAnimationDuration } }

        MouseArea {
            id: _iconButtonMouseArea

            anchors.fill: parent

            hoverEnabled: true

            onClicked: parent.clicked()
        }

        ToolTipPopup {
            text: _iconButton.tooltipText
            visible: _iconButtonMouseArea.containsMouse && !_iconButtonMouseArea.pressed
        }
    }

    QtObject {
        id: _private

        property ScreenplayElement currentSceneElement: Runtime.screenplayAdapter.currentElement
        property Scene currentScene: currentSceneElement ? currentSceneElement.scene : null
        property SceneHeading currentSceneHeading: currentScene && currentScene.heading.enabled ? currentScene.heading : null
    }
}
