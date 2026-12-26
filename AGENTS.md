# AGENTS.md

This file provides guidance to AI assistants and coding agents when working with code in this repository.

## Project Overview

Scrite is an open-source desktop screenwriting application built with Qt/QML. It supports Windows, macOS, and Linux. The codebase targets Qt 6.11+ (the Qt 5 → Qt 6 port is complete and merged to `master`).

## Working Expectations

These are the project's standing rules for any AI assistant (or contributor) working in this repository.

- Plan before any code change: investigate the issue, present the plan, and stop. Only an explicit go-ahead
  after the plan authorizes edits, and only for the plan as presented. Work that spreads to more files, or a
  revised design after new feedback, needs a new plan and a new approval.
- Questions, complaints and bug reports get answers and proposals, not edits. If unsure whether a message is an
  instruction, treat it as a question.
- Do not build the project or create commits on your own initiative. After making changes, report what changed
  and stop. Commit only when explicitly asked, and then: no `Co-Authored-By` or `Signed-off-by` attribution
  lines (commits are already attributed to the author's profile handle, and AI use is stated in the message
  body when it matters, so the line adds no information), the commit message (subject and body) wrapped at
  ~72 columns, and never `git add -f`.
- Confine file changes to Read/Edit/Write-class tools. Do not edit, search or transform files with shell
  scripts (sed/python/etc.). Shell use is limited to plain directory listing and git operations that were
  explicitly requested.

## Build System

The project uses CMake 3.27+ with Qt 6.11+. Open the project in Qt Creator and build, or use the command line:

```bash
cmake -B build -S .
cmake --build build
```

Build artifacts go to `binary/` (not `build/`). The main app lives under `apps/desktop/`.

There are no automated tests — the project relies on manual testing.

## Code Formatting

Uses clang-format with Qt's coding style (WebKit base). Key rules:
- Column limit: 100 characters
- Pointer binds to type: `int *ptr` (not `int* ptr`)
- No namespace indentation
- Braces wrap after class/function/struct declarations, not after control statements

Run formatter: `clang-format -i <file>`

## Code Conventions (C++)

- Write minimal, focused code: the smallest design that satisfies the request, no speculative helpers, flags,
  wrapper layers, and exactly the requested change. Prefer reusing the mechanism an existing code path uses.
- Domain knowledge lives in the class that owns it: provider facts (URLs, commands, capabilities, model names)
  belong in the subclass of the provider's client class, never hardcoded in QML or generic code; nothing about
  one feature is hardcoded inside another feature or shared component.
- Write code without adding comments; at most one short comment before a class declaration.
- Mirror naming conventions; do not introduce invented prefixes (`g_`, `k`, `m_`, `s_`) for globals, constants
  or members. No anonymous namespaces; no new namespaces unless asked; internal helpers are plain classes in
  their own files (without the `*_EXPORT` macro); file-local helper functions are `static`.
