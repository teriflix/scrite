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
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../../globals"
import "../../controls"

Item {
    id: root

    required property int index
    required property int fileSize
    required property var metaData
    required property string filePath
    required property string relativeTime
    required property string timestampAsString

    readonly property ListView view: ListView.view

    width: view.ScrollBar.vertical.needed ? view.width - 20 : view.width
    height: _row.height + 10

    Row {
        id: _row

        width: parent.width - 20
        anchors.verticalCenter: parent.verticalCenter

        SctLabel {
            width: parent.width * 0.75
            anchors.top: parent.top

            text: root.relativeTime + "<br/><font size=\"-2\">" + root.timestampAsString + "</font>"
            padding: 5
            leftPadding: 12
            elide: Text.ElideRight
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
        }

        SctLabel {
            width: parent.width * 0.25
            anchors.top: parent.top

            text: _private.sceneCountText + "<br/><font size=\"-2\">" + Scrite.backupStrategy.sizeText(root.fileSize) + "</font>"
            padding: 5
            elide: Text.ElideRight
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
        }
    }

    MouseArea {
        anchors.fill: parent

        onClicked: root.view.currentIndex = root.index
    }

    QtObject {
        id: _private

        readonly property string sceneCountText: {
            if(!root.metaData.loaded)
                return "Loading metadata ..."
            return root.metaData.sceneCount + (root.metaData.sceneCount === 1 ? " Scene" : " Scenes")
        }
    }
}
