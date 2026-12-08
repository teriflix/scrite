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

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Controls.Material

import Scrite.App

import "../globals"

ToolBar {
    id: root

    required property ActionManager actionManager

    property int columns: -1 // -1 lays out all tool buttons in a single row
    property int display: ToolButton.IconOnly
    property bool flat: true

    Material.background: "transparent"

    implicitWidth: _layout.width
    implicitHeight: _layout.height

    focusPolicy: Qt.NoFocus

    GridLayout {
        id: _layout

        columns: root.columns
        rowSpacing: 0
        columnSpacing: 0

        Repeater {
            model: root.actionManager.visibleActions

            delegate: ActionToolButton {
                id: _delegate
                required property int index
                required property var modelData

                property var qmlAction: modelData

                flat: root.flat
                action: qmlAction
            }
        }
    }
}
