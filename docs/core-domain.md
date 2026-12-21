# `core` — the domain

`core` is a plain Dart package with no Flutter, no HTTP, no database
driver — just the bounded contexts that define what vaniabase *is*,
independent of how it's shown (`frontend`). `frontend` depends on it; it
depends on nothing project-specific.

For the architectural rules this package follows (entities, value
objects, private constructors, ports), see
[01-domain-layer.md](01-domain-layer.md). This document is about what's
actually modeled and why, not how DDD is applied mechanically.

The code carries no comments (a project rule), so this document is where
each rule's intent is written down.

## Catalog — what vaniabase is for

The pitch: **one private place to track everything you own or want to
track** — books, comics, magazines, movies, video games, and music
albums — instead of splitting that across five different apps (or a
spreadsheet).

An **Item** (`modules/catalog/domain/entities/item.dart`) is one entry in
that catalog. Every item belongs to exactly one owner (`ownerId`) — there
is no shared or public catalog, no browsing other users' collections.
Fields:

| Field | Required | Meaning |
|---|---|---|
| `title` | yes | What it's called |
| `creator` | yes | Author(s)/director(s)/artist(s) — a list, so co-authored works aren't forced into one string |
| `publisher` | yes | Who put it out |
| `category` | yes | `book`, `comic`, `magazine`, `movie`, `videogame`, or `musicAlbum` |
| `format` | yes | The physical/digital shape(s) it's in — a list, so a combo pack (e.g. DVD+Blu-ray) or a reissue isn't forced into one value — see below |
| `tags` | no | Freeform labels, for the user's own filtering/organizing |
| `topic` | no | Subject matter, distinct from tags (e.g. "cooking" vs. a personal tag like "to re-read") |
| `year` | no | Publication year |
| `description` | no | Free text |
| `language` | no | A list of 2-letter codes — a movie can carry more than one audio track |
| `reference` | no | ISBN or other catalog/reference number |
| `imageUrl` | no | Cover art |

### The category/format rule

Not every format makes sense for every category — a `musicAlbum` can't
be a `paperback`, a `book` can't be `vinyl`. This is enforced by
`ItemFormatPolicy`
(`modules/catalog/domain/services/item_format_policy.dart`), a domain
service (it's a rule about the relationship between two value objects,
not something either owns alone):

| Category | Allowed formats |
|---|---|
| `book` | `hardcover`, `paperback`, `ebook` |
| `comic` | `hardcover`, `paperback`, `ebook` |
| `magazine` | `paperback`, `digitalDownload` |
| `movie` | `dvd`, `bluRay`, `vhs`, `digitalDownload` |
| `videogame` | `cartridge`, `dvd`, `bluRay`, `miniDisc`, `digitalDownload` |
| `musicAlbum` | `cd`, `vinyl`, `cassette`, `miniDisc`, `digitalDownload` |

Since `format` is a list (`ItemFormats`, holding at least one `Format`),
the policy checks *every* selected format against the category — a
`movie` can be `[dvd, bluRay]` but not `[dvd, cd]`. `Item.create` and
`Item.update` both check this policy and throw
`InvalidFormatForCategoryError` if it's violated — so an invalid
category/format pairing can never exist in the system, not even
transiently, regardless of which layer is constructing the item.

An item can only ever be read, edited, or deleted by the user who owns
it. In the current Firebase-backed setup this is enforced by
`firestore.rules` at the data layer (`request.auth.uid ==
resource.data.ownerId`) rather than by `Item.isOwnedBy(userId)` — see
[frontend-app.md](frontend-app.md) for how the frontend talks to
Firestore.

### Search

`modules/catalog/domain/search/` holds the actual "does this item match
what the user typed" logic, kept independent of any storage or query
mechanism:

