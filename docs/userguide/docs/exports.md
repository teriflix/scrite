# Exporting Files

Screenplays written in Scrite can be exported to several formats, each suited
for different purposes:

- [PDF](#pdf) — Share a read-only copy with others
- [Final Draft](#final-draft) — Use with production planning and script
  breakdown software
- [Open Screenplay Format](#open-screenplay-format) — Exchange screenplays
  with other OSF-compatible screenwriting applications
- [Fountain](#fountain) or [Plain Text](#plain-text) — Edit with markdown
  editors
- [Open Document Format](#open-document-format) — Edit in word processing
  software like Microsoft Word, Apple Pages, Google Docs, Zoho Docs, or
  Open/Libre Office
- [HTML](#html) — Publish on your website as a continuous scroll
- [EPUB](#epub) — Read on phones, tablets and e-readers

## Export Menu

When you have a screenplay open in Scrite, click on the Export menu to get a
list of export options.

<img src="../images/exports/001-export-options.jpg"
alt="The Export menu on the toolbar" width="500"/>

Another way to get to export options is by typing `Export` into the [Command
Center](./user-interface.md#command-center).

<img src="../images/exports/002-export-options.jpg"
alt="Export options in the Command Center" width="800"/>

As you can notice the `Ctrl+P` shortcut is assigned to PDF Export by default.
You can assign a shortcut of your choice to all other export options.

## PDF

PDF is the most widely used format for sharing screenplays. It preserves your
screenplay's formatting perfectly across all devices and platforms, making it
ideal for sending to actors, directors, producers, or anyone who needs to read
your script without making changes.

When you select PDF from the [export menu](#export-menu), or [Command
Center](./user-interface.md#command-center), or by using the
[shortcut](./user-interface.md#keyboard-shortcuts) `Ctrl+P`, you will see a
dialog box like this.

<img src="../images/exports/003-pdf-export.jpg"
alt="The Export to PDF dialog" width="700"/>

This dialog box presents several options to customize the way in which you
generate the PDF export. Listed below are the options

|Option|Description|
|------|-----------|
|List characters for each scene|When checked, [character names](./screenplay.md#characters-and-dialogue) are listed below each scene heading in the PDF file.|
|Include title & synopsis of each scene, if available|When checked, [synopsis and title](./screenplay-advanced.md#scene-meta-data) for each scene is included in a box directly below scene heading of each scene.|
|Include featured image for scene, if available|When checked, the [featured image](./screenplay-advanced.md#featured-image) of each scene will be embedded right after the scene heading of each scene.|
|Use scene colors as background for scene headings|When checked, [color assigned to the scene](./screenplay-advanced.md#color-coding-scenes) is used as background to the scene heading in PDF.|
|Include scene comments, if available|When checked, any [comments captured against the scene](./screenplay-advanced.md#comments) will also be included in the PDF file.|
|Include scene content|This is checked by default, and it ensures that [scene content](./quickstart.md#typing-scene-content) is included in the PDF|
|Generate title page|This is checked by default, and it ensures that a properly formatted [title page](./screenplay.md#title-page) is generated as the first page of the PDF|
|Include logline in title page|When checked, it ensures that [logline](./screenplay.md#capturing-the-logline) is included in the title page if the previous option is also checked.|
|Use MORE and CONT'D breaks where appropriate|This is checked by default, and it ensures that dialog paragraphs at page boundaries are broken into two distinct blocks using MORE and CONT'D markers.|
|Include scene numbers|This is checked by default, and it ensures that [scene numbers](./screenplay-advanced.md#custom-scene-numbers) are mentioned against each scene in the generated PDF.|
|Include scene icons|This is checked by default, and it ensures that [scene icons](./screenplay-advanced.md#scene-type) are included next to the scene headings.|
|Use a single font, instead of separate ones for each language|This is checked by default.|
|Always include original dialogue variation|This is checked by default. When a dialogue is showing another [variation](./screenplay-advanced.md#dialogue-variations), the original is printed too.|
|Print each scene on a new page|When checked, each scene is generated on a new page. This option is especially useful when you want to print the PDF file and distribute preproduction work for scenes among various AD teams.|
|Print each act on a new page|When checked, it ensures that each act is generated on a new page in the PDF.|
|Include act breaks|When checked, it ensures that act breaks are clearly stated in the PDF.|

In addition to the checkable options stated above, you can customize the
[watermark text and comment](./screenplay-advanced.md#page-setup-and-watermark) to
optionally include in header or footer for this specific PDF file.

<!-- by hand: 004-pdf-export.jpg is a clean picture. Draw a box around
Watermark and Comment. -->

<img src="../images/exports/004-pdf-export.jpg"
alt="Watermark and comment, at the bottom of the Export to PDF dialog" width="700"/>

Upon clicking the `Generate PDF` button in the export dialog box, a PDF file is
generated and displayed for preview. To save this file, click on the `Save PDF`
button along the bottom bar and select a location to save the file.

<img src="../images/exports/005-pdf-export.jpg"
alt="The PDF preview, with the Save PDF menu open" width="800"/>

> NOTE: Language fonts are bundled into the PDF so that they render exactly as
> displayed on your computer anywhere they get opened. We recommend generating
> PDFs with watermark to make it difficult for anybody to plagiarize your work.

## Final Draft

Writers sometimes use multiple screenwriting apps while building their story.
With the Final Draft export option, we make it easy for writers to move between
various apps. FDX files exported from Scrite preserve a lot of formatting and
meta‑data. This also means that files imported from other FDX‑compatible apps
will retain formatting as well. The whole Final Draft export/import feature is
there to support the writer’s choice.

When you select Final Draft from the [export menu](#export-menu), or [Command
Center](./user-interface.md#command-center), you will see a dialog box like
this.

<!-- by hand: 006-final-draft.jpg is a clean picture. Draw an arrow to
Change path, because the text below refers to it. -->

<img src="../images/exports/006-final-draft.jpg"
alt="The Export to Final Draft dialog" width="700"/>

By default files exported are stored in the Downloads folder within your HOME
directory, but you can select any path you like by clicking on the `Change Path`
link as pointed out in the screenshot above.

> FDX files exported by Scrite are compatible on versions up to Final Draft 13.

You can change the file name in the field provided for that, and optionally
configure the following additional options:

|Option|Description|
|------|-----------|
|Explicitly mark text-fragments of different languages|When checked, Scrite will mark text-fragments for each language and assign a font for use while rendering it in Final Draft app. Please note that it is not possible to embed fonts into FDX files, so it is possible that the Final Draft app itself may not use the suggested font. If unchecked, then Final Draft will use a single font for all languages which is typically `Courier Final Draft`.|
|Include scene synopsis|When checked, Scrite will include scene synopsis for each scene wherever available.|

Click on the `Export` button in the dialog box to export the FDX file. Typically
Scrite will launch a `Finder` or `File Explorer` window with the exported file
selected, so that you can quickly open it in another app.

<img src="../images/exports/007-final-draft.jpg"
alt="The exported file in Final Draft" width="100%"/>

At any point you can [import the changed Final
Draft](./imports.md#drag-and-drop) file back into Scrite and continue
working on it. Successive export & imports will not result in loss of screenplay
content itself, but may lead to loss of other meta data like notes, tags and so
on.

## Open Screenplay Format

The [Open Screenplay Format](https://github.com/OpenScreenplayFormat/osf-sdk)
(OSF) is an open XML-based standard designed to make screenplays interoperable
across different screenwriting applications. Exporting to OSF lets you move your
screenplay to any other OSF-compatible tool without losing scene structure or
formatting.

When you select Open Screenplay Format from the [export menu](#export-menu), or
[Command Center](./user-interface.md#command-center), you will see a dialog box
with the following options.

|Option|Description|
|------|-----------|
|Include scene synopsis.|When checked, the synopsis for each scene is embedded in the exported OSF file wherever available.|
|Include scene notes.|When checked, notes attached to each scene are embedded in the exported OSF file wherever available.|

Both options are checked by default. Once you are done with the configuration,
click the `Export` button. Scrite will write an `.xml` file and typically launch
a `Finder` or `File Explorer` window with the exported file selected, so that
you can quickly open it in another app.

At any point you can import the OSF file back into Scrite using the
[import](./imports.md) options. Successive export and import round-trips
preserve screenplay content and structure, though Scrite-specific metadata such
as tags, colors, and notebook notes are not part of the OSF format and will not
be retained.

> OSF files exported by Scrite conform to the Open Screenplay Format
> specification. Compatibility with a specific third-party application depends
> on that application's level of OSF support.

## Fountain

The [Fountain](https://www.fountain.io) export makes it easy to work with
screenwriting apps that may not support the FDX format. By exporting to
Fountain, you can keep your script in a plain‑text, markdown‑style format that
is widely supported by many writing tools, ensuring smooth collaboration and
flexibility. Importantly, Fountain preserves formatting even when using Indic
languages, making it a reliable choice for multilingual scripts.

When you select Fountain from the [export menu](#export-menu), or [Command
Center](./user-interface.md#command-center), you will see a dialog box like
this.

<img src="../images/exports/008-fountain.jpg"
alt="The Export to Fountain dialog" width="700"/>

You can change the file name in the field provided for that, and optionally
configure the following additional options:

|Option|Description|
|------|-----------|
|Use ., @, !, > to explicitly mark scene heading, character, action and transitions.|When checked, Scrite ensures the use of proper [Fountain syntax](https://fountain.io/syntax/) for marking each paragraph type. This is especially useful if your screenplay uses non-English languages.|
|Use *, ** and _ to highlight italics, bold and underlined text.|When checked, Scrite marks texts formatted as bold, italics and underline.|
|Include title page fields|This is checked by default, and it writes your title page details at the top of the Fountain file.|
|Include act breaks|This is checked by default.|
|Include episode breaks|This is checked by default.|

Once you are done with the configuration options, you can either click on the
`Export` option to export to a file, or click on the `Copy to Clipboard` option
to copy a fountain representation of your entire screenplay to the clipboard.
This is especially useful if you just want to paste the content to another app.

When exported, typically Scrite will launch a `Finder` or `File Explorer` window
with the exported file selected, so that you can quickly open it in another app.

<img src="../images/exports/009-fountain.jpg"
alt="The exported file in a Fountain app" width="100%"/>

At any point you can [import the changed Fountain
File](./imports.md#drag-and-drop) back into Scrite and continue
working on it. Successive export & imports will not result in loss of screenplay
content, however you may need to reformat in parts occasionally.

## Plain Text

The plain‑text export does not use explicit markers for paragraph formatting
like Fountain does, but it relies on indentation to give the text file a
screenplay‑like appearance. This makes it easy to read and edit in any text
editor while still preserving the overall structure of the script.

When you select Text File from the [export menu](#export-menu), or [Command
Center](./user-interface.md#command-center), you will see a dialog box like
this.

<img src="../images/exports/010-plain-text.jpg"
alt="The Export to Text File dialog" width="700"/>

You can change the file name in the field provided for that, and optionally
configure the following additional options:

|Option|Description|
|------|-----------|
|Number of characters per line|The column width to use while generating text files. Scrite wraps texts to the next line once this character limit is reached.|
|Include scene numbers|When checked, scene numbers are included in the text file.|
|Include episode and act breaks|When checked, act and episode breaks are included in the text file.|
|Include scene synopsis.|When checked, scene synopsis if available will be included in the text file.|

Once you are done with the configuration options, you can either click on the
`Export` option to export to a file, or click on the `Copy to Clipboard` option
to copy a plain text representation of your entire screenplay to the clipboard.
This is especially useful if you just want to paste the content to another app.

When exported, typically Scrite will launch a `Finder` or `File Explorer` window
with the exported file selected, so that you can quickly open it in another app.

<img src="../images/exports/011-plain-text.jpg"
alt="The exported file in a text editor" width="774"/>

At any point you can [import the changed text
file](./imports.md#drag-and-drop) back into Scrite and continue
working on it. Successive export & imports will not result in loss of screenplay
content, however you may need to reformat in parts occasionally.

> NOTE: While Scrite encodes exported text in UTF-8, not all plain-text viewers
> and editors render unicode fonts properly. Please refer to the documentation
> and support of third party text viewer or editor software for more
> information.

## Open Document Format

The Open Document Format (ODF) export gives users the flexibility to work with
professional word‑processing applications such as Microsoft Word, OpenOffice,
Google Docs, and others. The exported file retains the screenplay’s structure
and formatting, allowing writers to edit, annotate, and collaborate in familiar
office environments.

When you select Open Document Format from the [export menu](#export-menu), or
[Command Center](./user-interface.md#command-center), you will see a dialog box
like this.

<img src="../images/exports/012-odf.jpg"
alt="The Export to Open Document Format dialog" width="700"/>

You can change the file name in the field provided for that, and optionally
configure the following additional options:

|Option|Description|
|------|-----------|
|List characters for each scene|When checked, [character names](./screenplay.md#characters-and-dialogue) are listed below each scene heading in the ODT file.|
|Include title & synopsis of each scene, if available|When checked, [synopsis and title](./screenplay-advanced.md#scene-meta-data) for each scene is included directly below scene heading of each scene.|
|Include featured image for scene, if available|When checked, the [featured image](./screenplay-advanced.md#featured-image) of each scene will be embedded right after the scene heading of each scene.|
|Use scene colors as background for scene headings|When checked, [color assigned to the scene](./screenplay-advanced.md#color-coding-scenes) is used as background to the scene heading in ODT.|
|Include scene comments, if available|When checked, any [comments captured against the scene](./screenplay-advanced.md#comments) will also be included in the ODT file.|
|Include scene content|This is checked by default, and it ensures that [scene content](./quickstart.md#typing-scene-content) is included in the ODT|
|Use a single font, instead of separate ones for each language|This is checked by default.|
|Include scene numbers|When checked, [scene numbers](./screenplay-advanced.md#custom-scene-numbers) are mentioned against each scene in the generated ODT.|
|Print each scene on a new page|When checked, each scene starts on a new page. This is turned off if act breaks are included or printed on a new page.|
|Print each act on a new page|When checked, each act starts on a new page, and act breaks are included.|
|Include act breaks|When checked, act breaks are stated in the document.|

Once you are done with the configuration options, you can click on the `Export`
option to export to an ODT file. Typically, Scrite will launch a `Finder` or
`File Explorer` window with the exported file selected, so that you can quickly
open it in another app.

<img src="../images/exports/013-odf.jpg"
alt="The exported file in a word processor" width="100%"/>

At the moment it is not possible to import an ODT or DOCX file in Scrite.
However, you can copy a plain-text representation of the entire screenplay to
the clipboard and use the [New from Clipboard](./imports.md#new-from-clipboard)
option to import the copied text into Scrite.

> NOTE: While Scrite encodes formatting options in the generated ODT file, you
> may notice formatting errors when the file is opened in a third party app.
> Please refer to the documentation and support of third party text viewer or
> editor software for more information.

## HTML

Exporting to HTML is ideal for publishing a screenplay directly on a website.
The resulting file preserves the layout and formatting of the script while being
lightweight and web‑friendly, making it easy to embed or link to from a site.

When you select HTML from the [export menu](#export-menu), or [Command
Center](./user-interface.md#command-center), you will see a dialog box like
this.

<img src="../images/exports/014-html.jpg"
alt="The Export to HTML dialog" width="700"/>

You can change the file name in the field provided for that, and optionally
configure the following additional options:

|Option|Description|
|------|-----------|
|Include scene numbers|When checked, it ensures that [scene numbers](./screenplay-advanced.md#custom-scene-numbers) are mentioned against each scene in the generated HTML.|
|Export with scene colors|When checked, [color assigned to the scene](./screenplay-advanced.md#color-coding-scenes) is used as background to the scene heading in HTML.|
|Include title page|This is checked by default.|
|Export font files and reference them|This is checked by default. Only fonts built into Scrite are exported.|
|Embed fonts and images in the HTML file|This is checked by default, and produces a single self-contained HTML file.|
|Make the HTML mobile friendly|This is checked by default. Text reflows to fit the width of the screen, instead of being laid out on a fixed size page.|

Once you are done with the configuration options, you can click on the `Export`
option to export to an HTML file. Typically, Scrite will launch a `Finder` or
`File Explorer` window with the exported file selected, so that you can quickly
open it in a browser. 

<!-- by hand: 015-html.jpg still shows another screenplay. Export Shuddhi with
Embed fonts and images turned off, and show the HTML file and its resources folder. -->

> If you turn off `Embed fonts and images in the HTML file`, a resources folder
> is generated next to it, with the fonts referenced in the HTML file. When you distribute or upload the HTML to a site,
> please ensure that the resources folder is also placed on the server in the same
> folder as the `.html` file. <img src="../images/exports/015-html.jpg"
> width="40%"/>

<img src="../images/exports/016-html.jpg"
alt="The exported file in a browser" width="100%"/>

You can also [import an HTML file](./imports.md#import-option) into Scrite.

> NOTE: While Scrite encodes formatting options in the generated HTML file, you
> may notice formatting errors when the file is opened in certain browsers.

## EPUB

EPUB is the format of e-books. Export to it when you, or your readers, want to
read the screenplay comfortably on a phone, tablet or e-reader.

|Option|Description|
|------|-----------|
|Include scene numbers|When checked, scene numbers are included.|
|Export with scene colors|When checked, scene colors are used for scene headings.|
|Include title page|This is checked by default. The cover photo of your title page, if any, becomes the cover of the e-book.|

<img src="../images/exports/017-epub-export.jpg"
alt="The Export to EPUB dialog" width="700"/>

<img src="../images/exports/018-epub.jpg"
alt="The exported file in an e-book reader" width="100%"/>

## Persistent Export Options

Checkable options in each of the export dialog boxes are persistent across
multiple use and sessions. This means if you have checked the `Generate title
page` option in [PDF Export](#pdf) dialog box, it will remain checked in
all future use of the same. This is done to save you the burden of having to
configure export options each time.

File name, comment and watermark texts however are not persistent.