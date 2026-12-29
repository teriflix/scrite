# Screenplay Tab: Basics

This chapter covers everything you need to write a complete, well organised
screenplay in Scrite. Once you are comfortable with it, explore [advanced
techniques](./screenplay-advanced.md) and [tips](./screenplay-tips.md).

The screenplay shown in the screenshots is Shuddhi, written by Adarsh H.
Eshwarappa.

<img src="../images/screenplay/001-title-page.jpg"
alt="The Screenplay tab, showing the title page of Shuddhi" width="100%"/>

## Capturing The Logline

A logline is a 2–3 line pitch for your screenplay. It often appears as the short
description of your film on IMDb.

If you want to capture the logline of your screenplay in Scrite, you can toggle
the logline editor in the Screenplay Editor Options Dialog.

<img src="../images/screenplay/002-logline.jpg"
alt="Screenplay Editor Options, with Show Logline Editor turned on" width="800"/>

Once enabled, Scrite presents a logline field below the title page on the
Screenplay Editor. You can capture the logline in this field.

<img src="../images/screenplay/003-logline.jpg"
alt="The logline field below the title page, with its last letters in red" width="800"/>

As you can see, Scrite highlights the last few words in the logline in red
color. This is because they spill over the recommend character limit for
loglines. While it is recommended that you don't exceed this limit, Scrite does
not prohibit you from capturing a longer logline.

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

<img src="../images/screenplay/004-paragraph-types.jpg"
alt="A scene with action, character, parenthetical, dialogue and transition, below the format toolbar" width="800"/>

### Characters And Dialogue

To write dialogue, make the paragraph a Character paragraph, type the name, press
`Enter` and type what they say. Scrite suggests names already used in your
screenplay.

Scrite automatically tags character presence in a scene if they have dialogue.

For example, in scene #13 below the receptionist has a dialogue, and you can
notice that Scrite has automatically captured the presence of this character.

<img src="../images/screenplay/005-auto-character-tagging.jpg"
alt="A scene where only the speaking character is tagged" width="800"/>

Karlyn is also in this scene, but she is not tagged automatically because she
doesn't speak in it.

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

<img src="../images/quickstart/026-dual-dialogue.jpg"
alt="Two dialogues marked as dual dialogue in the editor" width="800"/>

In PDF and ODT exports, and in the preview, the two are printed side by side.

<img src="../images/quickstart/025-dual-dialogue.jpg"
alt="Dual dialogue printed side by side in the PDF preview" width="604"/>

Dual dialogue is preserved when you export to or import from Fountain, Final
Draft, HTML and Open Screenplay Format.

> **NOTE**: You cannot change the paragraph type of a paragraph while it is part
> of a dual dialogue. Turn dual dialogue off first.

### Markup Tools

Markup Tools let you apply inline formatting to specific snippets of text. The
Markup Tools dock is hidden by default; toggle it from the Screenplay Editor
Options menu. You can move the dock to any part of the screen.

<img src="../images/screenplay/006-markup-tools.jpg"
alt="Screenplay Editor Options, with Show Markup Tools turned on" width="800"/>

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

<img src="../images/screenplay/007-markup-tools.jpg"
alt="Markup Tools with its color palette, below text in bold, italics and yellow" width="800"/>

## Working With Scenes

### Scene List Panel

You can toggle the visibility of the Scene List panel by clicking on the button
along the left edge of the app window, or by using the keyboard shortcut
`Alt+0`. 

<img src="../images/screenplay/008-scene-list-panel.jpg"
alt="The scene list panel, to the left of the screenplay editor" width="100%"/>

Using the Scene List Panel you can get a quick overview of all scenes in your
screenplay and even jump to a scene.

By default, clicking on a scene in the Scene List panel causes the scene to get
selected. You can select multiple scenes using `Ctrl+Click`.

<img src="../images/screenplay/009-multi-select.jpg"
alt="Four separate scenes selected in the scene list" width="395"/>

Or hold `Shift` to select a range.

<img src="../images/screenplay/010-multi-select.jpg"
alt="A range of scenes selected in the scene list" width="395"/>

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

<img src="../images/screenplay/011-insert-scenes.jpg"
alt="The scene before the new one, selected in the scene list and the editor" width="800"/>

… then click on the add scene button in the toolbar …

<!-- by hand: 019-adding-elements.png, the same picture as in quickstart.md. See the
note there. -->

<img src="../images/quickstart/019-adding-elements.png" width="40%"/>