- **`SearchTerm`** — a value object (trimmed, 1-100 characters) whose
  `matchesAny(candidates)` method is the matching algorithm itself:
  case-insensitive substring matching against whatever list of strings
  it's given. This is deliberately generic — it doesn't know about
  `Item` at all — so it can be reused anywhere a "does this text match
  this query" check is needed.
- **`Item.matches(SearchTerm)`** — the entity's own predicate, in the
  same spirit as `isOwnedBy`: it hands `SearchTerm.matchesAny` its own
  title, creator, publisher, topic, reference, and tags.
- **`ItemSearch.filter(items, term)`** — a small domain service that
  filters a `List<Item>` down to the matches (or returns every item
  unfiltered when the term is empty).
- **`ItemCriteria.search`** — the existing query-criteria pattern
  (`ownerId` + `pageRequest` + optional `category`) gained an optional
  `SearchTerm` field, so a search is just another criterion, not a
  separate query mechanism.

`frontend` doesn't hold full `Item` entities (see
[frontend-app.md](frontend-app.md)), so its search page calls
`SearchTerm.matchesAny` directly against its own read model's fields
rather than going through `Item.matches`/`ItemSearch` — the reusable
part is the matching algorithm on `SearchTerm`, not the entity-shaped
wrapper around it. The same page searches notes by passing each note's
title and body to `SearchTerm.matchesAny`, which is why it was kept
generic.

## Identity — accounts and sessions

The second bounded context: registering an account and proving who you
are on each request. Authentication itself is now handled by Firebase
Auth directly from `frontend` (see
[frontend-app.md](frontend-app.md)) rather than by a backend built on
this domain model, so the entities below currently describe the
identity rules as modeled in `core` without a consuming
application/infrastructure layer. Two entities:

**User** (`modules/identity/domain/entities/user.dart`) — an email,
a username, and a password hash. Business rules live in the value
objects, not scattered across handlers:

- **Email** — normalized (trimmed, lower-cased) on creation, must look
  like an email. Normalizing here means `Jane@Example.com` and
  `jane@example.com` are the same account — one less way to
  accidentally allow duplicate signups.
- **Username** — 3-30 characters, letters/digits/underscore only.
- **Password** — 8-128 characters, at least one letter and one digit.
  The domain only ever sees the raw password long enough to validate
  its shape; hashing would happen in an infrastructure adapter (e.g. a
  `PasswordHasher` implementation) — `PasswordHash` is what actually
  gets stored and compared. Firebase Auth handles this itself for the
  credentials it manages.

Both email and username are unique account-wide — registering with one
already taken fails with `EmailAlreadyRegisteredError` /
`UsernameAlreadyTakenError` rather than silently overwriting anything.

**RefreshToken** (`modules/identity/domain/entities/refresh_token.dart`)
— models a long-lived credential issued alongside a short-lived access
token at login, so an app wouldn't need to ask for a password again every
15 minutes. It knows its own validity: `isExpired` (past `expiresAt`),
`isRevoked` (explicitly logged out via `revoke()`), and `isValid`
(neither). Firebase Auth manages its own token refresh under the hood, so
`frontend` doesn't currently construct this entity — it's kept here as
domain modeling for a self-issued session, should the project ever need
one again.

## Notes — folders of free-form notes

The third bounded context, modeled on Apple Notes: a user keeps notes,
and every note lives in exactly one folder. Two entities, stored as two
flat Firestore collections (`note_folders`, `notes`) rather than notes
nested inside their folder, so a note can move between folders by
changing one field, "latest notes across all folders" is a single query,
and no document grows without bound.

