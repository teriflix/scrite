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
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../helpers"
import "../controls"

FloatingDock {
    id: root

    x: adjustedX(Runtime.markupToolsSettings.contentX)
    y: adjustedY(Runtime.markupToolsSettings.contentY)
    width: _private.sizeFor(Runtime.markupToolsSettings.rows).width
    height: _private.sizeFor(Runtime.markupToolsSettings.rows).height
    visible: _private.dockVisibility

    title: Runtime.markupToolsSettings.rows === 0 ? "" : "Markup Tools"

    resizable: true
    freeResize: false
    minimumWidth: _private.toolbuttonSize.width
    minimumHeight: _private.toolbuttonSize.height + titleBarHeight

    function init() { }

    Component.onCompleted: {
        Qt.callLater( () => { _private.enableSaveCoordinates = true })
    }

    content: ActionManagerToolBar {
        enabled: !Scrite.document.readOnly && Runtime.allowAppUsage
        actionManager: ActionHub.markupTools
        columns: _private.columnsFor(Runtime.markupToolsSettings.rows)
    }

    onResizeRequest: (newWidth, newHeight) => {
        // Snap to whichever supported layout is closest to the requested size
        const candidates = [1, 2, 0]
        var best = candidates[0]
        var bestDistance = Number.MAX_VALUE
        for(var i=0; i<candidates.length; i++) {
            const size = _private.sizeFor(candidates[i])
            const distance = Math.abs(size.width - newWidth) + Math.abs(size.height - newHeight)
            if(distance < bestDistance) {
                best = candidates[i]
                bestDistance = distance
            }
        }
        Runtime.markupToolsSettings.rows = best
    }

    onXChanged: {
        Qt.callLater(_private.saveCoordinates)
    }

    onYChanged: {
        Qt.callLater(_private.saveCoordinates)
    }

    onCloseRequest: {
        Runtime.screenplayEditorSettings.markupToolsDockVisible = false
    }

    // Private Section
    QtObject {
        id: _private

        readonly property size toolbuttonSize: Runtime.estimateTypeSize("ToolButton { icon.source: \"qrc:/icons/content/blank.png\"; display: ToolButton.IconOnly }")

        readonly property real minimumDockWidth: Runtime.idealFontMetrics.averageCharacterWidth * 18 // so that the title is never clipped in row layouts

        // rows: 1 = single row, 2 = two rows, 0 = single column
        function columnsFor(rows) {
            const count = Math.max(ActionHub.markupTools.count, 1)
            return rows === 0 ? 1 : Math.ceil(count / rows)
        }

        function sizeFor(rows) {
            const count = Math.max(ActionHub.markupTools.count, 1)
            const cols = columnsFor(rows)
            const rowCount = Math.ceil(count / cols)
            // The title is hidden in the single-column layout, so there is nothing to clip
            const minWidth = rows === 0 ? toolbuttonSize.width : minimumDockWidth
            return Qt.size(Math.max(toolbuttonSize.width * cols, minWidth),
                           toolbuttonSize.height * rowCount + root.titleBarHeight)
        }

        property bool enableSaveCoordinates: false
        property bool dockVisibility: Runtime.screenplayEditorSettings.markupToolsDockVisible && Runtime.screenplayEditor

        function saveCoordinates() {
            if(enableSaveCoordinates) {
                Runtime.markupToolsSettings.contentX = Math.round(root.x)
                Runtime.markupToolsSettings.contentY = Math.round(root.y)
            }
        }

        onDockVisibilityChanged: {
            if(dockVisibility)
                root.open()
            else
                root.close()
        }
    }
}
