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
import "../../helpers"

Item {
    id: root

    required property int index
    required property var modelData
    required property int selectedCount
    required property BackupLibrary library

    Layout.fillWidth: true

    implicitHeight: _layout.height + 4

    RowLayout {
        id: _layout

        width: parent.width - 40
        x: 40

        spacing: 10

        SctCheckBox {
            id: _checkBox

            enabled: !root.modelData.isProtected
            checked: root.selectedCount >= 0 && root.library.isBackupSelected(root.modelData.filePath)

            tristate: true
            nextCheckState: () => checkState

            onClicked: root.library.setBackupSelected(root.modelData.filePath, !root.library.isBackupSelected(root.modelData.filePath))

            ToolTipPopup {
                container: _checkBox
                text: "This is the newest backup of the screenplay you are working on, so it is kept."
                visible: !_checkBox.enabled && _checkBox.hovered
            }
        }

        SctLabel {
            Layout.fillWidth: true

            elide: Text.ElideRight
            text: root.modelData.relativeTime + "  <font size=\"-2\">" + root.modelData.timestampAsString + "</font>"
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
        }

        SctLabel {
            text: Scrite.backupStrategy.sizeText(root.modelData.fileSize)
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
        }
    }
}
