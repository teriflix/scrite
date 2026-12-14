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

import QtCore

import Scrite.App

Settings {
    property bool showTooltip: true

    property bool displayTracks: true
    property bool displayComments: true
    property real commentsHeightRatio: 0.35 // Height of the comments area, as a ratio of the height of the panel
    property string displaySceneLength: "TIME" // can be NO, PAGE, TIME, PAGE_1_8
    property string sceneTextMode: "HEADING" // can be SUMMARY, CARD also

    category: "Scene List Panel"
    location: Platform.settingsLocation
}