- Each `Q_PROPERTY` is a single clang-format-off block immediately followed by its getter, setter and its
  `Q_SIGNAL void xChanged();`. Any other signal goes in a `signals:` block (use `Q_SIGNAL` only for a
  property's NOTIFY). Bool getters and bool-returning functions are named `isXyz`.
- Private members are grouped by type, shortest type name first (int, bool, qint64, QTimer, QString, ...,
  long template types last). Fill structs larger than a few members by field name, never positionally.
- Call own/base-class members as `this->foo()` (in static member functions, `ClassName::foo()`); signals are
  emitted bare (`emit sig()`).
- Do not use `std::sort` on `QList` (known crash); use a selection sort with `qSwap()`.
- Long texts (LLM prompts, long user-facing messages) go into `.prompt`/`.txt` resource files under the owning
  feature's prompts folder, loaded at runtime and registered in CMake RESOURCES; short strings stay inline.

## Architecture

### C++ Backend (`apps/desktop/src/`)

| Module | Purpose |
|--------|---------|
| `core/` | App lifecycle, language engine, user auth, auto-update, crash reporting |
| `document/` | All screenplay data structures, serialization, undo/redo (`UndoHub`), notes, attachments |
| `quick/` | QML bindings, Qt Quick custom items, UI-facing wrappers for document objects |
| `importers/` | Final Draft (.fdx), Fountain, HTML importers |
| `exporters/` | PDF, Final Draft, Fountain, HTML, ODT, text exporters |
| `printing/` | Print support with custom screenplay formatting |
| `reports/` | Character/location reports, statistics |
| `network/` | REST API integration |
| `utils/` | Platform-specific transliteration (separate `.cpp` files per platform) |
| `crashpad/` | Google Crashpad integration and crash recovery dialog |

**Key singleton classes** (all accessed via `::instance()`):
- `ScriteDocument` — the root document model; owns `Screenplay`, scenes, characters
- `User` — authentication and account state
- `LanguageEngine` — multilingual input (Indian and international languages)
- `UndoHub` — application-wide undo/redo stack
- `ScriteDocumentVault` — recent documents management

**Main entry point:** `apps/desktop/main.cpp` → loads `apps/desktop/main.qml`

### QML Frontend (`apps/desktop/qml/`)

The UI is almost entirely QML (Qt Quick). Main structure:

- `main.qml` — application window root
- `ScriteMainWindowContent.qml` — central workspace
- Core editor views: `ScreenplayEditor.qml`, `StructureView.qml`, `NotebookView.qml`, `TimelineView.qml`, `ScritedView.qml`
- `globals/` — QML singletons and app-wide state
- `controls/` — reusable UI components
- `dialogs/` — modal dialogs
- `commandcenter/` — toolbar/command palette
- `floatingdockpanels/` — dockable side panels
- `helpers/` — utility QML components

The `Scrite` QML singleton (defined in `core/`) is the primary bridge between QML and the C++ backend — it exposes `ScriteDocument`, `User`, app settings, and other globals to QML.

### Third-Party Dependencies (`thirdparty/`)

- **KDE Sonnet** (submodule) — spell checking
- **QuaZip** (submodule) — ZIP archive support for `.scrite` files (which are ZIPs)
- **poly2tri** — polygon triangulation (structure canvas)
- **SimpleCrypt** — lightweight encryption
- **OpenSSL** — TLS for network features

## Platform-Specific Notes

- `utils/platformtransliterator_*.cpp` — separate transliteration implementations for Windows, macOS, Linux
- Windows uses Hunspell for spell check; macOS/Windows use native OS spell checking via KDE Sonnet backends
- macOS builds as universal binaries (x86_64 + arm64)
- Packaging scripts: NSIS (Windows), DMG (macOS), AppImage (Linux)

## QML Style Notes

Always use Qt 6 QML APIs — avoid any Qt 5-era deprecated APIs. `SystemPalette` is used for theming colors throughout the UI.

## Code Conventions (QML)

- New files start with the copyright header carrying the author's name and email. When editing an existing
  file, add the new author's name and email as an additional line right after the copyright header.
  Alias only `Qt.labs.platform` (as `Native`, with qualified names such as `Native.MenuItem`); other imports
  stay unaliased.
- File order: `id: root`; properties (required, then readonly, then editable; grouped by type); signals;
  functions; key UI; Actions/ActionHandler/Connections; root signal handlers; `QtObject { id: _private }` last.
  One blank line between sections and between property groups. Functions only used within the file live in
  `_private`. Attached properties (`Layout.*`, `FlickScrollSpeedControl.factor`, `ScrollBar.vertical`,
  `TabSequenceItem.*`, `DelayedProperty.*`, …) form one bunch, placed right after the `id` — after newly
  declared properties, before built-in property assignments.
- Use the `Sct*` controls (SctLabel, SctButton, SctCheckBox, SctComboBox, SctTextField, SctScrollBar, SctMenu,
  SctDialog, ...). Icon buttons are `FlatToolButton` with `Runtime.themedIcon("qrc:/icons/...")` and a tooltip;
  file-type icons come from the `image://fileIcon/<path>` provider. Never use `Shortcut {}` (use `Action` with
  `ActionHandler`/`ActionManager`, except language shortcuts in SctDialog); no `radius` on rectangles.
- List/tree delegates declare `required property` for every model role, `index` and `modelData` they use; they
  use `Abstract*Delegate` bases with file names ending in `Delegate`, are picked via `DelegateChooser` on
  `kind`, and shrink their width by the scrollbar's width whenever the scrollbar is visible.
- Every `Flickable` — and every other item that flicks, such as `ListView` — sets the attached
  property `FlickScrollSpeedControl.factor: Runtime.workspaceSettings.flickScrollSpeedFactor`, and
  `boundsBehavior: Flickable.StopAtBounds` with `boundsMovement: Flickable.StopAtBounds`, as the
  dialogs, lists and views all over `apps/desktop/qml/` and `extra/extensions/` do. A new scrolling
  view is never written without these. Bouncing is never wanted anywhere: `ScrollView` (whose inner
  flickable cannot be addressed from QML without these) is not used for scrollable content — text
  is scrolled by a `Flickable` carrying its editor (see `FlickableTextArea`, `LLMPromptEdit`), and
  other content by a `Flickable` carrying it, always with the three lines above. Never nest a
  Flickable inside another: `SctDialog` already scrolls its content in a no-bounce, speed-controlled
  Flickable of its own (apps/desktop/qml/controls/SctDialog.qml), so a dialog's `content:` is a
  plain layout, never a Flickable wrapping the whole dialog. A `Flickable` never brings a scroll bar
  of its own: wherever a `ScrollView` was replaced by one, attach `ScrollBar.vertical: SctScrollBar { }`.
  A child of a `Flickable` is sized from the Flickable's `id`, never `parent.*`: the child's `parent`
  is the Flickable's content item, whose width/height track `contentWidth`/`contentHeight`, so
  `height: Math.max(parent.height, contentHeight …)` against `contentHeight: child.height` is a
  binding loop that leaves the child blank. (See `FlickableTextArea`, `LLMPromptEdit`.)
- Never hardcode keyboard shortcuts in tooltips or labels; take them from the resolved `Action`
  (`action.shortcut`), resolved once at the owning view and passed down.
- An `SctTextField` with a placeholder but no label clears the placeholder once text is typed:
  `placeholderText: text === "" ? "..." : ""`.
- Dialogs and settings panels are always `SctDialog` launched through a singleton `DialogLauncher` file named
  `*Dialog.qml`; no Cancel button (the title-bar close icon and Esc close the dialog; the footer holds only the
  confirming action). The dialog root never references ids inside `content`/`bottomBar` — expose
  `readonly property alias` on the content root and read it through a null-guarded `contentInstance`.
- Debug logging uses `Gui.log(...)`, never `console.log`/`console.warn`.

## Documentation

User guide lives in `docs/userguide/` (MkDocs). To serve locally:

```bash
cd docs/userguide
pip install mkdocs mkdocs-material mkdocs-video
mkdocs serve
# Open http://127.0.0.1:8000
```
