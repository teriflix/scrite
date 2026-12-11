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

import "../globals"
import "../controls"
import "../helpers"
import "../dialogs"
import "../structureview"

SctMenu {
    id: root

    required property SceneGroup sceneGroup

    property ScreenplayElement element

    uri: "Scrite.App.ScreenplayEditor.SceneContextMenu"
    context: ScreenplayElementsContext {
        element: root.element
        sceneGroup: root.sceneGroup
    }

    SctMenuItem {
        enabled: root.sceneGroup.sceneCount === 1 && root.element && root.element.scene

        action: Action {
            text: "Scene Heading"
            checkable: true
            checked: root.element && root.element.scene && root.element.scene.heading.enabled
        }

        onTriggered: root.element.scene.heading.enabled = action.checked
    }

    SctMenu {
        enabled: root.sceneGroup.sceneCount === 1

        title: "Page Breaks"

        SctMenuItem {
            action: Action {
                text: "Before"
                checkable: true
                checked: root.element && root.element.pageBreakBefore
            }

            onTriggered: root.element.pageBreakBefore = action.checked
        }

        SctMenuItem {
            action: Action {
                text: "After"
                checkable: true
                checked: root.element && root.element.pageBreakAfter
            }

            onTriggered: root.element.pageBreakAfter = action.checked
        }
    }

    ColorMenu {
        title: "Color"
        enabled: !Scrite.document.readOnly && root.element

        onMenuItemClicked: (color) => {
            const sceneCount = root.sceneGroup.sceneCount
            for(var i=0; i<sceneCount; i++)
                root.sceneGroup.sceneAt(i).color = color
            root.close()
        }
    }

    MarkSceneAsMenu {
        title: "Mark Scene As"
        scene: root.element ? root.element.scene : null
        enabled: !Scrite.document.readOnly && !_omitIncludeMenuItem.omitted

        onTriggered: {
            const sceneCount = root.sceneGroup.sceneCount
            for(var i=0; i<sceneCount; i++)
                root.sceneGroup.sceneAt(i).type = scene.type
            root.close()
        }
    }

    SctMenuItem {
        text: "Make Sequence\t" + ActionHub.sceneListPanelOptions.find("makeSequence").shortcut

        enabled: !Scrite.document.readOnly && root.sceneGroup.canBeStacked

        onTriggered: {
            if(!root.sceneGroup.stack()) {
                MessageBox.information("Make Sequence Error",
                                       "Couldn't stack these scenes to make a sequence. Please try doing this on the Structure Tab.")
            }
        }
    }

    SctMenuItem {
        text: "Break Sequence\t" + ActionHub.sceneListPanelOptions.find("breakSequence").shortcut

        enabled: !Scrite.document.readOnly && root.sceneGroup.canBeUnstacked

        onTriggered: {
            if(!root.sceneGroup.unstack()) {
                MessageBox.information("Break Sequence Error",
                                       "Couldn't unstack these scenes to make a sequence. Please try doing this on the Structure Tab.")
            }
        }
    }

    StructureGroupsMenu {
        sceneGroup: root.sceneGroup
        enabled: !Scrite.document.readOnly
    }

    SctMenuItem {
        text: "Keywords\t" + ActionHub.sceneListPanelOptions.find("keywords").shortcut
        enabled: !Scrite.document.readOnly

        onClicked: SceneGroupKeywordsDialog.launch(root.sceneGroup)
    }

    SctMenu {
        id: _variationsMenu

        readonly property var createAction: ActionHub.editOptions.find("createDialogueVariations")
        readonly property var removeAction: ActionHub.editOptions.find("removeDialogueVariations")

        function sceneIndexes() {
            const screenplay = Scrite.document.screenplay
            const indexes = screenplay.hasSelectedElements ? screenplay.selectedElementIndexes()
                                                           : [screenplay.indexOfElement(root.element)]
            return indexes.filter((index) => !screenplay.elementAt(index).omitted)
        }

        title: "Dialogue Variations"

        SctMenuItem {
            text: "Create\t" + _variationsMenu.createAction.shortcut
            enabled: _variationsMenu.createAction.enabled

            onClicked: CreateDialogueVariationsDialog.launch(_variationsMenu.sceneIndexes())
        }

        SctMenuItem {
            text: "Remove\t" + _variationsMenu.removeAction.shortcut
            enabled: _variationsMenu.removeAction.enabled

            onClicked: RemoveDialogueVariationsDialog.launch(_variationsMenu.sceneIndexes())
        }
    }

    SctMenu {
        title: "Reports"

        width: 250

        Repeater {
            model: Runtime.sceneReports.reports ? Runtime.sceneReports.reports : 0

            delegate: SctMenuItem {
                required property int index
                required property var modelData

                text: modelData.name
                icon.source: Runtime.themedIcon("qrc" + modelData.icon)

                onTriggered: {
                    let props = {}
                    if(Scrite.document.screenplay.hasSelectedElements)
                        props[Runtime.sceneReports.propertyName] = Scrite.document.screenplay.selectedElementIndexes()
                    else
                        props[Runtime.sceneReports.propertyName] = [root.element.elementIndex]
                    ReportConfigurationDialog.launch(modelData.name, props, {initialPage: modelData.group})
                }
            }
        }
    }

    MenuSeparator { }

    SctMenuItem {
        text: "Copy\t" + ActionHub.sceneListPanelOptions.find("copy").shortcut

        onClicked: Scrite.document.screenplay.copySelection()
    }

    SctMenuItem {
        text: "Paste After\t" + ActionHub.sceneListPanelOptions.find("paste").shortcut
        enabled: Scrite.document.screenplay.canPaste

        onClicked: Scrite.document.screenplay.pasteAfter( Scrite.document.screenplay.indexOfElement(root.element) )
    }

    MenuSeparator { }

    SctMenuItem {
        id: _omitIncludeMenuItem

        property bool omitted: Scrite.document.screenplay.selectedElementsOmitStatus !== Screenplay.NotOmitted

        text: (omitted ? "Include" : "Omit") + "\t" + ActionHub.sceneListPanelOptions.find("includeOmit").shortcut

        onClicked: {
            root.close()
            if(omitted)
                Scrite.document.screenplay.includeSelectedElements()
            else
                Scrite.document.screenplay.omitSelectedElements()
        }
    }

    SctMenuItem {
        text: "Remove\t" + ActionHub.sceneListPanelOptions.find("remove").shortcut
        enabled: !Scrite.document.readOnly

        onClicked: {
            if(root.sceneGroup.sceneCount <= 1)
                Scrite.document.screenplay.removeElement(root.element)
            else
                Scrite.document.screenplay.removeSelectedElements();
            root.close()
        }
    }
}
