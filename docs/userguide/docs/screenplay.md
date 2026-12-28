# Screenplay Tab: Basics

This chapter covers everything you need to write a complete, well organised
screenplay in Scrite. Once you are comfortable with it, explore [advanced
techniques](./screenplay-advanced.md) and [tips](./screenplay-tips.md).

The screenplay shown in screenshots are from the 2019 film Knives Out. The
original screenplay can be downloaded from
[here](https://lionsgate.brightspotcdn.com/fb/14/23cd58a147afbb5c758ecb3dff0a/knivesout-final.pdf)
and all rights for the screenplay rests with its owners. We are using the
screenplay only for explaining features in the product.

<img src="../images/screenplay/001-knives-out.jpg" width="100%"/>

## Capturing The Logline

A logline is a 2–3 line pitch for your screenplay. It often appears as the short
description of your film on IMDb.

If you want to capture the logline of your screenplay in Scrite, you can toggle
the logline editor in the Screenplay Editor Options Dialog.

<img src="../images/screenplay/002-logline.jpg" width="65%"/>

Once enabled, Scrite presents a logline field below the title page on the
Screenplay Editor. You can capture the logline in this field.

<img src="../images/screenplay/003-logline.jpg" width="85%"/>

As you can see, Scrite highlights the last few words in the logline in red
color. This is because they spill over the recommend character limit for
loglines. While it is recommended that you don't exceed this limit, Scrite does
not prohibit you from capturing longer logline.

## Writing A Scene

Scrite is scene-centric. Your screenplay is a sequence of scenes, and each scene
has a scene heading followed by its content.

### Scene Headings And Paragraph Types

A scene heading states whether the scene is interior or exterior, where it takes
place and when, for example `INT. POLICE STATION - NIGHT`. Click the heading, or
press `Ctrl+0`, to edit it. Scrite suggests locations and moments you have used
before as you type. Press `Enter` to move into the scene content.

Every paragraph in the scene content has a type. The type decides how the
paragraph is laid out on screen and in the exported PDF.

| Paragraph Type | Shortcut |
|:---------------|:---------|
| Action | `Ctrl+1` |
| Character | `Ctrl+2` |
| Dialogue | `Ctrl+3` |
| Parenthetical | `Ctrl+4` |
| Shot | `Ctrl+5` |
| Transition | `Ctrl+6` |

> **NOTE**: On macOS, use `⌘` in place of `Ctrl`.

You will rarely need those shortcuts. Press `Enter` to start the next paragraph
and Scrite picks the type that usually follows. Press `Tab` to cycle through the
types.

<!-- screenshot: a scene with each paragraph type, format toolbar visible -->

### Characters And Dialogue

To write dialogue, make the paragraph a Character paragraph, type the name, press
`Enter` and type what they say. Scrite suggests names already used in your
screenplay.

Scrite automatically tags character presence in a scene if they have dialogue.

For example, in the scene #23 below Linda has a dialogue, and you can notice
that Scrite has automatically captured the presence of this character.

<img src="../images/screenplay/032-auto-character-tagging.jpg" width="100%"/>

Same is the case with scene #24, where Blank, Joni, Elliot, Linda, Richard and
Walt are captured as characters present in that scene.

This kind of tagging is especially useful when it comes to extracting reports.
For example, you may want to extract dialogues of a specific character across
all scenes, or get a table of character presence across all scenes in the film.
You can also tag [characters who don't speak](./screenplay-advanced.md#adding-mute-characters).

### Dual Dialogue

When two characters speak at the same time, format them as dual dialogue.

1. Write the two character and dialogue blocks one after the other.
2. Place the cursor in one of them.
3. Press `Ctrl+Alt+D` (Windows/Linux) or `Ctrl+⌥+D` (macOS), or use the context
   menu.

In the editor the two blocks appear one after the other, marked as a dual
dialogue, so that they remain easy to edit. Press the same shortcut again to go
back to normal dialogue.

<img src="../images/quickstart/029-dual-dialogue.png" width="75%"/>

In PDF and ODT exports, and in the preview, the two are printed side by side.

<img src="../images/quickstart/028-dual-dialogue.png" width="75%"/>

Dual dialogue is preserved when you export to or import from Fountain, Final
Draft, HTML and Open Screenplay Format.

> **NOTE**: You cannot change the paragraph type of a paragraph while it is part
> of a dual dialogue. Turn dual dialogue off first.

### Markup Tools

Markup Tools let you apply inline formatting to specific snippets of text. The
Markup Tools dock is hidden by default; toggle it from the Screenplay Editor
Options menu. You can move the dock to any part of the screen.

<img src="../images/screenplay/023-markup-tools.jpg" width="85%"/>

Select any text snippet and use Markup Tools to apply custom formatting. Hover
over buttons to see shortcuts:

- Bold: `Ctrl+B`
- Italics: `Ctrl+I`
- Underline: `Ctrl+U`
- Strikeout: `Ctrl+R`
- Hyperlink: `Ctrl+Alt+K`
- ALL CAPS: `Shift+F3`
- small caps: `Ctrl+Shift+F3`

You can also set text and background colors, and use `Clear Formatting` to start
over.

<img src="../images/screenplay/024-markup-tools.jpg" width="85%"/>

## Working With Scenes

### Scene List Panel

You can toggle the visibility of the Scene List panel by clicking on the button
along the left edge of the app window, or by using the keyboard shortcut
`Alt+0`. 

<img src="../images/screenplay/007-scene-list-panel.jpg" width="100%"/>

Using the Scene List Panel you can get a quick overview of all scenes in your
screenplay and even jump to a scene.

By default, clicking on a scene in the Scene List panel causes the scene to get
selected. You can select multiple scenes using `Ctrl+Click`.

<img src="../images/screenplay/008-multi-select.png" width="100%"/>

Or hold `Shift` to select a range.

<img src="../images/screenplay/009-multi-select.png" width="100%"/>

Whether you select one scene or many, you can right‑click to work on all
selected scenes at once, for instance to [color
them](./screenplay-advanced.md#color-coding-scenes). Press `Esc` to clear the
selection.

### Jumping Between Scenes

| Action | Windows, Linux | macOS |
|:-------|:---------------|:------|
| Previous / next scene | `Ctrl+Up` / `Ctrl+Down` | `⌥+Up` / `⌥+Down` |
| First / last scene | `Ctrl+Alt+Up` / `Ctrl+Alt+Down` | `⌘+⌥+Up` / `⌘+⌥+Down` |
| Jump to a scene number | `Ctrl+G` | `⌘+G` |

### Inserting Scenes

To insert a scene in-between two existing scenes in the screenplay, simply make
the first of the two scenes active…

<img src="../images/screenplay/045-insert-scenes.png" width="100%"/>

… then click on the add scene button in the toolbar …

<img src="../images/quickstart/013-adding-elements.png" width="40%"/>

… or use the [keyboard shortcut](./user-interface.md#keyboard-shortcuts)
`Ctrl+Shift+N`.

<img src="../images/screenplay/046-insert-scenes.png" width="100%"/>

Scrite automatically adds a scene, whose heading is a slight variation of the
previous scene. You can edit both the scene heading and the scene contents.

By default, Scrite places cursor in the newly added scene's content area. If you
want to alter the auto-generated heading for the new scene, then you can hit
`Ctrl+0` to switch focus to the scene heading. Alternatively, you can check the
"Set Cursor on Heading in New Scenes" options in "Screenplay Editor Options"
accessible from the [command center](user-interface.md#command-center).

<img src="../images/screenplay/047-insert-scenes.png" width="85%"/>

### Removing Scenes

Removing a scene is as simple as pulling out the scene menu and selecting the
"Remove" option.

<img src="../images/screenplay/048-remove-scene.jpg" width="50%"/>

> NOTE: Removed scenes are not deleted, they are just no longer a part of the
> screenplay. You can always add them back by switching to the Structure tab.

If scene numbers have already gone out to your production team, consider
[omitting the scene](./screenplay-advanced.md#omit-scenes) instead.

### Reordering Scenes

Drag scenes in the Scene List panel to reorder. Heading‑less scenes inherit
context from the previous scene in their new location.

<img src="../images/quickstart/009-reorder-scenes.gif" width="40%"/>

### Splitting Scenes

Place the cursor before the first character of the paragraph where you want to
split, then right‑click and select "Split Scene" or use `Ctrl+Shift+Enter`
(Windows/Linux) or `⌘+Shift+Return` (macOS). Dialogue character lists are split
accurately; mute characters remain in the original scene.

<img src="../images/screenplay/049-split-scene.jpg" width="85%"/>

### Merging Scenes

Place the cursor at the first line of the scene to merge into the previous one,
then right‑click "Join Previous Scene" or use `Ctrl+Shift+Backspace`
(Windows/Linux) or `⌘+Shift+Backspace` (macOS). Scrite inserts a separator
paragraph; you can delete it.

<img src="../images/screenplay/050-merge-scene.jpg" width="85%"/>

## Structuring Your Screenplay

### Acts

You can break your screenplay into multiple acts by adding act breaks. Simply
click on the `Act Break` icon in the toolbar, or use the keyboard shortcut
`Ctrl+Shift+B` to insert an act break after the current scene.

<img src="../images/quickstart/013-adding-elements.png" width="40%"/>

By default, Scrite uses `Save The Cat` story structure. So acts are named ACT 1,
ACT 2A, ACT 2B and ACT 3. But you can offer your own act naming convention by
editing the [formal story beats](./screenplay-advanced.md#formal-story-beats)
used in your screenplay.

<img src="../images/screenplay/070-act-breaks.jpg" width="100%"/>

You can move act breaks up and down the scene list panel, just like you can
[move up and down scenes](#reordering-scenes).

### Episodes

Just like act breaks, you can add episode breaks as well. This is especially
useful when you are writing screenplay for multiple episodes in a single
document. To insert an episode break after the current scene use the `Episode
Break` button on the toolbar, or the keyboard shortcut `Ctrl+Shift+P`.

<img src="../images/screenplay/071-episode-breaks.jpg" width="100%"/>

#### Episode Scene Numbers

Act numbers reset after each episode, but scene numbers remain linear by
default. You can restart scene numbers after each episode by toggling the
`Restart Episode Scene Numbers` option.

<img src="../images/screenplay/072-episode-breaks.jpg" width="100%"/>

### Interval Breaks

Films shown with an intermission can mark it with an interval break. Press
`Ctrl+Shift+L`, or run "Add/Insert Interval Break" from the [command
center](./user-interface.md#command-center), to insert one after the current
scene.

<!-- screenshot: an interval break in the editor and scene list panel -->

## Editing

### Copy / Paste

Select a snippet of text and copy it with `Ctrl+C`.

<img src="../images/screenplay/060-copy-text-snippet.jpg" width="100%"/>

You can paste the copied text elsewhere in the same Scrite document, or into
another, or into a document opened in any 3rd party app on your Desktop.

<img src="../images/screenplay/061-copy-text-snippet.jpg" width="100%"/>

To copy whole scenes, select one or more scenes on the scene list panel, right
click and click on `Copy` or use keyboard shortcut `Ctrl+Shift+C`.

<img src="../images/screenplay/065-copy-many-scenes.jpg" width="100%"/>

Then select the scene after which you want them, and choose `Paste After`
(`Ctrl+Shift+V`).

For copying between Scrite and other apps, see [Moving Text Between
Apps](./screenplay-advanced.md#moving-text-between-apps).

### Find & Replace

The find and replace feature works like it does in most other text editors,
except that it searches for and replaces text in scene content only, and not
within scene headings and notes.

Use the `Ctrl+F` shortcut, or click on the Find icon (as shown in the screenshot
below) to pull up the Find panel along the top edge of the screenplay editor. 

<img src="../images/screenplay/073-find.jpg" width="85%"/>

You can type a text to search in the find field and hit Return key to lookup
search results.

Use the `Ctrl+Shift+F` shortcut to show the replace field and options.

<img src="../images/screenplay/073-find-replace.jpg" width="85%"/>

### Rename Locations

To rename a location referenced in scene headings, you can trigger the `Rename
Location` option in [command center](./user-interface.md#command-center).

<img src="../images/screenplay/074-rename-location.jpg" width="66%"/>

In the dialog box that's shown next select a location to rename.

<img src="../images/screenplay/075-rename-location.jpg" width="66%"/>

Type the new location name and then click the `Rename` button.

<img src="../images/screenplay/076-rename-location.jpg" width="66%"/>

This will cause location names to be renamed in scene headings across the entire
screenplay.

<img src="../images/screenplay/077-rename-location.jpg" width="66%"/>

### Rename Characters

To rename a character referenced in scenes, you can trigger the `Rename
Character` option in [command center](./user-interface.md#command-center).

<img src="../images/screenplay/078-rename-character.jpg" width="66%"/>

In the dialog box that's shown next select a character to rename.

<img src="../images/screenplay/079-rename-character.jpg" width="66%"/>

Type the new character name and then click the `Rename` button.

<img src="../images/screenplay/080-rename-character.jpg" width="66%"/>

This will cause character names to be renamed across the entire screenplay.

There is another way to
[rename](./screenplay-advanced.md#alter-character-name) and
[merge](./screenplay-advanced.md#merge-characters) characters.

### Undo / Redo

Scrite offers undo `Ctrl+Z` and redo `Ctrl+Y` or `Ctrl+Shift+Z` much like other
Desktop apps. Each tab keeps its own undo history, so undo acts on the changes
you made in the tab you are working in. Since Scrite has a hierarchy of
documents, some edits cannot be undone.

> Note: If you face issues with Undo/Redo, please consider adding a description
> of the issue to this [dedicated
> thread](https://discord.com/channels/867082699716689951/1460194668959633534/1460194668959633534)
> on our Discord community server.

## Writing Aids

### Spell Check

Scrite integrates with your operating system’s spell check, sharing dictionaries
with other apps. If the language pack installed in your OS for a given language
comes bundled with a spell-check dictionary, then Scrite will simply make use of
that to mark mispelled words and offer suggestions from the same.

<img src="../images/screenplay/067-spell-check.jpg" width="100%"/>

> NOTE: Scrite completely relies on the operating-system to drive the
> spell-check functionality. It does not come bundled with a dictionary of its
> own.

Misspelled words are highlighted in red; right‑click for corrections. 

<img src="../images/screenplay/068-spell-check.jpg" width="40%"/>

Choose "Add to dictionary" (system‑wide) or "Ignore" (current document only).
Scrite recognizes character names as correct by default. 

> NOTE: Grammar check is not yet available.

You can enable/disable spell-check in Settings > Screenplay > Options page.

<img src="../images/screenplay/069-spell-check.jpg" width="100%"/>

### Auto-Capitalization

Scrite automatically capitalizes the first letter of each sentence in action and dialogue
paragraphs as you type. This is enabled by default and can be toggled in Settings >
Screenplay > Options.

<img src="../images/screenplay/081-auto-capitalize-settings.jpg" width="65%"/>

#### Exception List

Some abbreviations end with a period but do not end a sentence - `etc.`, `vs.`, `e.g.` and
similar. Without exceptions, Scrite would incorrectly capitalize the word that follows such
abbreviations.

The exception list tells Scrite which abbreviations should not trigger capitalization after
their period. The default list includes: `e.g.`, `i.e.`, `etc.`, `vs.`, `approx.`, `dept.`,
`est.`, `fig.`, and `misc.`

Each exception is shown as a tag alongside the checkbox. To add your own abbreviation, click
the `+` button, type the abbreviation, and press Enter. To remove one, click its × icon. A
dropdown suggests default abbreviations not yet in your list.

When "Capitalize Sentences" is unchecked, the exception list is shown at reduced opacity and
cannot be edited.

#### Ellipsis Handling

Consecutive periods, as in `..` or `...`, do not count as a sentence break, so the word that
follows them is not capitalized.

#### Spell Check Integration

Abbreviations in the exception list are also automatically excluded from spell check. If
`etc.` is in your list, for example, `etc` will not be flagged as misspelled. There is no
need to add these to your system dictionary manually.

### Add/Remove CONT'D

When a character's dialogue is interrupted by an action paragraph within the same scene and
then continues, professional screenwriting convention calls for `CONT'D` next to the character
name on the resumed block. Scrite can add and remove this automatically.

Enable or disable this in Settings > Screenplay > Options by checking "Add/Remove CONT'D".

<img src="../images/screenplay/082-contd-settings.jpg" width="85%"/>

When enabled, Scrite adds `CONT'D` whenever a character's dialogue resumes after an
interrupting action paragraph, and removes it automatically if that action paragraph is
deleted.

<img src="../images/screenplay/083-contd-example.jpg" width="65%"/>

## Finishing Your Screenplay

### Page Number And Screen Time

Although Scrite isn’t page‑centric, page counts still matter:

- Each page ≈ 1 minute of screen time, so page count helps estimate duration.
- Many structures are page‑centric (e.g., Save The Cat breaks into Act II at
  page 25).

Scrite lets you keep track of current page, total page count, current time and
total time on the status bar. In the editor area, page breaks are shown in a
bubble to the left of the editing area.

<img src="../images/screenplay/017-page-time-number.jpg" width="85%"/>

> **NOTE**: When exporting to PDF, page count may change depending on MORE and
> CONT’D usage.

Time values are approximate (1 page ≈ 1 minute). You can adjust 'Time Per Page'
in Settings > Screenplay > Page Setup.

<img src="../images/screenplay/018-time-per-page.jpg" width="85%"/>

Scrite automatically recalculates page count and time estimate as you type in a
background thread. You can, however, force a full refersh of these estimates by
clicking on the reload icon in the status bar.

<img src="../images/screenplay/018-2-page-time-number.jpg" width="85%"/>

### Title Page

Press `Ctrl+Shift+T` to edit the title page. It is described in the [Quick
Start](./quickstart.md#editing-the-title-page) guide. 

### Exporting And Reports

When your draft is ready, you can share it in several ways.

- **Export to PDF** (`Ctrl+P`) to send a read-only, industry formatted copy to
  actors, directors and producers.
- **Export to other formats** such as Final Draft, Fountain, Open Screenplay
  Format, Open Document, EPUB, HTML or plain text, to carry on working in another
  app or to publish. See [Exporting Files](./exports.md).
- **Generate reports** such as character dialogues, location lists, the
  scene-character matrix, scene metadata for production breakdowns, statistics
  and the two-column script. See [Reports](./reports.md).

Both are available from the `Export` and `Reports` menus, and from the [command
center](./user-interface.md#command-center).
