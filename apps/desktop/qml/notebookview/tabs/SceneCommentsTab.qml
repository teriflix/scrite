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
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../../globals"
import "../../helpers"
import "../../controls"
import ".."

Item {
    id: root

    required property real maxTextAreaSize
    required property real minTextAreaSize

    required property Scene scene

    EventFilter.events: [EventFilter.Wheel]
    EventFilter.onFilter: (object,event,result) => {
                              EventFilter.forwardEventTo(_textArea)
                              result.filter = true
                              result.accepted = true
                          }

    Rectangle {
        anchors.centerIn: parent

        width: parent.width >= root.maxTextAreaSize+20 ? root.maxTextAreaSize : parent.width-20
        height: parent.height - 20

        color: Runtime.colors.tintTx(root.scene.color, Runtime.colors.sceneHeadingTint)
        border.width: 1
        border.color: Runtime.colors.primary.borderColor

        FlickableTextArea {
            id: _textArea

            ScrollBar.vertical: _scrollBar

            anchors.fill: parent
            anchors.margins: 5

            adjustTextWidthBasedOnScrollBar: false
            font.pointSize: Runtime.notebookFontPointSize
            placeholderText: "Scene Comments"
            readOnly: Scrite.document.readOnly
            text: root.scene.comments
            undoRedoEnabled: true
            background: null

            onTextEdited: root.scene.comments = text
        }
    }

    SctScrollBar {
        id: _scrollBar

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        orientation: Qt.Vertical
        flickable: _textArea
    }

    ActionHandler {
        action: ActionHub.sceneListPanelOptions.find("editSceneSynopsis")

        enabled: root.visible && !Scrite.document.readOnly

        onTriggered: () => {
                         _textArea.textArea.forceActiveFocus()
                     }
    }
}