**NoteFolder** (`modules/notes/domain/entities/note_folder.dart`) — an
owner and a **FolderName** (1-100 characters, trimmed). `rename()` is the
only mutation. Folder names are meant to be unique per user, but that is
a check for the application layer (Firestore can't enforce uniqueness),
not something the entity can guarantee on its own.

**Note** (`modules/notes/domain/entities/note.dart`) — an owner, the
`NoteFolderId` it belongs to, a **NoteTitle** (1-200 characters), a
**NoteBody** (up to 100,000 characters, empty allowed via
`NoteBody.empty()`), a `pinned` flag, a `locked` flag, a **NoteColor**
(`none` or one of purple, magenta, yellow, blue, green, orange, teal;
`NoteColor.parse` throws `InvalidNoteColorError` on any other name), a
**NoteImportance** (`low`, `mid` or `high`, `low` by default;
`NoteImportance.parse` throws `InvalidNoteImportanceError` on any other
name) and a `position`.
Behaviour:

- `update(title:, body:)` changes only what is given. On a locked note it
  throws `NoteLockedError`: locking is how a user protects a note from
  accidental edits, since notes open ready to type in.
- `lock()` / `unlock()` toggle that protection. A locked note can still be
  pinned or moved to another folder (that's organising, not editing).
- `moveTo(folderId)` re-files the note at the top of its new folder;
  moving to the folder it is already in is a no-op, so it doesn't bump
  `updatedAt`.
- `pin()` / `unpin()` are idempotent for the same reason.
- `recolor(color)` sets the background colour the user tells notes apart
  by. Like pinning it's organising, so a locked note can be recoloured;
  recolouring with the same colour is a no-op.
- `changeImportance(importance)` sets how important the note is. It's
  organising too, so a locked note can change it, and setting the same
  importance is a no-op.
- `position` is the note's free order within its folder (lower comes
  first), set by the user dragging notes around. `Note.topPositionFor(at)`
  is minus `at` in milliseconds, so a new note starts above every note
  created before it. `reposition(position)` doesn't bump `updatedAt`:
  reordering isn't editing.

Every other mutation bumps `updatedAt`, which is what "latest notes"
orders by.
Repository ports: `NoteFolderRepository`
(`modules/notes/domain/repositories/note_folder_repository.dart`) and
`NoteRepository` (`modules/notes/domain/repositories/note_repository.dart`).
`NoteRepository.listByOwner(ownerId, folderId:)` returns the owner's
notes (optionally only one folder's), most recently updated first.

## Tasks — a plain to-do list

A fourth, deliberately small bounded context: a user keeps a flat list
of tasks, with no folders. One entity, stored in one flat Firestore
collection (`tasks`).

**Task** (`modules/tasks/domain/entities/task.dart`) — an owner, a
**TaskName** (1-200 characters, trimmed), a **TaskImportance** (`low`,
`mid` or `high`, `low` by default; `TaskImportance.parse` throws
`InvalidTaskImportanceError` on any other name) and a `completed` flag,
plus `createdAt`/`updatedAt`. `TaskImportance` is its own enum rather
than a reuse of `NoteImportance`, so the two modules don't depend on
each other even though the values match today.
Behaviour:

- `Task.create` starts a task as not completed.
- `rename(name)`, `changeImportance(importance)`, `complete()` and
  `reopen()` each bump `updatedAt`, and each is a no-op when nothing
  changes, so re-saving the same value doesn't count as an edit.
- A completed task can still be renamed or reprioritised: completing is
  not a lock.

Repository port: `TaskRepository`
(`modules/tasks/domain/repositories/task_repository.dart`), with
`listByOwner(ownerId, completed:)`.

## Kakebo — money across bank accounts, day by day

The fifth bounded context, named after the Japanese household ledger but
deliberately not a classic one: instead of a monthly budget sheet, it's a
calendar of money. A user keeps several **bank accounts**, records
**movements** (incomes, expenses and transfers between their own
accounts) on calendar days, and sorts incomes and expenses into their own
**categories**. Everything is in euros, stored as integer cents so no sum
ever drifts by a rounding error. Three entities, stored as three flat
Firestore collections (`kakebo_accounts`, `kakebo_categories`,
`kakebo_movements`).

Value objects (`modules/kakebo/domain/value_objects/`):

- **Money** (`money.dart`) — a signed amount of cents, at most
  ±999,999,999.99 (`MoneyOutOfRangeError` beyond). `Money.parse` reads
  what a person types: digits, an optional sign, and up to two decimals
  after either `.` or `,` (`12`, `12,5`, `-3.40`); thousands separators
  are rejected (`InvalidMoneyError`) rather than guessed, since `1.234`
  could mean either. It adds, subtracts, negates and compares.
- **MovementAmount** (`movement_amount.dart`) — the size of a movement:
  a `Money` that must be greater than zero
  (`NonPositiveMovementAmountError`). Whether money comes in or goes out
  is the movement's kind, never the amount's sign.
- **CalendarDay** (`calendar_day.dart`) — a date with no time or time
  zone (year, month, day), stored as `yyyy-MM-dd`. A movement happens on a
  day, not at an instant, so a late-night expense never slides into the
  next day when read in another time zone. It knows its week (starting on
  Monday), month and year bounds, adds days and months (clamping 31 Jan +
  1 month to 28/29 Feb) and orders itself.
- **AccountName** (`modules/kakebo/domain/value_objects/account_name.dart`) / **CategoryName**
  (`modules/kakebo/domain/value_objects/category_name.dart`) — 1-50 characters, trimmed.
- **MovementConcept** (`modules/kakebo/domain/value_objects/movement_concept.dart`) — free text describing a movement, up to 200
  characters, empty allowed.
- **AccountColor** (`modules/kakebo/domain/value_objects/account_color.dart`) — one of the app's accent colours (purple, magenta,
  yellow, blue, green, orange, teal), so each account can be told apart on
  the calendar and the chart. `AccountColor.firstUnused` picks the first
  colour no other account uses yet, in `AccountColor.defaultOrder` (blue,
  magenta, orange, purple, teal, green, yellow), as the default for a new
  account. That order puts first the colours that stay distinguishable
  for colour-blind readers and on both light and dark backgrounds, so the
  first three accounts are told apart safely without anyone choosing.
- **CategoryKind** (`modules/kakebo/domain/value_objects/category_kind.dart`: `income`, `expense`) and
  **MovementKind** (`modules/kakebo/domain/value_objects/movement_kind.dart`: `income`, `expense`,
  `transfer`); `MovementKind.categoryKind` says which
  categories fit a movement (none for a transfer), and
  `MovementKind.effectSign` is the one rule for which way money moves
  (see `effectOn` below).
- **KakeboPeriod** (`kakebo_period.dart`) — a `KakeboView` (`day`,
  `week`, `month`, `year`) plus an anchor day: its `start`/`end` (weeks run
  Monday to Sunday), its `days`, and the `previous`/`next` period of the
  same size. `chartStart` is the start, except for a single day, whose
  evolution is shown over the 30 days ending on it (one point isn't an
  evolution).
- `AccountId` (`modules/kakebo/domain/value_objects/account_id.dart`), `CategoryId`
  (`modules/kakebo/domain/value_objects/category_id.dart`), `MovementId` (`modules/kakebo/domain/value_objects/movement_id.dart`) —
  UUID v4 ids, like the other modules'.

**BankAccount** (`modules/kakebo/domain/entities/bank_account.dart`) — an
owner, a name, a colour and an **opening balance** (`Money`, may be
negative for an overdrawn account): what the account held before the first
recorded movement, so a running balance can start from real money instead
of zero. `rename`, `recolor` and `changeOpeningBalance` bump `updatedAt`
only when something changes.

**MovementCategory**
(`modules/kakebo/domain/entities/movement_category.dart`) — an owner, a
name and a fixed `CategoryKind`. A category is for incomes or for
expenses, never both, and its kind can't change afterwards (that would
silently re-file every movement using it); only `rename` exists.

