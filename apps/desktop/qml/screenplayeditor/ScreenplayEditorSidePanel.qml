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

import "../globals"
import "../dialogs"
import "../helpers"
import "../controls"
import "./scenelistpanel"

Item {
    id: root

    required property bool readOnly
    required property ScreenplayAdapter screenplayAdapter

    property alias expanded: _sidePanel.expanded
    property alias minPanelWidth: _sidePanel.minPanelWidth
    property alias maxPanelWidth: _sidePanel.maxPanelWidth

    signal positionScreenplayEditorAtTitlePage()

    width: _sidePanel.width

    SidePanel {
        id: _sidePanel

        height: parent.height

        z: expanded ? 1 : 0

        label: ""
        buttonY: 20
        maxPanelWidth: Runtime.screenplayEditorSettings.sidePanelWidth
        borderColor: Color.translucent(Runtime.colors.primary.borderColor, 0.5)
        borderWidth: 0.5

        content: root.screenplayAdapter.elementCount === 0 ? _private.emptyScreenplayContent : _private.filledScreenplayContent
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("copy")
        enabled: true

        onTriggered: () => {
                         Scrite.document.screenplay.copySelection()
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("paste")
        enabled: !Scrite.document.readOnly && Scrite.document.screenplay.canPaste

        onTriggered: () => {
                         Scrite.document.screenplay.pasteAfter(root.screenplayAdapter.currentIndex)
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("remove")
        enabled: !Scrite.document.readOnly

        onTriggered: () => {
                         if(_private.sceneGroup.sceneCount <= 1)
                             Scrite.document.screenplay.removeElement(root.screenplayAdapter.currentElement)
                         else
                             Scrite.document.screenplay.removeSelectedElements();
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("keywords")
        enabled: !Scrite.document.readOnly

        onTriggered: () => {
                         SceneGroupKeywordsDialog.launch(_private.sceneGroup)
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("clearSelection")
        enabled: root.screenplayAdapter.isSourceScreenplay && root.screenplayAdapter.screenplay.hasSelectedElements

        onTriggered: () => {
                         root.screenplayAdapter.screenplay.clearSelection()
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("makeSequence")
        enabled: !Scrite.document.readOnly && _private.sceneGroup.canBeStacked

        onTriggered: () => {
                         if(!_private.sceneGroup.stack()) {
                             MessageBox.information("Make Sequence Error",
                                                    "Couldn't stack these scenes to make a sequence. Please try doing this on the Structure Tab.")
                         }
                     }
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("breakSequence")
        enabled: !Scrite.document.readOnly && _private.sceneGroup.canBeUnstacked

        onTriggered: () => {
                         if(!_private.sceneGroup.unstack()) {
                             MessageBox.information("Break Sequence Error",
                                                    "Couldn't unstack these scenes to make a sequence. Please try doing this on the Structure Tab.")
                         }
                     }
    }

    ActionHandler {
        property bool omitted: Scrite.document.screenplay.selectedElementsOmitStatus !== Screenplay.NotOmitted
        property string text: omitted ? "Include" : "Omit"

        action: ActionHub.sceneListPanelOptions.find("includeOmit")
        enabled: !Scrite.document.readOnly

        onTriggered: () => {
                         if(omitted)
                             Scrite.document.screenplay.includeSelectedElements()
                         else
                             Scrite.document.screenplay.omitSelectedElements()
                     }
    }

    QtObject {
        id: _private

        readonly property Component emptyScreenplayContent: Item {
            SctLabel {
                anchors.top: parent.top
                anchors.topMargin: 50
                anchors.horizontalCenter: parent.horizontalCenter

                width: parent.width * 0.9

                text: "Scene headings will be listed here as you add them into your screenplay."
                visible: root.screenplayAdapter.elementCount === 0
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
        }

        readonly property Component filledScreenplayContent: FocusScope {
            ColumnLayout {
                anchors.fill: parent

                spacing: 0

                SceneListPanelHeader {
                    Layout.fillWidth: true

                    leftPadding: 10
                    rightPadding: 10

                    onClicked: _private.showTitlePage()
                }

                Loader {
                    id: _sceneListPanelLoader

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    sourceComponent: _sceneListPanel

                    property bool displayTracks: Runtime.sceneListPanelSettings.displayTracks && Runtime.appFeatures.structure.enabled && Runtime.screenplayTracksSettings.displayTracks
                    onDisplayTracksChanged: {
                        active = false
                        Qt.callLater( () => { active = true } )
                    }
                }
            }
        }

        readonly property bool tracksVisible: Runtime.sceneListPanelSettings.displayTracks && Runtime.screenplayTracksSettings.displayTracks && root.screenplayAdapter.isSourceScreenplay

        readonly property SceneGroup sceneGroup: SceneGroup {
            id: _sceneGroup

            structure: Scrite.document.structure
            evaluateLengths: true

            function refresh() {
                clearScenes()
                if(root.screenplayAdapter.screenplay.hasSelectedElements)
                    root.screenplayAdapter.screenplay.gatherSelectedScenes(_sceneGroup)
                else
                    addScene(root.screenplayAdapter.screenplay.activeScene)
            }
        }

        readonly property Connections sceneGroupConnections: Connections {
            target: root.screenplayAdapter.screenplay
            enabled: root.screenplayAdapter.isSourceScreenplay

            function onSelectionChanged() {
                Qt.callLater(_private.sceneGroup.refresh)
            }

            function onCurrentElementIndexChanged() {
                Qt.callLater(_private.sceneGroup.refresh)
            }
        }

        Component.onCompleted: sceneGroup.refresh()

        readonly property Component sceneListPanelViewComponent: SceneListPanel {
            readOnly: root.readOnly
            screenplayAdapter: root.screenplayAdapter
            tracksVisible: _private.tracksVisible
            sceneGroup: _private.sceneGroup

            onCollapseSidePanelRequest: () => { _sidePanel.expanded = false }
        }

        readonly property Component sceneListCardViewComponent: SceneListCardView {
            readOnly: root.readOnly
            screenplayAdapter: root.screenplayAdapter
            tracksVisible: _private.tracksVisible
            sceneGroup: _private.sceneGroup

            onCollapseSidePanelRequest: () => { _sidePanel.expanded = false }
            onTitlePageRequest: () => {
                                    _private.showTitlePage()
                                    if(root.readOnly)
                                        MessageBox.information("ReadOnly Mode", "Title card fields cannot be edited since the document is opened in readonly mode.")
                                    else
                                        TitlePageDialog.launch()
                                }
        }

        function showTitlePage() {
            if(root.screenplayAdapter.isSourceScreenplay)
                root.screenplayAdapter.screenplay.clearSelection()
            root.screenplayAdapter.currentIndex = -1

            root.positionScreenplayEditorAtTitlePage()
        }
    }

    Component {
        id: _sceneListPanel

        SplitView {
            id: _sceneListPanelSplitView

            orientation: Qt.Vertical

            RowLayout {
                SplitView.fillHeight: true
                SplitView.minimumHeight: 100

                spacing: 0

                ScreenplayTracksView {
                    id: _screenplayTracksView

                    Layout.fillHeight: true

                    DelayedProperty.initial: 0
                    DelayedProperty.delay: 10
                    DelayedProperty.set: _sceneListViewLoader.item ? _sceneListViewLoader.item.delegateCount : 0

                    enabled: Math.abs(DelayedProperty.get - root.screenplayAdapter.elementCount) < 2
                    visible: Runtime.sceneListPanelSettings.displayTracks && Runtime.screenplayTracksSettings.displayTracks && root.screenplayAdapter.isSourceScreenplay
                    listView: _sceneListViewLoader.item
                    screenplay: root.screenplayAdapter.screenplay

                    property var __watch: [Runtime.sceneListPanelSettings.sceneTextMode, Runtime.screenplayEditorSettings.slpSynopsisLineCount]
                    on__WatchChanged: Qt.callLater( () => {
                                                       if(_sceneListViewLoader.item !== null)
                                                           _sceneListViewLoader.item.updateCacheBuffer()
                                                   })
                }

                Loader {
                    id: _sceneListViewLoader

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    property bool cardMode: Runtime.sceneListPanelSettings.sceneTextMode === "CARD"
                    sourceComponent: cardMode ? _private.sceneListCardViewComponent : _private.sceneListPanelViewComponent
                    onCardModeChanged: {
                        active = false
                        Qt.callLater( () => { active = true } )
                    }

                    ToolTipPopup {
                        background: Rectangle {
                            color: Runtime.colors.accent.c500.background
                            opacity: 0.9
                        }

                        delay: 0
                        text: {
                            const sceneGroup = _private.sceneGroup
                            const fields = [
                                             sceneGroup.sceneCount + " scene(s)",
                                             "<b>Duration</b> " + (sceneGroup.evaluatingLengths ? "...." : TMath.timeLengthString(sceneGroup.timeLength)),
                                             "<b>Page Count</b> " + (sceneGroup.evaluatingLengths ? "...." : sceneGroup.pageCount + " or " + sceneGroup.pageLength1_8 + " page(s)")
                                         ]
                            return "<p>Scene Selection:</p>" + SMath.formatAsBulletPoints(fields)
                        }
                        textColor: Runtime.colors.accent.c500.text
                        visible: Runtime.sceneListPanelSettings.showTooltip && _private.sceneGroup.sceneCount >= 2
                        parseShortcutInText: false
                    }
                }
            }

            Rectangle {
                SplitView.minimumHeight: 100
                SplitView.preferredHeight: _sceneListPanelSplitView.height * Runtime.sceneListPanelSettings.commentsHeightRatio

                color: Runtime.colors.primary.editor.background
                border.color: Runtime.colors.accent.borderColor
                border.width: 0.5
                visible: Runtime.sceneListPanelSettings.displayComments

                // Remembered, so that the notepad area is the same size in the next session.
                onHeightChanged: {
                    if(SplitView.view.resizing)
                        Runtime.sceneListPanelSettings.commentsHeightRatio = height / _sceneListPanelSplitView.height
                }

                ColumnLayout {
                    anchors.fill: parent

                    spacing: 0

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: _notepadTitle.height

                        color: Runtime.colors.accent.c100.background

                        SctText {
                            id: _notepadTitle

                            width: parent.width

                            elide: Text.ElideRight
                            color: Color.textColorFor(parent.color)
                            text: "Notepad"
                            padding: 10

                            font.bold: true
                            font.family: Runtime.sceneEditorFontMetrics.font.family
                            font.pointSize: Runtime.idealFontMetrics.font.pointSize
                        }

                        FlatToolButton {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter

                            suggestedWidth: _notepadTitle.height
                            suggestedHeight: _notepadTitle.height

                            iconSource: Runtime.themedIcon("qrc:/icons/navigation/close.png")
                            toolTipText: "Hide Notepad"

                            onClicked: Runtime.sceneListPanelSettings.displayComments = false
                        }
                    }

                    FlickableTextArea {
                        id: _notepadTextArea

                        Component.onCompleted: textArea.cursorPosition = textArea.length

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        Keys.onEscapePressed: (event) => {
                                                  let action = ActionHub.editOptions.find("editSceneContent")
                                                  if(action && action.enabled) {
                                                      action.trigger(_notepadTextArea.textArea)
                                                      event.accepted = true
                                                  } else {
                                                      event.accepted = false
                                                  }
                                              }

                        // Screenplay comments are shown in Notepad
                        text: root.screenplayAdapter.isSourceScreenplay ? root.screenplayAdapter.screenplay.comments : ""
                        enabled: root.screenplayAdapter.isSourceScreenplay
                        font.pointSize: Runtime.notebookFontPointSize
                        readOnly: root.readOnly || Scrite.document.readOnly
                        undoRedoEnabled: true
                        markdownSyntaxEnabled: true
                        adjustTextWidthBasedOnScrollBar: false

                        onTextEdited: root.screenplayAdapter.screenplay.comments = text

                        ActionHandler {
                            action: ActionHub.sceneListPanelOptions.find("editScreenplayComments")
                            enabled: Runtime.sceneListPanelSettings.displayComments
                            onTriggered: _notepadTextArea.textArea.forceActiveFocus()
                        }
                    }
                }

                // Stands in for the placeholder text of the text area, which cannot show markdown.
                TextArea {
                    anchors.fill: parent
                    anchors.topMargin: _notepadTitle.height

                    topPadding: 5
                    leftPadding: 5
                    rightPadding: 5
                    bottomPadding: 5

                    background: null
                    focusPolicy: Qt.NoFocus
                    font.pointSize: Runtime.notebookFontPointSize
                    opacity: 0.6
                    readOnly: true
                    text: "## Thoughts, Ideas, Snippets\n\nJot down thoughts about your screenplay on the go. It's not per scene, it's for the entire screenplay."
                    textFormat: TextEdit.MarkdownText
                    verticalAlignment: Text.AlignTop
                    visible: _notepadTextArea.text === "" && !_notepadTextArea.textArea.activeFocus
                    wrapMode: Text.WordWrap

                    TapHandler {
                        onTapped: _notepadTextArea.textArea.forceActiveFocus()
                    }
                }
            }
        }
    }

    Component {
        id: _sceneTreePanel

        Item {
            // TODO:
        }
    }
}
