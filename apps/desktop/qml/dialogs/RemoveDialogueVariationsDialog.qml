/****************************************************************************
**
** Copyright (C) 2026 Prashanth N Udupa
** Author: Prashanth N Udupa (prashanth@scrite.io,
**                            prashanth.udupa@gmail.com)
**
** This code is distributed under GPL v3. Complete text of the license
** can be found here: https://www.gnu.org/licenses/gpl-3.0.txt
**
** This file is provided AS IS with NO WARRANTY OF ANY KIND, INCLUDING THE
** WARRANTY OF DESIGN, MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE.
**
****************************************************************************/

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../controls"
import "../helpers"

DialogLauncher {
    id: root

    function launch(sceneIndexes) {
        return doLaunch({ "initialSceneIndexes": sceneIndexes ? sceneIndexes : [] })
    }

    name: "RemoveDialogueVariationsDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        readonly property ErrorReport errorReport: Scrite.dialogueVariations.errorReport

        property var initialSceneIndexes: []

        property var sceneIndexes: []

        readonly property string scenesText: SceneSelectionDialog.describe(sceneIndexes)

        readonly property var variationNames: Scrite.document.structure.sceneElementVariationNames.filter(
                                                  (name) => name.toLowerCase() !== Scrite.dialogueVariations.defaultVariation.toLowerCase())

        readonly property bool canApply: contentInstance !== null
                                         && contentInstance.variationName !== ""
                                         && !contentInstance.acceptingNewText

        function apply() {
            const removed = Scrite.dialogueVariations.removeDialogueVariations(
                                _dialog.contentInstance.variationName, _dialog.sceneIndexes,
                                _dialog.contentInstance.chosenNames)
            if(removed <= 0)
                MessageBox.information("Remove Dialogue Variations",
                                        _dialog.errorReport.errorMessage)
        }

        title: "Remove Dialogue Variations"
        width: 560
        height: 340

        content: Item {
            readonly property alias variationName: _variationComboBox.currentText
            readonly property alias chosenNames: _charactersInput.chosenNames
            readonly property alias charactersText: _charactersInput.description
            readonly property alias acceptingNewText: _charactersInput.acceptingNewText

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "Variation:"
                    }

                    SctComboBox {
                        id: _variationComboBox

                        Layout.fillWidth: true

                        model: _dialog.variationNames
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "Scenes:"
                    }

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true

                        elide: Text.ElideRight
                        text: _dialog.scenesText
                    }

                    FlatToolButton {
                        Layout.alignment: Qt.AlignVCenter

                        iconSource: Runtime.themedIcon("qrc:/icons/action/edit.png")
                        toolTipText: "Change the scene selection."

                        onClicked: SceneSelectionDialog.launch(
                                       _dialog.sceneIndexes,
                                       (indexes) => { _dialog.sceneIndexes = indexes })
                    }

                    FlatToolButton {
                        Layout.alignment: Qt.AlignVCenter

                        visible: _dialog.sceneIndexes.length > 0
                        iconSource: Runtime.themedIcon("qrc:/icons/action/close.png")
                        toolTipText: "Clear the scene selection, to include all scenes."

                        onClicked: _dialog.sceneIndexes = []
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredWidth: 90

                        topPadding: 5
                        text: "Characters:"
                    }

                    DialogueCharactersInput {
                        id: _charactersInput

                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignTop
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }

        bottomBar: Item {
            height: _buttonsLayout.height + 20

            RowLayout {
                id: _buttonsLayout

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 20
                anchors.verticalCenter: parent.verticalCenter

                spacing: 10

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                SctButton {
                    text: "Remove"
                    enabled: _dialog.canApply

                    onClicked: _dialog.apply()

                    ActionHandler {
                        action: _dialog.acceptAction
                        enabled: _dialog.canApply

                        onTriggered: _dialog.apply()
                    }
                }
            }
        }

        Connections {
            target: Scrite.dialogueVariations

            function onDialogueVariationsRemoved(variationName, removed, firstSceneIndex) {
                MessageBox.information("Remove Dialogue Variations",
                                       "Removed the variation <b>" + variationName + "</b> from "
                                       + removed + " paragraph(s).<br><br>"
                                       + "Scenes: " + _dialog.scenesText + "<br>"
                                       + "Characters: " + _dialog.contentInstance.charactersText,
                                       () => {
                                           if(firstSceneIndex >= 0) {
                                               Runtime.screenplayAdapter.currentIndex = firstSceneIndex
                                               ActionHub.triggerLater(ActionHub.editOptions.find("editSceneContent"))
                                           }
                                           _dialog.close()
                                       })
            }
        }

        onAboutToShow: {
            _dialog.errorReport.clear()
            _dialog.sceneIndexes = SceneSelectionDialog.resolve(_dialog.initialSceneIndexes)
        }
    }
}