**Movement** (`modules/kakebo/domain/entities/movement.dart`) — an owner, a
kind, a `CalendarDay`, a `MovementAmount`, the account it happens in, an
optional category and a concept. Built with `Movement.income`,
`Movement.expense` or `Movement.transfer`:

- A **transfer** moves money between two of the user's own accounts
  (`accountId` → `toAccountId`). The two must differ
  (`TransferToSameAccountError`) and a transfer never has a category
  (`TransferCannotBeCategorizedError`): it's neither something earned nor
  something spent, so it changes each account's balance but not the
  combined total, nor any income or expense figure.
- `effectOn(account)` is the rule every balance is built from: an income
  adds its amount to its account, an expense subtracts it, a transfer
  subtracts from the source and adds to the destination; any other account
  is unaffected. It's `MovementKind.effectSign` times the amount, the same
  rule `KakeboLedger` uses.
- `reschedule`, `changeAmount`, `describe`, `categorize` and
  `moveToAccounts` edit it, bumping `updatedAt` only on a real change and
  re-checking the transfer rules. The kind is fixed once created.

**MovementCategoryPolicy**
(`modules/kakebo/domain/services/movement_category_policy.dart`) — the
rule between a movement and a category, which neither owns alone: an
income needs an income category and an expense an expense one
(`CategoryKindMismatchError`); a transfer takes none. The errors live in
`modules/kakebo/domain/errors/kakebo_errors.dart`.

