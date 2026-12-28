# Reports

Scrite’s **Reports** lets you generate ready‑made, exportable summaries of your screenplay from a
variety of perspectives. Most reports can be exported as a PDF or ODT file (and some as XLSX) and are
designed to help you analyze, share, or present your work.

 - [Character Report](#character-report) – an extract of dialogues for one or more selected
   characters.
 - [Character Screenplay](#character-screenplay) – an extract of scenes in which the chosen
   characters appear, with their dialogue highlighted in yellow.
 - [Location Report](#location-report) – an extract of all locations used and the scenes in which
   they appear.
 - [Notebook Report](#notebook-report) – an extract of all story, scene, and character notes captured
   in the Notebook.
 - [Scene‑Character Matrix](#scenecharacter-matrix) – table showing which characters appear in each
   scene.
 - [Scene Metadata Report](#scene-metadata-report) – spreadsheet (XLSX) listing every scene's
   heading, page number, page length, screen time, tags, keywords, and characters.
 - [Screenplay Subset](#screenplay-subset) – an extract of a manually selected subset of scenes or
   of scenes that match specific keywords, beats, or episodes.
 - [Statistics Report](#statistics-report) – Single‑page PDF with visual charts (action‑to‑dialogue
   ratio, location distribution, character presence, timeline, pacing, etc.).
 - [Two‑Column Report](#twocolumn-report) – PDF/ODT of the screenplay in a two‑column audio‑video
   format.

## Reports Menu

When you have a screenplay open in Scrite, click on the Reports menu to get a list of report options.

<img src="../images/reports/001-reports-menu.jpg"
alt="The Reports menu on the toolbar" width="500"/>

Another way to get to report options is by typing `Reports` in the [Command
Center](./user-interface.md#command-center).

<img src="../images/reports/002-report-options.jpg"
alt="The Command Center, listing the reports" width="800"/>

You can assign a shortcut of your choice to frequently used reports to invoke them quickly.
Additionally, certain reports can be invoked from a scene or character context. We'll look into all
those details in one or more sections below.

## Layout of Report Configuration Dialogs

Reports can be finely configured before generating files. Unlike exports, the configuration dialog
boxes for reports are a bit more elaborate in that they present options across one or more pages.

<img src="../images/reports/003-dialog-box-layout.jpg"
alt="The pages of a report dialog" width="800"/>

We will not be going through each option in every report within this chapter, but we will broadly
present the kind of options available in each report. We encourage you to switch pages in a report
configuration dialog box to explore all options available.

In general:

- The **Basic** page lets you select the file type, and specify watermark and comment texts
  for use in PDF. Most reports offer PDF and ODT. Scene Character Matrix and Scene Metadata offer PDF
  and spreadsheet (XLSX) instead.
- The **Options** page lets you toggle one or more options to control report generation
- Other pages let you filter or lookup aspects of the screenplay to include in the report.

## Character Report

Exports a PDF/ODT containing all dialogues for one or more selected characters. Useful for reviewing
a character’s voice or for creating a character‑specific script.

Upon invoking this report in the menu or command center, you can switch to the Characters tab to
select one or more characters whose dialogues you want included in the report.

<img src="../images/reports/004-character-report.jpg"
alt="The Character Report dialog, with two characters selected" width="800"/>

Hit the `Generate` button once you've selected characters to include to see a preview of the report.

<img src="../images/reports/005-character-report.jpg"
alt="The preview of a Character Report" width="100%"/>

The preview can then be saved to disk using the `Save PDF` option in the dialog box footer bar.

You can choose whether the report includes scene headings, dialogues and character notes. If you use
[dialogue variations](./screenplay-advanced.md#dialogue-variations), the original dialogue is included
alongside the current one in PDF, unless you turn that off.

This report, and others that support filtering by character names, can be invoked by clicking on the
character name bubble as well.

<img src="../images/reports/006-character-report.jpg"
alt="The menu of a character, with Character Report highlighted" width="740"/>

## Character Screenplay

Creates a PDF/ODT that lists every scene in which the chosen characters appear, with their dialogue
highlighted in yellow. Great for quick reference or for sending a focused script to collaborators.

Upon invoking this report in the menu or command center, you can switch to the Characters tab to
select one or more characters whose dialogues you want included in the report.

<img src="../images/reports/007-character-screenplay.jpg"
alt="The Character Screenplay dialog, with two characters selected" width="800"/>

To further filter for scenes that match a keyword or story beat, you can switch to the `Keywords`
and `Tags` page.

<img src="../images/reports/008-character-screenplay.jpg"
alt="The Character Screenplay dialog, with its Tags page" width="800"/>

Similarly, if you are working on a multi-episode screenplay switch to the `Episodes` page and select
the episodes you want to filter.

Hit the `Generate` button once you've configured all options.

<img src="../images/reports/009-character-screenplay.jpg"
alt="The preview of a Character Screenplay, with dialogues in yellow" width="100%"/>

The preview can then be saved to disk using the `Save PDF` option in the dialog box footer bar.

This report, and others that support filtering by character names, can be invoked by clicking on the
character name bubble as well.

<img src="../images/reports/010-character-screenplay.jpg"
alt="The menu of a character, with Character Screenplay highlighted" width="740"/>

## Location Report

Generates a PDF/ODT that lists all locations used in the screenplay and the scenes in which they
appear. Handy for production planning and location scouting.

Upon invoking this report in the menu or command center, you will see a dialog box like this. This
is a very simple report so there aren't many options to configure.

<img src="../images/reports/011-location-report.jpg"
alt="The Location Report dialog" width="800"/>

Hit the `Generate` button to generate the report.

<img src="../images/reports/012-location-report.jpg"
alt="The preview of a Location Report" width="100%"/>

The preview can then be saved to disk using the `Save PDF` option in the dialog box footer bar.

If you select Open Document Format in the report dialog box, then Scrite will generate an ODT file for
you with the same contents.

<img src="../images/reports/013-location-report.jpg"
alt="A Location Report opened in a word processor" width="100%"/>

## Notebook Report

Exports a PDF/ODT that compiles all notes from the Notebook, including story, scene, and character
annotations. Ideal for keeping a single source of truth for all research and ideas.

<img src="../images/reports/014-notebook-report.jpg" width="100%"/>

By default the whole notebook is printed. To print only parts of it, tick them in the report dialog.
You can also start each act, episode or note on a new page.

More information about this report is in the chapter on [Notebook
Tab](./notebook.md#notebook-report).

## Scene‑Character Matrix

Produces a PDF or spreadsheet (XLSX) table that shows which characters appear in each scene. Useful
for tracking character presence and balancing scenes, and during production planning.

Upon invoking this report in the menu or command center, you will see a dialog box like this. 

<img src="../images/reports/015-scene-character-matrix.jpg"
alt="The Scene Character Matrix dialog" width="800"/>

By default all characters are selected, but you can shortlist only a subset of characters if you
like.

The report is saved as a spreadsheet by default. To see a preview, choose PDF on the Basic page before
you hit `Generate`. The PDF report looks like this.

<img src="../images/reports/016-scene-character-matrix.jpg"
alt="The preview of a Scene Character Matrix" width="100%"/>

With the spreadsheet format, Scrite saves an XLSX file, which can then be opened in any spreadsheet
app.

<img src="../images/reports/017-scene-character-matrix.jpg"
alt="A Scene Character Matrix opened in a spreadsheet app" width="100%"/>

## Scene Metadata Report

Generates a spreadsheet (XLSX) — or, optionally, an A3 landscape PDF — that lists every scene in the
screenplay as a row with its key metadata in columns. This is the go‑to report for production
breakdowns, script analysis, and sharing structured scene data with a production team.

### Always‑present columns

| Column | Description |
|--------|-------------|
| **INT/EXT** | Whether the scene is interior, exterior, or another location type |
| **Location Name** | The location from the scene heading |
| **Time of Day** | The time‑of‑day (DAY, NIGHT, etc.) from the scene heading |
| **Scene #** | The resolved scene number |

When the screenplay contains **acts**, an **Act #** column is automatically added. When it contains
**episodes**, an **Episode #** column is added as well.

### Optional columns

The following columns are included by default but can be individually toggled off in the **Columns**
section of the report configuration dialog:

| Column | Description |
|--------|-------------|
| **Synopsis** | The scene synopsis text |
| **Formal Tags** | The structural groups/tags assigned to the scene |
| **Keywords** | Free‑form keywords attached to the scene |
| **Start Page** | The page number on which the scene starts |
| **Page Count (1/8)** | The scene length expressed in 1/8‑page units |
| **Scene Time** | The estimated screen time for the scene |
| **Characters** | Comma‑separated list of characters who appear in the scene |

### Output format

By default the report is saved as an **XLSX** spreadsheet. Columns are auto‑sized to fit their
content; the Synopsis column uses word‑wrap so long synopses remain readable. If you switch the
format to PDF, the report is rendered on **A3 landscape** pages to accommodate the wide table.

<img src="../images/reports/018-scene-metadata-report.jpg"
alt="A Scene Metadata Report opened in a spreadsheet app" width="100%"/>

## Screenplay Subset

Creates a PDF/ODT of a selected subset of scenes. You can choose scenes manually or automatically
include scenes that match specific keywords, beats, or episodes.

A typical use case of this report is to extract scenes for a specific location. In the configuration
dialog for this report, switch to the `Scenes` page and enter the location name in the filter above
to get a filtered set of scenes. Then hit `Select All` to select them.

<img src="../images/reports/019-screenplay-subset-report.jpg"
alt="The Screenplay Subset dialog, with scenes of one location selected" width="800"/>

Then hit the `Generate` button to generate a PDF of just the selected scenes.

<img src="../images/reports/020-screenplay-subset-report.jpg"
alt="The preview of a Screenplay Subset" width="100%"/>

Another way to generate this report is by selecting a bunch of scenes on the [scene list
panel](./screenplay.md#scene-list-panel), and invoking this report from the `Reports` option of the
context menu.

<img src="../images/reports/021-screenplay-subset-report.jpg"
alt="Selected scenes in the scene list, with Screenplay Subset in the menu" width="800"/>

Scenes selected on the scene list panel will already show up checked in the dialog box. You can
configure more options if you like and generate the report from there.

## Two‑Column Report

Generates a PDF/ODT that presents the screenplay in a two‑column audio‑video format, making it
easier to read on screens or to use as a cue sheet.

This report is much like the [screenplay subset report](#screenplay-subset), except it generates
output in two column format. You can pick from one of the layouts listed in the configuration dialog
box, and even customise the space distribution between the columns.

<img src="../images/reports/022-two-column-report.jpg"
alt="The Two Column Report dialog, with its layouts" width="800"/>

Upon generating the report you will notice that the entire screenplay is presented in a two column
format, with all the visuals in the left column and the dialogues in the right column.

<img src="../images/reports/023-two-column-report.jpg"
alt="The preview of a Two Column Report" width="100%"/>

As with the Character Report, the original version of a dialogue with
[variations](./screenplay-advanced.md#dialogue-variations) is included in PDF by default.

## Statistics Report

Outputs a single‑page PDF with visual charts that display key metrics such as action‑to‑dialogue
ratio, location distribution, character presence, timeline, pacing, and more. Great for quick
analytics.

The configuration dialog box for this report lets you pick characters and locations to include. By
default the report picks up to 6 most prominent characters and locations.

<img src="../images/reports/024-statistics-report.jpg"
alt="The Statistics Report dialog" width="800"/>

Upon hitting the `Generate` button you will get a one-page PDF that looks like this.

<img src="../images/reports/025-statistics-report.jpg"
alt="A Statistics Report" width="730"/>

By making use of graphs this one single page communicates the ratio of action to dialog, interior to
exterior scenes, time distribution between various acts and story beats, pacing of scenes, the way
in which character presence and location occupancy is spread across the entire timelength of the
screenplay.
