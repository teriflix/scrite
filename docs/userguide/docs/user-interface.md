# User Interface
Scrite's interface is primarily a tab-view. It consists of three tabs

- Screenplay Tab (`Alt+1`)
- Structure Tab (`Alt+2`)
- Notebook Tab (`Alt+3`)

Each tab offers a perspective and mode of interaction with your screenplay. Irrespective of which
tab you choose to work with, they all help you work on a single screenplay in the document that is
currently open.

You can switch between these tabs by clicking on the tab buttons to the top right of the window, or
by using the keyboard shortcuts as listed above.

## Screenplay Tab
The screenplay tab offers a scene-after-scene view of your screenplay, as you might have already
seen in the chapters before. 

<img src="../images/screenplay/008-scene-list-panel.jpg"
alt="The Screenplay tab, with one scene after the other" width="100%"/>

Each scene is a distinct block of text. In fact, if you toggle the Scene Blocks option ON ...

<img src="../images/screenplay-tab/001-scene-blocks.jpg"
alt="Screenplay Editor Options, with Show Scene Blocks ticked" width="800"/>

... the Screenplay Editor shows each scene as a distinct block.

<img src="../images/screenplay-tab/002-scene-blocks.jpg"
alt="Two scenes shown as separate blocks" width="800"/>

Scrite's document model stores each scene as a distinct object, and within each scene it stores each
paragraph as a distinct object with a unique ID. This allows for rapid manipulation of the document
by various internal modules, and by extensions and plugins we plan to feature in future updates.

Each scene has a scene heading, followed by scene content. The UI also shows scene number and a page
number bubble at approximately the place within the scene where the page break is likely to land.

<!-- by hand: 003-parts-of-a-scene.jpg is the clean picture. Draw the labels Scene Number, Scene
Heading, Page Number (approximate) and Scene Content on it. -->

<img src="../images/screenplay-tab/003-parts-of-a-scene.jpg"
alt="The parts of a scene: scene number, scene heading, page number and scene content" width="100%"/>

