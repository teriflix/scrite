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
import QtQuick.Dialogs
import QtQuick.Layouts
import QtQuick.Controls

import Scrite.App

import "../"
import "../../tasks"
import "../../globals"
import "../../helpers"
import "../../controls"

Item {
    id: root

    property string mode

    signal closeRequest()

    Component.onCompleted: {
        _private.switchMode()
        root.modeChanged.connect(_private.switchMode)
        Qt.callLater( () => { _layoutLoader.active = true } )
    }

    Loader {
        id: _layoutLoader

        anchors.fill: parent

        // The layout depends on the size, which is zero until the dialog sizes its content. Loading
        // before that makes the layout, and then replaces it while its pages are still being made.
        // So, we create this loader a bit after the root item is created. See Component.onCompleted's
        // loadLater() call.
        active: false

        sourceComponent: {
            if(_private.layoutType === 1)
                return _homeScreenLayout1

            if(_private.layoutType === 2)
                return _homeScreenLayout2

            return _homeScreenLayout2
        }
    }

    // Use this if the scaled _banner height is less than 60% of the home screen height
    Component {
        id: _homeScreenLayout1

        ColumnLayout {
            spacing: 0

            TopBanner {
                Layout.fillWidth: true
                Layout.preferredHeight: (_private.bannerSize.height / _private.bannerSize.width) * width
            }

            StackView {
                Layout.fillWidth: true
                Layout.fillHeight: true

                clip: true

                initialItem: ContentPageLayout1 { }

                function onShowScriptalay() {
                    push(_scriptalayPage)
                }

                function onShowImportPanel() {
                    push(_importPage)
                }

                function onShowVaultPanel() {
                    push(_vaultPage)
                }

                Component.onCompleted: {
                    _private.showScriptalay.connect(onShowScriptalay)
                    _private.showVaultPanel.connect(onShowVaultPanel)
                    _private.showImportPanel.connect(onShowImportPanel)
                }
            }
        }
    }

    // Use this otherwise
    Component {
        id: _homeScreenLayout2

        StackView {
            clip: true

            initialItem: ContentPageLayout2 { }

            function onShowScriptalay() {
                push(_scriptalayPage)
            }

            function onShowImportPanel() {
                push(_importPage)
            }

            function onShowVaultPanel() {
                push(_vaultPage)
            }

            Component.onCompleted: {
                _private.showScriptalay.connect(onShowScriptalay)
                _private.showVaultPanel.connect(onShowVaultPanel)
                _private.showImportPanel.connect(onShowImportPanel)
            }
        }
    }

    component TopBanner : Image {
        id: _banner

        readonly property StackView stackView: Aggregation.firstSiblingByType("QQuickStackView") as StackView

        source: {
            if(stackView.currentItem && stackView.currentItem.bannerImage)
                return stackView.currentItem.bannerImage
            return _private.defaultBannerImage
        }
        fillMode: Image.PreserveAspectFit

        Image {
            Component.onCompleted: Runtime.execLater(_banner, 50, () => { visible = true } )

            anchors.centerIn: parent

            source: (_banner.stackView.currentItem && _banner.stackView.currentItem.bannerImage) ? "" : "qrc:/images/banner_logo_overlay.png"
            width: root.width * 0.3
            fillMode: Image.PreserveAspectFit
            smooth: true; mipmap: true
            visible: false
        }

        RowLayout {
            spacing: 20

            anchors.bottom: parent.bottom
            anchors.bottomMargin: 20
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !_topBannerToolTip.visible

            LinkButton {
                Layout.fillWidth: true

                text: "Learning Guides"
                color: Qt.rgba(0,0,0,0)
                textColor: "white"
                iconSource: "image://icon/dark/qrc:/icons/action/help.png"

                onClicked: Qt.openUrlExternally(Runtime.userGuidesUrl)
            }

            LinkButton {
                Layout.fillWidth: true

                text: "Discord Community"
                color: Qt.rgba(0,0,0,0)
                textColor: "white"
                iconSource: "image://icon/dark/qrc:/icons/action/forum.png"

                onClicked: JoinDiscordCommunity.launch()
            }
        }

        SctLabel {
            id: _topBannerToolTip

            width: parent.width * 0.75

            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 20
            anchors.bottomMargin: 20

            color: "white"
            elide: Text.ElideRight
            padding: 10
            visible: text !== ""
            wrapMode: Text.WordWrap
            font.pointSize: Runtime.idealFontMetrics.font.pointSize
            maximumLineCount: 4
            verticalAlignment: Text.AlignBottom
            horizontalAlignment: Text.AlignLeft

            background: Rectangle {
                color: "black"
                opacity: 0.8
                radius: 5
            }

            property Item source

            Connections {
                target: _private

                function onShowTooltipRequest(_source, _text) {
                    _topBannerToolTip.source = _source
                    _topBannerToolTip.text = _text
                }

                function onHideTooltipRequest(_source) {
                    if(_topBannerToolTip.source === _source) {
                        _topBannerToolTip.source = null
                        _topBannerToolTip.text = ""
                    }
                }
            }
        }

        Poster {
            id: _topBannerPoster

            anchors.fill: parent

            property Item sourceItem

            Connections {
                target: _private

                function onShowPosterRequest(_source, _image, _logline) {
                    _topBannerPoster.sourceItem = _source
                    _topBannerPoster.source = _image
                    _topBannerPoster.logline = _logline
                }

                function onHidePosterRequest(_source) {
                    if(_topBannerPoster.sourceItem === _source) {
                        _topBannerPoster.sourceItem = null
                        _topBannerPoster.source = undefined
                        _topBannerPoster.logline = ""
                    }
                }
            }
        }
    }

    component SideBanner : ColumnLayout {
        spacing: 20

        Image {
            Layout.fillWidth: true
            Layout.preferredHeight: (_private.bannerSize.height / _private.bannerSize.width) * width

            source: _private.defaultBannerImage
            fillMode: Image.PreserveAspectFit

            Image {
                readonly property StackView stackView: Aggregation.firstParentByType("QQuickStackView") as StackView

                anchors.centerIn: parent
                source: (stackView.currentItem && stackView.currentItem.bannerImage) ? "" : "qrc:/images/banner_logo_overlay.png"
                width: parent.width * 0.3
                fillMode: Image.PreserveAspectFit
                smooth: true; mipmap: true
                visible: false
                Component.onCompleted: Runtime.execLater(parent, 50, () => { visible = true } )
            }

            Poster {
                id: _sideBannerPoster

                anchors.fill: parent

                property Item sourceItem

                Connections {
                    target: _private

                    function onShowPosterRequest(_source, _image, _logline) {
                        _sideBannerPoster.sourceItem = _source
                        _sideBannerPoster.source = _image
                    }

                    function onHidePosterRequest(_source) {
                        if(_sideBannerPoster.sourceItem === _source) {
                            _sideBannerPoster.sourceItem = null
                            _sideBannerPoster.source = undefined
                        }
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: _toolTipLayout.implicitHeight > height

            ColumnLayout {
                id: _toolTipLayout

                anchors.fill: parent
                spacing: 10

                SctLabel {
                    id: _sideBannerTooltip

                    Layout.fillWidth: true
                    Layout.fillHeight: source ? true : false

                    text: defaultText
                    padding: 8

                    font.pointSize: Runtime.idealFontMetrics.font.pointSize

                    elide: Text.ElideRight
                    wrapMode: Text.WordWrap

                    property Item source

                    Connections {
                        target: _private

                        function onShowTooltipRequest(_source, _text) {
                            _sideBannerTooltip.source = _source
                            _sideBannerTooltip.text = _text
                            _sideBannerHelpButtons.visible = false
                        }

                        function onHideTooltipRequest(_source) {
                            if(_sideBannerTooltip.source === _source) {
                                _sideBannerTooltip.source = null
                                _sideBannerTooltip.text = _sideBannerTooltip.defaultText
                                _sideBannerHelpButtons.visible = true
                            }
                        }
                    }

                    readonly property string defaultText: File.read(":/misc/homescreen_info.md")
                }

                ColumnLayout {
                    id: _sideBannerHelpButtons

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    LinkButton {
                        Layout.fillWidth: true

                        text: "Learning Guides"
                        iconSource: Runtime.themedIcon("qrc:/icons/action/help.png")

                        onClicked: Qt.openUrlExternally(Runtime.userGuidesUrl)
                    }

                    LinkButton {
                        Layout.fillWidth: true

                        text: "Discord Community"
                        iconSource: Runtime.themedIcon("qrc:/icons/action/forum.png")

                        onClicked: JoinDiscordCommunity.launch()
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }
                }
            }
        }
    }

    component ContentPageLayout1 : Item {
        RowLayout {
            anchors.fill: parent
            anchors.topMargin: 25
            anchors.leftMargin: 50
            anchors.rightMargin: 50
            anchors.bottomMargin: 25

            spacing: 20

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    NewFileOptions {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    OpenFileOptions {
                        Layout.fillWidth: true
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 10

                    QuickFileOpenOptions {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    ImportOptions {
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }

    component ContentPageLayout2 : Item {
        RowLayout {
            anchors.fill: parent
            anchors.topMargin: 25
            anchors.leftMargin: 50
            anchors.rightMargin: 50
            anchors.bottomMargin: 25

            spacing: 20

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 20

                    NewFileOptions {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    QuickFileOpenOptions {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    OpenFileOptions {
                        Layout.fillWidth: true
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 20

                    SideBanner {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    ImportOptions {
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }

    Component {
        id: _iconFromSource

        Image {
            fillMode: Image.PreserveAspectFit
            smooth: true; mipmap: true
        }
    }

    Component {
        id: _iconFromImage

        QImageItem {
            fillMode: QImageItem.PreserveAspectFit
            useSoftwareRenderer: Runtime.currentUseSoftwareRenderer
        }
    }

    component LinkButton : Rectangle {
        id: _button

        property string text
        property string tooltip
        property string iconSource
        property color  textColor: Runtime.colors.primary.editor.text
        property var    iconImage: Gui.emptyQImage // has to be QImage
        property bool   singleClick: true
        property bool   showPoster: false
        property bool   containsMouse: _buttonMouseArea.containsMouse

        signal clicked()
        signal doubleClicked()

        width: 100
        height: _buttonLayout.height + 6
        color: _buttonMouseArea.containsMouse ? Runtime.colors.primary.highlight.background : Qt.rgba(0,0,0,0)

        implicitWidth: _buttonIcon.implicitWidth + _buttonLabel.implicitWidth + _buttonLayout.spacing
        implicitHeight: _buttonLayout.height + 10

        RowLayout {
            id: _buttonLayout
            width: parent.width - 10
            anchors.centerIn: parent
            spacing: 5
            opacity: enabled ? 1 : 0.6

            Loader {
                id: _buttonIcon

                Layout.preferredWidth: Runtime.iconImageSize
                Layout.preferredHeight: Runtime.iconImageSize

                sourceComponent: {
                    if(_button.iconSource !== "")
                        return _iconFromSource
                    return _iconFromImage
                }

                onLoaded: {
                    if(_button.iconSource !== "")
                        item.source = Qt.binding( () => { return Runtime.themedIcon(_button.iconSource) } )
                    else
                        item.image = Qt.binding( () => { return _button.iconImage ? _button.iconImage : Gui.emptyQImage } )
                }
            }

            SctLabel {
                id: _buttonLabel

                Layout.fillWidth: true

                text: _button.text
                color: _button.textColor
                elide: Text.ElideRight
                padding: 3
                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                font.underline: _button.singleClick ? _buttonMouseArea.containsMouse : false
            }
        }

        MouseArea {
            id: _buttonMouseArea

            anchors.fill: parent

            hoverEnabled: _button.singleClick || _button.tooltip !== ""
            cursorShape: _button.singleClick ? Qt.PointingHandCursor : Qt.ArrowCursor

            onClicked: _button.clicked()
            onDoubleClicked: _button.doubleClicked()
            onEntered: {
                if(hoverEnabled) {
                    if(parent.tooltip !== "")
                        _private.showTooltipRequest(parent, parent.tooltip)

                    if(parent.showPoster) {
                        if(parent.iconSource !== "")
                            _private.showPosterRequest(parent, parent.iconSource, parent.tooltip)
                        else
                            _private.showPosterRequest(parent, parent.iconImage, parent.tooltip)
                    }
                }
            }
            onExited: {
                if(hoverEnabled) {
                    _private.hideTooltipRequest(parent)
                    _private.hidePosterRequest(parent)
                }
            }
        }
    }

    component NewFileOptions : Item {
        ColumnLayout {
            anchors.fill: parent

            SctLabel {
                id: _newFileLabel

                text: "New File"

                font.pointSize: Runtime.idealFontMetrics.font.pointSize
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                // Layout.leftMargin: 20
                // Layout.rightMargin: 20

                color: Qt.rgba(0,0,0,0)
                border.width: _templatesView.interactive ? 1 : 0
                border.color: Runtime.colors.primary.borderColor

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 1

                    visible: !Runtime.appFeatures.templates.enabled

                    LinkButton {
                        Layout.fillWidth: true

                        text: "New from Clipboard"
                        enabled: Scrite.document.canImportFromClipboard
                        tooltip: "Create a new screenplay by interpreting text on the clipboard as fountain file."
                        iconSource: Runtime.themedIcon("qrc:/icons/filetype/document.png")

                        onClicked: {
                            if(Scrite.document.canImportFromClipboard)
                                SaveFileTask.save( () => {
                                                        Scrite.document.importFromClipboard()
                                                        root.closeRequest()
                                                    } )
                            else
                                MessageBox.information("Clipboard Empty", "No text is available in the system clipboard to import.")
                        }
                    }

                    LinkButton {
                        Layout.fillWidth: true

                        text: "Blank Document"
                        tooltip: "A crisp and clean new document to write your next blockbuster!"
                        iconSource: Runtime.themedIcon("qrc:/icons/filetype/document.png")

                        onClicked: {
                            SaveFileTask.save( () => {
                                                    root.enabled = false
                                                    Scrite.document.reset()
                                                    root.closeRequest()
                                                } )
                        }
                    }

                    DisabledFeatureNotice {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        featureName: "Screenplay Templates"
                        visible: !Runtime.appFeatures.templates.enabled
                    }
                }

                ListView {
                    id: _templatesView

                    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor
                    ScrollBar.vertical: SctScrollBar {
                        flickable: _templatesView
                    }

                    anchors.fill: parent
                    anchors.margins: 1

                    clip: true
                    currentIndex: -1
                    highlightMoveDuration: 0
                    interactive: height < contentHeight
                    model: Runtime.appFeatures.templates.enabled ? Runtime.libraryService.templates : []
                    visible: Runtime.appFeatures.templates.enabled

                    header: LinkButton {
                        width: _templatesView.width

                        text: "New from Clipboard"
                        enabled: Scrite.document.canImportFromClipboard
                        tooltip: "Create a new screenplay by interpreting text on the clipboard as fountain file."
                        showPoster: false
                        iconSource: Runtime.themedIcon("qrc:/icons/filetype/document.png")

                        onClicked: {
                            if(Scrite.document.canImportFromClipboard)
                                SaveFileTask.save( () => {
                                                        Scrite.document.importFromClipboard()
                                                        root.closeRequest()
                                                    } )
                            else
                                MessageBox.information("Clipboard Empty", "No text is available in the system clipboard to import.")
                        }
                    }

                    delegate: LinkButton {
                        id: _templateDelegate

                        required property int index
                        required property var record

                        width: _templatesView.width

                        iconSource: _templateDelegate.index === 0 ? _templateDelegate.record.poster : Runtime.libraryService.templates.baseUrl + "/" + _templateDelegate.record.poster
                        showPoster: _templateDelegate.index > 0
                        text: _templateDelegate.record.name
                        tooltip: _templateDelegate.record.description

                        onClicked: {
                            SaveFileTask.save( () => {
                                                    var task = OpenFromLibraryTask.openTemplateAt(Runtime.libraryService, _templateDelegate.index)
                                                    task.finished.connect(root.closeRequest)
                                                } )
                        }
                    }
                }

                BusyIndicator {
                    anchors.centerIn: parent

                    running: Runtime.libraryService.busy
                }
            }
        }
    }

    component OpenFileOptions : ColumnLayout {
        readonly property StackView stackView: Aggregation.firstParentByType("QQuickStackView") as StackView

        LinkButton {
            Layout.fillWidth: true

            text: "Open ..."
            iconSource: Runtime.themedIcon("qrc:/icons/file/folder_open.png")
            tooltip: "Launches a file dialog box so you can select a .scrite file to load from disk."

            onClicked: {
                SaveFileTask.save( () => {
                                        _openFileDialog.open()
                                    } )
            }
        }

        LinkButton {
            Layout.fillWidth: true

            enabled: Runtime.recentFiles.count > 0
            iconSource: Runtime.recentFiles.count === 0 ? Runtime.themedIcon("qrc:/icons/filetype/document.png") : Runtime.themedIcon("qrc:/icons/action/library.png")
            text: Runtime.recentFiles.count === 0 ? "Recent files ..." : "Scriptalay"
            tooltip: Runtime.recentFiles.count === 0 ? "Reopen a recently opened file." : "Download a screenplay from our online library."

            onClicked: parent.stackView.push(_scriptalayPage)
        }
    }

    Component {
        id: _quickFilesRecentFilesDelegate

        LinkButton {
            id: _quickRecentFile

            required property int index
            required property scriteFileInfo fileInfo

            width: ListView.view.width

            text: {
                if(Runtime.recentFiles.preferTitleVersionText)
                    return _quickRecentFile.fileInfo.title === "" ? _quickRecentFile.fileInfo.baseFileName : composeTextFromTitleAndVersion(_quickRecentFile.fileInfo)
                return _quickRecentFile.fileInfo.baseFileName
            }
            tooltip: {
                let ret = _quickRecentFile.fileInfo.logline
                if(_private.layoutType === 2) {
                    const fp = "<font size=\"-1\">" + _quickRecentFile.fileInfo.filePath + "</font>"
                    if(ret === "")
                        ret = fp
                    else
                        ret += "<br/><br/>" + fp
                }
                return ret
            }
            iconSource: _quickRecentFile.fileInfo.hasCoverPage ? "" : Runtime.themedIcon("qrc:/icons/filetype/document.png")
            iconImage: _quickRecentFile.fileInfo.hasCoverPage ? _quickRecentFile.fileInfo.coverPageImage : null
            showPoster: _quickRecentFile.fileInfo.hasCoverPage

            ToolTipPopup {
                container: _quickRecentFile
                text: _quickRecentFile.fileInfo.filePath
                visible: _quickRecentFile.containsMouse && _private.layoutType === 1
            }

            onClicked: {
                if(_quickRecentFile.fileInfo.filePath === Scrite.document.fileName)
                    root.closeRequest()
                else
                    SaveFileTask.save( () => {
                                            var task = OpenFileTask.open(_quickRecentFile.fileInfo.filePath)
                                            task.finished.connect(root.closeRequest)
                                        } )
            }

            function composeTextFromTitleAndVersion(fi) {
                return fi.version === "" ? fi.title : (fi.title + " <font size=\"-1\">(" + fi.version + ")</font>")
            }
        }
    }

    Component {
        id: _quickFilesScriptalayDelegate

        LinkButton {
            id: _scriptalayDelegate

            required property int index
            required property var record

            width: ListView.view.width

            iconSource: Runtime.libraryService.screenplays.baseUrl + "/" + _scriptalayDelegate.record.poster
            showPoster: true
            text: _scriptalayDelegate.record.name
            tooltip: "<i>" + _scriptalayDelegate.record.authors + "</i><br/><br/>" + _scriptalayDelegate.record.logline

            onClicked: {
                SaveFileTask.save( () => {
                                        var task = OpenFromLibraryTask.openScreenplayAt(Runtime.libraryService, _scriptalayDelegate.index)
                                        task.finished.connect(root.closeRequest)
                                    } )
            }
        }
    }

    // This component should show "Recent Files", if recent files exist
    // It should show Scriptalay Scripts, if no recent files exist.
    component QuickFileOpenOptions : Item {
        id: _quickFileOptions

        property bool scriptalayMode: Runtime.recentFiles.count === 0

        ColumnLayout {
            anchors.fill: parent

            RowLayout {
                Layout.fillWidth: true

                SctToolButton {
                    Layout.preferredHeight: _quickFileOptionsLabel.height
                    Layout.preferredWidth: _quickFileOptionsLabel.height

                    visible: Runtime.recentFiles.count > 0
                    toolTipText: "Click to remove items from the recent files list."

                    icon.width: _quickFileOptionsLabel.height * 0.75
                    icon.height: _quickFileOptionsLabel.height * 0.75
                    icon.source: Runtime.themedIcon("qrc:/icons/action/edit.png")

                    onClicked: EditRecentFilesDialog.launch()
                }

                SctLabel {
                    id: _quickFileOptionsLabel

                    Layout.fillWidth: true

                    font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    text: _quickFileOptions.scriptalayMode ? "Scriptalay" : "Recent Files"
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                // Layout.leftMargin: 20
                // Layout.rightMargin: 20

                color: Qt.rgba(0,0,0,0)
                border.width: quickFilesView.interactive ? 1 : 0
                border.color: Runtime.colors.primary.borderColor

                ListView {
                    id: quickFilesView // shows either Scriptalay or Recent Files

                    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor
                    ScrollBar.vertical: SctScrollBar {
                        flickable: quickFilesView
                    }

                    anchors.fill: parent
                    anchors.margins: 1

                    clip: true
                    currentIndex: -1
                    delegate: _quickFileOptions.scriptalayMode ? _quickFilesScriptalayDelegate : _quickFilesRecentFilesDelegate
                    highlightMoveDuration: 0
                    interactive: height < contentHeight
                    model: _quickFileOptions.scriptalayMode ? Runtime.libraryService.screenplays : Runtime.recentFiles
                }
            }
        }
    }

    component ImportOptions : ColumnLayout {
        readonly property StackView stackView: Aggregation.firstParentByType("QQuickStackView") as StackView

        // Show restore and import options
        LinkButton {
            Layout.fillWidth: true

            text: "Recover ..."
            tooltip: "Open cached files from your private on-disk vault."
            iconSource: Runtime.themedIcon("qrc:/icons/file/backup_open.png")

            onClicked: parent.stackView.push(_vaultPage)
        }

        LinkButton {
            Layout.fillWidth: true

            text: "Import ..."
            tooltip: "Import a screenplay from Final Draft, Fountain or HTML formats."
            iconSource: Runtime.themedIcon("qrc:/icons/file/import_export.png")

            onClicked: parent.stackView.push(_importPage)
        }
    }

    component ScriptalayPage : Item {
        id: _scriptalayPageContent

        // Show contents of Scriptalay
        property bool hasSelection: _screenplaysView.currentIndex >= 0

        function openSelected() {
            SaveFileTask.save( () => {
                                    if(_screenplaysView.currentIndex >= 0) {
                                         var task = OpenFromLibraryTask.openScreenplayAt(Runtime.libraryService, _screenplaysView.currentIndex)
                                         task.finished.connect(root.closeRequest)
                                     }
                                } )
        }

        RowLayout {
            anchors.fill: parent
            spacing: 30

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true

                color: Qt.rgba(0,0,0,0)
                border.width: 1
                border.color: Runtime.colors.primary.borderColor

                ListView {
                    id: _screenplaysView

                    FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor
                    ScrollBar.vertical: SctScrollBar {
                        flickable: _screenplaysView
                    }

                    anchors.fill: parent
                    anchors.margins: 1

                    clip: true
                    model: Runtime.libraryService.screenplays
                    currentIndex: -1
                    highlight: Rectangle {
                        color: Runtime.colors.primary.highlight.background
                    }
                    highlightMoveDuration: 0
                    highlightResizeDuration: 0

                    delegate: LinkButton {
                        id: _screenplayDelegate

                        required property int index
                        required property var record

                        width: _screenplaysView.width

                        text: _screenplayDelegate.record.name
                        singleClick: false
                        iconSource: Runtime.libraryService.screenplays.baseUrl + "/" + _screenplayDelegate.record.poster

                        onClicked: _screenplaysView.currentIndex = _screenplayDelegate.index
                        onDoubleClicked: {
                            _screenplaysView.currentIndex = _screenplayDelegate.index
                            Qt.callLater(_scriptalayPageContent.openSelected)
                        }
                    }
                }
            }

            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 20

                    Image {
                        readonly property StackView stackView: Aggregation.firstParentByType("QQuickStackView") as StackView

                        Layout.fillWidth: true
                        Layout.preferredHeight: (_private.bannerSize.height / _private.bannerSize.width) * width

                        visible: _private.layoutType === 2
                        source: stackView.currentItem && stackView.currentItem.bannerImage ? stackView.currentItem.bannerImage : ""
                        fillMode: Image.PreserveAspectFit

                        Poster {
                            id: _scriptalayPoster

                            anchors.fill: parent

                            property Item sourceItem

                            Connections {
                                target: _private

                                function onShowPosterRequest(_source, _image, _logline) {
                                    _scriptalayPoster.sourceItem = _source
                                    _scriptalayPoster.source = _image
                                }

                                function onHidePosterRequest(_source) {
                                    if(_scriptalayPoster.sourceItem === _source) {
                                        _scriptalayPoster.sourceItem = null
                                        _scriptalayPoster.source = undefined
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        color: Qt.rgba(0,0,0,0)
                        border.width: 1
                        border.color: Runtime.colors.primary.borderColor

                        Flickable {
                            id: _screenplayDetailsFlick

                            ScrollBar.vertical: SctScrollBar {
                                flickable: _screenplayDetailsFlick
                            }

                            anchors.fill: parent
                            anchors.margins: 1

                            contentWidth: _screenplayDetailsText.width
                            contentHeight: _screenplayDetailsText.height
                            clip: true
                            flickableDirection: Flickable.VerticalFlick

                            TextArea {
                                id: _screenplayDetailsText

                                property var record: _screenplaysView.currentIndex >= 0 ? Runtime.libraryService.screenplays.recordAt(_screenplaysView.currentIndex) : undefined

                                Component.onDestruction: {
                                    _private.hideTooltipRequest(_screenplayDetailsText)
                                    _private.hidePosterRequest(_screenplaysView.currentItem)
                                }

                                width: _screenplayDetailsFlick.width-20

                                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                                padding: 8
                                readOnly: true
                                text: record ? composeTextFromRecord(record) : defaultText
                                textFormat: record ? TextArea.RichText : TextArea.MarkdownText
                                wrapMode: Text.WordWrap
                                verticalAlignment: Text.AlignTop

                                background: Item { }

                                onRecordChanged: {
                                    if(record) {
                                        _private.showTooltipRequest(_screenplaysView.currentItem, record.logline)
                                        _private.showPosterRequest(_screenplaysView.currentItem, _screenplaysView.currentItem.iconSource, record.logline)
                                    }
                                }

                                function composeTextFromRecord(_record) {
                                    var ret =
                                            "<strong>Written By:</strong> " + _record.authors + "<br/><br/>" +
                                            "<strong>Pages:</strong> " + _record.pageCount + "<br/>" +
                                            "<strong>Revision:</strong> " + _record.revision + "<br/><br/>" +
                                            "<strong>Copyright:</strong> " + _record.copyright + "<br/><br/>" +
                                            "<strong>Source:</strong> " + _record.source
                                    if(_private.layoutType === 2)
                                        ret += "<br/><br/><strong>Logline:</strong> " + _record.logline
                                    return ret
                                }

                                readonly property string defaultText: File.read(":/misc/scriptalay_info.md")
                            }
                        }
                    }
                }
            }
        }
    }

    component VaultPage : Rectangle {
        id: _vaultPageContent

        border.width: 1
        border.color: Runtime.colors.primary.borderColor
        color: Qt.rgba(0,0,0,0)

        function openSelected() {
            if(_vaultFilesView.currentIndex < 0)
                return

            SaveFileTask.save( () => {
                                    root.enabled = false

                                    var task = OpenFileTask.openAnonymously(_vaultFilesView.currentItem.fileInfo.filePath)
                                    task.finished.connect(root.closeRequest)
                                } )
        }

        function clearVault() {
            if(Scrite.vault.documentCount === 0)
                return

            MessageBox.question("Clear Confirmation",
                                "Are you sure you want to purge all documents in your vault?",
                                ["Yes", "No"],
                                (answer) => {
                                    if(answer === "Yes")
                                        Scrite.vault.clearAllDocuments()
                                })
        }

        ListView {
            id: _vaultFilesView

            FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor
            ScrollBar.vertical: SctScrollBar { flickable: _vaultFilesView }

            anchors.fill: parent
            anchors.margins: 1

            clip: true
            currentIndex: count ? 0 : -1
            highlightMoveDuration: 0
            highlightResizeDuration: 0
            model: Scrite.vault
            visible: count > 0

            highlight: Rectangle {
                color: Runtime.colors.primary.highlight.background
            }

            delegate: LinkButton {
                id: _vaultFileDelegate

                required property int index
                required property scriteFileInfo fileInfo
                required property string timestampAsString
                required property string relativeTime
                property string fileSizeInfo: {
                    const fileSize = _vaultFileDelegate.fileInfo.fileSize
                    if(fileSize < 1024)
                        return fileSize + " B"
                    if(fileSize < 1024*1024)
                        return Math.round(fileSize / 1024, 2) + " KB"
                    return Math.round(fileSize / (1024*1024), 2) + " MB"
                }

                width: _vaultFilesView.width-1
                height: 60

                singleClick: false
                iconImage: _vaultFileDelegate.fileInfo.hasCoverPage ? _vaultFileDelegate.fileInfo.coverPageImage : null
                iconSource: _vaultFileDelegate.fileInfo.hasCoverPage ? "" : Runtime.themedIcon("qrc:/icons/filetype/document.png")
                text: "<b>" + _vaultFileDelegate.fileInfo.title + "</b> (" + _vaultFileDelegate.fileInfo.sceneCount + (_vaultFileDelegate.fileInfo.sceneCount === 1 ? " Scene" : " Scenes") + ")<br/>" +
                      "<font size=\"-1\">" + fileSizeInfo + ", " + _vaultFileDelegate.relativeTime + " on " + _vaultFileDelegate.timestampAsString + "</font>"

                onClicked: _vaultFilesView.currentIndex = _vaultFileDelegate.index
                onDoubleClicked: {
                    _vaultFilesView.currentIndex = _vaultFileDelegate.index
                    Qt.callLater(_vaultPageContent.openSelected)
                }
            }
        }

        ColumnLayout {
            anchors.centerIn: parent

            width: parent.width * 0.8

            SctLabel {
                Layout.fillWidth: true

                horizontalAlignment: Text.AlignHCenter
                text: Scrite.vault.busy ? "Looking for documents in the vault ..." : "No documents found in vault."
                visible: Scrite.vault.documentCount === 0
                wrapMode: Text.WordWrap
            }

            BusyIndicator {
                Layout.alignment: Qt.AlignHCenter

                visible: Scrite.vault.busy
                running: Scrite.vault.busy
            }
        }

    }

    component ImportPage : Item {
        property bool hasActionButton: _importPageStackLayout.currentIndex >= 1
        property string actionButtonText: _importPageStackLayout.currentIndex === 1 ? "Browse" : "Import"

        function onActionButtonClicked() {
            if(_importPageStackLayout.currentIndex === 1)
                _dropBrowseItem.doBrowse()
            else if(_importPageStackLayout.currentIndex === 2) {
                SaveFileTask.save( () => {
                                        root.enabled = false
                                        _importDroppedFileItem.doImport()
                                    } )
            }
        }

        QtObject {
            id: _fileToImport

            property bool valid: path !== ""
            property string path
            property var info: File.info(path)
            property string name: info.fileName
            property string folder: info.absolutePath
        }

        BasicAttachmentsDropArea {
            id: _importDropArea

            anchors.fill: parent

            enabled: Runtime.appFeatures.importer.enabled
            allowedType: Attachments.NoMedia
            allowedExtensions: ["scrite", "fdx", "txt", "fountain", "html"]

            onDropped: _fileToImport.path = attachment.filePath
        }

        StackLayout {
            id: _importPageStackLayout

            anchors.fill: parent

            currentIndex: Runtime.appFeatures.importer.enabled ? (_fileToImport.valid ? 2 : 1) : 0

            DisabledFeatureNotice {
                visible: !Runtime.appFeatures.importer.enabled
                featureName: "Import from 3rd Party Formats"
            }

            Rectangle {
                id: _dropBrowseItem

                function doBrowse() {
                    _importFileDialog.open()
                }

                color: Qt.rgba(0,0,0,0)
                border.width: 1
                border.color: Runtime.colors.primary.borderColor

                FileDialog {
                    id: _importFileDialog

                    options: Runtime.fileDialogOptions
                    title: "Import Screenplay"
                    objectName: "Import Dialog Box"
                    nameFilters: Scrite.document.importFileNameFilters
                    currentFolder: Runtime.workspaceSettings.lastOpenImportFolderUrl

                    onCurrentFolderChanged: Runtime.workspaceSettings.lastOpenImportFolderUrl = currentFolder

                    onAccepted: {
                        if(selectedFile !== "")
                            _fileToImport.path = Url.toPath(selectedFile)
                    }
                }

                ColumnLayout {
                    width: parent.width-40
                    anchors.centerIn: parent
                    spacing: 20

                    SctLabel {
                        Layout.fillWidth: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: _importDropArea.active ? _importDropArea.attachment.originalFileName : "Drop a file on to this area to import it."

                        font.pointSize: Runtime.idealFontMetrics.font.pointSize+2
                    }

                    SctLabel {
                        Layout.fillWidth: true
                        Layout.leftMargin: 40
                        Layout.rightMargin: 40

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        color: Runtime.colors.primary.c700.background
                        text: _importDropArea.active ? "Drop to import this file." : "(Allowed file types: " + _importFileDialog.nameFilters.join(", ") + ")"
                        wrapMode: Text.WordWrap

                        font.pointSize: Runtime.idealFontMetrics.font.pointSize-1
                    }
                }
            }

            Rectangle {
                id: _importDroppedFileItem

                function doImport() {
                    Runtime.workspaceSettings.lastOpenImportFolderUrl = "file://" + _fileToImport.folder

                    var task = OpenFileTask.openOrImport(_fileToImport.path)
                    task.finished.connect(root.closeRequest)
                }

                color: Qt.rgba(0,0,0,0)
                border.width: 1
                border.color: Runtime.colors.primary.borderColor

                ColumnLayout {
                    anchors.centerIn: parent

                    width: parent.width-40
                    spacing: 20

                    SctLabel {
                        Layout.fillWidth: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        elide: Text.ElideMiddle
                        text: _fileToImport.name

                        font.pointSize: Runtime.idealFontMetrics.font.pointSize+2
                        font.bold: true
                    }

                    SctLabel {
                        Layout.fillWidth: true

                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Click on 'Import' _button to import this file."

                        font.pointSize: Runtime.idealFontMetrics.font.pointSize
                    }
                }
            }
        }
    }

    component StackPage : Item {
        id: _stackPage

        property Component content
        property QtObject contentItem: _contentLoader.item

        property Component title
        property QtObject titleItem: _titleLoader.item

        property Component buttons
        property QtObject buttonsItem: _buttonsLoader.item

        readonly property StackView stackView: Aggregation.firstParentByType("QQuickStackView") as StackView

        Item {
            anchors.fill: parent
            anchors.topMargin: 25
            anchors.leftMargin: 50
            anchors.rightMargin: 50
            anchors.bottomMargin: 25

            Loader {
                id: _contentLoader

                anchors.top: parent.top
                anchors.bottom: _buttonsRow.top
                anchors.bottomMargin: 20

                width: parent.width

                sourceComponent: _stackPage.content
            }

            RowLayout {
                id: _buttonsRow

                anchors.bottom: parent.bottom

                width: parent.width

                SctButton {
                    text: "< Back"

                    EventFilter.target: Scrite.app
                    EventFilter.events: [EventFilter.KeyPress,EventFilter.KeyRelease,EventFilter.Shortcut]
                    EventFilter.onFilter: (watched,event,result) => {
                        if(event.key === Qt.Key_Escape) {
                            result.acceptEvent = true
                            result.filter = true
                            _stackPage.stackView.pop()
                        }
                    }

                    onClicked: _stackPage.stackView.pop()
                }

                Loader {
                    id: _titleLoader

                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    sourceComponent: _stackPage.title
                }

                Loader {
                    id: _buttonsLoader

                    sourceComponent: _stackPage.buttons
                }
            }
        }
    }

    Component {
        id: _scriptalayPage

        StackPage {
            id: _scriptalayPageItem

            readonly property string bannerImage: "qrc:/images/homescreen_scriptalay_banner.png"

            content: ScriptalayPage { }

            title: Item {
                Image {
                    anchors.centerIn: parent
                    source: Runtime.themedIcon("qrc:/images/library.png")
                    height: 36
                    fillMode: Image.PreserveAspectFit
                }
            }

            buttons: SctButton {
                text: "Open"
                enabled: _scriptalayPageItem.contentItem.hasSelection && Runtime.libraryService.screenplays.count > 0
                onClicked: _scriptalayPageItem.contentItem.openSelected()
            }
        }
    }

    Component {
        id: _vaultPage

        StackPage {
            id: _vaultPageItem

            content: VaultPage { }

            title: SctLabel {
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: Scrite.vault.documentCount > 0 ? "Select a file to restore from the vault." : ""
                font.pointSize: Runtime.idealFontMetrics.font.pointSize
                elide: Text.ElideRight
            }

            buttons: RowLayout {
                spacing: 10

                SctButton {
                    text: "Open"
                    onClicked: _vaultPageItem.contentItem.openSelected()
                    enabled: Scrite.vault.documentCount > 0
                }

                SctButton {
                    text: "Clear"
                    enabled: Scrite.vault.documentCount > 0
                    onClicked: _vaultPageItem.contentItem.clearVault()
                }
            }
        }
    }

    Component {
        id: _importPage

        StackPage {
            id: _importPageItem

            content: ImportPage { }

            title: Item { }

            buttons: RowLayout {
                SctButton {
                    visible: _importPageItem.contentItem.hasActionButton
                    text: _importPageItem.contentItem.actionButtonText
                    onClicked: _importPageItem.contentItem.onActionButtonClicked()
                }
            }
        }
    }

    FileDialog {
        id: _openFileDialog

        options: Runtime.fileDialogOptions
        title: "Open Scrite Document"
        nameFilters: ["Scrite Documents (*.scrite)"]
        objectName: "Open File Dialog"
        currentFolder: Runtime.workspaceSettings.lastOpenFolderUrl

        onCurrentFolderChanged: Runtime.workspaceSettings.lastOpenFolderUrl = currentFolder

        onAccepted: {
            Runtime.workspaceSettings.lastOpenFolderUrl = currentFolder

            const path = Url.toPath(selectedFile)

            let task = OpenFileTask.open(path)
            task.finished.connect(root.closeRequest)
        }
    }

    SctDialog {
        id: _missingRecentFilesNotificationDialog

        property var missingFiles: Runtime.recentFiles.missingFiles

        width: root.width * 0.8
        height: Math.min(350, root.height * 0.8)
        title: "Recent Files Missing"

        content: Item {
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20

                spacing: 20

                SctLabel {
                    Layout.fillWidth: true

                    text: "The following recent file(s) were either deleted, renamed, moved, or otherwise not accessible and will no longer be shown in the home screen:"
                    wrapMode: Text.WordWrap
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    color: Runtime.colors.primary.c100.background
                    border.width: 1
                    border.color: Runtime.colors.primary.borderColor

                    ListView {
                        id: _missingFilesList

                        anchors.fill: parent
                        anchors.margins: 1

                        highlight: Rectangle {
                            color: Runtime.colors.primary.highlight.background
                        }
                        highlightMoveDuration: 0
                        highlightResizeDuration: 0

                        clip: true
                        currentIndex: -1

                        delegate: SctText {
                            id: _missingFileDelegate

                            required property int index
                            required property string modelData

                            width: _missingFilesList.width
                            padding: 8
                            rightPadding: 20
                            elide: Text.ElideMiddle
                            text: _missingFileDelegate.modelData
                            color: _missingFilesList.currentIndex === _missingFileDelegate.index ? Runtime.colors.primary.highlight.text : Runtime.colors.primary.c100.text

                            MouseArea {
                                id: _missingFileMouseArea

                                anchors.fill: parent

                                hoverEnabled: parent.truncated

                                onClicked: _missingFilesList.currentIndex = _missingFileDelegate.index
                            }

                            ToolTipPopup {
                                container: _missingFileMouseArea

                                text: _missingFileDelegate.modelData
                                visible: _missingFileMouseArea.containsMouse
                            }
                        }

                        Component.onCompleted: {
                            model = JSON.parse( JSON.stringify(_missingRecentFilesNotificationDialog.missingFiles) )
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    SctCheckBox {
                        text: "Don't show again"
                        checked: false
                        onToggled: Runtime.applicationSettings.notifyMissingRecentFiles = !checked
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                    }

                    Link {
                        text: "More Info"
                        onClicked: Qt.openUrlExternally("https://www.scrite.io/version-1-2-released/#chapter7_recent_files_not_found_notification")
                    }
                }
            }
        }

        function reportMissingRecentFiles() {
            if(Runtime.applicationSettings.notifyMissingRecentFiles) {
                if(missingFiles.length && missingFiles.length > 0)
                    open()
            } else {
                Runtime.recentFiles.missingFiles = []
            }
        }

        onClosed: Runtime.recentFiles.missingFiles = []
        onMissingFilesChanged: Qt.callLater(reportMissingRecentFiles)

        Component.onCompleted: Qt.callLater(reportMissingRecentFiles)
    }

    QtObject {
        id: _private

        readonly property size bannerSize: Qt.size(1920, 1080)
        readonly property string defaultBannerImage: "qrc:/images/homescreen_banner.png"

        property int layoutType: {
            const s = root.width / bannerSize.width
            const h = bannerSize.height * s
            return (h <= root.height * 0.6) ? 1 : 2
        }

        signal showTooltipRequest(Item _source, string _text)
        signal hideTooltipRequest(Item _source)
        signal showPosterRequest(Item _source, var _image, string _logline)
        signal hidePosterRequest(Item _source)
        signal showScriptalay()
        signal showVaultPanel()
        signal showImportPanel()

        function switchMode() {
            Runtime.execLater(root, 500, () => {
                                  if(root.mode === "Scriptalay") {
                                      _private.showScriptalay()
                                  } else if(root.mode === "Import") {
                                      _private.showImportPanel()
                                  } else if(root.mode === "Recover") {
                                      _private.showVaultPanel()
                                  }
                              })
        }
    }
}
