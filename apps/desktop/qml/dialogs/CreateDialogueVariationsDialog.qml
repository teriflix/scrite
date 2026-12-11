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

    /**
      Launches the dialog that creates a dialogue variation on every dialogue that has another
      variation, or updates the text of it if it exists already. The text of the new variation
      comes from the variation interface the user picks.
      */
    function launch(sceneIndexes) {
        return doLaunch({ "initialSceneIndexes": sceneIndexes ? sceneIndexes : [] })
    }

    name: "CreateDialogueVariationsDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        readonly property ProgressReport progressReport: Scrite.dialogueVariations.progressReport
        readonly property ErrorReport errorReport: Scrite.dialogueVariations.errorReport

        property string variationName: ""
        property string sourceVariationName: ""
        property var variationInterface: null
        property bool updated: false

        property var initialSceneIndexes: []

        property var sceneIndexes: []

        readonly property string scenesText: SceneSelectionDialog.describe(sceneIndexes)

        readonly property var variationNames: {
            const defaultVariation = Scrite.dialogueVariations.defaultVariation
            const ret = [defaultVariation]
            const names = Scrite.document.structure.sceneElementVariationNames
            for(let i=0; i<names.length; i++)
                if(names[i].toLowerCase() !== defaultVariation.toLowerCase() && ret.indexOf(names[i]) < 0)
                    ret.push(names[i])
            return ret
        }

        readonly property bool updatesExisting: variationName.toLowerCase() === Scrite.dialogueVariations.defaultVariation.toLowerCase()
                                                || Scrite.document.structure.sceneElementVariationNames.some(
                                                    (name) => name.toLowerCase() === variationName.toLowerCase())

        readonly property bool canApply: variationInterface !== null
                                         && contentInstance !== null
                                         && !contentInstance.acceptingNewText
                                         && (progressReport.status === ProgressReport.NotStarted
                                             || progressReport.status === ProgressReport.Finished)

        function apply() {
            const variations = Scrite.dialogueVariations

            _dialog.updated = _dialog.updatesExisting

            const applied = variations.createDialogueVariations(
                    _dialog.variationName, _dialog.sourceVariationName, _dialog.sceneIndexes,
                    _dialog.contentInstance.chosenNames, _dialog.variationInterface)
            if(applied <= 0) {
                MessageBox.information("Create Dialogue Variations",
                                       _dialog.errorReport.errorMessage)
                return
            }

            const progressReport = variations.progressReport
            if(progressReport.status !== ProgressReport.Finished) {
                WaitDialog.launch("Creating dialogue variations ...", progressReport, null,
                                  () => variations.abort())
            }
        }

        title: "Create Dialogue Variations"
        width: Math.min(Scrite.window.width*0.9, 700)
        height: Math.min(Scrite.window.height*0.9, Math.max(560, Scrite.window.height*0.8), requiredHeight)

        content: Flickable {
            id: _flickable

            readonly property alias chosenNames: _charactersInput.chosenNames
            readonly property alias charactersText: _charactersInput.description
            readonly property alias acceptingNewText: _charactersInput.acceptingNewText

            clip: true
            contentWidth: width
            contentHeight: _contentLayout.height + 40
            implicitHeight: contentHeight

            FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

            ScrollBar.vertical: SctScrollBar {
                id: _vscrollBar
            }

            ColumnLayout {
                id: _contentLayout

                Component.onCompleted: Qt.callLater(_variationNameField.forceActiveFocus)

                x: 20
                y: 20
                width: _flickable.width - 40 - (_vscrollBar.needed ? _vscrollBar.width : 0)

                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "Name:"
                    }

                    SctTextField {
                        id: _variationNameField

                        Layout.fillWidth: true

                        placeholderText: text === "" ? "Variation name" : ""
                        completionStrings: _dialog.variationNames
                        validator: RegularExpressionValidator {
                            regularExpression: /^[\p{L}\p{M}\p{N}_\- ]*$/u
                        }

                        onTextChanged: _dialog.variationName = text.trim()
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    visible: _dialog.variationNames.length > 1
                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "Source:"
                    }

                    SctComboBox {
                        id: _sourceVariationComboBox

                        Layout.fillWidth: true

                        model: _dialog.variationNames

                        onCurrentIndexChanged: {
                            if(currentIndex >= 0)
                                _dialog.sourceVariationName = currentText
                        }

                        Component.onCompleted: {
                            currentIndex = Math.max(0, find(Scrite.dialogueVariations.defaultVariation))
                            _dialog.sourceVariationName = currentText
                        }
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

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "Value:"
                    }

                    SctComboBox {
                        id: _variationInterfaceComboBox

                        Layout.fillWidth: true

                        model: Scrite.dialogueVariations.variationInterfaces

                        displayText: _dialog.variationInterface
                                     ? _dialog.variationInterface.title : ""

                        delegate: ItemDelegate {
                            required property int index
                            required property var modelData

                            width: _variationInterfaceComboBox.width
                            text: modelData.title
                            highlighted: _variationInterfaceComboBox.highlightedIndex === index
                        }

                        onCurrentIndexChanged: {
                            if(model && currentIndex >= 0) {
                                _dialog.variationInterface = model.objectAt(currentIndex)
                                Scrite.dialogueVariations.prepare(
                                            _dialog.variationInterface)
                            } else {
                                _dialog.variationInterface = null
                            }
                        }

                        Component.onCompleted: {
                            currentIndex = 0
                            if(model && model.objectCount > 0) {
                                _dialog.variationInterface = model.objectAt(currentIndex)
                                Scrite.dialogueVariations.prepare(
                                            _dialog.variationInterface)
                            }
                        }
                    }

                    FlatToolButton {
                        Layout.alignment: Qt.AlignVCenter

                        visible: _dialog.variationInterface !== null
                                 && _dialog.variationInterface.configUi !== ""
                                 && _dialog.variationInterface.configUiMode
                                            === DialogueVariations.DialogConfigUi
                        iconSource: Runtime.themedIcon(
                                        "qrc:/icons/action/settings_applications.png")
                        toolTipText: "Configure " + (_dialog.variationInterface !== null
                                                     ? _dialog.variationInterface.title : "")

                        onClicked: _configDialog.open()
                    }
                }

                SctGroupBox {
                    Layout.fillWidth: true
                    Layout.leftMargin: 100

                    visible: _dialog.variationInterface !== null
                             && _dialog.variationInterface.configUi !== ""
                             && _dialog.variationInterface.configUiMode
                                        === DialogueVariations.EmbeddedConfigUi
                    title: "Configure " + (_dialog.variationInterface !== null
                                           ? _dialog.variationInterface.title : "")

                    Loader {
                        id: _embeddedInterfaceConfig

                        width: parent.width

                        source: {
                            const variation = _dialog.variationInterface
                            return variation !== null
                                   && variation.configUiMode
                                              === DialogueVariations.EmbeddedConfigUi
                                   && variation.configUi !== "" ? variation.configUi : ""
                        }

                        onLoaded: {
                            const variation = _dialog.variationInterface
                            if(item && variation)
                                item.variation = variation
                        }
                    }
                }

                SctLabel {
                    Layout.fillWidth: true
                    Layout.topMargin: 10

                    visible: _dialog.variationInterface !== null
                    wrapMode: Text.WordWrap
                    text: {
                        const variationInterface = _dialog.variationInterface
                        if(variationInterface === null)
                            return ""

                        const source = _dialog.sourceVariationName
                        return _dialog.updatesExisting
                                ? "The existing text of the " + _dialog.variationName
                                  + " variation is replaced with text generated from the " + source
                                  + " variation, using " + variationInterface.title + "."
                                : variationName === ""
                                      ? "A new variation is created on every dialogue that has the "
                                            + source + " variation, with text generated from its "
                                            + "text, using " + variationInterface.title + "."
                                      : "A variation called " + _dialog.variationName
                                            + " is created on every dialogue that has the " + source
                                            + " variation, with text generated from its text, using "
                                            + variationInterface.title + "."
                    }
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
                    text: _dialog.updatesExisting ? "Update" : "Create"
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

            function onDialogueVariationsCreated(variationName, created, failed, cancelled, firstSceneIndex) {
                const lines = [(_dialog.updated ? "Updated the text of the variation "
                                                : "Created the variation ")
                               + "<b>" + variationName + "</b> in " + created + " dialogue(s)."]
                if(failed > 0)
                    lines.push(failed + " could not be generated.")
                if(cancelled > 0)
                    lines.push(cancelled + " were cancelled.")
                lines.push("", "Source: " + _dialog.sourceVariationName,
                           "Scenes: " + _dialog.scenesText,
                           "Characters: " + _dialog.contentInstance.charactersText)

                MessageBox.information("Create Dialogue Variations", lines.join("<br>"),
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

        SctDialog {
            id: _configDialog

            title: _dialog.variationInterface !== null
                   ? "Configure " + _dialog.variationInterface.title : ""
            width: 560
            height: Math.min(Scrite.window.height * 0.8, Math.max(260, requiredHeight + 20))

            content: Item {
                Loader {
                    id: _configLoader

                    x: 20
                    y: 20
                    width: parent.width - 40

                    source: {
                        const variation = _dialog.variationInterface
                        return variation !== null && variation.configUi !== "" ? variation.configUi : ""
                    }

                    onLoaded: {
                        const variation = _dialog.variationInterface
                        if(item && variation)
                            item.variation = variation
                    }
                }
            }
        }
    }
}
