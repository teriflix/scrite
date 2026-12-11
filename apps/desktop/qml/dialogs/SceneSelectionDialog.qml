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

pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../controls"
import "../helpers"

DialogLauncher {
    id: root

    function launch(initialIndexes, callback) {
        const dlg = doLaunch({ "initialIndexes": initialIndexes })
        if(dlg)
            dlg.selectionAccepted.connect(callback)
        return dlg
    }

    function resolve(indexes) {
        const screenplay = Scrite.document.screenplay
        const list = indexes && indexes.length > 0 ? indexes : screenplay.selectedElementIndexes()
        return list.filter((index) => {
                               const element = screenplay.elementAt(index)
                               return element !== null
                                       && element.elementType === ScreenplayElement.SceneElementType
                           })
    }

    function describe(indexes) {
        const screenplay = Scrite.document.screenplay
        const numbers = []
        for(let i=0; i<indexes.length; i++)
            numbers.push(screenplay.elementAt(indexes[i]).resolvedSceneNumber)

        if(numbers.length === 0)
            return "All scenes"

        const maxListed = 4
        const listed = numbers.slice(0, maxListed).join(", ")
        return numbers.length > maxListed
                ? "Scenes " + listed + " and " + (numbers.length - maxListed) + " more"
                : (numbers.length === 1 ? "Scene " : "Scenes ") + listed
    }

    name: "SceneSelectionDialog"
    singleInstanceOnly: true

    dialogComponent: SctDialog {
        id: _dialog

        required property var initialIndexes

        property var selection: {
            const ret = {}
            for(let i=0; i<initialIndexes.length; i++)
                ret[initialIndexes[i]] = true
            return ret
        }
        property int anchorIndex: -1

        readonly property var screenplay: Scrite.document.screenplay
        readonly property var selectedIndexes: Object.keys(selection).map(Number).sort((a, b) => a - b)
        readonly property int selectionCount: selectedIndexes.length

        signal selectionAccepted(var indexes)

        function isSceneAt(index) {
            const element = screenplay.elementAt(index)
            return element !== null && element.scene !== null
                    && contentInstance.filter(element.scene)
        }

        function select(index, extendRange) {
            const ret = Object.assign({}, selection)

            if(extendRange && anchorIndex >= 0) {
                const checked = ret[anchorIndex] === true
                const from = Math.min(anchorIndex, index)
                const to = Math.max(anchorIndex, index)
                for(let i=from; i<=to; i++) {
                    if(!isSceneAt(i))
                        continue
                    if(checked)
                        ret[i] = true
                    else
                        delete ret[i]
                }
            } else {
                if(ret[index] === true)
                    delete ret[index]
                else
                    ret[index] = true
                anchorIndex = index
            }

            selection = ret
        }

        function selectAll() {
            const ret = Object.assign({}, selection)
            for(let i=0; i<screenplay.elementCount; i++) {
                if(isSceneAt(i))
                    ret[i] = true
            }
            selection = ret
        }

        function clearSelection() {
            const ret = Object.assign({}, selection)
            for(let i=0; i<screenplay.elementCount; i++) {
                if(isSceneAt(i))
                    delete ret[i]
            }
            selection = ret
        }

        title: "Select Scenes"
        width: 640
        height: Math.min(Scrite.window.height*0.9, 600)

        content: Item {
            id: _content

            function filter(scene) {
                if(scene) {
                    if(scene.heading.enabled) {
                        var ret = true
                        if(ret && _locTypeFilter.items.length > 0)
                            ret &= _locTypeFilter.items.contains(scene.heading.locationType)
                        if(ret && _momentFilter.items.length > 0)
                            ret &= _momentFilter.items.contains(scene.heading.moment)
                        if(ret && _locFilter.items.length > 0)
                            ret &= _locFilter.items.contains(scene.heading.location)

                        return ret
                    }
                }

                return _locTypeFilter.items.length === 0 && _momentFilter.items.length === 0 && _locFilter.items.length === 0
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 10

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true

                        wrapMode: Text.WordWrap
                        text: "Click to check a scene. Shift+Click to check or uncheck a range of scenes."
                    }

                    SctButton {
                        text: "Select All"

                        onClicked: _dialog.selectAll()
                    }

                    SctButton {
                        text: "Unselect All"

                        onClicked: _dialog.clearSelection()
                    }
                }

                SctLabel {
                    Layout.fillWidth: true

                    wrapMode: Text.WordWrap
                    font.italic: true
                    font.pointSize: Runtime.minimumFontMetrics.font.pointSize

                    text: "Filter by: "
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.rightMargin: 20

                    spacing: 10

                    function split(string) {
                        string = string.trim()
                        if(string === "")
                            return []
                        var items = string.split(",")
                        for(var i=0; i<items.length; i++)
                            items[i] = items[i].trim().toUpperCase()
                        items.contains = function(string) {
                            for(var i=0; i<this.length; i++) {
                                if(string.indexOf(this[i]) >= 0)
                                    return true
                            }
                            return false
                        }

                        return items
                    }

                    SctTextField {
                        id: _locTypeFilter

                        Layout.preferredWidth: (parent.width - parent.spacing*2)*0.25

                        label: ""
                        placeholderText: "INT, EXT ..."

                        property var items: parent.split(text)
                        font.capitalization: Font.AllUppercase
                    }

                    SctTextField {
                        id: _locFilter

                        Layout.fillWidth: true

                        label: ""
                        placeholderText: Scrite.document.structure.allLocations()[0] + " ..."

                        property var items: parent.split(text)
                        font.capitalization: Font.AllUppercase
                    }

                    SctTextField {
                        id: _momentFilter

                        Layout.preferredWidth: (parent.width - parent.spacing*2)*0.25

                        label: ""
                        placeholderText: "DAY, NIGHT ..."

                        property var items: parent.split(text)
                        font.capitalization: Font.AllUppercase
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    color: Runtime.colors.primary.c50.background
                    border.width: 1
                    border.color: Runtime.colors.primary.c50.text

                    ListView {
                        id: _listView

                        Component.onCompleted: Qt.callLater(() => {
                                                                if(_dialog.selectionCount > 0)
                                                                    positionViewAtIndex(_dialog.selectedIndexes[0],
                                                                                        ListView.Beginning)
                                                            })

                        ScrollBar.vertical: SctScrollBar {
                            id: _scrollBar
                        }

                        FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

                        anchors.fill: parent
                        anchors.margins: 1

                        clip: true
                        model: _dialog.screenplay

                        boundsBehavior: ListView.StopAtBounds
                        boundsMovement: ListView.StopAtBounds

                        delegate: Item {
                            id: _delegate

                            required property int index
                            required property ScreenplayElement screenplayElement

                            readonly property bool isScene: screenplayElement.scene !== null
                                                            && _content.filter(screenplayElement.scene)

                            width: _listView.width - (_scrollBar.needed ? _scrollBar.width : 0)
                            height: isScene ? _checkBox.height : 0

                            SctCheckBox {
                                id: _checkBox

                                width: parent.width - 1

                                font.family: Scrite.document.formatting.defaultFont.family
                                font.pointSize: Runtime.idealFontMetrics.font.pointSize

                                visible: _delegate.isScene
                                checked: _dialog.selection[_delegate.index] === true
                                text: {
                                    const scene = _delegate.screenplayElement.scene
                                    if(scene && scene.heading.enabled)
                                        return "[" + _delegate.screenplayElement.resolvedSceneNumber + "] "
                                                + scene.heading.text
                                    return "NO SCENE HEADING"
                                }
                            }

                            MouseArea {
                                anchors.fill: parent

                                enabled: _delegate.isScene

                                onClicked: (mouse) => {
                                               _dialog.select(_delegate.index,
                                                              (mouse.modifiers & Qt.ShiftModifier) !== 0)
                                           }
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    spacing: 10

                    SctLabel {
                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true

                        text: _dialog.selectionCount === 0
                              ? "All Scenes Are Selected"
                              : _dialog.selectionCount + " Scene(s) Are Selected"
                    }

                    SctButton {
                        text: "Ok"

                        onClicked: _dialog.acceptAction.trigger()
                    }
                }
            }

            ActionHandler {
                action: _dialog.acceptAction

                onTriggered: () => {
                                 _dialog.selectionAccepted(_dialog.selectedIndexes)
                                 _dialog.close()
                             }
            }
        }
    }
}
