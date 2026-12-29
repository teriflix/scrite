# Advanced Structuring Tools

This chapter assumes you are familiar with [Structure Tab
basics](./structure.md).

## Stories Have A Shape

The canvas is blank on purpose, so that the arrangement of your cards can follow
the shape of your story. A few ideas to try:

- **Parallel tracks**: if your story runs on two timelines, place them in two
  separate rows or columns and give each its own color. As you sequence scenes
  on the timeline, the arrows show how the story weaves between them.
- **Loops**: place a recurring moment in the middle, with the other scenes
  around it.

<img src="../images/structure-tab/007-two-tracks.jpg" alt="Two color coded tracks of scenes, with arrows weaving between them" width="800"/>

### Repeating A Scene

One scene can appear at several places in your screenplay, as in a story told
from more than one point of view. Drag the same card to the timeline each time
it is needed. All those places share one scene, so anything you write in it shows
up everywhere it appears.

## Sequences

Group scenes that form one unit of story into a sequence, also called a stack.
Stacked cards take up the space of one card, with tabs to bring each scene to
the front.

To stack:

- drag the handle of one card onto another card, or
- select several cards, right-click and choose `Stack`, or
- use `Make Sequence` from the scene menu.

Scenes must be on the timeline and belong to the same act before they can be
stacked. Moving the top card moves the whole stack. To take a card out, drag its
handle onto an empty part of the canvas, or use `Break Sequence`.

<img src="../images/structure-tab/008-stack.jpg" alt="Two stacks of index cards with their tabs" width="800"/>

## Acts And Episodes

Many stories are told in acts. A common three act division gives about a quarter
of the running time to the setup, half to the confrontation and the last quarter
to the resolution. Some writers prefer four or five acts.

Add act breaks (`Ctrl+Shift+B`) and episode breaks (`Ctrl+Shift+P`) from the
toolbar or keyboard. The canvas draws a labelled box around the scenes of each
act, showing how many scenes it holds. In screenplays with episodes, each episode
gets its own box with its acts inside, and act numbering restarts with each
episode.

- Boxes follow their cards as you move them.
- Drag a box to move all its cards together.
- Double-click a box to select all its cards.
- Drag an act break on the timeline to change where the act begins.

<img src="../images/structure-tab/009-act-boxes.jpg" alt="Boxes around the scenes of each act on the canvas" width="473"/>

## Laying Out Cards

The `Layout Options` button arranges cards for you:

- Layout Horizontally
- Layout Vertically
- Flow Horizontally
- Flow Vertically

With cards selected, only those are arranged. Otherwise all cards are.

### Beat Board Layout

Turn on `Beat Board Layout` on the canvas toolbar to have Scrite arrange cards
act by act, and keep them arranged as you insert scenes or move act breaks. While
it is on, cards cannot be dragged around. Turn it off to move them yourself.

<img src="../images/structure-tab/010-beat-board.jpg" alt="The canvas in Beat Board Layout, with one row of cards for each act" width="100%"/>

## Tagging Story Beats

Tags connect your cards to a story structure, so that you can see which beat
each scene serves. Scrite offers beat sheets such as `Classic Story Beats` and
`Hero's Journey`, and you can also [create your own](#your-own-beat-sheet).

Select one or more cards and click `Tag` on the toolbar, or right-click and use
`Tag Groups`. A scene can carry several tags, and the tags appear at the foot of
its card.

<img src="../images/structure-tab/011-tag-menu.jpg" alt="The Tag menu, with a story beat ticked" width="450"/>

### Grouping By Category

The `Grouping Options` button decides what the boxes on the canvas are drawn
around: `None`, `Acts`, or any of your tag categories.

### Your Own Beat Sheet

Choose `Customise` under Grouping Options, or run `Customize Beats` from the
[command center](./user-interface.md#command-center), to edit categories and
beats. You can change them for the current document, or set the default for new
ones. [Templates](./templates.md) come with their own beat sheets.

<img src="../images/structure-tab/012-beats-editor.jpg" alt="The Customise Story Beats dialog" width="800"/>

### Following A Story Thread

Create a category for your story threads or timelines and tag each card with its
thread. Group by that category to see how the threads are spread and paced. To
read one thread on its own, generate a [Screenplay Subset
report](./reports.md#screenplay-subset) filtered by that tag.

## Keywords And Tracks

Keywords are free form labels for anything you want to follow: a prop, a theme,
a subplot. Add them from the card menu, or from the scene menu for several scenes
at once.

Tracks show sequences, story beats and keywords as bars running above the
timeline, and beside the scene list in the screenplay editor. Configure them in
Settings, or with `Configure Screenplay Tracks` in the command center. You can
limit keyword tracks to the keywords you care about.

<img src="../images/structure-tab/013-timeline-tracks.jpg" alt="The timeline, with story beat and sequence tracks above the scenes" width="800"/>

## Index Card Fields

Index card fields prompt you to answer the same questions for every scene. By
default these are Conflict, Emotional Change and Page Target. You can have up to
five, each with a short label and a description.

Right-click a card and choose `Index Card Fields`, or run `Customize Index Card
Fields` from the command center. As with story beats, you can set them for this
document or as the default for new ones.

<img src="../images/structure-tab/014-card-fields.jpg" alt="The Customise Index Card Fields dialog" width="800"/>

## Card View Options

The view options button on the status bar offers:

- **Index Cards**: title, synopsis and fields.
- **Photo Cards**: the [featured
  image](./screenplay-advanced.md#featured-image) of each scene. Drag a photo
  onto a card to set it.
- **Synopsis Cards**: simple synopsis boxes. You can switch to these only while
  the canvas is empty.

<!-- screenshot: 015-photo-cards.jpg, Photo Cards view -->

## Annotations

Annotations add other material to the canvas, such as reference photos, links to
songs or videos, and lines that mark plot points.

Click `New Annotation` on the toolbar, or right-click the canvas and use the
`Annotation` menu. The types are Text, Oval, Image, Rectangle, Website Link,
Vertical Line and Horizontal Line. Move and resize them as you like, and adjust
them in the `Annotation Properties` panel.

You can also drop an image file straight onto the canvas, or select some cards,
right-click and choose `Annotate With Rectangle`.

<img src="../images/structure-tab/016-annotation-properties.jpg" alt="A rectangle on the canvas, with its Annotation Properties panel" width="540"/>

## Exporting The Canvas

Use `Structure Canvas PDF` on the canvas toolbar, or from the Export menu, to
save the canvas as a PDF. It is produced as a single large page. To print it
across several sheets, use the poster printing option of your PDF viewer.

## Canvas Settings

Settings > Structure lets you configure:

- the grid, and the colors of the canvas and grid,
- the default color of new scenes,
- whether the timeline shows a cursor, and whether its blocks show scene
  headings or synopses,
- zoom speed with the mouse wheel,
- the size of the preview thumbnail,
- automatically zooming in on the card you are editing.

## Notebook Alongside Structure

Turn on `Stack Structure & Notebook` in Settings to keep the
[Notebook](./notebook.md) in the Structure Tab, so that notes for the current
scene or character are always at hand.
