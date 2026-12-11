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

DialogLauncher {
    id: root

    function launch(sceneElement) {
        if(!sceneElement) {
            Gui.log("RenameDialogueVariationDialog: No scene element to rename the variation of.")
            return null
        }

        return doLaunch({ "sceneElement": sceneElement })
    }

    name: "RenameDialogueVariationDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        required property SceneElement sceneElement

        readonly property string variationName: sceneElement !== null ? sceneElement.variationName : ""

        width: 680
        height: 280

        title: "Rename Variation: " + variationName

        content: Item {
            Component.onCompleted: Qt.callLater(_newName.forceActiveFocus)

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 20

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.preferredWidth: 90

                        text: "New Name:"
                    }

                    SctTextField {
                        id: _newName

                        Layout.fillWidth: true

                        placeholderText: text === "" ? "Variation name" : ""
                        maximumLength: 16
                        includeEmojiSymbols: false
                        validator: RegularExpressionValidator {
                            regularExpression: /^[\p{L}\p{M}\p{N}_\- ]*$/u
                        }
                        completionStrings: {
                            const names = Scrite.document.structure.sceneElementVariationNames
                            return names.filter(
                                        name => name.toLowerCase()
                                                     !== _dialog.variationName.toLowerCase())
                        }

                        onTextChanged: {
                            if(text.includes("\n"))
                                text = text.replace("\n", "")
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctCheckBox {
                        id: _chkEverywhere

                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignVCenter

                        text: "Rename the variation everywhere in the screenplay"
                    }

                    SctButton {
                        Layout.alignment: Qt.AlignVCenter

                        text: "Rename"
                        enabled: _dialog.acceptAction.enabled

                        onClicked: _dialog.acceptAction.trigger()
                    }
                }
            }

            ActionHandler {
                action: _dialog.acceptAction

                enabled: {
                    const sceneElement = _dialog.sceneElement
                    const newName = _newName.text.trim()
                    if(sceneElement === null || newName === ""
                       || newName.toLowerCase() === Scrite.dialogueVariations.defaultVariation.toLowerCase()
                       || newName === sceneElement.variationName)
                        return false
                    if(newName.toLowerCase() === sceneElement.variationName.toLowerCase())
                        return !_chkEverywhere.checked
                    return _chkEverywhere.checked
                            ? true : sceneElement.isVariationNameAvailable(newName)
                }

                onTriggered: {
                    const sceneElement = _dialog.sceneElement
                    const newName = _newName.text.trim()
                    if(_chkEverywhere.checked) {
                        const renamed = Scrite.dialogueVariations.renameDialogueVariations(
                                    sceneElement.variationName, newName)
                        if(renamed === 0) {
                            MessageBox.information(
                                        "Rename Failed",
                                        Scrite.dialogueVariations.errorReport.errorMessage)
                            return
                        }
                    } else {
                        sceneElement.renameVariation(sceneElement.variationName, newName)
                    }
                    _dialog.close()
                }
            }
        }
    }
}
