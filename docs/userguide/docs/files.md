# File Management

The basic file operations in Scrite have already been described in the [Quick
Start](./quickstart.md) and [User Interface](./user-interface.md) chapters. In
this chapter we will look at a few nuances.

## Shortcuts

The following table lists all shortcuts related to file operations in Scrite.

|Shortcut|Description|
|--------|-----------|
|`Ctrl+O`|*Open File*: Launches [Home Screen](./quickstart.md#home-screen). You can open a file from [Scriptalay](./scriptalay.md), [Recent Files](#recent-files) list or from the disk|
|`Ctrl+N`|*New File*: Launches [Home Screen](./quickstart.md#home-screen). You can start a new file from a [template](./templates.md), or [clipboard](./imports.md#new-from-clipboard).|
|`Ctrl+Shift+O`|*Scriptalay*: Launches [Home Screen](./quickstart.md#home-screen) and switches to the [Scriptalay](./scriptalay.md) page if it's not already visible.|
|`Ctrl+S`|*Save File*: Saves the currently open file. If the file is being saved for the first time, a file dialog is displayed to ask for folder & file name.|
|`Ctrl+Shift+S`|*Save As*: Always shows a file dialog box to ask for a new name to save the file|
|`Ctrl+W`|*Close File*: Closes the current file and loads a blank document with one empty scene|

> NOTE: Replace `Ctrl` with `Cmd` on macOS.

## Command Center

Each of the actions listed above can also be accessed from the [Command
Center](./user-interface.md#command-center). Additionally, there are a few more
options you can lookup in the command center by typing one or more of the
following keywords.

|Keyword|Description|
|------|-----------|
|Protect Document|Allow edits on this document by only a few people, more about this in the [Shield](#shield) section.|
|Import|Import a screenplay from Fountain, Final Draft or Plain Text files.|
|Open Backup Copy|[Load a backup](#loading-a-backup) of the currently open file.|
|Recover|Recover an unsaved document from the [vault](#vault).|
|Reveal Backups Folder|Open the folder holding [backups](#backups) of the current file.|
|Manage Backups|See which screenplays have [backups](#managing-backups), and delete the ones you no longer need.|
|Recent...|Just typing Recent in the command center lists up to 10 recently opened files, and you can quickly select from them. Alternatively, you can also type author name or a couple of words from the title or logline in the command center, and it will shortlist relevant options for you from Scriptalay, Templates and Recent Files|

> NOTE: Aside from recent files, you can assign a shortcut of your choice to
> each of the above commands.

## Recent Files

Scrite lists up to 10 recent files in the [Home
Screen](./quickstart.md#home-screen). You can hover over any of the recently
opened files to see the cover page, logline and authors. Simply click on a file
you want and have Scrite open it. It's that simple.

To configure the contents of the recent files list, click on the edit icon.

<!-- by hand: 001-recent-files.jpg is a clean picture. Mark the edit icon next to Recent Files. -->

<img src="../images/files/001-recent-files.jpg"
alt="Recent files on the Home Screen, with the edit icon next to the title" width="800"/>

In the resulting dialog box, you can remove one or more files from the list.

<img src="../images/files/002-recent-files.jpg" width="85%"/>

## Auto Save

Scrite auto‑saves documents every 60 seconds by default. Auto‑save kicks in only
after you save your work to a `.scrite` file once.

You can toggle auto‑save and change the interval in Settings → Application.

<img src="../images/files/003-auto-save.jpg"
alt="Application options in Settings, with Auto Save and Backup Options" width="800"/>

## Backups

Every time a file is saved either manually, or as a result of [auto
save](#auto-save), Scrite keeps a backup. A file that has not changed is not
backed up again.

### Where Backups Are Kept

Choose one of the following under `Backup Options` in Settings → Application:

- a visible `Scrite Backups` folder next to your screenplay (the default),
- Scrite's own data folder, or
- a folder of your choice.

### How Long They Are Kept

Scrite keeps more of your recent work and thins out older backups:

- from the last 3 hours, backups at least 5 minutes apart,
- between 3 and 24 hours old, one per hour,
- older than that, one per day.

Daily backups are kept for one month by default. You can choose anything from one
week to three months. The newest backup is never removed.

<img src="../images/files/004-backup-options.jpg"
alt="Backup Options, with where to store backups and how long to keep them" width="800"/>

> **NOTE**: If you used an earlier version of Scrite, your old `<name> Backups`
> folders are copied into the new arrangement. Scrite tells you what it copied
> and asks whether to keep or delete the old folders.

> **NOTE**: `Save As` gives the new file its own identity, so a copy does not
> share backups with the original.

### Managing Backups

The Backup Options dialog shows how much space the backups of the current
screenplay take, and lets you reveal or delete them. Click `Manage All Backups ...` to list every
screenplay that has backups, with sizes, so that you can delete the ones you no
longer need.

<img src="../images/files/005-manage-backups.jpg"
alt="The Manage Backups dialog" width="780"/>

## Loading a Backup

Whenever you open a file the toolbar shows an icon for loading a backup copy of
that file.

<img src="../images/files/006-loading-a-backup.jpg"
alt="The Open Backup Copy icon on the toolbar, with its tooltip" width="550"/>

Click it to open a dialog and select a backup to load in a new or the current
window. Backups are grouped by how old they are.

<img src="../images/files/007-loading-a-backup.jpg"
alt="The Select a Backup to Load dialog" width="639"/>

> NOTE: Backups load anonymously—you must save them explicitly with a new file
name, and they won’t overwrite the source file.

## Vault

Did you ever face a situation where you wrote something, but forgot to save it?
Worry not - happens to the best of writers! Scrite keeps a copy of your unsaved
files in the vault from which you can recover. 

The vault can be accessed from the [Home Screen](./quickstart.md#home-screen) or
by typing Recover in the [Command Center](#command-center).

<img src="../images/files/008-vault.jpg"
alt="The Recover option on the Home Screen, highlighted" width="798"/>

Files recovered from the vault are opened anonymously and have to be saved to
disk explicitly.

> NOTE: Vault only keeps a copy of files that have *not* been saved even once. 

## Lock File
Scrite creates a .lock file next to your document every time it is opened. This
is done to ensure that a second instance of Scrite doesn’t open the same
document and cause read-write-locks, or worse corrupt your document.

This .lock file is automatically deleted when you close the Scrite app or open
another document in it. In odd cases where the .lock file was not removed you
will see an error message like this:

<img src="../images/files/009-lockfile.jpg" width="65%"/>

As the dialog box suggests,

- First verify that there are no other instances of Scrite either in your
  computer or elsewhere (over the network) where the document in question is
  opened.
- Click “Ok” on the dialog box.
- Scrite would have launched File Explorer (on Windows), Finder (on macOS) or
  File Manager (on Linux) where the lock file in question can be found. If you
  don't see it, check if they are opened in a background window. Go ahead and
  delete the .lock file manually.
- You can then come back and reopen the document and it should work fine.

*If you see this message all the time*, then it's possible that Scrite isn’t
closing properly or that you are saving directly on a cloud-synced folder and
the syncing of files across devices is not working properly. Try saving your
Scrite file on a local folder and check again.

## Shield

By default Scrite stores screenplays in an interoperable format as described in
this [page here](https://www.scrite.io/interoperable-document-format/). This
means anybody can unpack the contents of the Scrite document and further process
its contents. This ensures easy integration with other tools, and even custom
tools written by studios and independent software developers.

If you want to prohibit anybody from opening your Scrite document, and ensure
that it opens only on those systems where your email-id is used to activate the
Scrite installation, then you can use the Shield feature to lock your
screenplays.

Click on the shield icon on the bottom left corner of the screenplay editor.

<img src="../images/files/010-shield.jpg"
alt="The shield icon on the status bar, with its tooltip" width="550"/>

This launches a dialog box where you can toggle protection, to lock the
screenplay so it can only be opened on devices where Scrite is activated using
your email-id.

<!-- by hand: 011-shield.png is the old picture. Retake the Shield dialog, hide the
email address in it, and label the switch and the collaborators. -->

<img src="../images/files/011-shield.png" width="100%"/>

Optionally, you can add email ids of one or more collaborators who you want to
hand-pick and permit opening the file. This means that the file can now be
opened on devices with Scrite activated using either your email-id or any one of
your collaborator’s email ids.

> Note: Adding a collaborator here doesn't mean Scrite will automatically share
> the screenplay with your collaborators. You will still have to explicitly
> share the file with them via email or cloud storage services like Google
> Drive, OneDrive etc. Please also note that collaborators added thus cannot
> edit the file in real time, since [we do not support
> that](#no-real-time-collaboration) just yet.

If anybody else attempts to open the screenplay, they will see this message.

<img src="../images/files/012-shield.png" width="60%"/>

Once locked, the shield icon on the status bar shows up as checked.

<!-- by hand: 013-shield.png is the old picture. A clean one without a label is in
screenshots/to-label/013-shield.jpg. Label the shield icon at its left end. -->

<img src="../images/files/013-shield.png" width="85%"/>

At any time, you can turn off Shield protection for your files by going back to
the shield dialog box.

Please note that your collaborators will not be able to turn off shield, or add
additional collaborators. That right rests only with you.

> NOTE: By turning on Shield, contents of your screenplay, notebook and
> structure tabs will be encrypted. However, photos and attachments in notebook
> and the title page will not be encrypted. In a future version we hope to
> encrypt them as well. Please be aware that while our encryption keys are not
> public, we do not guarantee that the encryption mechanism is hack-proof. It is
> possible that someone may be able to decrypt the contents of your file, but we
> imagine that it isn’t too easy to do so.

## No Real-Time Collaboration

Scrite does not offer real time collaborative editing yet. We hope to build
support for that in a future update.