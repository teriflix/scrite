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
import "../../helpers"

Item {
    id: root

    property string label: ""

    property Action insertAction: null

    signal clicked()

    width: 22
    height: 22

    Image {
        anchors.fill: parent
        anchors.margins: 3

        source: Runtime.themedIcon(root.insertAction.icon.source)
    }

    MouseArea {
        id: _mouseArea

        anchors.fill: parent

        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()
    }

    ToolTipPopup {
        container: root
        text: root.label
        visible: _mouseArea.containsMouse
    }
}
