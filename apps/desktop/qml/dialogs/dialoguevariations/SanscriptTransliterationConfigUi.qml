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

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../../controls"

RowLayout {
    id: root

    property var variation: null

    spacing: 10

    SctLabel {
        Layout.alignment: Qt.AlignVCenter

        text: "Language to transliterate into:"
    }

    SctComboBox {
        id: _languageComboBox

        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter

        model: root.variation ? root.variation.transliteratableLanguages : []
        textRole: "name"
        valueRole: "code"

        onCurrentIndexChanged: {
            const item = currentIndex >= 0 && model ? model[currentIndex] : null
            const languageCode = item ? item.code : -1
            if(root.variation && typeof languageCode === "number")
                root.variation.languageCode = languageCode
        }

        Component.onCompleted: {
            if(root.variation && root.variation.languageCode >= 0)
                currentIndex = indexOfValue(root.variation.languageCode)
        }
    }
}
