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
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../../globals"
import "../../controls"

Item {
    id: root

    property int nrQuestionDigits: form ? evalNrQuestionDigits() : 2

    required property real maxTextAreaSize
    required property real minTextAreaSize

    property Form form: note ? note.form : null
    property Note note

    // If false, the title and the description of the note are not shown, and so can't be edited.
    property bool showHeading: true

    // Shown after the choice of questions to view, for whatever a page wants next to it.
    property Component viewAccessory

    function evalNrQuestionDigits() {
        var nrQs = form.questionCount
        if(nrQs < 10)
            return 1
        if(nrQs < 100)
            return 2
        return 3
    }

    function refreshAnswers() {
        let editing = false
        const count = _fieldsRepeater.count
        for(let i=0; i<count; i++) {
            let item = _fieldsRepeater.itemAt(i)
            if(item.textFieldHasActiveFocus) {
                editing = true
                continue
            }
            item.reloadAnswer()
        }

        if(_formQuestionsModel.filterForms && !editing)
            Qt.callLater(_formQuestionsModel.invalidate)
    }

    EventFilter.events: [EventFilter.Wheel]
    EventFilter.onFilter: (object,event,result) => {
        EventFilter.forwardEventTo(_flickable)
        result.filter = true
        result.accepted = true
    }

    clip: true

    SortFilterObjectListModel {
        id: _formQuestionsModel

        property bool filterForms: !Runtime.notebookSettings.showAllFormQuestions

        function formFilterFunction(form) {
            if(filterForms)
                return root.note.getFormData(form.id) !== ""
            return true;
        }

        sourceModel: root.form.questionsModel
        filterFunction: formFilterFunction

        onFilterFormsChanged: invalidate()
    }

    Connections {
        target: root.note

        function onFormDataChanged() {
            Qt.callLater(root.refreshAnswers)
        }
    }

    Flickable {
        id: _flickable

        function ensureVisible(cr) {
            var cy = contentY
            var ch = height
            if(cr.y < cy)
                cy = Math.max(cr.y, 0)
            else if(cr.y + cr.height > cy + ch)
                cy = Math.min(cr.y + cr.height - ch, contentHeight-ch)
            else
                return
            contentY = cy
        }

        ScrollBar.vertical: _vscrollBar
        ScrollBar.horizontal: _hscrollBar

        flickableDirection: Flickable.VerticalFlick
        FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor

        anchors.centerIn: parent

        width: Math.max(root.minTextAreaSize, Math.min(parent.width-20, root.maxTextAreaSize))
        height: parent.height

        contentWidth: _formLayout.width
        contentHeight: _formLayout.height

        Column {
            id: _formLayout

            width: _vscrollBar.needed ? _flickable.width-20 : _flickable.width
            spacing: 20

            Column {
                property bool visibleToUser: GMath.doRectanglesIntersect( Qt.rect(x,y,width,height),
                                                    Qt.rect(0,_flickable.contentY,width,_flickable.height) )

                width: parent.width
                spacing: parent.spacing

                opacity: visibleToUser ? 1 : 0

                Item {
                    width: parent.width
                    height: 1
                }

                SctTextField {
                    id: _title

                    TabSequenceItem.manager: _tabManager
                    TabSequenceItem.sequence: 0

                    width: parent.width

                    enabled: root.showHeading
                    placeholderText: "Title"
                    text: root.note ? root.note.title : ""
                    visible: root.showHeading
                    wrapMode: Text.WordWrap

                    font.bold: true
                    font.pointSize: Runtime.notebookFontPointSize + 2

                    onTextEdited: {
                        if(root.note)
                            root.note.title = text
                    }

                    onActiveFocusChanged: {
                        if(activeFocus)
                            _flickable.contentY = 0
                    }
                }

                SctTextField {
                    id: _description

                    TabSequenceItem.manager: _tabManager
                    TabSequenceItem.sequence: 1

                    width: parent.width

                    enabled: root.showHeading
                    placeholderText: "Description"
                    text: root.note ? root.note.summary : ""
                    visible: root.showHeading
                    wrapMode: Text.WordWrap

                    font.pointSize: Runtime.notebookFontPointSize

                    onTextEdited: {
                        if(root.note)
                            root.note.summary = text
                    }

                    onActiveFocusChanged: {
                        if(activeFocus)
                            _flickable.contentY = 0
                    }
                }

                SctLabel {
                    width: parent.width

                    elide: Text.ElideRight
                    maximumLineCount: 5
                    text: root.note ? root.note.summary : ""
                    visible: text !== "" && !root.showHeading
                    wrapMode: Text.WordWrap
                    font.pointSize: Runtime.notebookFontPointSize
                }

                SctLabel {
                    width: parent.width

                    elide: Text.ElideRight
                    maximumLineCount: 2
                    text: root.form.moreInfoUrl == "" ? "" : "To learn more about this form, visit <a href=\"" + root.form.moreInfoUrl + "\">" + root.form.moreInfoUrl + "</a>"
                    visible: text !== ""
                    wrapMode: Text.WordWrap

                    onLinkActivated: Qt.openUrlExternally(root.form.moreInfoUrl)
                }
            }

            RowLayout {
                width: parent.width

                spacing: 10

                SctLabel {
                    Layout.alignment: Qt.AlignVCenter

                    text: "View"
                }

                SctRadioButton {
                    text: "All"
                    checked: Runtime.notebookSettings.showAllFormQuestions

                    onToggled: Runtime.notebookSettings.showAllFormQuestions = true
                }

                SctRadioButton {
                    text: "Answered"
                    checked: !Runtime.notebookSettings.showAllFormQuestions

                    onToggled: Runtime.notebookSettings.showAllFormQuestions = false
                }

                Item {
                    Layout.fillWidth: true
                }

                Loader {
                    Layout.alignment: Qt.AlignVCenter

                    sourceComponent: root.viewAccessory
                }
            }

            Repeater {
                id: _fieldsRepeater

                function switchToNextField(index) {
                    if(index === count-1)
                        return

                    const item = itemAt(index+1)
                    item.assumeFocus(0)
                }

                function switchToPreviousField(index) {
                    if(index === 0)
                        return

                    const item = itemAt(index-1)
                    item.assumeFocus(-1)
                }

                model: _formQuestionsModel

                delegate: FormField {
                    required property int index
                    required property QtObject objectItem

                    property FormQuestion formQuestion: objectItem as FormQuestion

                    property bool visibleToUser: GMath.doRectanglesIntersect( Qt.rect(x,y,width,height),
                                                        Qt.rect(0,_flickable.contentY,width,_flickable.height) )

                    Component.onCompleted: reloadAnswer()

                    function reloadAnswer() {
                        if(root.note) {
                            const a = root.note.getFormData(formQuestion.id)
                            if(a !== answer)
                                answer = a
                        }
                    }

                    anchors.right: parent.right

                    width: _formLayout.width

                    answerLength: formQuestion.type
                    indentation: formQuestion.indentation*50
                    nrQuestionDigits: root.nrQuestionDigits
                    opacity: visibleToUser ? 1 : 0
                    placeholderText: formQuestion.answerHint === "" ? "Your answer ..." : formQuestion.answerHint
                    question: formQuestion.questionText
                    questionKey: formQuestion.id
                    questionNumber: formQuestion.number
                    spacing: _formLayout.spacing/2
                    tabSequenceIndex: 2+index
                    tabSequenceManager: _tabManager

                    onCursorRectangleChanged: {
                        if(!textFieldHasActiveFocus)
                            return
                        var cr = cursorRectangle
                        cr = mapToItem(_formLayout, cr.x, cr.y, cr.width, cr.height)
                        cr = Qt.rect(cr.x, cr.y-4, cr.width, cr.height+8)
                        _flickable.ensureVisible(cr)
                    }

                    onTextFieldHasActiveFocusChanged: {
                        if(!textFieldHasActiveFocus)
                            return
                        var cr = mapToItem(_formLayout, 0, 0, width, minHeight)
                        _flickable.ensureVisible(cr)
                    }

                    onAnswerChanged: {
                        if(root.note)
                            root.note.setFormData(formQuestion.id, answer)
                    }

                    onFocusNextRequest: {
                        _fieldsRepeater.switchToNextField(index)
                    }

                    onFocusPreviousRequest: {
                        _fieldsRepeater.switchToPreviousField(index)
                    }
                }
            }

            Item {
                property bool visibleToUser: GMath.doRectanglesIntersect( Qt.rect(x,y,width,height),
                                                    Qt.rect(0,_flickable.contentY,width,_flickable.height) )

                width: parent.width
                height: 20

                opacity: visibleToUser ? 1 : 0
            }
        }
    }

    TabSequenceManager {
        id: _tabManager

        wrapAround: true
    }

    SctScrollBar {
        id: _vscrollBar

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        flickable: _flickable
        orientation: Qt.Vertical
    }

    SctScrollBar {
        id: _hscrollBar

        anchors.left: parent.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        flickable: _flickable
        orientation: Qt.Horizontal
    }

    onNoteChanged: {
        if(note) {
            if(root.showHeading) {
                if(note.objectName === "_newNote")
                    _description.forceActiveFocus()
                else if(note.objectName === "_focusNote") {
                    _description.forceActiveFocus()
                    _tabManager.focusNext()
                }
            }
            note.objectName = ""
        }
    }
}
