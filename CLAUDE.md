# WishShare

SwiftUI app for sharing wishlists, backed by Supabase (Postgres + Google OAuth).

## Structure

The project follows MVC. Every Swift file belongs to exactly one of these:

| Folder | Holds | Rules |
| --- | --- | --- |
| `Model/` | Data types (`WishList`, `Wish`, `User`, `Friend`) | Plain structs. No SwiftUI, no networking. |
| `View/` | SwiftUI views | Layout and user interaction only. No Supabase calls. |
| `Controller/` | `ObservableObject` classes | State and business logic. All Supabase access lives here. |
| `Services/` | Shared infrastructure (`Supabase.swift`) | Clients and configuration, not feature logic. |

### Group related files in subfolders

When several files belong to the same screen or feature, put them in a subfolder
named after it, rather than letting `View/` grow flat:

```
View/
├── HomeView.swift
├── HomeContent/            files that only HomeView and its children use
│   ├── WishListView.swift
│   ├── WishListRow.swift
│   └── Wish/               nested again when a sub-feature has its own files
│       ├── WishRow.swift
│       └── WishView.swift
└── FriendsContent/
    └── AddFriendView.swift
```

A file used by more than one feature belongs one level up, not in either
feature's folder.

## Conventions

- **Comments in English**, even though the UI is in Norwegian. Write them only
  where the *why* is non-obvious; don't restate what the code says.
- **User-facing strings are Norwegian.** Keep terms consistent with the app:
  *ønskeliste*, *ønske*, *venner*, *delt med deg*.
- Controllers are `@MainActor final class ... : ObservableObject`.
- Async controller methods take what they need as parameters (e.g.
  `fetchWishLists(for currentUserID:)`) rather than reaching into other controllers.

## Supabase

- **Access control is enforced by RLS, never by the app.** Anyone can call the
  API with the anon key, so hiding something only in SwiftUI is cosmetic.
  If a user shouldn't see or change a row, write the policy.
- Postgres is snake_case, Swift is camelCase — map with `CodingKeys`.
- Write with a dedicated `Encodable` payload struct when the model doesn't match
  the table (extra fields like `WishList.wishes`, or missing ones like
  `wish_list_id`). Let the database fill `created_at` and other defaults.
- Because of `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY`, a file calling
  Supabase needs **both** `import Supabase` (for `.from`) and `import PostgREST`
  (for `.select`, `.insert`, `.eq`, `.execute`, `.value`).

## Traps worth remembering

- **`let id = UUID()` breaks decoding.** A `let` with a default value is silently
  excluded from `Codable`, so every fetched row gets a fresh random id. Use
  `var id: UUID = UUID()`.
- **A missing `@EnvironmentObject` is a runtime crash, not a compile error.**
  After adding one to a view, update every `#Preview` that renders it *or can
  navigate to it*.
- **Demo mode must work entirely offline.** Controllers guard with
  `guard !isDemo else { ... }` and mutate local arrays instead of calling
  Supabase. Keep that path working when adding a feature.
- `.listRowBackground` and `.listRowInsets` apply to a row or a `Section`, never
  to the `List` itself.

## Building

Xcode is installed but not selected, so command-line builds need:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcodebuild \
  -project WishShare.xcodeproj -scheme WishShare \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

Secrets live in `Secrets.xcconfig` (gitignored). They reach the app through
`Config/Info.plist`, because `INFOPLIST_KEY_*` only works for Apple's own keys —
not custom ones.
