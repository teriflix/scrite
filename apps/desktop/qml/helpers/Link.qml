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
import QtQuick.Controls

import Scrite.App

import "../globals"
import "../controls"

SctLabel {
    id: root

    property alias containsMouse: _mouseArea.containsMouse

    property color hoverColor: Runtime.colors.hoveredLinkColor
    property color defaultColor: Runtime.colors.defaultLinkColor

    signal clicked()

    color: enabled ? (_mouseArea.containsMouse ? hoverColor : defaultColor) : Runtime.colors.primary.c100.text
    opacity: enabled ? 1.0 : 0.5

    font.pointSize: Runtime.idealFontMetrics.font.pointSize
    font.underline: true

    MouseArea {
        id: _mouseArea

        anchors.fill: parent

        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true

        onClicked: root.clicked()
    }
}
