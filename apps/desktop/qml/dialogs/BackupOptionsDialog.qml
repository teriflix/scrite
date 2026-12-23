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

pragma Singleton

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../globals"
import "../helpers"
import "../controls"
import "./settingsdialog"

DialogLauncher {
    id: root

    parent: Scrite.window.contentItem

    function launch() { return doLaunch() }

    name: "BackupOptionsDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        width: Math.min(Scrite.window.width-80, 920)
        height: Math.min(Scrite.window.height-80, Math.max(requiredHeight, 560))

        title: "Backup Options"

        content: Item {
            implicitHeight: _page.implicitHeight

            BackupOptionsPage {
                id: _page

                anchors.fill: parent

                scrollBarWidth: _dialog.requiredHeight > _dialog.height ? 20 : 0
            }
        }
    }
}
