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

pragma ComponentBehavior: Bound

import QtQuick

import Scrite.App

import "../globals"
import "../controls"

/**
  Lets the user choose the characters whose dialogues an operation is limited to. When none are
  chosen, the operation is not limited by character.
  */
TextListInput {
    id: root

    property var chosenNames: []

    readonly property string description: chosenNames.length > 0 ? chosenNames.join(", ") : "All characters"

    // The name of the character that matches text, ignoring case, or an empty string.
    function availableName(text) {
        const lower = text.trim().toLowerCase()
        const found = Scrite.document.structure.characterNames.find(name => name.toLowerCase() === lower)
        return found ? found : ""
    }

    function setChosen(name, chosen) {
        let names = chosenNames.filter(n => n !== name)
        if(chosen)
            names.push(name)
        chosenNames = names
    }

    font.capitalization: Font.AllUppercase

    // Whoever uses this puts a label of their own next to it.
    labelIconVisible: false
    label.visible: false

    addTextButtonTooltip: "Click here to choose a character whose dialogues are included."
    completionStrings: Scrite.document.structure.characterNames
    labelIconSource: Runtime.themedIcon("qrc:/icons/content/persons_add.png")
    labelText: "Characters"
    textList: chosenNames

    SctLabel {
        topPadding: 5
        bottomPadding: 5

        visible: root.chosenNames.length === 0
        opacity: 0.7
        text: "(all characters)"
    }

    onTextCloseRequest: (text, source) => setChosen(text, false)
    onConfigureTextRequest: (text, tag) => { tag.closable = true }
    onNewTextRequest: (text) => {
                          const name = availableName(text)
                          if(name !== "")
                              setChosen(name, true)
                      }
}
