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
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Controls.Material

import Scrite.App

import "../globals"
import "../controls"

Item {
    id: root

    parent: Scrite.window.contentItem

    /**
      Shows a dialog box that asks the user to wait, with the message and, if there is a
      progressReport, its progress. Returns the dialog, which the caller closes.

      The dialog box is shown in the main window, unless parentItem is given. It must be an
      item in the window in which the dialog box is to be shown, for example the contentItem
      of another window that Scrite shows.
      */
    function launch(message, progressReport, parentItem, abortHandler) {
        var initialProps = {
            "message": "Please wait ..."
        }
        if(message && typeof message === "string")
            initialProps.message = message
        if(progressReport && Object.isOfType(progressReport, "ProgressReport"))
            initialProps.progressReport = progressReport
        if(abortHandler && typeof abortHandler === "function")
            initialProps.abortHandler = abortHandler

        var dlg = _dialogComponent.createObject(parentItem ?? root, initialProps)
        if(dlg) {
            dlg.closed.connect(dlg.destroy)
            dlg.open()
            return dlg
        }

        console.log("Couldn't launch WaitDialog")
        return null
    }

    Component {
        id: _dialogComponent

        SctDialog {
            id: _dialog

            property string message
            property ProgressReport progressReport
            property var abortHandler

            // The window that the dialog is shown in, which is not always the main window.
            readonly property var hostWindow: (parent ? parent.Window.window : null) ?? Scrite.window

            width: Math.min(500, _dialog.hostWindow.width*0.5)
            height: 200 // placeholder; updateHeight() keeps it sized to the content

            clip: true
            title: "Please wait ..."
            closePolicy: Popup.NoAutoClose
            titleBarButtons: null
            appOverrideCursor: Qt.WaitCursor
            appCloseButtonVisible: false

            // Height is refreshed imperatively rather than declared as a binding, because
            // Popup.open() writes to height internally, which would break any QML binding set
            // before open() is called. The same write can happen later, when the progress text
            // grows to a second line or the host window is resized, so it is updated here.
            function updateHeight() {
                height = Math.min(Math.max(200, contentItem.implicitHeight + header.height + footer.height),
                                  hostWindow.height * 0.5)
            }

            onOpened: updateHeight()

            Connections {
                target: _dialog.hostWindow

                function onHeightChanged() {
                    _dialog.updateHeight()
                }
            }

            contentItem: ColumnLayout {
                id: _progressContent

                spacing: 20

                onImplicitHeightChanged: Qt.callLater(_dialog.updateHeight)

                SctLabel {
                    Layout.fillWidth: true

                    text: _dialog.message
                    elide: _dialog.progressReport ? Text.ElideMiddle : Text.ElideRight
                    wrapMode: _dialog.progressReport ? Text.NoWrap : Text.WrapAtWordBoundaryOrAnywhere
                    padding: 16
                    maximumLineCount: 5
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                }

                ProgressBar {
                    Layout.fillWidth: true
                    Layout.leftMargin: 20
                    Layout.rightMargin: 20

                    to: 1
                    from: 0
                    value: _dialog.progressReport ? _dialog.progressReport.progress : 0
                    visible: !Platform.isMacOSDesktop && _dialog.progressReport !== null
                }

                BusyIndicator {
                    Layout.alignment: Qt.AlignHCenter

                    running: Platform.isMacOSDesktop
                    visible: Platform.isMacOSDesktop
                }

                SctButton {
                    Layout.alignment: Qt.AlignHCenter

                    visible: _dialog.abortHandler !== undefined && typeof _dialog.abortHandler === "function"
                    text: "Abort"

                    onClicked: _dialog.abortHandler()
                }

                SctLabel {
                    Layout.fillWidth: true

                    text: _dialog.progressReport ? (_dialog.progressReport.progressText + " (" + Math.round(_dialog.progressReport.progress*100,0) + "%)") : " - "
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    maximumLineCount: 2
                    padding: 8
                    visible: _dialog.progressReport !== null
                    bottomPadding: 16
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            Connections {
                target: _dialog.progressReport

                function onProgressFinished() {
                    if(_dialog.abortHandler !== undefined && _dialog.abortHandler !== null)
                        _dialog.close()
                }
            }
        }
    }
}
