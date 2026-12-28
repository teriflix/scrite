# Screenplay Tab: Advanced

These techniques help you plan, rewrite and prepare a screenplay for production.
If you are new to the editor, start with the [basics](./screenplay.md).

## Dialogue Variations

Sometimes you are not sure about a line. You want to try a sharper version, a
gentler one, or the same line in another language, without losing what you had.
Dialogue variations let one dialogue hold several named versions.

Turn on `Allow Dialogue Variations` in Screenplay Editor Options to use this
feature.

<!-- screenshot: a dialogue with the variation chip and its menu open -->

### Working With One Dialogue

The first version of every dialogue is called `Original`, and it cannot be
renamed or removed. A chip on the dialogue shows the current version. Use its
arrows to move between versions, and its menu to add, duplicate, rename or
remove a version. When a dialogue has more than one version, it carries a small
tag.

### Switching The Whole Screenplay

You can give versions the same name in many dialogues, say `Shorter` or
`Kannada`, and switch all of them at once from the variations button on the
status bar. Holding `Ctrl` while using the arrows on a chip also switches across
the screenplay.

A variation name may use letters, digits, spaces, `-` and `_`. If you name a
variation after a language configured in Scrite, switching to it also switches
the input language.

### Creating And Removing Variations In Bulk

Use `Create Dialogue Variations` and `Remove Dialogue Variations` from the
status bar button, the scene menu or the [command
center](./user-interface.md#command-center). You can limit these to chosen
scenes and characters, and Scrite reports what it changed. A new variation can
start as a copy of the existing text, or as a transliteration into another
Indian language using Sanscript.

<!-- screenshot: Create Dialogue Variations dialog -->

Variations are saved with your document, can be undone, and travel with scenes
when you copy and paste them. When exporting to PDF, or generating the Character
and Two-Column reports, you can choose to always include the original dialogue
alongside the current version.

## Planning Views

### Color Coding Scenes

While plotting, many writers use post‑it notes on a pinboard. Some prefer color
coding; others don’t. If you like color coding scenes, Scrite supports it.

Select one or more scenes on the Scene List Panel, and right-click to view a
menu. From here you can select a color to assign to your selected scenes.

<img src="../images/screenplay/004-scene-colors.jpg" width="85%"/>

As you assign colors to different scenes, the Scene List panel uses the same
color coding to display scene headings, as does the scene heading area in the
screenplay editor.

Infact, you can also open the scene options menu in the screenplay editor to
assign scene color for a specific scene.

<img src="../images/screenplay/005-scene-colors.jpg" width="65%"/>

### Color Intensity

Some writers prefer to see intense colors for their scenes, and some prefer
subdued colors. You can change the color intensity by clicking on Screenplay
Editor Options Dialog, and dragging to color intensity slider as you see fit.

<img src="../images/screenplay/006-color-intensity.jpg" width="65%"/>

### Scene Heading vs Scene Summary

By default the Scene List Panel shows scene heading for each scene in a list
view. You can, however, configure the scene list panel to show scene synopsis or
summary instead. Use the `Text` option in the menu at the top of the panel.

<img src="../images/screenplay/010-scene-list-panel-summary-text.jpg"
width="85%"/>

You can change the number of lines from the synopsis to display in Settings.

<img src="../images/screenplay/011-scene-list-panel-summary-text.jpg"
width="85%"/>

### Cards View

Choose `Text > Cards` in the same menu to see your screenplay as a column of
index cards. Each card shows the scene number, heading, title, synopsis and
length, tinted with the scene color. Acts and episodes appear as banners, and a
compact card at the top opens the title page.

<!-- screenshot: scene list panel in Cards view -->

- Hover over the gap between two cards to insert a scene there.
- Edit the title and synopsis right on the current card. `Tab` and `Shift+Tab`
  move between fields and cards.
- Press `Ctrl+;` to jump to the synopsis of the current card.
- Use the menu icon on the current card for scene options.

### Empty Scene Icon

The Scene List panel shows an "empty‑scene" icon for scenes with only a
scene‑heading but no content. This icon disappears as soon as some content is
typed or pasted into the scene.

<img src="../images/screenplay/012-empty-scene-icon.png" width="50%"/>

### Length Estimates

You can toggle display of scene lengths against each scene in the scene list
panel, either in terms of screentime, pages, or eighths of a page as is common
in production.

<img src="../images/screenplay/013-scene-lengths-in-scene-list-panel.jpg"
width="85%"/>

Notice how the scene list panel shows aggregate time for act breaks. This helps
in getting a quick impression of pacing in your screenplay.

### Tooltips

You can enable tooltips and get additional information about each scene as you
hover over them in the scene list panel. Additionally, when you select a bunch
of scenes a separate tooltip shows up along the top with aggregate lengths of
the selected scenes.

<img src="../images/screenplay/014-scene-list-panel-tooltips.jpg" width="85%"/>

### Sequences

As a writer you may want to bundle multiple scenes into a sequence, because they
all form a logical group in your story. Simply select a range of scenes and
bundle them together into a sequence.

<img src="../images/screenplay/015-scene-list-panel-sequence.jpg" width="85%"/>

Scenes that are part of a sequence have a arrow prior to their scene number in
the scene list panel.

You can easily add/remove scenes to a sequence by using the context menu, with
`Make Sequence` and `Break Sequence`. Bundling scenes together like this allows
you to capture rich detail about the way you look at elements of the story
unfolding across scenes in the screenplay.

### Story Tracks

Scrite lets you tag keywords and formal story beats (from Save The Cat, or your
own beat sheet) against each scene, or on a bunch of them at once. You can
enable the display of tracks to get a quick overview of story elements along
side the scene headings in the scene list panel.

<img src="../images/screenplay/016-scene-list-panel-tracks.jpg" width="85%"/>

Notice how the tracks on the left also shows a bar for each sequence (#1, #2
etc..) in a separate track. You can choose which tracks are shown from
`Tracks > Configure` in the menu at the top of the panel.

## Story Beats & Keywords

Scrite lets you tag additional meta-data to your scenes to get an overall
impression of your story structure, design or flow. The way in which all of this
is shown in the screenplay tab differs from the way in which its shown in the
[structure tab](./structure-advanced.md#tagging-story-beats). Together they give
you a comprehensive view of your story.

### Formal Story Beats

By formal story beats we mean beats from story structures like `Save The Cat`,
or `Hero's Journey`, or even custom beat sheets you may create.

With `Characters & Tags` enabled you can click on the plus sign next to `Formal
Tags` to tag the scene with one or more beats from your story structure.

<img src="../images/screenplay/054-formal-tags.jpg" width="85%"/>

By default, Scrite offers beats from `Save The Cat` beat sheet. But you can add
your own beats by clicking on the `Customize` button in the popup.

<img src="../images/screenplay/055-formal-tags.jpg" width="85%"/>

The syntax for describing story beats is self-explanatory.

### Keywords

In addition to formal story beats, you can tag your scenes with custom keywords
which can offer additional context to your scenes.

Just click on the plus icon next to `Keywords` ...

<img src="../images/screenplay/056-keywords.jpg" width="85%"/>

... and add a keyword in the text field shown there. You can add any number of
keywords to a scene. To add keywords to several scenes at once, select them and
press `Ctrl+Shift+W`.

Keywords and tags thus added will be rendered as [tracks](#story-tracks) along
side scenes in the scene list panel.

## Notes Alongside Your Scenes

### Side Panel

Scrite lets you capture additional information per scene. While the Notebook tab
is best for capturing this information, the Screenplay editor also offers access
to Comments, Featured Image, and Index Card Fields.

<img src="../images/screenplay/027-enable-side-panel.jpg" width="100%"/>

Press `Alt+,` to show or hide the panel, and `Alt+.` to move through its tabs.

#### Comments

Check the "Show Comments Panel" in Screenplay Editor Options to show a pullout
for each scene. 

<img src="../images/screenplay/027-scene-comments-panel.jpg" width="100%"/>

Clicking it opens a comment box per scene. For long scenes, the comment box
scrolls with the scene and shows a title bar for clarity.

<img src="../images/screenplay/028-scene-comments-panel.jpg" width="100%"/>

#### Featured Image

The comment box has multiple tabs. Click the Featured Image tab to assign a
photo per scene. Drag and drop or click "Select Photo". Typically this is a
storyboard sketch or location photo, but you can choose any image.

<img src="../images/screenplay/029-featured-image.jpg" width="100%"/>

#### Index Card Fields

Use the next tab to capture structured metadata per scene. By default, Index
Card Fields includes:

- Conflict
- Emotional Change
- Page Target

You can edit these fields by clicking the Edit icon; configure up to five
fields. These fields can also be edited in the [Structure
tab](./structure-advanced.md#index-card-fields).

<img src="../images/screenplay/030-index-card-fields.jpg" width="100%"/>

#### Scene Meta Data

When synopsis, characters & tags are hidden in screenplay editor, they show up
in the fourth tab on the comments panel. This can be handy, because the comments
panel scrolls along with the scene.

<img src="../images/screenplay/031-meta-data.jpg" width="100%"/>

### Act And Episode Summaries

When synopsis display is turned on (`Ctrl+Alt+S`), act, episode and interval
breaks in the editor also offer a summary field. Use it to note what a whole act
or episode is meant to achieve.

<!-- screenshot: an act break with its summary field -->

### Screenplay Notepad

The notepad is one note for the screenplay as a whole, for reminders, open
questions and rewrite plans. Turn on `Show Comments` from the menu at the top of
the scene list panel, or press `Ctrl+'`. The same text is available in the
[Notebook](./notebook.md#story).

<!-- screenshot: screenplay notepad beside the scene list panel -->

## Characters

### Adding Mute Characters

Notice that in Scene #23 below, while Linda has a dialogue, Meg, Richard and
Joni are also present in the scene, but they are mute. So, strictly speaking they
are present in the scene and as such should be tagged as well.

<img src="../images/screenplay/032-auto-character-tagging.jpg" width="100%"/>

You can add mute characters to the scene either manually, or by asking Scrite to
scan for mute characters automatically. To manually add a mute character, click
on the + icon and enter the character name, or press `Ctrl+7`.

<img src="../images/screenplay/033-add-mute-character.jpg" width="50%"/>

You can add as multiple mute characters. Notice that mute characters will have a
cancel icon, which makes it possible to remove them from the scene.

<img src="../images/screenplay/034-add-mute-character.jpg" width="85%"/>

To automatically scan for mute characters, trigger the "Scan Mute Characters"
action from the [command center](user-interface.md#command-center).

<img src="../images/screenplay/035-scan-mute-characters.jpg" width="85%"/>

Scrite will look for references to character names in the scene, who may not
have a dialogue but are present in the scene nevertheless. However, please note
that Scrite only recognizes characters as mute in a scene if they are present in
atleast one other scene in the screenplay, either because they have a dialogue
or because they are mute.

> NOTE: Scanning for mute characters currently works only for character names in
> English.

### Invisible Characters

In some cases, it is possible that a character has a dialogue in the scene but
is invisible.

<img src="../images/screenplay/036-capture-invisible-characters.jpg"
width="85%"/>

In the scene above, Joni has a dialogue but is invisible, because we only hear
Joni’s voice but don’t actually see Joni on the scene. Said in other words, Joni
is invisible.

While extracting character presence reports, we need to make sure that Joni’s
presence is not marked in this scene, let it impacts scheduling chart that an AD
may create for the actor who plays Joni.

Invisible character names are shown in italics, if "Capture Invisible Character"
is checked in Settings > Screenplay > Options page.

<img src="../images/screenplay/037-capture-invisible-characters.jpg"
width="85%"/>

### Alter Character Name

If you have "Show Scene Characters and Tags" turned on in Screenplay Editor
options, then you can click on a character name in the character list shown
under scene heading and select "Rename/Merge Character" option ….

<img src="../images/screenplay/038-rename-characters.jpg" width="66%"/>

… and Scrite will then present a dialog box for you where you can provide a new
name for your character.

<img src="../images/screenplay/039-rename-characters.jpg" width="66%"/>

In this dialog you can either provide a new name and Scrite will rename it for
you.

Once renamed, the changes cannot be undone. However, you can rename the new name
back to its original name.

Scrite not only changes the name in character paragraphs, but also in scene
headings and other paragraphs, including references to the name in scene
synopsis and notes.

> NOTE: Character renaming works best with English names written in Latin
> charset. If you have written your entire Screenplay in other language(s), then
> Scrite can’t properly rename your characters unless an entire word is found
> with the character name in it.

### Merge Characters

Suppose that you have a screenplay where you may have accidentally used two
names for the same character. In this case, Maya and Mayavi.

<img src="../images/screenplay/040-merge-characters.png" width="66%"/>

You may want to merge Mayavi into Maya across the entire screenplay, even if the
name is used in action or dialogue paragraphs. Just like you would rename
characters, you can click on Mayavi and select the "Rename/Merge Character"
option.

<img src="../images/screenplay/041-merge-characters.png" width="66%"/>

Scrite will present a dialog for you to enter the new character name. In that
dialog box, write the name of the character you want to merge this one with.

<img src="../images/screenplay/042-merge-characters.png" width="66%"/>

Now, upon clicking the "Rename" button, you will notice that Scrite recognizes
it as a merge workflow and will ask you to confirm it.

<img src="../images/screenplay/043-merge-characters.png" width="66%"/>

Upon clicking "Yes" in this dialog box, Scrite not only changes Mayavi to Maya
everywhere in the screenplay, but it will also move notes, attachments, and
photos associated with Mayavi with the notes, attachments, and photos of Maya.

> NOTE: This works works best with English names written in Latin charset. If
> you have written your entire Screenplay in other language(s), then Scrite
> can’t properly rename your characters unless an entire word is found with the
> character name in it.

## Preparing For Production

### Custom Scene Numbers

By default, Scrite generates scene numbers automatically and regenerates them if
you change order or insert scenes. 

<img src="../images/screenplay/025-custom-scene-numbers.png" width="100%"/>

You can apply custom numbers (e.g., 1, 1A, 1B) by editing the scene number
field (`Ctrl+Alt+0`). Automatic numbering resumes for scenes without custom
numbers. Custom numbers appear in preview, exported PDFs, and reports.

<img src="../images/screenplay/026-custom-scene-numbers.png" width="100%"/>

Two commands in the [command center](./user-interface.md#command-center) help
when numbering needs a fresh start:

- **Re-evaluate Scene Numbers** works the numbers out again, updating numbers
  like 1A and 2A to match the current order of scenes.
- **Remove user scene numbers** discards all custom numbers and goes back to
  plain sequential numbering.

### Omit Scenes

Sometimes, the entire script is handed over to the production team, who may have
used the scene numbers as stated in the screenplay. Later, you might want to
remove a scene. However, removing a scene alters the scene numbers of all
subsequent scenes, which can be an issue. Instead, you can omit the scene.

<img src="../images/screenplay/051-omit-scene.jpg" width="50%"/>

Omitted scenes appear in the screenplay but are hidden in the UI and generated
PDFs. This reduces the screenplay’s time and page count. You can click the
"Include" button to bring them back.

<img src="../images/screenplay/052-omit-scene.jpg" width="100%"/>

This approach keeps the scene numbers intact while effectively removing the
scene.

### Scenes Without Heading

You can turn off scene headings for specific scenes. Pull out the scene menu and
uncheck "Scene Heading". The editor shows "NO SCENE HEADING". Such scenes are
shown as is in preview and exported as such in PDF and reports.

<img src="../images/screenplay/044-no-scene-heading.png" width="100%"/>

### Scene Type

Many writers, specificially Indian writers, prefer to mark a scene as action,
montage or song scene. This helps them with production planning and more.

<img src="../images/screenplay/026a-scene-type.jpg" width="85%"/>

### Page Breaks

While generating PDF files you can configure Scrite to generate each scene, or
episode, or act on a new page. In addition to that, you can also insert page
breaks before and after scenes. This allows you to bunch a group of scenes in
sequence while generating PDFs.

<img src="../images/screenplay/059-page-breaks.jpg" width="100%"/>

## Layout

### Formatting Paragraphs

You can format paragraph types and have that format applied to all paragraphs of
those types. Go to Settings > Screenplay > Formatting Rules to view and edit the
currently applied rules. 

<img src="../images/screenplay/019-formatting.png" width="100%"/>

Click any paragraph in the preview and alter properties. 

Close the dialog and Scrite applies your formatting rules across all scenes. 

<img src="../images/screenplay/020-formatting.png" width="100%"/>

These formats are used in preview, exported PDFs, and reports.

<img src="../images/screenplay/021-formatting.png" width="100%"/>

Scrite does not apply special formatting to fragments of text (bold, italic,
underline, color) within paragraphs via Formatting Rules. Use [Markup
Tools](./screenplay.md#markup-tools) for inline formatting.

Formatting options are saved with the file and reused each time you open it,
even if another file used different options. Scrite maintains two sets of
formatting options:

1. Default formatting options used for new files.
2. Document‑specific options used for the current file.

Click "Factory Reset" to discard document‑specific options and use defaults.
Click "Make Default" to set current options as your defaults.

<img src="../images/screenplay/022-formatting.png" width="100%"/>

### Text Alignment

Individual action paragraphs can be left aligned, centered, right aligned or
justified using [Markup Tools](./screenplay.md#markup-tools). This is handy for
things like a title card or an on-screen message.

To bring every paragraph back to the alignment set in your formatting rules, run
`Reset text alignment` from the [command
center](./user-interface.md#command-center). This cannot be undone.

<!-- screenshot: alignment buttons in Markup Tools with a centered action line -->

### Page Setup and Watermark

You can configure the page size, and content to show in header & footer of
generated PDFs by opening Settings > Screenplay > Page Setup tab.

<img src="../images/screenplay/053-page-setup.jpg" width="100%">

In the same page you can also configure the watermark to use in generated PDF
files.

#### Watermarks are File Specific

Please note that watermarks are file-specific. This means that any change you
make to watermark settings only applies to the file that is currently open. If
you open another file, the watermark settings wont carry over to that file. Said
in other words, watermark settings are saved along with the file and will be
loaded whenever that file is opened.

You could save modified watermark settings as defaults, so that new documents
created from then on will use those settings.

#### Impromptu Watermarks

While generating PDF of your screenplay or extracting reports, you can change
the watermark text in the [report generation](./reports.md) dialog box.

> NOTE: The ability to configure or turn off watermark is restricted in certain
> subscription plans. Please lookup plan features for more information.

## Moving Text Between Apps

### Copying Scenes In Fountain Format

If your selection includes more than one block of text or an entire scene, ... 

<img src="../images/screenplay/062-copy-full-scene.jpg" width="100%"/>

...then by default, Scrite copies a Fountain representation of the selection
when you trigger Copy `Ctrl+C`.

<img src="../images/screenplay/063-copy-full-scene.jpg" width="100%"/>

The benefit of copying text in Fountain format is that it makes pasting into
Scrite, or 3rd-party screenwriting apps more productive because Fountain
preserves formatting.

However, if you prefer to copy in plain-text, then you can uncheck the `Copy
text in Fountain format` in Settings > Screenplay > Options.

<img src="../images/screenplay/064-copy-full-scene.jpg" width="100%"/>

Copying several scenes from the scene list panel also places a Fountain
representation on the clipboard.

<img src="../images/screenplay/066-copy-many-scenes.jpg" width="100%"/>

The same settings page lets you choose whether headings, characters, actions and
transitions are explicitly marked in copied text, and whether bold, italics and
underline are carried along.

### Pasting Content

Text snippets are pasted inline, much like other apps do.

However if the text on the clipboard contains several blocks of text, then
Scrite parses it as a Fountain file and lets you paste content into a specific
scene. You could also select the `Paste After` option (`Ctrl+Shift+V`) to paste
content after the current scene. This is especially useful while copy/pasting
content to 3rd party apps.

Under Settings > Screenplay > Options you can choose whether pasted plain text
is read as Fountain, whether adjacent action and dialogue paragraphs are merged,
and whether bold, italics and underline are kept.

### Linked Scenes

When you copy and paste scenes within the screenplay editor, Scrite links them
where possible instead of making duplicates. A linked scene appears in two places
in your screenplay, and editing one edits the other. This suits flashbacks and
repeated moments. If you would rather get independent copies, uncheck `When
possible, link scenes while pasting` in Settings > Screenplay > Options.

<!-- screenshot: paste options in Settings -->

### Copy/Pasting Scenes to 3rd Party Apps

After selecting one or more scenes on the scene list panel, you can right click
and copy selected scenes in Fountain format to the clipboard. If the clipboard
has plain text or Fountain, "Paste After" lets you insert it after the current
scene.

This way you can copy content out of Scrite to third party apps, and back.