Repository ports: `BankAccountRepository`
(`modules/kakebo/domain/repositories/bank_account_repository.dart`),
`MovementCategoryRepository`
(`modules/kakebo/domain/repositories/movement_category_repository.dart`)
and `MovementRepository`
(`modules/kakebo/domain/repositories/movement_repository.dart`).

### The ledger

A day's **total** is the running balance: an account's opening balance
plus the effect of every movement up to and including that day, summed
over the accounts being looked at. A day's **net** is its incomes minus
its expenses.

**KakeboLedger** (`modules/kakebo/domain/services/kakebo_ledger.dart`) is
the domain service that computes both. Like `SearchTerm`, it works on
plain keys rather than entities, so the frontend can feed it its read
models (whose ids are Firestore's, not UUIDs): a `LedgerAccount` (key,
opening cents) per account and a `LedgerEntry` (kind, day, amount, account
key, destination key) per movement.

- Built once, it keeps for each account the days that account changed and
  the cumulative change up to each, so `balanceOf(account, day)` (end of
  that day) is the opening balance plus a binary search.
- `totalAt` and `balancesAt` sum or list the selected accounts;
  `series(from, to, accounts)` gives one `KakeboBalancePoint` per day
  (per-account and total), for a chart.
- `flowOn(day, accounts)` / `flowBetween(from, to, accounts)` give a
  **KakeboFlow**: incomes, expenses, and transfers in and out. `net` is
  incomes minus expenses. A transfer between two selected accounts cancels
  out and doesn't appear; one between a selected and an unselected account
  shows as a transfer in or out, since it does change the selected
  balance. So, for any selection, the total at the end of a period always
  equals the total before it plus the flow's `balanceChangeCents`.
- Entries pointing at an account the ledger doesn't know (deleted, or
  never there) move no balance and appear in no flow.

How the calendar uses it is described in
[frontend-app.md](frontend-app.md#kakebo).

## Shared building blocks

`shared/` holds the handful of concepts that don't belong to either
bounded context: `Timestamp` and `DomainNumber` (base value-object
patterns other value objects build on), `PageRequest`/`PageResult` (the
offset-based pagination contract `frontend`'s catalog list query uses —
see [frontend-app.md](frontend-app.md)), and `DomainError`/`DomainWarning`,
the base types every business-rule violation in this document
(`WeakPasswordError`, `InvalidFormatForCategoryError`,
`ItemNotFoundError`, ...) extends — see
[01-domain-layer.md](01-domain-layer.md#domain-errors-and-warnings-live-in-the-domain-not-the-application-layer).
