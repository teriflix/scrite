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

import "../../../../helpers"
import "../../../../globals"
import "../../../../controls"

/**
  A small control for switching, adding, duplicating and removing the text variations of a
  SceneElement. It works for any kind of SceneElement. Whoever uses it decides for which
  elements it is shown, and where.

  It never takes keyboard focus, except when a variation name is being typed. When that is done,
  it asks for focus to be given back to the text editor, by emitting focusEditorRequest().
  */

Item {
    id: root

    required property SceneElement sceneElement

    property bool readOnly: false

    // The chip makes its name narrower, to fit within this width. Zero means no limit.
    property real maximumWidth: 0

    // True while the menu is shown or a name is being typed. Both take focus away from the text
    // editor, so whoever uses this must keep showing it for the same element until this is false.
    readonly property bool busy: _menu.visible || _private.editMode !== ""

    signal focusEditorRequest()

    // Emitted just before this chip changes the variations of its element. Variations can also be
    // changed by others, but only this chip asks for the cursor to be placed at the start of the element.
    signal variationsAboutToChange()

    implicitWidth: _layout.implicitWidth + 2
    implicitHeight: _private.editMode !== "" ? _private.unit * 1.5 : _private.unit

    Rectangle {
        anchors.fill: parent

        color: Runtime.colors.primary.c50.background
        radius: 4
        border.width: 1
        border.color: Runtime.colors.primary.borderColor

        opacity: _hoverHandler.hovered || busy ? 1 : 0.5
    }

    HoverHandler {
        id: _hoverHandler
    }

    RowLayout {
        id: _layout

        anchors.centerIn: parent

        spacing: 0

        FlatToolButton {
            Layout.preferredWidth: _private.unit
            Layout.preferredHeight: _private.unit

            enabled: _private.canSwitch
            iconSource: Runtime.themedIcon("qrc:/icons/navigation/arrow_left.png")
            toolTipText: "Previous Variation"

            onClicked: (modifiers) => { _private.stepVariation(-1, modifiers & Qt.ControlModifier) }
        }

        Item {
            id: _nameArea

            Layout.preferredWidth: {
                const wantedWidth = _private.editMode !== "" ? 140 : Math.max(70, Math.min(200, _nameLabel.implicitWidth + 16))
                if(root.maximumWidth <= 0)
                    return wantedWidth

                return Math.max(0, Math.min(wantedWidth, root.maximumWidth - 2*_private.unit - 2))
            }
            Layout.preferredHeight: root.implicitHeight

            SctLabel {
                id: _nameLabel

                anchors.centerIn: parent

                width: parent.width - 8

                text: root.sceneElement ? root.sceneElement.variationName : ""
                elide: Text.ElideRight
                visible: _private.editMode === ""
                font.pointSize: _private.fontPointSize
                horizontalAlignment: Text.AlignHCenter
            }

            MouseArea {
                id: _nameMouseArea

                anchors.fill: parent

                enabled: _private.editMode === "" && root.sceneElement !== null
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                onClicked: _private.openMenu()

                ToolTipPopup {
                    container: _nameMouseArea
                    text: "Switch, add, rename or remove variations of this paragraph"
                    visible: _nameMouseArea.containsMouse && !_menu.visible
                }
            }

            SctTextField {
                id: _nameEditor

                anchors.fill: parent
                anchors.margins: 2

                // The field is only about one line tall, which leaves no room for the padding of the
                // Material text field. Without this, the text is placed above the field.
                topPadding: 0
                bottomPadding: 0
                verticalAlignment: Text.AlignVCenter

                // The chip has a border, so the field needs no underline.
                background: Item { }

                color: _private.editedNameIsUnusable ? _private.invalidColor : Material.foreground
                visible: _private.editMode !== ""
                placeholderText: text === "" ? "Variation name" : ""
                completionStrings: Scrite.document.structure.sceneElementVariationNames
                includeEmojiSymbols: false
                maximumLength: 16
                validator: RegularExpressionValidator {
                    regularExpression: /^[\p{L}\p{M}\p{N}_\- ]*$/u
                }
                font.pointSize: _private.fontPointSize
                horizontalAlignment: Text.AlignHCenter

                onVisibleChanged: () => {
                                      if(visible) {
                                          text = ""
                                          forceActiveFocus()
                                      }
                                  }

                onEditingComplete: () => { _private.commitEdit(text) }

                Keys.onEscapePressed: () => { _private.endEdit() }
            }
        }

        FlatToolButton {
            Layout.preferredWidth: _private.unit
            Layout.preferredHeight: _private.unit

            enabled: _private.canSwitch
            iconSource: Runtime.themedIcon("qrc:/icons/navigation/arrow_right.png")
            toolTipText: "Next Variation"

            onClicked: (modifiers) => { _private.stepVariation(1, modifiers & Qt.ControlModifier) }
        }
    }

    SctMenu {
        id: _menu

        // The menu must not take focus away from the text editor.
        focus: false

        // A menu cannot hide a submenu, so this one is added to the menu only when there is more
        // than one variation to change between.
        Instantiator {
            model: root.sceneElement !== null && root.sceneElement.variationCount > 1 ? 1 : 0

            delegate: SctMenu {
                title: "Change Variation"

                // Like the menu above, this must not take focus away from the text editor.
                focus: false
                enabled: _private.canEdit

                Repeater {
                    model: root.sceneElement ? root.sceneElement.variationNames : []

                    delegate: SctMenuItem {
                        required property string modelData

                        checkable: true
                        checked: root.sceneElement !== null && root.sceneElement.variationName === modelData
                        focusPolicy: Qt.NoFocus
                        text: modelData

                        onClicked: _private.apply(modelData)
                    }
                }
            }

            onObjectAdded: (index, object) => { _menu.insertMenu(0, object) }
            onObjectRemoved: (index, object) => { _menu.removeMenu(object) }
        }

        SctMenu {
            title: "Add Variation"

            // Like the menu above, this must not take focus away from the text editor.
            focus: false
            enabled: _private.canEdit

            SctMenuItem {
                focusPolicy: Qt.NoFocus
                text: "Custom ..."

                onClicked: _private.beginEdit("add")
            }

            // Items made by repeaters follow the items declared above them, in the order the repeaters
            // are declared in. Names that this paragraph already has are switched to, not added again.
            Repeater {
                model: _private.namesUsedElsewhere

                delegate: SctMenuItem {
                    required property string modelData

                    focusPolicy: Qt.NoFocus
                    text: modelData

                    onClicked: _private.apply(modelData)
                }
            }

            Repeater {
                model: 1

                delegate: MenuSeparator { }
            }

            Repeater {
                model: _private.languageNames

                delegate: SctMenuItem {
                    required property string modelData

                    focusPolicy: Qt.NoFocus
                    text: modelData

                    onClicked: _private.apply(modelData)
                }
            }
        }

        SctMenuItem {
            enabled: _private.canEdit
            focusPolicy: Qt.NoFocus
            text: "Duplicate Variation"

            onClicked: _private.duplicate()
        }

        SctMenuItem {
            enabled: _private.canRenameOrRemove
            focusPolicy: Qt.NoFocus
            text: "Rename Variation ..."

            onClicked: RenameDialogueVariationDialog.launch(root.sceneElement)
        }

        SctMenuItem {
            enabled: _private.canRenameOrRemove
            focusPolicy: Qt.NoFocus
            text: "Remove Variation"

            onClicked: _private.remove()
        }
    }

    // Whichever way the variation changes (arrows, menu, actions, undo), the language follows it.
    Connections {
        target: root.sceneElement
        enabled: root.sceneElement !== null && !root.readOnly

        function onVariationNameChanged() {
            _private.activateLanguageNamed(root.sceneElement.variationName)
        }
    }

    ActionHandler {
        action: ActionHub.editOptions.find("addVariation")
        enabled: _private.canEdit

        onTriggered: () => {
                         root.sceneElement.addVariation("")
                     }
    }

    ActionHandler {
        action: ActionHub.editOptions.find("cloneVariation")
        enabled: _private.canEdit

        onTriggered: () => {
                         _private.duplicate()
                     }
    }

    ActionHandler {
        action: ActionHub.editOptions.find("renameVariation")
        enabled: _private.canRenameOrRemove

        onTriggered: RenameDialogueVariationDialog.launch(root.sceneElement)
    }

    ActionHandler {
        action: ActionHub.editOptions.find("removeVariation")
        enabled: _private.canRenameOrRemove

        onTriggered: () => {
                         _private.remove()
                     }
    }

    QtObject {
        id: _private

        // "" when no name is being typed, and "add" for the name of a new variation.
        property string editMode: ""

        // The language that was active before a name started being typed.
        property int beforeLanguage: -1

        // A tad smaller than the scene editor's font, which looks bigger in sans-serif.
        readonly property real fontPointSize: Runtime.sceneEditorFontMetrics.font.pointSize * 0.8

        readonly property real unit: Math.round(Runtime.sceneEditorFontMetrics.lineSpacing)

        readonly property bool canEdit: root.sceneElement !== null && !root.readOnly
        readonly property bool canSwitch: canEdit && root.sceneElement.variationCount > 1

        // The first variation is the default one, which can never be renamed or removed.
        readonly property bool canRenameOrRemove: canEdit && root.sceneElement.variationNames.indexOf(root.sceneElement.variationName) > 0

        readonly property color invalidColor: Color.translucent("red", 0.9)

        readonly property int maxLanguageNames: 4

        // Names that other paragraphs have for their variations, but this one doesn't.
        readonly property var namesUsedElsewhere: {
            if(root.sceneElement === null)
                return []

            const ownNames = root.sceneElement.variationNames.map( (name) => name.toLowerCase() )
            const allNames = Scrite.document.structure.sceneElementVariationNames
            return allNames.filter( (name) => !ownNames.includes(name.toLowerCase()) )
        }

        // Names of up to four languages from the language menu, as a shorthand for variations by language.
        // Languages that offer the scripts used in the screenplay come first, others fill the space left.
        // English is left out, because the main text is assumed to be in English. So are names that
        // are already offered as variation names used elsewhere in the screenplay, or are variations of this paragraph.
        readonly property var languageNames: {
            const structure = Scrite.document.structure
            const supportedLanguages = Runtime.language.supported
            const ownNames = root.sceneElement ? root.sceneElement.variationNames : []
            const skipNames = structure.sceneElementVariationNames.concat(ownNames).map( (name) => name.toLowerCase() )
            skipNames.push("english")

            const ret = []
            const include = (name) => {
                if(ret.length < maxLanguageNames && !skipNames.includes(name.toLowerCase())) {
                    skipNames.push(name.toLowerCase())
                    ret.push(name)
                }
            }

            for(const language of structure.sceneElementLanguages)
                include(language.name)

            for(let i=0; i<supportedLanguages.count; i++)
                include(supportedLanguages.languageAt(i).name)

            return ret
        }

        readonly property bool editedNameIsUnusable: {
            const typedName = _nameEditor.text.trim()
            if(typedName === "" || root.sceneElement === null)
                return false

            return !root.sceneElement.isVariationNameAvailable(typedName)
        }

        // Variations change after the menu has closed. Changing them while the menu is open
        // changes the menu itself, and the text editor takes the cursor back only once the menu is gone.
        function changeLater(callback) {
            Runtime.execLater(root, Runtime.stdAnimationDuration, () => {
                                  root.variationsAboutToChange()
                                  callback()
                              })
        }

        function apply(name) {
            changeLater( () => {
                if(root.sceneElement.isVariationNameAvailable(name)) {
                    root.sceneElement.addVariation(name)
                } else {
                    root.sceneElement.variationName = name
                }
            } )
        }

        // If the name of the active variation is that of a language in the language menu, that language
        // is made the active one, so that its text can be typed right away. Default is in English.
        function activateLanguageNamed(name) {
            if(name === Scrite.dialogueVariations.defaultVariation) {
                Runtime.language.setActiveCode(QtLocale.English)
                return
            }

            const supportedLanguages = Runtime.language.supported
            for(let i=0; i<supportedLanguages.count; i++) {
                const language = supportedLanguages.languageAt(i)
                if(language.name.toLowerCase() === name.trim().toLowerCase()) {
                    Runtime.language.setActiveCode(language.code)
                    return
                }
            }
        }

        function duplicate() {
            changeLater( () => {
                root.sceneElement.duplicateVariation("")
            } )
        }

        function remove() {
            changeLater( () => {
                root.sceneElement.removeVariation(root.sceneElement.variationName)
            } )
        }

        // Steps to the next (direction > 0) or previous (direction < 0) variation of this element,
        // cycling like the arrows always do. With Ctrl held, every element of the screenplay that
        // has that variation switches to it.
        function stepVariation(direction, ctrlHeld) {
            const names = root.sceneElement.variationNames
            const nextIndex = (names.indexOf(root.sceneElement.variationName) + direction + names.length)
                              % names.length

            if(ctrlHeld)
                Scrite.document.structure.switchSceneElementVariation(names[nextIndex])
            else if(direction < 0)
                root.sceneElement.previousVariation()
            else
                root.sceneElement.nextVariation()
        }

        function openMenu() {
            if(root.sceneElement !== null)
                _menu.popup(root, 0, root.height)
        }

        function beginEdit(mode) {
            if(!canEdit)
                return

            // Variation names are typed in English only.
            beforeLanguage = Runtime.language.activeCode
            Runtime.language.setActiveCode(QtLocale.English)

            editMode = mode
        }

        function commitEdit(typedName) {
            if(editMode === "")
                return

            const name = typedName.trim()
            if(name === "") {
                endEdit()
                return
            }

            if(editedNameIsUnusable)
                return

            root.sceneElement.addVariation(name)

            endEdit()
        }

        function endEdit() {
            // Focus goes back to the text editor before editMode is cleared, so that
            // whoever uses this never sees the text editor lose focus without busy being true.
            root.focusEditorRequest()
            editMode = ""

            if(beforeLanguage > 0)
                Runtime.language.setActiveCode(beforeLanguage)

            beforeLanguage = -1
        }
    }
}
