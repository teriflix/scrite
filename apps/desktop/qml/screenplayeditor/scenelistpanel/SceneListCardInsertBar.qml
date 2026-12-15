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

import Scrite.App

import "../../globals"

Item {
    id: root

    property bool boxed: true
    property string mode: "Add" // Could be "Insert" too

    required property Action newSceneAction
    required property Action actBreakAction
    required property Action episodeBreakAction

    signal newSceneRequest()
    signal actBreakRequest()
    signal episodeBreakRequest()

    width: _buttons.width + 12
    height: _buttons.height + 8

    Rectangle {
        anchors.fill: parent

        color: Runtime.colors.primary.editor.background
        visible: root.boxed
        border.width: 1
        border.color: Color.translucent(Runtime.colors.primary.editor.text, 0.5)
    }

    Row {
        id: _buttons

        anchors.centerIn: parent

        spacing: root.boxed ? 6 : 12

        SceneListCardInsertButton {
            insertAction: root.newSceneAction
            label: root.mode + " Scene"
            onClicked: root.newSceneRequest()
        }

        SceneListCardInsertButton {
            insertAction: root.actBreakAction
            label: root.mode + " Act Break"
            onClicked: root.actBreakRequest()
        }

        SceneListCardInsertButton {
            insertAction: root.episodeBreakAction
            label: root.mode + " Episode Break"
            onClicked: root.episodeBreakRequest()
        }
    }
}
