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
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import Scrite.App

import ".."
import "../globals"
import "../helpers"
import "../controls"
import "../notifications"

Item {
    id: root

    SplitView {
        id: _mainSplit

        Material.background: _private.splitViewBackgroundColor

        anchors.fill: parent

        orientation: Qt.Vertical

        Item {
            id: _row1

            SplitView.fillHeight: true

            SplitView {
                id: _editorSplit

                Material.background: _private.splitViewBackgroundColor

                anchors.fill: parent

                orientation: Qt.Horizontal

                Item {
                    id: _col1

                    SplitView.fillWidth: true
                    SplitView.minimumWidth: 80

                    Rectangle {
                        anchors.fill: parent

                        color: Runtime.colors.primary.c50.background
                        border.width: 1
                        border.color: Runtime.colors.primary.borderColor
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 1

                        spacing: 0

                        VerticalToolBar {
                            id: _toolbar

                            Layout.fillHeight: true

                            actions: _contentLoader.item ? _contentLoader.item.toolbarActions : null
                            enabled: Runtime.dialogs.objectCount === 0
                        }

                        Loader {
                            id: _contentLoader

                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            sourceComponent: _private.currentTab === Runtime.MainWindowTab.NotebookTab ? _private.notebook : _private.structureCanvas
                        }
                    }
                }

                Item {
                    id: _col2

                    SplitView.minimumWidth: 16
                    SplitView.preferredWidth: root.width * 0.5

                    ScreenplayTab {
                        id: _screenplayEditor

                        anchors.fill: parent
                    }
                }

                onResizingChanged: {
                    if(!resizing)
                        _private.saveLayoutDetails()
                }
            }
        }

        Item {
            id: _row2

            SplitView.minimumHeight: 16
            SplitView.maximumHeight: DelayedProperty.value * 2
            SplitView.preferredHeight: DelayedProperty.value

            DelayedProperty.delay: 1000
            DelayedProperty.watch: _private.preferredTimelineHeight

            TimelineView {
                id: _timeline

                DelayedProperty.delay: 1000
                DelayedProperty.watch: _private.minimumTimelineHeight

                anchors.fill: parent

                enabled: visible
                visible: height > DelayedProperty.value && Runtime.appFeatures.structure.enabled
                showCursor: Runtime.timelineViewSettings.showCursor && _screenplayEditor.hasFocus
                showNotesIcon: Runtime.showNotebookInStructure
            }

            SctLabel {
                anchors.centerIn: parent

                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                text: "Timeline hidden due to space constraint."
                visible: !_timeline.visible && Runtime.appFeatures.structure.enabled
                width: _row2.width * 0.5
            }

            DisabledFeatureNotice {
                anchors.fill: parent

                visible: !Runtime.appFeatures.structure.enabled
                featureName: "Structure"
            }
        }

        onResizingChanged: {
            if(!resizing)
                _private.saveLayoutDetails()
        }
    }

    QtObject {
        id: _private

        property int currentTab: Runtime.mainWindowTab === Runtime.MainWindowTab.NotebookTab ? Runtime.MainWindowTab.NotebookTab : Runtime.MainWindowTab.StructureTab

        property int minimumTimelineHeight: 70 + Math.ceil(_timeline.tracksHeight)
        property int preferredTimelineHeight: 140 + Math.ceil(_timeline.tracksHeight)
        property color splitViewBackgroundColor: Qt.darker(Runtime.colors.primary.windowColor, 1.1)

        Component.onCompleted: restoreLayoutDetails()

        property Connections documentConnections: Connections {
            target: Scrite.document

            function onJustReset() {

            }

            function onAboutToSave() {
                _private.saveLayoutDetails()
            }

            function onJustLoaded() {
                _private.restoreLayoutDetails()
            }
        }

        readonly property Component structureCanvas: Item {
            readonly property ActionManager toolbarActions: Runtime.appFeatures.structure.enabled ? ActionHub.structureCanvasOperations : null

            Loader {
                anchors.fill: parent

                active: Runtime.appFeatures.structure.enabled

                sourceComponent: StructureView {
                    onEditorRequest: () => {
                                         // No need to implement, because currentIndex change in ScreenplayAdapter
                                         // causes the editor to become visible anyway
                                     }

                    onReleaseEditorRequest: () => {
                                                // No need to implement, because currentIndex change in ScreenplayAdapter
                                                // causes the editor to get released anyway
                                            }
                }
            }

            DisabledFeatureNotice {
                anchors.fill: parent

                visible: !Runtime.appFeatures.structure.enabled
                featureName: "Structure"
            }
        }

        readonly property Component notebook: Item {
            readonly property ActionManager toolbarActions: Runtime.appFeatures.notebook.enabled ? ActionHub.notebookOperations : null

            Loader {
                anchors.fill: parent

                active: Runtime.appFeatures.notebook.enabled

                sourceComponent: NotebookView { }
            }

            DisabledFeatureNotice {
                anchors.fill: parent

                visible: !Runtime.appFeatures.notebook.enabled
                featureName: "Notebook"
            }
        }

        readonly property BusyMessage busyMessage: BusyMessage {
            message: "Loading tab ..."

            function aboutToSwitchTab(from, to) {
                visible = true
            }

            function finishedTabSwitch(to) {
                visible = false
            }
        }

        readonly property Connections runtimeConnections: Connections {
            target: Runtime

            function onAboutToSwitchTab(from, to) {
                _private.busyMessage.aboutToSwitchTab(from, to)
            }

            function onFinishedTabSwitch(to) {
                _private.busyMessage.finishedTabSwitch(to)
            }
        }

        function saveLayoutDetails() {
            if(Scrite.document.readOnly || _editorSplit.width <= 0 || _mainSplit.height <= 0)
                return

            var userData = Scrite.document.userData
            userData["structureTab"] = {
                "version": 1,
                "screenplayEditorWidth": _col2.width/_editorSplit.width,
                "timelineViewHeight": _row2.height/_mainSplit.height
            }
            Scrite.document.userData = userData
        }

        function restoreLayoutDetails() {
            const structureTab = Scrite.document.userData["structureTab"]
            if(!structureTab || structureTab.version !== 1 || _editorSplit.width <= 0 || _mainSplit.height <= 0)
                return

            const editorWidth = structureTab.screenplayEditorWidth
            const timelineHeight = structureTab.timelineViewHeight
            if(!(editorWidth > 0 && editorWidth < 1) || !(timelineHeight > 0 && timelineHeight < 1))
                return

            _row2.SplitView.preferredHeight = _mainSplit.height * timelineHeight
            _col2.SplitView.preferredWidth = _editorSplit.width * editorWidth
        }
    }
}
