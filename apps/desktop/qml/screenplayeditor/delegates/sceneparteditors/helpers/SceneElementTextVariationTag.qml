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

import Scrite.App

import "../../../../globals"
import "../../../../controls"

/**
  A light weight, flat label that shows the name of the active text variation of a SceneElement
  that has more than one variation. It has no controls, and looks like it cannot be clicked on.
  Clicking on it only emits clicked(), so that whoever uses it can move the cursor to the element,
  where SceneElementTextVariationChip takes over.
  */

Rectangle {
    id: root

    required property SceneElement sceneElement

    // The tag makes its name narrower, to fit within this width. Zero means no limit.
    property real maximumWidth: 0

    signal clicked()

    implicitWidth: Math.min(_layout.implicitWidth + 12, maximumWidth > 0 ? maximumWidth : Number.MAX_VALUE)
    implicitHeight: Math.round(Runtime.sceneEditorFontMetrics.lineSpacing)

    color: Runtime.colors.primary.c10.background
    radius: 4
    opacity: 0.5

    RowLayout {
        id: _layout

        anchors.centerIn: parent

        width: parent.width - 12

        spacing: 4

        Image {
            Layout.preferredWidth: _label.implicitHeight * 0.8
            Layout.preferredHeight: _label.implicitHeight * 0.8

            source: Runtime.themedIcon("qrc:/icons/editor/variations.png")
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
        }

        SctLabel {
            id: _label

            Layout.fillWidth: true

            text: root.sceneElement ? root.sceneElement.variationName : ""
            elide: Text.ElideRight
            font.pointSize: Runtime.sceneEditorFontMetrics.font.pointSize * 0.8
            horizontalAlignment: Text.AlignLeft
        }
    }

    MouseArea {
        anchors.fill: parent

        onClicked: root.clicked()
    }
}