As [mentioned earlier](index.md#pagecentric), Scrite is structure-first and scene-centric. Even so,
it updates the page count and current page as you type.

It does this by building an internal, paginated document from all scenes in your screenplay. This
work happens in a background thread to keep the UI smooth and responsive.

Note that this internal pagination is approximate. It does not apply certain page layout rules—e.g.,
a dialogue block that spans pages should be split with MORE and CONT'D markers. The generated PDF
does apply these rules, so the page markers you see in the editor may not match the final PDF
boundaries.

Treat the editor’s page markers as a guide to scene length, not as exact pagination.

> **NOTE**: Scrite does not position itself as a page centric editor, and as such does not offer
> page layouting on par with other screenwriting apps.

Further reading: [Screenplay Tab basics](screenplay.md), [advanced](screenplay-advanced.md) and
[tips](screenplay-tips.md)

## Structure Tab
When Scrite began, this was the only tab. It remains central to how we think about screenplays. At
its core, the tab has three parts:

<!-- by hand: 001-parts-of-structure-tab.jpg, the same picture as in structure.md. See
the note there. -->

<img src="../images/structure-tab/001-parts-of-structure-tab.jpg" width="100%"/>

- The structure canvas lets you shape your story by placing index cards on a wide, open canvas.
- You can pull scenes from the canvas to the timeline and sequence them into a narrative.
- You can edit the sequenced scenes in the screenplay editor area.

This tab is inspired by popular video editing apps: the canvas is for gathering and shaping
material, the timeline is for sequencing, and the screenplay editor is for detailed writing. This
way you can simultaneously view the big picture on the canvas, the details in the editor, and the
sequence and pacing on the timeline. Together, they give you a comprehensive view of your
screenplay.

Some writers prefer to plot the whole story on the canvas before writing any scenes, much like on a
whiteboard.

<img src="../images/notebook-tab/001-story-structure.jpg"
alt="The structure canvas, with index cards grouped by story beat" width="100%"/>

Further reading: [Structure Tab](structure.md) and [Advanced Structuring
Tools](structure-advanced.md)

## Notebook Tab
The Notebook provides a comprehensive set of tools for capturing notes about scenes, characters, and
the story.

<img src="../images/notebook-tab/011-character-information.jpg"
alt="The Notebook tab, with a character's photo, details and profile" width="100%"/>

Many writers begin by capturing notes and research: story ideas, character details, relationships,
and a breakdown of acts, key scenes, or story beats. Others write the screenplay first—at least a
first draft—and add notes to scenes and characters later. The Notebook works for both.

<img src="../images/notebook-tab/002-notebook.jpg" width="100%"/>

If you prefer to plot your story on a canvas or whiteboard before writing, the [Structure
tab](#structure-tab) is ideal. You can use the two together.

By default, the Notebook has its own tab. You can also stack it inside the Structure tab to
reference notes while writing.

<img src="../images/notebook-tab/003-notebook-within-structure.jpg" alt="The Stack Structure &amp; Notebook option in Settings" width="800"/>

Toggle the “Stack Structure & Notebook” option in Settings to view both in a single tab and
automatically pull up scene or character notes as you type.

<img src="../images/notebook-tab/004-notebook-within-structure.jpg"
alt="The notebook inside the Structure tab, beside the screenplay" width="100%"/>

Further reading: [Notebook Tab](notebook.md)

## Menu Bar And Toolbar
On macOS, Scrite's menu is shown in the Apple menu bar itself, at the top of the screen. On Windows
and Linux, it is shown as a menu bar within the Scrite window.

The toolbar, at the top of the Scrite window, offers quick access to common actions, including a
button to switch between light and dark themes. It is contextual, so the buttons it shows can change
depending on the tab you are in. On Windows and Linux, it sits below the menu bar.

To make more room for writing, press `Ctrl+.` (`Cmd+.` on macOS) to hide or show the toolbar. On
Windows and Linux, you can also press `Ctrl+Shift+.` to hide or show the menu bar. The menu bar
cannot be hidden on macOS.

<img src="../images/ui/001-menu-bar-and-toolbar.jpg"
alt="The menu bar at the top of the screen on macOS, and the toolbar in the Scrite window" width="100%"/>

Scrite remembers the layout of your tabs and of the Structure tab, and restores it when you open the
document again. If scrolling feels too fast or too slow, you can change the mouse wheel scroll speed
in Settings.

## Keyboard Shortcuts
Most menu items, toolbars, and buttons in Scrite have keyboard shortcuts. Hover over any control to
see its shortcut.

<img src="../images/ui/002-shortcut-in-tooltip.jpg"
alt="A toolbar button, with its shortcut in the tooltip" width="380"/>

You can also open the Shortcuts dialog by using `Ctrl+E` on Windows & Linux, `Cmd+E` on macOS to
view all shortcuts and customize them.

<img src="../images/ui/003-shortcuts-dialog.jpg"
alt="The Shortcuts dialog" width="800"/>

Example: You can launch the Settings dialog by using `Ctrl+,` on Windows and Linux, and `Cmd+,` on
macOS.

<img src="../images/ui/004-settings-dialog.jpg"
alt="The Shortcuts dialog, with the shortcut for Settings" width="800"/>

Some actions don’t have built-in shortcuts, but you can assign them. For example, you can set
`Ctrl+Alt+T` (`Cmd+Opt+T` on macOS) for the Statistics Report. If a shortcut you assign clashes with
another, then Scrite shows you a message and lets you configure another shortcut.

<img src="../images/ui/005-customising-shortcuts.jpg"
alt="The Change Shortcut dialog for the Statistics Report" width="640"/>

From then on, that shortcut opens the Statistics Report dialog—configure options and press `Enter`
to generate.

<img src="../images/ui/006-customising-shortcuts.jpg"
alt="The new shortcut in the list" width="800"/>

By clicking on the Revert icon next to the shortcut, you can revert to default.

It’s that simple. Explore existing shortcuts and customize them as you like.

> NOTE: Shortcuts for switching between languages can only be configured in the [Language
> Settings](./languages.md#keyboard-shortcuts) dialog box.

## Command Center
Scrite has hundreds of actions, and it’s hard to remember every shortcut. The Command Center helps:
press `Ctrl+/` or `Cmd+/` to open it.

<img src="../images/ui/007-command-center.jpg"
alt="The Command Center over the editor" width="100%"/>

Type a few letters of the command you need; the Command Center filters and shows matching actions.
When you type more than one word, only actions matching every word are listed.

<img src="../images/ui/008-command-center.jpg"
alt="The Command Center, with report actions" width="800"/>

Use the arrow keys to select an action and press `Enter`. That’s it.

Optionally, you can click on the Assign link next to a command for which there is no shortcut, and
assign a custom shortcut.

The command center also lists templates, scripts from Scriptalay and your recently opened files as
well. You can look for them by typing file name, or author, title, subtitle, or any word in the
logline.

<img src="../images/ui/009-command-center.jpg"
alt="The Command Center, with Scriptalay files" width="800"/>

> **NOTE**: Command center only lists actions that are available in the current context. So it's
> possible that you won't find one or more commands in here, even though they are listed in the
> shortcuts dialog box.

## Help Center
Starting with version 2.0.20, you can look up help topics in this user guide, from within the app.

Just hit the `F1` key to launch the help center. Type a keyword or two to filter relevant topics,
use the arrow keys to select one and hit `Return` to open it in your browser.

<img src="../images/ui/010-help-center.jpg"
alt="The Help Center, with search results" width="800"/>

## Settings Dialog
The Settings dialog box is a one stop solution for viewing and configuring all application settings.
You can trigger it by hitting the `Ctrl+,` (`Cmd+,` on macOS) keyboard shortcut.

<img src="../images/ui/011-settings.jpg"
alt="The Options menu, with Settings highlighted" width="600"/>

Across various tabs, you can configure settings related to several aspects of Scrite.

## Dark Mode
Starting with version 3.0, you can toggle between light and dark modes. 

<img src="../images/ui/012-dark-mode.jpg"
alt="The Structure tab in dark mode" width="100%"/>

By default Scrite follows the color theme set in your OS. But you can explicitly set light or dark
mode depending on your preference in the [Settings](#settings-dialog) > Application > Theme page.

<img src="../images/ui/013-dark-mode.jpg"
alt="The Theme page in Settings" width="800"/>

Alternatively, you can also use the [command center](#command-center) to toggle between light and
dark modes. 

<img src="../images/ui/014-dark-mode.jpg"
alt="Toggle Color Theme in the Command Center" width="800"/>

The quickest way is the shortcut: `Meta+Shift+D` on Windows & Linux and `Cmd+Shift+D` on macOS. You
can change it to any other combination you like.

> Meta = Windows key

<img src="../images/ui/015-dark-mode.jpg"
alt="The Change Shortcut dialog for the color theme" width="640"/>

### PDF Page Colors in Dark Mode
While rendering PDF pages in dark mode, a subtle gray background is used for PDF pages. This is done
to ensure that PDF pages don't show up in a jarring bright white background when in dark mode. You
can configure a different color if you like, or even turn the whole thing off.

<img src="../images/ui/016-dark-mode.jpg"
alt="PDF page colors on the Theme page" width="390"/>

## Jump to Scene
Working in a large screenplay? Press `Ctrl+G` (`Cmd+G` on macOS), type a scene/act/episode,
and press `Enter` to jump.

<img src="../images/ui/017-jump-to-scene.jpg"
alt="The Quick Jump dialog, with a list of scenes" width="718"/>

## Scene Navigation
With keyboard focus on the scene content area in any scene within the screenplay editor, use
`Ctrl+Up`/`Ctrl+Down` (`⌥+Up`/`⌥+Down` on macOS) to jump to the previous/next scene. Use
`Ctrl+Alt+Up`/`Ctrl+Alt+Down` (`Cmd+Opt+Up`/`Cmd+Opt+Down` on macOS) to jump to the first/last
scene.

Additionally, while typing scene content, you can also:

|Action|Windows & Linux|macOS|
|:-----|:-------|:-------|
|Toggle Synopsis|`Ctrl+Alt+S`|`Cmd+Opt+S`|
|Toggle Character & Scene Tags|`Ctrl+Alt+C`|`Cmd+Opt+C`|
|Edit Scene Heading|`Ctrl+0`|`Cmd+0`|
|Edit Scene Number|`Ctrl+Alt+0`|`Cmd+Opt+0`|

You don’t have to memorize these, open the Shortcuts Dialog (`Ctrl+E`/`Cmd+E`) to discover.

<img src="../images/ui/018-scene-navigation.jpg"
alt="The Shortcuts dialog, with shortcuts for scenes" width="800"/>
