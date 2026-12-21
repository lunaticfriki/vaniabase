# `frontend` — the app

A Flutter web app: the visual front door to the catalog described in
[core-domain.md](core-domain.md), talking directly to Firebase Auth and
Cloud Firestore — there is no custom backend in between. It owns its own
application/infrastructure/presentation layers on top of the shared
`core` domain.

## Pages and navigation

Routing is `go_router` (`app_router.dart`), gated by one rule: signed
out and not already on `/login` or `/signup` → redirected to `/login`;
signed in and on one of those two → redirected to `/`. That check runs
on every navigation (it's wired to `SessionStateService`'s stream via
`GoRouterRefreshStream`), so logging out mid-session immediately kicks
the user back to `/login` rather than leaving a stale authenticated
screen on-screen.

| Route | Page | Requires auth |
|---|---|---|
| `/login` | Sign in with email + password | no |
| `/signup` | Register (email, username, password) | no |
| `/` | Home: a compact preview of recently added items, then the tasks to do, a Kakebo summary and the latest notes | yes |
| `/items` | The full catalog, paginated, sortable | yes |
| `/completed` | Items marked completed (reuses `/items`'s list view) | yes |
| `/items/new` | Add an item | yes |
| `/items/import` | Bulk import items from a spreadsheet | yes |
| `/items/:id` | Item detail | yes |
| `/items/:id/edit` | Edit an item | yes |
| `/categories` | Categories, each with a preview of its items | yes |
| `/categories/:category` | Items in one category, paginated (reuses `/items`'s list view) | yes |
| `/formats` | Formats, each with a preview of its items | yes |
| `/formats/:format` | Items in one format, paginated (reuses `/items`'s list view) | yes |
| `/tags` | Tag cloud; click a tag to filter items below | yes |
| `/topics` | Topics, browsable by first letter | yes |
| `/authors` | Authors/creators, browsable by first letter | yes |
| `/languages` | Languages, browsable by first letter | yes |
| `/publishers` | Publishers, browsable by first letter | yes |
| `/search` | Debounced text search across the catalog's items and the user's notes | yes |
| `/notes` | Notes browser: folders, and the notes of the selected one (`?folder=<id>` preselects) | yes |
| `/notes/all` | Every note from every folder, most recently updated first (the Notes menu's home) | yes |
| `/notes/pinned` | Pinned notes from every folder | yes |
| `/notes/new` | Write a note (`?folder=<id>` preselects its folder) | yes |
| `/notes/:id` | A note, open for editing: write, move, pin, lock or delete it | yes |
| `/notes/:id/edit` | Redirects to `/notes/:id` (kept for older links) | yes |
| `/notes/folders/:folderId/delete` | Delete a folder, choosing which of its notes to move elsewhere first | yes |
| `/tasks` | Tasks still to do (most important, then newest), with a link to the completed ones | yes |
| `/tasks/completed` | Completed tasks (most recently updated first): mark one as not done, or delete it forever | yes |
| `/tasks/new` | Add a task (name and importance) | yes |
| `/tasks/:id` | A task: rename it, change its importance, tick it off or delete it | yes |
| `/kakebo` | The money calendar: day, week, month or year view, per-account and total balances, incomes, expenses and the balance chart | yes |
| `/kakebo/accounts` | Bank accounts: add, edit (name, colour, opening balance) or delete them | yes |
| `/kakebo/categories` | Income and expense categories: add, rename or delete them | yes |
| `/kakebo/movements/new` | Record an income, expense or transfer (`?date=yyyy-MM-dd` presets the day) | yes |
| `/kakebo/movements/:id` | A movement: edit or delete it | yes |

All of the above except `/login` and `/signup` share a persistent shell
(`AppShellView`): a header with links to each page, a search button
that's always pinned directly in the header (never inside the collapsible
menu, on any screen width, so it's one tap away regardless of layout),
and a single floating **Add** button (plus icon, `AddMenuFabView` in
`shared/layout/add_menu_fab_view.dart`) bottom-right on every shell page
except the add/import/detail/edit ones (where it would either be
redundant or overlap the page's own controls — see
`_addItemFabHiddenRoutes` in `app_shell_view.dart`), and on every notes
route (`_isNotesRoute`), tasks route (`_isTasksRoute`) and kakebo route
(`_isKakeboRoute`): the notes browser, the task list and the kakebo
calendar show their own floating **New note** / **New task** / **New
movement** button in that same spot instead, and the other pages of those
modules have none. Tapping Add turns its plus into a cross (a 45° turn)
and fans out four small labelled buttons above it, top to bottom:
**New note** (`/notes/new`; the folder defaults to the first one, and
with no folders it says to create one first), **New task**
(`/tasks/new`), **New movement** (`/kakebo/movements/new`) and **Add
item** (`/items/new`). Picking one closes the
menu and opens that page; tapping Add again, or anywhere outside the
menu, closes it. The options stay in the bottom-right corner with the
button (their `SizeTransition` uses `fixedCrossAxisSizeFactor: 1`, so a
row is only as wide as its label and button), and the small buttons are
centred on the large one. `AddMenuFabView` only knows the labels, icons and
callbacks the shell hands it, so `shared/` still imports no module.
There is a footer with a GitHub link and the current year.
The light/dark theme toggle and the logout button (signed-in only) live
inside the nav menu itself rather than as separate pinned header buttons —
on screens narrower than `navWideBreakpoint` (1280px) that means they're
part of the same hamburger dropdown as every other page link
(`_showResponsiveMenu` in `app_header_view.dart`, which opens as a
full-width dropdown with one collapsible section per module, followed by
Download all data, the theme options and, if signed in, log out); on wide screens they render as
the trailing icons in the same horizontally-scrollable icon row as the
rest of the nav (wrapped in a `SingleChildScrollView` so the row degrades
to a horizontal scroll instead of overflowing as pages are added, rather
than requiring the wide-screen icon row to keep shrinking). `/login` and
`/signup` render standalone, outside the shell.

`navWideBreakpoint` is 1280px, not a tablet-ish 640px, because the wide
header carries a lot: the greeting (up to 160px), Search, four module
dropdowns, Download all data, theme, accent colour and log out. Below
about 1250px that row squeezed the "VANIABASE" title out of view, since
the toolbar lays out the actions before the title. A header test pins
this: signed in with a long name, at `navWideBreakpoint` the title must
get its full intrinsic width. If a new header action is added, that test
says whether the breakpoint has to move.

Navigation is grouped by module so it stays readable as modules are
added (`app_header_view.dart`):

- **Database** groups every catalog page: complete collection, completed,
  categories, formats, tags, topics, authors, languages, publishers, add
  item and import. On wide screens it's a single dropdown button
  (`_ModuleMenuButton`). In the narrow hamburger menu "Database" is a
  section header, not a link: tapping it shows or hides its pages, so the
  menu opens short (just "Database" and "Notes") instead of listing every
  page at once. Its pages appear under it, indented by `navSubItemIndent`
  (32px, an icon plus its gap) so their icons line up under the
  "Database" label; the complete collection (`/items`) is reached from
  its "Complete collection" link.
- **Notes** is built the same way, right after it: "All notes"
  (`/notes/all`, also the module's home), "Folders" (`/notes`, the folder
  browser, `onNavigateNoteFolders`) and "Pinned" (`/notes/pinned`), more
  to come. Every module is a
  `_NavModule` (a `home` entry plus its `items`). On wide screens each is a
  `_ModuleMenuButton` dropdown labelled with icon and name ("Database",
  "Notes"). In the narrow menu all modules live in one stateful menu
  entry (`_CollapsibleModulesEntry`), with a divider between them. Each
  module is a header row (accent-coloured icon, bold label, chevron down
  or up) that expands its items beneath it (`AnimatedSize`, 150ms). Only
  one section is open at a time: opening "Notes" closes "Database", and
  tapping an open header closes it. Every section starts closed each time
  the menu opens. Tapping an item closes the menu and navigates; `home`
  is not used here, since each module's home is also one of its items.
- **Tasks** comes after Notes: "All tasks" (`/tasks`, also its home),
  "Completed" (`/tasks/completed`) and "New task" (`/tasks/new`).
- **Kakebo** comes after Tasks: "Calendar" (`/kakebo`, also its home),
  "Accounts", "Categories" and "New movement".
- Theme, accent colour and log out come last, as before. Search stays
  pinned in the header.

### Signing in and up

Both `LoginStateService` and `SignupStateService` follow the same shape:
idle → in-progress → either back to idle (success) or a failure state
carrying the message from the `FirebaseAuthException` Firebase Auth
throws (translated in `FirebaseIdentityRepository`), so "email already
in use" or "wrong password" reaches the user close to verbatim rather
than a generic "something went wrong." Neither state service touches
`SessionStateService` directly — on success, Firebase Auth's own
`authStateChanges` stream fires, `SessionStateService` (which subscribes
to it) updates itself, and that's what flips the router's redirect logic
and reveals the authenticated shell.

`LoginStateService` also tracks up to 5 remembered accounts
(`RememberedAccount`, `RememberedAccountsRepository`), shown as
dismissible chips above the form (`_RememberedAccountsList` in
`login_view.dart`) that fill in the email (and password, if saved) on
tap. `LocalRememberedAccountsRepository` is the only implementation:
emails live in `shared_preferences` (most-recently-used first,
`_maxAccounts`-capped, oldest dropped on overflow) while passwords —
only stored when the "Remember password on this device" checkbox is
checked — go in `flutter_secure_storage` instead, keyed per email, so
plaintext passwords never sit in `shared_preferences`. A successful
login always upserts the email (moving it to the front); the password
entry is written or deleted based on the checkbox each time, so
unchecking it on a later login for the same account forgets the saved
password without forgetting the account itself. The list refreshes
after every login and after `forgetAccount`, which removes both the
`shared_preferences` entry and the secure-storage password in one call.

### Live data: `watchAll` over one-shot fetches

`ItemReadService.watchAll({category, format, completed})` returns a
`Stream<List<ItemReadModel>>`, not a `Future` — `FirestoreItemRepository`
backs it with a Firestore `snapshots()` listener, so every page/state
service that subscribes to it (`HomeStateService`, `ItemListStateService`,
`CategoriesStateService`, `FormatsStateService`, `TagsStateService`,
`SearchStateService`, and the authors/languages/publishers/topics state
services) re-emits automatically when the underlying data changes, with
no manual refresh or refetch-after-write step anywhere in the app.
`category`/`completed` are pushed down as Firestore `where` clauses so
the server does that filtering; `format` is pushed down the same way but
as `arrayContains`, since an item's `format` field is itself a list.
Anything beyond that (sorting, paging, letter/tag grouping) happens
client-side over whatever the stream last delivered, since the client SDK
has no server-side `offset()`, sort-by-derived-field, or grouping
support.

The one exception is **Download data** (see "Downloading data" below),
which reads each collection once with `get()` so the backup is complete
rather than whatever the cache delivers first.

### Notes

The `notes` module (`frontend/lib/modules/notes/`) reads and writes two
Firestore collections, `note_folders` and `notes`, through
`FirestoreNoteRepository`, which implements `NoteFolderReadService`,
`NoteReadService`, `NoteFolderWriteService` and `NoteWriteService`. The
folder write methods are named `createFolder`/`renameFolder` so they
don't clash with the note ones on that single class.

Every notes route (`/notes`, `/notes/pinned`, `/notes/new`, `/notes/:id`,
`/notes/folders/:folderId/delete`) sits inside a nested `ShellRoute` whose layout is
`NotesShellContainer`
(`modules/notes/presentation/notes_shell/notes_shell_container.dart`). It
owns a single `NotesBrowserStateService` for all of them. That service
watches the user's folders (sorted by name client-side, so no composite
index is needed), selects the requested folder (`?folder=`) or the first
one, and watches that folder's notes in the user's own order (see
"Ordering notes" below). On `/notes/:id`, `showNote` looks up the note and
selects its folder. It runs again whenever the path changes, not only the
note id. When a note is saved into another folder, the note page itself
calls `selectFolder` so the sidebar follows it.
`/notes/all`, `/notes/pinned` and `/notes/new` are declared before
`/notes/:id` so "all", "pinned" and "new" aren't read as note ids.

`/notes/pinned` (`PinnedNotesContainer` → `NoteGridPageView`, backed by
`PinnedNotesStateService`) shows pinned notes from every folder, most
recently updated first, as the same card grid as a folder's notes
(`NoteCardView` with `noteCardGridDelegate`, no drag handle, since the
order isn't the user's here), each with its unpin button. Unpinning drops the
note from the list live. It watches `NoteReadService.watchAll(pinned:
true)`, a server-side `where('pinned', ...)` that needs the composite
index (`owner_id`, `pinned`, `updated_at` desc) in
`firestore.indexes.json`. Until that index is deployed and built, the page
shows Firestore's error. The sidebar stays on this page but highlights no
folder (`NotesShellContainer` passes no selected folder for this path),
since the page spans them all.

`/notes/all` (`AllNotesContainer` → `NoteGridPageView`, backed by
`AllNotesStateService`) is the same page for every note: "All notes",
how many there are, and the card grid, most recently updated first, each
card with its pin button ("No notes yet." when there are none). It
watches `NoteReadService.watchAll()` with no filter, which uses the same
(`owner_id`, `updated_at` desc) index as home's "Latest notes". It's what
the menu's "Notes" and "All notes" entries and home's "See all" open, the
way "Database" opens the complete collection; the folder browser
(`/notes`) is the menu's "Folders". Like `/notes/pinned`, the sidebar
stays but highlights no folder. `NoteGridPageView` takes the title and
empty message, so both pages share it.

- **Wide screens** (≥ `notesBrowserWideBreakpoint`, 700px): the layout
  draws the folder sidebar (`NoteFolderSidebarView`) next to the current
  route. The sidebar stays mounted when you open a note, so only the
  right pane changes: the folder's notes on `/notes`, the note on
  `/notes/:id`. Both fill that pane, left-aligned with the same 16px
  padding, so an open note sits right next to the sidebar, exactly where
  the notes list was (`NoteFormView` has no centred max-width column).
  Clicking a folder goes to `/notes?folder=<id>`.
- **Narrow screens**: no sidebar. `/notes` shows folder chips above the
  notes, and an open note is full screen. The "New folder" chip comes
  first, so it's reachable without scrolling past many folders; the
  folder chips follow, sorted by name (case-insensitive). The selected
  chip is shown by its background alone (`showCheckmark: false`), like
  the sidebar's highlighted row.
- Picking a folder keeps the folder list where it was scrolled: on wide
  screens the sidebar never remounts, and on narrow screens the `/notes`
  page is keyed without its query (`_fastPage(..., keepAcrossQuery: true)`
  in `app_router.dart`), so `?folder=` changes update the same page
  instead of building a new one that would reset the chips' scroll. Every
  other route keeps the default key, which includes the full URI so query
  changes (for example the catalog filters) still rebuild the page.

`NotesBrowserContainer` (`/notes`) doesn't create its own state; it reads
the layout's service. The sidebar is its own `Material` and draws its
folder rows directly (`_FolderRow` in `note_folder_sidebar_view.dart`),
not as `ListTile`s. A `ListTile` paints its highlight on the nearest ancestor
`Material`, the app shell's, and in the running desktop app that left
the selected highlight visible but the sidebar text missing.

Home's "Latest notes" section is `LatestNotesContainer`, which shows the
8 most recently updated notes across all folders, as the same cards as
the notes browser (`NoteCardView`, laid out with `noteCardGridDelegate`
in a non-scrolling grid, no drag handle). Its title and "See
all" link (to `/notes/all`) are always visible (`LatestNotesView`): a spinner while
loading, the error message on failure (for example, while a Firestore
index is still building), "No notes yet." when empty. The catalog module
doesn't import it: `app_router.dart` hands it to `HomeContainer` through
`extraSections`, so the router stays the only place that composes
modules. The mappers tolerate documents created by hand in the Firebase
console (missing `body`/`pinned`/`color`/`importance`, or dates stored as strings).

#### Writing notes and folders

- **Pinning**: every note card (`NoteCardView`) in a folder's grid and in
  home's "Latest notes" has a pin button: accent-coloured when pinned,
  faded when not ("Pin"/"Unpin" tooltips). It calls `togglePinned` on
  `NotesBrowserStateService` or `LatestNotesStateService`, which writes
  `pinned` through `NoteWriteService.update`. The lists re-render on their
  own from the snapshot listeners. Pinning doesn't move a note within its
  folder (that order is the user's), the pinned ones are gathered on
  `/notes/pinned` instead. A
  failed write shows a snack bar (`toggleNotePinUtil`). Like every note
  write, pinning bumps `updated_at` (the domain's `Note.pin`/`unpin` do
  too), so a newly pinned or unpinned note also moves to the top of
  "Latest notes". Without `onTogglePin` the card
  only shows a pin icon on pinned notes.

- **Note colours**: like Google Keep, each note can have a background
  colour so notes are easy to tell apart. The choices are the layout's
  accent colours (`AppAccentColor`: purple, magenta, yellow, blue, green,
  orange, teal) plus "No color", picked from the swatch icon
  (`NoteColorPickerView`, tooltip "Note color") at the start of the
  editor's icon row. The swatches are the same `ColorSwatchView` the
  header's accent picker uses. On `/notes/new` the colour is part of what
  "Create note" saves. On an open note it's written right away, like the
  pin (`EditNoteStateService.recolor`, also on a locked note), and doesn't
  wait for Save. The note's colour is stored as `color` on its Firestore
  document (the `NoteColor` name, `none` by default; a missing or unknown
  value reads as `none`). A coloured note's card (`NoteCardView`) and
  editor (`NoteFormView`) get a background of that colour blended over
  the surface (`noteColorBackgroundUtil`: 25% in light mode, 30% in dark),
  so the text stays readable, and the card's offset block takes the full
  colour instead of the accent. A note with no colour looks as before.
  `noteColorSeedUtil` maps a `NoteColor` to the `AppAccentColor` with the
  same name; a test keeps the two lists in sync.

- **Note importance**: each note is `low` (the default), `mid` or `high`
  (`NoteImportance` in core). It's stored as `importance` on its Firestore
  document (the enum's name; a missing or unknown value reads as `low`,
  so notes written before the field existed need no migration). The
  picker is `NoteImportancePickerView` (`note_importance/`): a signal icon
  with one, two or three bars (`Pixel.cellularsignal1`-`3`), muted for
  low, `tertiary` for mid and `error` for high, that opens a menu of the
  three levels (tooltip "Importance: <level>"). It sits in two places:
  - **On every note card** (`NoteCardView.onImportanceChanged`), next to
    the pin, in a folder's grid, "All", "Pinned" and home's "Latest
    notes". A choice is written right away through the page's state
    service (`changeImportance(note, importance)` on
    `NotesBrowserStateService`, `AllNotesStateService`,
    `PinnedNotesStateService` and `LatestNotesStateService`); a failed
    write shows a snack bar (`changeNoteImportanceUtil`). Without the
    callback, the card only shows the icon for mid and high notes.
  - **In the note view**, first in the icon row, before the colour
    picker. On `/notes/new` it's part of what "Create note" saves; on an
    open note it's written right away, like the colour
    (`EditNoteStateService.changeImportance`, also on a locked note).

- **Folders**: "New folder" is the `+` button next to "Folders" in the
  sidebar (wide), the first chip before the folder chips (narrow), or the
  button shown when there are no folders yet. The pencil next to the selected
  folder's name renames it. Both open the same dialog
  (`showNoteFolderDialog` in `note_folder_dialog/`), backed by
  `NoteFolderFormStateService`, which validates the name with the
  domain's `FolderName` (1-100 characters, trimmed). A new folder is
  selected right away (`/notes?folder=<id>`).
- **Deleting a folder**: the trash icon next to the selected folder's
  name opens `/notes/folders/:folderId/delete` (`DeleteNoteFolderView`,
  backed by `DeleteNoteFolderStateService`). The shell gets that
  `:folderId` as its folder, so the sidebar keeps it highlighted. The page
  lists the folder's notes, live, each with a checkbox and where it's
  going. "Move selected to…" sends the selected notes to another existing
  folder, to a new one ("New folder…" asks for a name, validated with
  `FolderName`), or back to being deleted ("Don't move"). It can be
  repeated, so notes can be split across several folders. Every note that
  isn't moved is deleted with the folder. The page sums this up ("2 notes
  will be moved, 1 note will be deleted.") and "Delete folder" asks for
  confirmation with the same counts. Afterwards it goes to `/notes`, which
  selects the first remaining folder.
  - The plan is a `Map<noteId, NoteMoveTarget>`
    (`application/folder/note_move_target.dart`):
    `ExistingFolderTarget(folderId)` or `NewFolderTarget(name)`. New folders
    exist only in the plan until the deletion is confirmed. Cancelling
    creates nothing, and each distinct name becomes one folder.
  - `NoteFolderWriteService.deleteFolder` does it in two phases. First it
    commits the new folders and every move (moves bump `updated_at`, like
    the domain's `Note.moveTo`). Only after that does it delete the
    remaining notes and the folder. A failure halfway can therefore never
    lose a note the user chose to keep. The folder's notes are re-read from
    Firestore at that point, so a note that arrived after the page loaded
    is deleted too, as the confirmation says. Writes go in `WriteBatch`es
    of at most 450, under Firestore's 500-write limit.
- **Notes**: the floating "New note" button (bottom-right, like the
  catalog's "Add item", shown when a folder is selected) opens
  `/notes/new?folder=<selected>`. `NotesBrowserView` places that button
  with a nested, transparent `Scaffold`, and its list keeps 96px of bottom
  padding so the button never covers the last note. Creating a note goes
  to it.
- **A note is always open for editing**, like Apple Notes: `/notes/:id`
  is `EditNoteContainer` (backed by `EditNoteStateService`), there's no
  separate read-only page or edit button. Both it and `/notes/new` use
  `NoteFormView`:
  - A **header fixed at the top**: back arrow on the left; on the right
    when the note was last edited ("New note" on a new one) and the
    folder's name. The folder is plain text (no underline or dropdown
    arrow); tapping it opens a menu of folders to move the note to.
    Under the header, a **row of icons**, also right-aligned: colour, pin,
    lock, delete and save (a save icon, tooltip "Save" / "Create note"). The
    body scrolls under them, so a long note never pushes save off screen.
    Ctrl+S / Cmd+S saves too.
  - The **title** is fixed under the icon row too; only the body scrolls.
    It's large (`headlineMedium`, bold), has no underline or label, just a
    "Title" hint, and is underlined only while focused (typing in it).
  - The **body is a rich text editor** with a formatting toolbar, also
    fixed under the title (it scrolls sideways on narrow screens): a
    "Text style" menu (Normal, Heading 1-3), bold, italic, underline,
    strikethrough, inline code, bulleted/numbered lists, checklists, quote,
    code block, indent/outdent (lists only), undo and redo. Buttons for the
    styles under the cursor are highlighted. Cmd/Ctrl+B, I and U work too.
    The toolbar is hidden while the note is locked. The editor is injected
    (`NoteFormView.editor`, a `RichTextEditor` from `getIt`): see "Rich text
    editor" below.
  - **Save** stays on the page and shows a "Note saved" snack bar
    (`EditNoteReady.justSaved`). It's disabled until something changed
    since the last save (`NoteFormView` compares against `initial`, which
    the page updates after each save, taking the trimmed text unless more
    was typed meanwhile). The body is compared through the editor's own
    Markdown (`RichTextEditorController.content`), read once when the form
    opens, so a note whose stored text normalises slightly differently
    doesn't start out "changed". Going back with unsaved changes asks
    "Discard changes?".
  - **Pin** is saved right away on an existing note (`onTogglePin`,
    writing only `pinned`); on a new note it's part of the form.
  - **Lock** (existing notes only) makes the note read-only: fields become
    `readOnly` (text can still be selected and copied), the folder can't
    be changed, the save icon disappears, Delete is disabled, and a
    "Locked: unlock to edit" line shows above the title. Locking also
    saves whatever was typed (one write with
    `locked: true`), so nothing unsaved hides behind a read-only note.
    Unlocking writes only `locked: false`. `EditNoteStateService` refuses
    to save or delete a locked note on its own as well, mirroring the
    domain's `NoteLockedError`.
  - **Delete** (trash icon) asks for confirmation, then goes to the folder
    the note was in.
  - `AddNoteStateService` and `EditNoteStateService` validate with
    `validateNoteInputUtil`, which applies the domain's `NoteTitle`
    (required, 1-200 characters) and `NoteBody` (optional, up to 100000,
    counted on the stored Markdown) and trims both. The form pages don't watch folders themselves: they
    read the list from the shell's `NotesBrowserStateService`.
- **Ordering notes**: within a folder, notes are in whatever order the
  user leaves them. `/notes` is a grid of cards (`NoteCardView`, at most
  280px wide, styled like the catalog's `ItemCardView`: square, flat, over
  an offset accent-coloured block, or the note's colour if it has one), each showing the date, title and the
  first lines of the body as plain text (`richTextPlainTextUtil` strips
  the Markdown, so `**rice**` previews as "rice"; search matches against
  that same plain text). Drag a card by its handle (the grip icon in its
  top-left corner), or long-press it anywhere, and drop it on another card
  (outlined in the accent colour while hovered): it takes that card's place
  (`_DraggableNoteCard`, a `Draggable`/`LongPressDraggable` inside a
  `DragTarget`). Each note stores a `position` (lower first),
  sorted client-side in `NotesBrowserStateService`, so the existing
  `updated_at` index still serves the query. `reorder(oldIndex,
  newIndex)` shows the new order immediately and writes only the moved
  note's position, halfway between its new neighbours (or one step past
  the first/last one), through `NoteWriteService.reorder`, without
  bumping `updated_at`. Only if halving no longer gives a distinct number
  does it renumber the whole folder 0, 1, 2… in one batch. A failed write
  shows "Couldn't save the new order" and the snapshot puts the notes
  back. New notes, and notes moved into a folder (from the note page or
  when deleting a folder), get `Note.topPositionFor(now)`, so they land
  on top. Notes written before ordering existed have no `position`; the
  mapper reads them as `topPositionFor(created_at)`, i.e. newest first,
  until they're first dragged.
- **Ids and dates**: new documents get Firestore auto ids (not the
  domain's UUIDs), like catalog items. `created_at`/`updated_at` are
  `FieldValue.serverTimestamp()`. Until the server confirms a local
  write, the live snapshot has null there, so the repository shows those
  dates as "now" (only when the document has pending writes). Otherwise
  a new note would briefly read "1 Jan 1970".
- **Live updates**: lists and the sidebar update on their own through the
  existing snapshot listeners. The note page is loaded once and then
  keeps its own copy, updated from each successful write, so it never
  overwrites what's being typed with a snapshot.
- `NoteFormView` and `NoteFolderSidebarView` each wrap their content in
  their own transparent `Material`, so field highlights and ink don't
  land on the app shell's `Material` (see above).

#### Rich text editor (`shared/rich_text_editor/`)

A shared, cross-cutting module (flat, like the other `shared/` concerns)
that keeps the editor library behind a port, so it can be swapped by
writing one adapter and changing one line in `composition_root.dart`.

- **Stored format: Markdown, one line per line.** A note's `body` stays a
  plain string in Firestore, so the database, the domain's `NoteBody` and
  the mappers didn't change, and nothing stored depends on the editor
  library. `MarkdownRichTextCodec` reads and writes it. Unlike CommonMark,
  every newline is a new line and blank lines are kept, so notes written
  before formatting existed (plain text) open and save back unchanged.
  - Inline: `**bold**`, `*italic*` (`_italic_` is read too),
    `<u>underline</u>`, `~~strikethrough~~`, `` `code` ``.
  - Lines: `# `/`## `/`### ` headings, `- ` bullets, `1. ` numbered,
    `- [ ] `/`- [x] ` checklist, `> ` quote, ```` ``` ```` fenced code
    blocks. List items are indented 2 spaces per level.
  - Typed characters that would read as markup are backslash-escaped
    (`5\*3`, `\# not a heading`), and a lone `*` or `_` in older notes
    (no closing marker on the line) stays literal.
  - Font families and sizes beyond the three headings can't be stored in
    Markdown, so the editor doesn't offer them.
- **The model** (`rich_text_document.dart`): `RichTextDocument` → lines
  (`RichTextLine`: a `RichTextBlockStyle`, `checked`, `indent`) → spans
  (`RichTextSpan`: text plus `RichTextInlineStyle`s). Pure Dart, no
  library types. The codec and every adapter speak this model.
- **The port** (`rich_text_editor.dart`):
  - `RichTextEditor`: `createController(content:)` and
    `build(controller:, readOnly:, autofocus:, placeholder:)`, which
    returns the editing widget.
  - `RichTextEditorController` (a `Listenable`): `content` (the Markdown),
    the active inline/block styles under the cursor,
    `toggleInlineStyle`, `toggleBlockStyle` (toggling the active one
    returns the line to a paragraph), `indent`/`outdent`,
    `undo`/`redo`/`canUndo`/`canRedo`, `dispose`.
  - Callers only ever see these two types. `NoteFormView` receives a
    `RichTextEditor` from its container (`getIt<RichTextEditor>()`).
- **The toolbar** (`RichTextToolbarView`) is built only on the port, so it
  works with any adapter. Its buttons have stable keys
  (`rich-text-toolbar-<style name>`, `-indent`, `-outdent`, `-undo`,
  `-redo`, `-text-style`).
- **The Quill adapter** (`quill/`, `flutter_quill`), the only code that
  imports the library:
  - `QuillRichTextEditor` implements `RichTextEditor` and refuses a
    controller it didn't create. Its widget scopes Quill's localization
    delegate itself, so `main.dart` doesn't need to know about Quill.
  - `QuillRichTextEditorController` wraps a `QuillController`. The block
    style is read from the line under the cursor (Quill's selection style
    is empty at the start of a line).
  - `QuillDeltaMapper` is the anti-corruption layer between the model and
    Quill's Delta. Attributes the model doesn't know (links, colours,
    pasted from elsewhere) are dropped on save.
- **Swapping the library**: add `shared/rich_text_editor/<library>/` with a
  `RichTextEditor` implementation and a mapper to/from
  `RichTextDocument`, then register it in `composition_root.dart` instead
  of `QuillRichTextEditor`. Stored notes, the codec, the toolbar and the
  notes module stay as they are.
- **Tests**: views get `FakeRichTextEditor`
  (`test/shared/rich_text_editor/fake_rich_text_editor.dart`), a
  `TextField`-backed implementation of the port that records toolbar
  calls, so `enterText` works on the body. The codec, the mapper, the Quill
  controller and the toolbar have their own tests next to it.

### Tasks

The `tasks` module (`frontend/lib/modules/tasks/`) is a flat to-do list
with no folders. It reads and writes one Firestore collection, `tasks`,
through `FirestoreTaskRepository`, which implements `TaskReadService` and
`TaskWriteService`. A task document has `owner_id`, `name`,
`importance` (`low`/`mid`/`high`), `completed`, `created_at` and
`updated_at`. `owner_id` is what the security rule in `firestore.rules`
checks, as for every other collection, so a document without it (added
by hand in the console, say) is invisible to the app. `TaskMapper`
defaults whatever is missing or unreadable (no name → empty, unknown
importance → `low`, no `completed` → not completed).

`watchAll()` filters on `owner_id` only, so it needs no composite
index. `sortTasksUtil` does the ordering client-side: tasks still to do
come first, most important first and then newest first, followed by the
completed ones, most recently updated first.

- **Task list** (`/tasks`, `TaskListContainer` → `TaskListView`): a
  header with "N to do · N done", then one row per task still to do
  (`TaskTileView`): a checkbox that ticks it off, the name and an
  importance picker (`TaskImportancePickerView`, the same signal-bars
  icons and colours as notes). A ticked-off task leaves this list; when
  any are done a "Completed (N)" button below the list opens
  `/tasks/completed`. Tapping a row opens the task; the floating **New
  task** button opens `/tasks/new`.
- **Completed tasks** (`/tasks/completed`, `CompletedTasksContainer` →
  `CompletedTasksView`, reusing `TaskListStateService` for its
  `completed` list): each completed task, struck through, with an undo
  button ("Mark as not done", sends it back to `/tasks`) and a trash
  button ("Delete forever"), which asks for confirmation before deleting
  the document.
  Checkbox and importance changes write straight away
  (`TaskListStateService`); a failed write shows a snackbar
  (`runTaskChangeUtil`).
- **Add / edit** (`/tasks/new`, `/tasks/:id`): one `TaskFormView` with a
  name field and an importance picker, saved with the button, Enter or
  Cmd/Ctrl+S. Creating a task (`AddTaskStateService`) goes back to the
  list. On an existing task (`EditTaskStateService`) the importance
  picker and the "Completed" checkbox save immediately, Save writes the
  name and shows "Task saved", and the trash button deletes after a
  confirmation dialog, then returns to `/tasks`.

On wide screens (`itemViewModeWideBreakpoint`, 640px and up) Home keeps
the single row of latest items, then lays its extra sections out in
equal columns (`HomeView._wideColumns`), in order: "Tasks to do",
"Kakebo" and "Latest notes". It fits as many columns of at least 300px
(`_minColumnWidth`) as the content width allows and wraps the rest onto
another row, so at 1100px all three sit side by side, while at ~800px
Tasks and Kakebo share a row and Latest notes takes the full width
below. "Latest notes" shows at most `latestNotesWideCount` (4) notes on
wide screens. On narrow screens the sections stack, and "Latest notes"
shows all 8.

Home shows a **Tasks to do** section above "Latest notes"
(`PendingTasksContainer` → `PendingTasksView`, handed to `HomeContainer`
as an extra section in `app_router.dart`, like the notes one). It lists
up to `pendingTasksCount` (8) tasks not yet completed, in the task
list's order (most important, then newest), using the same rows as
`/tasks`. Ticking one completes it, so it drops out of the section. When
more are waiting it adds "+N more", and "See all" opens `/tasks`. With
nothing left it says "Nothing to do.".

### Kakebo

The `kakebo` module (`frontend/lib/modules/kakebo/`) is a calendar of
money across the user's bank accounts (see
[core-domain.md](core-domain.md#kakebo--money-across-bank-accounts-day-by-day)
for the rules). It reads and writes three Firestore collections through
one `FirestoreKakeboRepository`
(`modules/kakebo/infrastructure/firestore_kakebo_repository.dart`), which
implements `BankAccountReadService`/`BankAccountWriteService`,
`MovementCategoryReadService`/`MovementCategoryWriteService` and
`MovementReadService`/`MovementWriteService`.

| Collection | Fields |
|---|---|
| `kakebo_accounts` | `owner_id`, `name`, `color` (an `AccountColor` name), `opening_balance_cents`, `created_at`, `updated_at` |
| `kakebo_categories` | `owner_id`, `name`, `kind` (`income`/`expense`), `created_at`, `updated_at` |
| `kakebo_movements` | `owner_id`, `kind` (`income`/`expense`/`transfer`), `date` (`yyyy-MM-dd`), `amount_cents` (always positive), `account_id`, `to_account_id` (transfers only), `category_id` (optional, never on transfers), `concept`, `created_at`, `updated_at` |

Every query filters on `owner_id` only, so no composite index is needed;
the whole history is watched live and everything else (balances, sums,
periods) is computed client-side. The mappers
(`modules/kakebo/infrastructure/acl/`) tolerate hand-made documents: an
unknown colour reads as purple, an unknown category kind as `expense`, an
unknown movement kind as `expense`, a missing or unreadable date as
1 Jan 1970, a missing amount as 0. Amounts are integer cents end to end;
only the presentation layer turns them into text
(`modules/kakebo/presentation/kakebo_money_format_util.dart`: Spanish euro
style, `1.234,56 €`, with a real minus sign).

#### Balances and flows

The arithmetic lives in `core` (`KakeboLedger` and `KakeboPeriod`, see
[core-domain.md](core-domain.md#kakebo--money-across-bank-accounts-day-by-day)).
The frontend only adapts its read models to it:
`buildKakeboLedgerUtil` (`application/ledger/build_kakebo_ledger_util.dart`)
turns each `BankAccountReadModel` into a `LedgerAccount` (keyed by its
Firestore id) and each `MovementReadModel` into a `LedgerEntry`, once per
snapshot. `groupMovementsByDayUtil`
(`application/movement/group_movements_by_day_util.dart`) groups the
movements by day, oldest first, for the day view's list.

#### The calendar (`/kakebo`)

`KakeboCalendarContainer` → `KakeboCalendarView`, backed by
`KakeboCalendarStateService`
(`application/calendar/kakebo_calendar_state_service.dart`). The service
watches accounts, categories and movements, waits until all three have
delivered once, and rebuilds the ledger on every snapshot. It also holds
the page's own state: the current `KakeboPeriod` (starting on today's
month), and which accounts are hidden.

- **Toolbar**: a Day / Week / Month / Year switch, previous / Today /
  next buttons, and the period's title ("21 December 2026", "14-20 Dec
  2026", "December 2026", "2026").
- **Accounts legend** (`AccountLegendView`): one chip per account, in its
  colour, with its balance at the end of the period, plus a **Total** chip
  with the sum of the visible ones. Tapping an account's chip hides or
  shows it (`toggleAccount`); every number on the page, the calendar cells
  and the chart follow. The last visible account can't be hidden.
  "Accounts" opens `/kakebo/accounts`.
- **Period summary** (`PeriodSummaryView`): balance at the start, incomes,
  expenses, net, transfers (only when non-zero) and balance at the end.
- **The period itself**:
  - **Month**: a Monday-first grid (`MonthGridView`). Each day shows its
    number, its end-of-day total, and that day's incomes (`+`) and expenses
    (`−`) when there are any; today is outlined, days with movements are
    shaded and future days' totals are muted. The amounts scale down to
    fit their cell, and on cells narrower than `monthGridCompactCellWidth`
    (80px, i.e. phones) they're compacted (`1,2k`). Tapping a day opens it
    in day view.
  - **Week**: one row per day (`WeekView`) with the total, the incomes and
    expenses, and each visible account's balance in its colour. Tapping a
    row opens that day.
  - **Day**: the day's total, its balance per account, and its movements
    (`MovementTileView`: kind icon, concept or category, account — or
    "A → B" for a transfer — and the signed amount in green/red). Tapping a
    movement opens it for editing.
  - **Year**: twelve month tiles (`YearView`) with each month's incomes,
    expenses, net and end-of-month total. Tapping one opens that month.
- **Chart** (`BalanceChartView`): the evolution of the balance over the
  period (or over the last 30 days in day view), one 2px line per visible
  account in its colour and a 3px line for the total, drawn with a
  `CustomPainter` (no charting dependency), over a recessive grid with
  compact y labels and the first, middle and last days on x. With a single
  visible account only that line is drawn. Hovering, tapping or dragging
  across it moves a crosshair, and the readout above the plot shows that
  day's date, total and each account's name and balance (the last day when
  nothing is hovered). Account colours are the app's accent colours, and
  some pairs aren't safe for colour-blind readers (orange/green) or light
  backgrounds (yellow), so the readout always names each account next to
  its colour rather than relying on colour alone; new accounts default to
  the safest order (`AccountColor.defaultOrder`).
- The floating **New movement** button opens
  `/kakebo/movements/new?date=<day>`, preset to the selected day in day
  view, or today. With no accounts yet, the page asks to create one first
  and links to `/kakebo/accounts`.

#### Movements (`/kakebo/movements/new`, `/kakebo/movements/:id`)

`MovementFormContainer` → `MovementFormView`, backed by
`MovementFormStateService`
(`application/movement/movement_form_state_service.dart`), which loads
the accounts, the categories and (when editing) the movement. The form:
a kind switch (Expense / Income / Transfer, fixed once created, mirroring
the domain), the amount (`12,50` or `12.50`), the date (a date picker), the
account (for a transfer, "From" and "To"), the category (only those of the
matching kind, or "No category"; hidden for transfers), and the concept.
`validateMovementInputUtil` checks it with the domain's `MovementAmount`,
`MovementConcept`, `MovementCategoryPolicy` and the transfer rule before
anything is written. Saving goes back to the calendar; on an existing
movement the trash icon deletes it after a confirmation.

#### Accounts and categories (`/kakebo/accounts`, `/kakebo/categories`)

- **Accounts** (`AccountsContainer` → `AccountsView`, backed by
  `AccountsStateService`): each account with its colour, its opening
  balance, its current balance and how many movements it has, then the
  total. "New account" and the pencil open the same dialog
  (`showAccountDialog`): name, colour (the first unused one by default) and
  opening balance, validated with `AccountName` and `Money`. Deleting an
  account asks for confirmation, saying how many movements go with it, and
  then deletes the account and **every movement touching it**, including
  transfers to or from it (a transfer with a missing side would make the
  other account's history wrong). `deleteAccount` does that in
  `WriteBatch`es of at most 450, movements first, the account last.
- **Categories** (`CategoriesContainer` → `CategoriesView`, backed by
  `CategoriesStateService`): income and expense categories in two lists,
  sorted by name, each with how many movements use it. "New category"
  asks for a name and a kind; the pencil renames. Deleting a category
  keeps its movements: `deleteCategory` clears their `category_id` (they
  show as "No category") and then deletes the category.

#### Home summary

Home shows a **Kakebo** section between "Tasks to do" and "Latest notes"
(`KakeboSummaryContainer` → `KakeboSummaryView` in
`kakebo/presentation/summary/`, handed to `HomeContainer` in
`app_router.dart` like the other extra sections). It is read-only.
`KakeboSummaryStateService` watches accounts and movements (not
categories), builds the ledger with `buildKakeboLedgerUtil` and shows,
over every account: the total balance today, then this month's incomes,
expenses and net from the 1st up to today (transfers between accounts
cancel out, so they are not shown), then each account (sorted as on
`/kakebo`, with its colour) and its balance today. Movements dated after
today are left out. "See all" opens `/kakebo`; with no accounts it says
"No accounts yet.".

#### Navigation

**Kakebo** comes after Tasks in the header: "Calendar" (`/kakebo`, also
its home), "Accounts", "Categories" and "New movement". The shell's add
menu gets a **New movement** option, and every `/kakebo` route hides the
shell's add button (`_isKakeboRoute`), since the calendar has its own.
`firestore.rules` gives the three collections the same owner-only rule
as every other collection.

### Home vs. "All items" vs. "Completed"

Home shows the 10 most-recently-added items (`homeItemCount` in
`HomeStateService`) as a taste of the catalog, with a "See all items"
link — it is deliberately not paginated, so it reads as a preview, not a
second copy of the list page. `/items` is the real browse experience:
every item, sortable (see below), `PaginationControlView` stepping one
page at a time via `ItemListStateService.nextPage`/`previousPage`, or
jumping straight to one via `goToPage`, over the sorted list held in
memory. Besides the prev/next buttons, `PaginationControlView` has an
editable "Page N of M" text field — typing a number and pressing
enter/tapping away jumps straight there, clamped to `[1, totalPages]`
and reverted to the current page on an unparseable value
(`_PaginationControlViewState._submit`); `PaginatedItemGridView` wires
the same field to a local `setState` instead of a state service, since
its pages are already fully in memory (see "Browsing" below).
`/completed` reuses the exact same
`ItemListContainer`/`ItemListView` with `completed: true` passed through
to `watchAll`, just without the sort control
(`ItemListContainer(completed: true)`, `enableSort` left at its default
`false` — see "Sorting" below for why sort and the completed filter don't
combine).

Both pages, plus `/categories/:category` and `/formats/:format`, lay out
items with the same `ResponsiveItemGrid`
(`shared/layout/responsive_item_grid.dart`), centered. On mobile it
targets up to 5 columns, narrowing to fewer, wider columns (and more rows)
on small screens. On desktop the columns, rows and card size come from
the viewport (see below). Tapping a card on any of these pages opens
`/items/:id`.

On desktop (width ≥ `itemViewModeWideBreakpoint`) every
`ItemListView`-backed page fits the viewport with **no vertical scroll**:
the grid takes whatever height is left between the title row and the
pagination control + footer (both pinned below it; the pagination slot is
always reserved via `Visibility.maintain`, so its appearing can't change
the height and loop the layout). `desktopItemGridLayout`
(`shared/layout/item_view_mode.dart`) sizes cards from that height: up to
`itemViewModeDesktopMaxRows` (3) rows, each card's width derived from the
row height minus `ItemCardView.chromeHeight` (the measured details text +
shadow) at the image's 3:4 ratio, capped at
`itemViewModeGridDesktopMaxItemWidth`. If 3 rows would make cards
narrower than `itemViewModeDesktopFitMinItemWidth` (90px) it drops to 2,
then 1. Columns are as many as fit the width, and the page size is
`columns × rows`, reported by the view through `onPageSizeChanged` to
`ItemListStateService.setPageSize` (the container only sets the page size
itself on mobile). `setPageSize` keeps the first visible item on screen
rather than jumping to page 1, so resizing the window doesn't lose your
place. Mobile is unchanged: a scrollable grid with the fixed page sizes
from `itemViewModeGridAwarePageSize`. A floating **Add item** button (see "Pages and navigation"
above) is the primary way to reach `/items/new` from any of them.

Home's items section is titled "Latest items". Every home section (the
two titles, the items and "Latest notes") shares one centred column, at
most `HomeView.contentMaxWidth` (1100px) wide, so the titles always start
at the same left edge. Home lays its items out
differently, because it's a preview page
with other sections below it ("Latest notes"), so it's kept compact
(`HomeView`, `modules/catalog/presentation/home/home_view.dart`):

- **Desktop** (width ≥ `itemViewModeWideBreakpoint`): a single row of
  cards 150-190px wide, left-aligned under the title. Only as
  many of the 10 items as fit the column are shown, so the row never
  wraps.
- **Mobile**: always the dense, image-only `grid` layout. Home has no
  view-mode toggle.

Every `ItemListView`-backed page carries an independent
**view mode** toggle (`ItemViewModeToggle`,
`shared/layout/item_view_mode_toggle.dart`) next to the page title:
`list` (one item per row, `ResponsiveItemGrid.targetColumns = 1` with a
wider `maxItemWidth`), `twoColumns` (2 per row), or `grid` (the default
auto-fit-up-to-5 layout). Each is backed by its own
`ItemViewModeStateService`, a small `Cubit<ItemViewMode>` that persists
its choice to `shared_preferences` under a page-specific key
(`item_list_view_mode` shared by `/items` and everything built on
`ItemListContainer` — `/completed`, `/categories/:category`,
`/formats/:format`; search and the paginated browse pages keep their
own), each remembered independently across reloads.

### Sorting

`/items` is the only list with a sort control (`ItemListContainer
(enableSort: true)` → a `Pixel.sort` popup menu in `ItemListView`, wired
to `ItemListStateService.setSortOption`). `ItemSortOption`
(`application/item_sort_option.dart`) is one of `createdAtDesc` (default),
`createdAtAsc`, `title`, or `author`; changing it re-sorts the in-memory
item list and resets to page 1 (`ItemListStateService._emitPage`).
`/completed` and `/categories/:category` reuse the same container without
`enableSort`, so they stay in `watchAll`'s default newest-first order —
sorting was scoped to the one page people actually reorder rather than
threaded through every `ItemListContainer` use.

### Browsing: categories, formats, tags, topics, authors, languages, publishers, and search

Eight more ways into the same catalog, all reachable from the header nav:

- **`/categories`** (`CategoryListContainer`/`CategoriesStateService`) —
  one tile per category, each showing up to a handful of that
  category's most recent item covers as small thumbnails next to the
  name, so a tile reads as a preview rather than just a label. The
  thumbnail count is computed from the tile's actual width
  (`LayoutBuilder`, in the shared `PreviewTileView` widget), so a wider
  window shows more covers instead of a fixed number. Tapping a tile
  opens `/categories/:category`, which reuses the same `ItemListView` as
  `/items` with a category filter.
- **`/formats`** (`FormatListContainer`/`FormatsStateService`) — the same
  tile-per-entry shape as `/categories`, over `formatLabels` instead of
  `categoryLabels`, sharing the same `PreviewTileView` widget for the
  tile itself. Tapping a tile opens `/formats/:format`, which reuses
  `ItemListView` with a format filter the same way `/categories/:category`
  does with a category filter.
- **`/tags`** (`TagsContainer`/`TagsStateService`) — every tag used
  across the catalog, laid out as a tag cloud where font size scales
  with how often that tag appears (a `Map<String, int>` frequency count
  over whatever `watchAll` last delivered drives a linear min↔max
  font-size mapping). Tapping a tag filters a `PaginatedItemGridView`
  shown below the cloud, without navigating away; tapping the same tag
  again clears the filter, and selecting a new one auto-scrolls the
  results heading into view (`Scrollable.ensureVisible` off a `GlobalKey`
  in `_TagsBodyState.didUpdateWidget`). The item detail page's tag chips
  link here too, via `/tags?tag=<tag>`, which pre-selects that tag on
  load (`TagsContainer.initialTag` → `TagsStateService`'s constructor).
- **`/topics`, `/authors`, `/languages`, `/publishers`** (their matching
  `*Container`/`*StateService` pairs) — four instances of the same
  shape: collect the distinct values of one `ItemReadModel` field
  (`topic`, `creator` — flattened, since it's a list — `language`, and
  `publisher` respectively) from the live item stream, then browse them
  through the shared `AlphabetIndexView`
  (`presentation/alphabet_index_view.dart`) — an A–Z strip
  (`letterForEntry` in `application/alphabet_util.dart` buckets anything
  not starting with A–Z under `#`) that narrows to the matching entries
  on tap, then to that entry's items in a `PaginatedItemGridView` below,
  auto-scrolled into view the same way `/tags` does. Each page also
  accepts a query param to preselect an entry on load
  (`?topic=`, `?author=`, `?language=`, `?publisher=`), the same pattern
  `/tags?tag=` uses.
- **`/search`** (`SearchContainer`/`SearchStateService`) — a single text
  field, debounced 300ms (`Timer`-based cancel-and-restart in
  `SearchStateService.onQueryChanged`) before it searches, so it doesn't
  re-query on every keystroke. Firestore has no server-side text search,
  so this filters the live item stream in memory using `core`'s
  `SearchTerm.matchesAny` against each item's title, creator, publisher,
  topic, reference, tags, and year (as a string) — see
  [core-domain.md](core-domain.md#search) for why that matching logic
  lives in `core` rather than being reimplemented here. Like `/tags?tag=`,
  a `?q=` query param pre-fills and immediately runs the search on load
  (`SearchContainer.initialQuery` → `SearchStateService`'s constructor);
  the item detail page's reference and year fields link here, since
  neither has its own dedicated browsing page.
  It **searches notes too**: `SearchStateService` also watches
  `NoteReadService.watchAll()` (the notes module's application layer, the
  only way one module reaches another) and matches each note's title and
  body with the same `SearchTerm.matchesAny`. `SearchLoaded.notes` holds
  the matches; the page shows them first under "Notes (n)", as the same
  cards as the notes browser (tapping one pushes `/notes/:id`), then the
  items under "Items (n)". "No results" shows only when neither matches.
  Export covers items only. Catalog still doesn't depend on the notes
  module's presentation: `SearchView`/`SearchContainer` take a
  `noteResultsBuilder`, and `app_router.dart` passes one that builds the
  notes module's `NoteCardGridView` (a non-scrolling grid of
  `NoteCardView`s, also used by home's "Latest notes").

`PaginatedItemGridView` (`presentation/paginated_item_grid_view.dart`) is
the client-side-paginated grid `/tags`, `/topics`, `/authors`,
`/languages`, and `/publishers` all share for their filtered results —
distinct from `ItemListView`'s pagination in that it paginates a list
that's already fully in memory (a filtered subset) rather than driving
`ItemListStateService`'s page-fetching, and resets to page 1 whenever its
`Key` changes (each page passes `ValueKey(selectedEntry)`, so switching
which tag/author/etc. is selected starts back at page 1).

### Bulk import

`/items/import` (`BulkImportContainer`/`BulkImportStateService`) accepts
a `.xlsx`, `.ods`, or `.csv` file (picked via `file_picker`, decoded with
`spreadsheet_decoder` for the spreadsheet formats or the `csv` package
for `.csv`) with a header row and one item per row; `parseBulkImportFile`
(`application/bulk_import_parser.dart`) normalizes header names against
a fixed set of aliases (`author`/`authors`/`creator`/`creators` all map
to the `creator` column, `isbn`/`reference` both map to `reference`,
etc.), then validates each row against the same constraints the domain
value objects enforce — an invalid or missing required field doesn't
abort the import, it's collected as a per-row error and surfaces in a
preview table (`BulkImportPreview.validRows`/`invalidCount`) before
anything is written. Confirming the import calls
`ItemWriteService.create` once per valid row sequentially, emitting
`BulkImportImporting(total, completed)` after each one so the view can
show live progress, and finishes on `BulkImportDone(succeeded, failures)`
— a per-row try/catch means one row failing (e.g. a transient write
error) doesn't stop the rest of the batch.

### Export

Every page that shows a filtered list of items — `/items`, `/completed`,
`/categories/:category`, `/search`, and the selected-entry results on
`/tags`/`/topics`/`/authors`/`/languages`/`/publishers` — has an Export
button (`exportItemsWithFeedback`, `presentation/bulk_export_feedback.dart`)
that writes exactly the items currently displayed to a `.csv` file, in
the same column layout `parseBulkImportFile` reads
(`application/bulk_export_service.dart`: `buildBulkExportCsvBytes` +
`buildBulkExportFileName`, UTF-8 BOM prefixed so Excel detects the
encoding), so an exported file can be re-imported without remapping.
Saving goes through `FilePicker.platform.saveFile` — the same package
already used for picking the bulk-import file — which opens a native
save dialog on desktop/mobile and triggers a browser download on web, no
extra platform-specific code needed.

### Downloading data (local copies)

Every module's header menu (Database, Notes, Tasks, Kakebo — the wide
dropdowns and the narrow hamburger alike) ends with a **Download data**
entry (`downloadDataLabel`) that saves the whole module, unfiltered, to a
single `.json` file, so the user can keep local copies of everything they
have in Firestore. It's a full-fidelity backup, unlike the catalog's CSV
Export above, which only covers the items on screen and drops ids and
timestamps so the file can be re-imported.

| Menu | File | Collections |
|---|---|---|
| Database | `vaniabase-database-<yyyy-MM-dd>.json` | `items` |
| Notes | `vaniabase-notes-<yyyy-MM-dd>.json` | `folders`, `notes` (body as stored, i.e. Markdown) |
| Tasks | `vaniabase-tasks-<yyyy-MM-dd>.json` | `tasks` |
| Kakebo | `vaniabase-kakebo-<yyyy-MM-dd>.json` | `accounts`, `categories`, `movements` (amounts in cents, days as `yyyy-MM-dd`) |

Every file shares one envelope (`shared/backup/backup_file_util.dart`,
`buildBackupFile`): `app`, `module`, `version` (`backupFormatVersion`,
currently 1), `exportedAt`, `counts` per collection, then the
collections themselves. Records keep their Firestore ids (so references
such as a note's `folderId` or a movement's `accountId`/`categoryId`
resolve within the file), enums are written by name, timestamps as UTC
ISO-8601, and each collection is sorted oldest first (movements by day).
Catalog images are referenced by `imageUrl`; the image files themselves
aren't downloaded.

Each module owns its slice under `application/backup/`: a
`<Module>BackupReadService` port with one-shot `fetchAll…()` reads, and a
pure `<module>_backup_util.dart` (`build<Module>Backup` serialises,
`load<Module>Backup` fetches then serialises). The Firestore repository
implements the port with a plain `where('owner_id', …).get()` — a
deliberate exception to the live-`watchAll` rule below, since a stream's
first snapshot can come from the local cache (which may only hold a
limited query's documents, e.g. the latest notes) and a backup must not
be silently partial. The presentation helper
(`presentation/download_<module>_backup_util.dart`) hands the loader to
`downloadBackupWithFeedback` (`shared/backup/download_backup_util.dart`),
which shows a "Preparing…" snackbar, saves via `saveBackupFile`
(`FilePicker.platform.saveFile`, like Export) and reports the record
count, or an error. Cancelling the save dialog shows nothing.

**Download all data** (`downloadAllDataLabel`) grabs every module at
once, e.g. for a monthly snapshot. On wide screens it's a download icon
button in the header, right after the module dropdowns; in the narrow
hamburger it's its own entry below the modules. It produces the same
four files as the per-module entries (one `.json` per module, not
merged). `downloadAllData` (`shared/layout/download_all_data_util.dart`)
passes the four module loaders to `downloadAllBackupsWithFeedback`
(`shared/backup/download_all_backups_util.dart`), which fetches them all
in parallel first — if any read fails nothing is saved and it reports
"Could not download all data." — then saves each file in turn through
`saveBackupFile`. On web that's four browser downloads (the browser may
ask once to allow multiple downloads); on desktop/mobile it's one save
dialog per file. The final snackbar reports how many files and records
were saved; cancelled dialogs are skipped, a file that fails to save
doesn't stop the rest ("Downloaded X of N files; some could not be
saved."), and cancelling every dialog shows nothing.

### Adding and viewing an item

`/items/new` and editing an existing item both use the same
`ItemFormView` (`initial: null` means "add" mode) covering every field
an item has — title, creator(s), publisher, category, format(s), a
completed checkbox, and the optional tags/topic/year/description/
language(s)/reference/image. `format` is multi-select (a `Wrap` of
`FilterChip`s over every `formatLabels` entry — at least one is
required) and `language` is a comma-separated text field, mirroring
`tags`/`creator`, each entry checked against the same 2-letter-code
pattern the domain's `Language` value object enforces — both are lists
end-to-end (`ItemReadModel.format`/`.language`, Firestore array fields)
since a real-world item can have more than one (a movie's multiple audio
tracks, a DVD+Blu-ray combo pack). `ItemMapper.toReadModel` also accepts
a legacy single-string value for either field (items written before this
became a list), wrapping it in a one-element list on read — so existing
data keeps working with no migration, and just becomes a proper array
the next time the item is edited and saved. The image is picked from the
gallery (`image_picker`) and uploaded to Firebase Storage
(`FirestoreItemRepository._uploadImage`); removing it clears the
`image_url` field and deletes the stored object.

`/items/:id` (`ItemDetailStateService`) lays out differently either side
of `itemDetailWideBreakpoint` (700px, `item_detail_view.dart`). Wide: the
image sits beside a scrollable column of the rest of the fields, with
text **Back**/**Edit** buttons above them. Narrow: the image becomes a
full-bleed hero behind the title/creator (`_ItemHeroImage`, a dark
gradient over the bottom of the image keeps that text legible over any
photo), and Back/Edit become translucent `OverlayIconButton`s
(`shared/layout/overlay_icon_button.dart` — a pill-shaped semi-transparent
button meant to sit on top of image content) that fade in as the page
scrolls. On narrow screens the hero image also stays visually pinned in
place while the field list scrolls up over it, like a bottom sheet over a
header photo, rather than scrolling away with the rest of the page: the
image is a normal child at the top of the scrolling `Column` (not a
separate `Positioned` layer behind the `Scrollable`, which would put it
outside the scroll gesture's hit-test region and make it untappable —
`Scrollable` always claims its whole bounds for the drag gesture) and is
counter-translated by the live scroll offset each frame
(`Transform.translate` in `_NarrowItemDetailState.build`, offset clamped
to `[0, constraints.maxHeight]`) so it renders at a fixed screen position
even as its layout position scrolls normally; the field list's opaque
background then naturally paints over it as it scrolls up. The same
scroll offset also drives `headerOpacity` for the Back/Edit bar (a 120px
fade distance) — both are recomputed straight from
`ScrollController.offset` on every scroll notification (not cached behind
a change check), since the sticky-image translate needs to track the
full scroll range, not just the short header fade. On narrow screens
`AppShellView` also hides the app's own header entirely on this route
(`_isItemDetailPage` check), letting the hero image use the full viewport
height instead of losing space to two stacked toolbars. Either layout's
back button pops the navigation stack (falling back to `/items` if the
page was opened directly, e.g. from a shared link). Tapping the image
opens it fullscreen (`openFullscreenImage` →
`presentation/item_detail/fullscreen_image_view.dart`): a black
`InteractiveViewer` (pinch/scroll to zoom, up to 4x) with a tap-to-toggle
`OverlayIconButton` back control, pushed on the root navigator so it
covers the app shell too. A chip next to the title reflects `completed`
("Completed" vs. "Not completed") and is itself tappable — toggling it
calls `ItemDetailStateService.toggleCompleted()`, which writes through
`ItemWriteService.update` and updates the chip in place, without a full
page reload.

Most other fields link back into the browsing pages they came from,
filtered to that exact value: publisher → `/publishers?publisher=`,
category → `/categories/:category`, format → `/formats/:format`, topic →
`/topics?topic=`, language → `/languages?language=`, and the tag chips →
`/tags?tag=` (see "Browsing: categories, formats, tags, topics, authors,
languages, publishers, and search" above). Reference and year have no
dedicated browsing page, so they link to `/search?q=` instead. Creator
has no field row of its own — since it's already shown right under the
title on the hero image, that text is itself the tap target
(`_HeroCreatorLinks`, nested inside the hero image's own tap-to-fullscreen
`GestureDetector`; Flutter's gesture arena resolves a tap on the name to
the more specific inner recognizer), linking to `/authors?author=`.
Format and language can each hold more than one value, so those two
fields render as plain comma-joined text with each value individually
tappable (`_LinkedValuesRow`) rather than as chips — chips are reserved
for tags, the one multi-value field meant to visually stand out as
freeform/user-defined rather than a fixed catalog value.

Editing an item also offers **Delete**, which confirms via a dialog
before calling `EditItemStateService.delete()` — this removes both the
Firestore document and its stored image.

### Session persistence

`SessionStateService` doesn't manage tokens itself — it wraps
`FirebaseAuth.instance.authStateChanges()`, so it just reflects whatever
Firebase Auth's own (browser-persisted, auto-refreshing) session state
is. `main.dart` awaits `SessionStateService.ready`
(`FirebaseAuth.authStateReady()`) before `runApp`, so a page reload
resolves the real signed-in/out state before the router makes its first
redirect decision, rather than flashing `/login` first.

## Look and feel

- **Typography** — Inconsolata everywhere (`AppTheme`, via
  `google_fonts`), a deliberate monospace choice rather than the
  Material default.
- **Color** — primary is a light purple, seeded through Material 3's
  `ColorScheme.fromSeed` so every derived shade (containers, borders,
  disabled states, ...) stays in family automatically rather than being
  hand-picked. Links use the *secondary* color, which differs by theme
  on purpose: a deeper purple on light backgrounds where a pale one
  wouldn't have enough contrast, and a lighter, higher-luminance purple
  on the app's dark background (`AppTheme._darkBackground`, a dark
  near-black rather than pure `#000000`) so it stays legible there.
- **Theme switching** — `ThemeStateService` toggles `ThemeMode` app-wide
  from the header button (light/dark/system, not just a two-way toggle);
  both `ThemeData`s are pre-built in `AppTheme` rather than computed
  per-toggle. The choice persists across reloads via `shared_preferences`
  (`ThemeStateService`'s constructor seeds its initial state by reading
  the `theme_mode` key, `setMode` writes it back), defaulting to dark
  when nothing's stored yet rather than following the OS.
- **Icons** — `pixelarticons` (`Pixel.*`) throughout instead of Material
  icons, matching the pixel-art aesthetic.

## Under the hood

- **State management** — one state service per page/concern, living in
  that feature's `application/` layer, not presentation (`LoginStateService`,
  `SignupStateService`, `HomeStateService`, `ItemListStateService`,
  `AddItemStateService`, `EditItemStateService`, `ItemDetailStateService`,
  `BulkImportStateService`, `CategoriesStateService`, `FormatsStateService`,
  `TagsStateService`, `TopicsStateService`, `AuthorsStateService`,
  `LanguagesStateService`, `PublishersStateService`, `SearchStateService`),
  plus three app-wide/shared ones outside any single page's `application/`
  layer, in `shared/`: `SessionStateService` (who's signed in),
  `ThemeStateService` (light/dark/system), and `ItemViewModeStateService`
  (list/two-columns/grid — instantiated once per page rather than as a
  single app-wide singleton, so each list page keeps its own choice).
  The kakebo module adds `KakeboCalendarStateService`,
  `MovementFormStateService`, `AccountsStateService` and
  `CategoriesStateService`.
  The notes module adds `NotesBrowserStateService`,
  `PinnedNotesStateService`, `LatestNotesStateService`,
  `AddNoteStateService`, `EditNoteStateService`,
  `NoteFolderFormStateService` and `DeleteNoteFolderStateService`. Each is
  implemented as a `Cubit<State>` (the sealed state classes live
  alongside their service in the same file, not split out separately),
  but named/placed to say what it *is* (application's reactive state
  holder) rather than which library implements it — see
  [03-application-layer-cqrs.md](03-application-layer-cqrs.md#readwrite-services-stay-pure-the-state-service-holds-the-reactive-state).
  Pages subscribe to state via `BlocProvider`/`BlocBuilder` and choose
  which view to render; views are pure/props-only — see
  [05-presentation-layer.md](05-presentation-layer.md).
- **Wiring** — `get_it` as the composition root (`composition_root.dart`),
  explicit `registerLazySingleton`/`registerFactory` calls, no codegen —
  see [08-tech-flutter-dart.md](08-tech-flutter-dart.md). Besides the two
  app-wide state services, `getIt` also holds the `SharedPreferences`
  instance (`registerSingleton`, awaited once during
  `configureDependencies` since obtaining it is itself async) that
  `ThemeStateService` reads/writes; a per-page state service is
  constructed directly in its Page's `BlocProvider.create` instead.
- **Firebase** — `firebase_auth` and `cloud_firestore` are called
  directly from infrastructure (`FirebaseIdentityRepository`,
  `FirestoreItemRepository`); nothing above the infrastructure layer
  imports either package, so the application/presentation layers stay
  ignorant of Firebase the same way they were previously ignorant of
  `package:http`.
- **Completed status** — items carry a `completed` flag (Firestore field
  `completed`, defaulting to `false` when absent on older documents —
  see `ItemMapper.toReadModel`). It's set via the checkbox in
  `ItemFormView` (shared by add/edit), threaded through
  `ItemWriteService.create`/`update` and the two state services, and
  rendered as a tappable status chip on the detail page (`_CompletedBadge`
  in `item_detail_view.dart`) that toggles it directly without opening
  the edit form.
- **Firebase configuration** — `firebase_options.dart` builds the
  project's `FirebaseOptions` per platform (web/android/ios/macos) from
  environment variables (`FIREBASE_API_KEY`, `FIREBASE_API_KEY_ANDROID`,
  `FIREBASE_API_KEY_IOS`, ...) rather than hardcoding them, read via
  `flutter_dotenv` from `frontend/.env` (gitignored; `main.dart` calls
  `dotenv.load()` before `Firebase.initializeApp`, which runs before
  anything else). Copy `frontend/.env.example` to `frontend/.env` and fill
  in your project's config to run locally — the committed
  `google-services.json` / `GoogleService-Info.plist` that `flutterfire
  configure` normally generates are gitignored and unused here for the same
  reason. Linux/Windows aren't supported since Firebase's Flutter plugins
  don't target them. Per-user data isolation is enforced server-side by
  `firestore.rules` at the repo root, not by anything in the Flutter app.