… or use the [keyboard shortcut](./user-interface.md#keyboard-shortcuts)
`Ctrl+Shift+N`.

<img src="../images/screenplay/012-insert-scenes.jpg"
alt="The new scene, with a heading made from the scene before it" width="800"/>

Scrite automatically adds a scene, whose heading is a slight variation of the
previous scene. You can edit both the scene heading and the scene contents.

By default, Scrite places cursor in the newly added scene's content area. If you
want to alter the auto-generated heading for the new scene, then you can hit
`Ctrl+0` to switch focus to the scene heading. Alternatively, you can check the
"Set Cursor on Heading in New Scenes" options in "Screenplay Editor Options"
accessible from the [command center](user-interface.md#command-center).

<img src="../images/screenplay/013-insert-scenes.jpg"
alt="Screenplay Editor Options, with Set Cursor on Heading in New Scenes turned on" width="800"/>

### Removing Scenes

Removing a scene is as simple as pulling out the scene menu and selecting the
"Remove" option.

<img src="../images/screenplay/014-remove-scene.jpg"
alt="The scene menu, with Remove highlighted" width="800"/>

> NOTE: Removed scenes are not deleted, they are just no longer a part of the
> screenplay. You can always add them back by switching to the Structure tab.

If scene numbers have already gone out to your production team, consider
[omitting the scene](./screenplay-advanced.md#omit-scenes) instead.

### Reordering Scenes

Drag scenes in the Scene List panel to reorder. Heading‑less scenes inherit
context from the previous scene in their new location.

<img src="../images/quickstart/014-reorder-scenes.gif" width="40%"/>

### Splitting Scenes

Place the cursor before the first character of the paragraph where you want to
split, then right‑click and select "Split Scene" or use `Ctrl+Shift+Enter`
(Windows/Linux) or `⌘+Shift+Return` (macOS). Dialogue character lists are split
accurately; mute characters remain in the original scene.

<img src="../images/screenplay/015-split-scene.jpg"
alt="The text menu, with Split Scene highlighted" width="800"/>

### Merging Scenes

Place the cursor at the first line of the scene to merge into the previous one,
then right‑click "Join Previous Scene" or use `Ctrl+Shift+Backspace`
(Windows/Linux) or `⌘+Shift+Backspace` (macOS). Scrite inserts a separator
paragraph; you can delete it.

<img src="../images/screenplay/016-merge-scene.jpg"
alt="The text menu, with Join Previous Scene highlighted" width="800"/>

## Structuring Your Screenplay

### Acts

You can break your screenplay into multiple acts by adding act breaks. Simply
click on the `Act Break` icon in the toolbar, or use the keyboard shortcut
`Ctrl+Shift+B` to insert an act break after the current scene.

<!-- by hand: 019-adding-elements.png, the same picture as in quickstart.md. See the
note there. -->

<img src="../images/quickstart/019-adding-elements.png" width="40%"/>

By default, Scrite does not insist on using any beat sheet. It offers a few, such
as `Classic Story Beats` and `Hero's Journey`, and you can create your own if you
like. See [formal story beats](./screenplay-advanced.md#formal-story-beats).

<img src="../images/screenplay/017-act-breaks.jpg"
alt="An act break in the scene list and the editor" width="800"/>

You can move act breaks up and down the scene list panel, just like you can
[move up and down scenes](#reordering-scenes).

### Episodes

Just like act breaks, you can add episode breaks as well. This is especially
useful when you are writing screenplay for multiple episodes in a single
document. To insert an episode break after the current scene use the `Episode
Break` button on the toolbar, or the keyboard shortcut `Ctrl+Shift+P`.

<img src="../images/screenplay/018-episode-breaks.jpg"
alt="An episode break in the scene list and the editor" width="800"/>

#### Episode Scene Numbers

Act numbers reset after each episode, but scene numbers remain linear by
default. You can restart scene numbers after each episode by toggling the
`Restart Episode Scene Numbers` option.

<img src="../images/screenplay/019-episode-breaks.jpg"
alt="Restart Episode Scene Numbers turned on, with new numbers in the scene list" width="800"/>

### Interval Breaks

Films shown with an intermission can mark it with an interval break. Press
`Ctrl+Shift+L`, or run "Add/Insert Interval Break" from the [command
center](./user-interface.md#command-center), to insert one after the current
scene.

<img src="../images/screenplay/020-interval-break.jpg"
alt="An interval break in the scene list and the editor" width="800"/>

## Editing

### Copy / Paste

Select a snippet of text and copy it with `Ctrl+C`.

<img src="../images/screenplay/021-copy-text-snippet.jpg"
alt="Selected text in a scene, with Copy highlighted in the menu" width="800"/>

You can paste the copied text elsewhere in the same Scrite document, or into
another, or into a document opened in any 3rd party app on your Desktop.

<img src="../images/screenplay/022-copy-text-snippet.jpg"
alt="The copied sentence, pasted in TextEdit" width="586"/>

To copy whole scenes, select one or more scenes on the scene list panel, right
click and click on `Copy` or use keyboard shortcut `Ctrl+Shift+C`.

<img src="../images/screenplay/023-copy-many-scenes.jpg"
alt="Four selected scenes, with Copy highlighted in the menu" width="670"/>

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

<img src="../images/screenplay/024-find.jpg"
alt="The find field above the screenplay editor, with one result highlighted" width="800"/>

You can type a text to search in the find field and hit Return key to lookup
search results.

Use the `Ctrl+Shift+F` shortcut to show the replace field and options.

<img src="../images/screenplay/025-find-replace.jpg"
alt="The replace field, below the find field" width="800"/>

> **NOTE**: Find and replace works best with text in the Latin charset. In other
> scripts, such as Kannada, letters often join or change shape within a word, so
> searching for a part of a word may not find every match. Search for complete
> words or phrases instead.
>
> Take extra care when replacing. If the text you searched for is part of a
> longer word, only that part is replaced, which can garble the word. Check each
> match before you replace it.

If you want to search by meaning rather than by exact words, use [semantic
search](https://www.scrite.io/docs/ai/search-scenes/) in Scrite-AI.

### Rename Locations

To rename a location referenced in scene headings, you can trigger the `Rename
Location` option in [command center](./user-interface.md#command-center).

<img src="../images/screenplay/026-rename-location.jpg"
alt="Rename Location in the Command Center" width="800"/>

In the dialog box that's shown next select a location to rename.

<img src="../images/screenplay/027-rename-location.jpg"
alt="Selecting a location to rename" width="640"/>

Type the new location name and then click the `Rename` button.

<img src="../images/screenplay/028-rename-location.jpg"
alt="The Rename Location dialog, with the new name" width="680"/>

This will cause location names to be renamed in scene headings across the entire
screenplay.

<img src="../images/screenplay/029-rename-location.jpg"
alt="The message after renaming a location" width="500"/>

### Rename Characters

To rename a character referenced in scenes, you can trigger the `Rename
Character` option in [command center](./user-interface.md#command-center).

<img src="../images/screenplay/030-rename-character.jpg"
alt="Rename Character in the Command Center" width="800"/>

In the dialog box that's shown next select a character to rename.

<img src="../images/screenplay/031-rename-character.jpg"
alt="Selecting a character to rename" width="640"/>

Type the new character name, check "I understand that the rename operation cannot
be undone" and then click the `Rename` button.

<img src="../images/screenplay/032-rename-character.jpg"
alt="The Rename/Merge Character dialog, with the new name and its box ticked" width="680"/>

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

<img src="../images/screenplay/033-spell-check.jpg"
alt="The Language page in Settings" width="800"/>

> NOTE: Scrite completely relies on the operating-system to drive the
> spell-check functionality. It does not come bundled with a dictionary of its
> own.

Misspelled words are highlighted in red; right‑click for corrections. 

<img src="../images/screenplay/034-spell-check.jpg"
alt="The menu of a misspelled word, with a suggestion" width="800"/>

Choose "Add to dictionary" (system‑wide) or "Ignore" (current document only).
Scrite recognizes character names as correct by default. 

> NOTE: Grammar check is not yet available.

You can enable/disable spell-check in Settings > Screenplay > Options page.

<img src="../images/screenplay/035-spell-check.jpg"
alt="Screenplay options in Settings, with Spell Check turned on" width="800"/>

### Auto-Capitalization

Scrite automatically capitalizes the first letter of each sentence in action and dialogue
paragraphs as you type. This is enabled by default and can be toggled in Settings >
Screenplay > Options.

<img src="../images/screenplay/036-auto-capitalize-settings.jpg"
alt="Screenplay options in Settings, with Capitalize Sentences and its exceptions" width="800"/>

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

<img src="../images/screenplay/037-contd-settings.jpg"
alt="Screenplay options in Settings, with Add/Remove CONT'D and its tooltip" width="800"/>

When enabled, Scrite adds `CONT'D` whenever a character's dialogue resumes after an
interrupting action paragraph, and removes it automatically if that action paragraph is
deleted.

<img src="../images/screenplay/038-contd-example.jpg"
alt="A character who goes on speaking after an action, marked CONT'D" width="800"/>

## Finishing Your Screenplay

### Page Number And Screen Time

Although Scrite isn’t page‑centric, page counts still matter:

- Each page ≈ 1 minute of screen time, so page count helps estimate duration.
- Many structures are page‑centric (e.g., Save The Cat breaks into Act II at
  page 25).

Scrite lets you keep track of current page, total page count, current time and
total time on the status bar. In the editor area, page breaks are shown in a
bubble to the left of the editing area.

<img src="../images/screenplay/039-page-time-number.jpg"
alt="A page break bubble in the editor, with page and time on the status bar" width="800"/>

> **NOTE**: When exporting to PDF, page count may change depending on MORE and
> CONT’D usage.

Time values are approximate (1 page ≈ 1 minute). You can adjust 'Time Per Page'
in Settings > Screenplay > Page Setup.

<img src="../images/screenplay/040-time-per-page.jpg"
alt="Page Setup in Settings, with Time Per Page" width="800"/>

Scrite automatically recalculates page count and time estimate as you type in a
background thread. You can, however, force a full refersh of these estimates by
clicking on the reload icon in the status bar.

<img src="../images/screenplay/041-page-time-number.jpg"
alt="The reload icon on the status bar, with its tooltip" width="550"/>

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
