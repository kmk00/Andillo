# Cloud snapshot sync (folder and WebDAV)

Andillo is local-first. SQLite remains the primary working copy. Sync is an
optional, manual snapshot workflow, not a managed account or real-time merge.

## Backends

- **Cloud folder** — upload a full backup ZIP into a folder managed by a
  desktop cloud client (Nextcloud, Dropbox, Google Drive, …).
- **WebDAV** — upload the same ZIP directly to a Nextcloud, ownCloud or generic
  WebDAV server with HTTP Basic auth.

Both backends reuse `BackupService`: the ZIP contains the SQLite database
(including word notes), media, covers, backgrounds and `manifest.json`. Upload
replaces the remote snapshot. Restore downloads/copies it, then stages it for the
**next** application start so the running database is never replaced underneath
an open connection.

## WebDAV setup

Settings → Data → Cloud sync → **WebDAV**.

| Field | Example |
| --- | --- |
| Server URL | `https://cloud.example.com/remote.php/dav/files/alice` |
| Remote folder | `Andillo` |
| Username | `alice` |
| Password | an app password (recommended when 2FA is enabled) |

The remote folder must already exist. The snapshot is stored as
`<remote folder>/andillo-sync.zip` (the shared sync filename).

Buttons:

- **Save WebDAV settings** — stores URL/path/username in SQLite and, only when
  entered, the password in the platform keychain.
- **Test connection** — PROPFIND on the remote folder. A 401/403 is reported as
  an authentication failure; a 404 means the server was reached but the folder
  is missing.
- **Clear password** — deletes the keychain entry. Clearing is explicit; an
  empty password field never deletes an existing secret.
- **Upload snapshot** / **Restore from cloud** — PUT and GET the ZIP. Restore
  asks for confirmation and is applied on the next launch.

## Security and privacy

- Passwords live in `flutter_secure_storage` (system keychain), key
  `sync.webdav.password`. They are not written to SQLite, backups or logs.
- URLs containing `user:password@` are rejected so credentials cannot leak into
  the settings table.
- HTTPS is required for non-loopback hosts. Plain HTTP is accepted only for
  `localhost`, `127.0.0.1`, `[::1]` and `*.localhost`, primarily for local
  development and tests.
- Transport protection is HTTPS. Snapshots are **not** additionally encrypted
  by Andillo and are not encrypted at rest by the app; rely on the server's
  HTTPS and storage controls. The backup contains user data and media, including
  word notes, custom covers, app/deck backgrounds and playlist images.
- AI API keys are not part of the snapshot.

## Timestamps and restore behaviour

Status uses the remote `getlastmodified`/`Content-Length` (PROPFIND, with a HEAD
fallback) and the local database mtime. The UI shows both times and whether
local or remote looks newer. The restore confirmation repeats that indication.

This is a heuristic, not conflict resolution:

- Local newer → uploading replaces the remote snapshot.
- Remote newer → restoring replaces local data on the next start.
- Clocks on the client and server can disagree.
- A whole-database restore discards local changes made since the snapshot.

Close Andillo on other devices before uploading or restoring.

## Known gaps

- **No incremental sync or merge.** Each operation transfers and replaces the
  whole snapshot. There is no per-table revision tracking, mutation queue or
  conflict resolution for reviews, card scheduling, word notes or background
  choices.
- **No automatic retry/background scheduling.** Sync is manual.
- **Folder creation is not automated.** The remote WebDAV folder must exist;
  Andillo does not run MKCOL to create missing collections.
- **Provider quirks are not abstracted.** Some servers disable PROPFIND,
  require app passwords, use unusual base paths, or handle redirects/basic auth
  differently. Test with the specific provider. Nextcloud/ownCloud normally use
  `/remote.php/dav/files/<username>`.
- **Large snapshots are buffered in memory** for PUT because the backup ZIP is
  built in memory by `BackupService`.
- **No real-provider integration test.** Automated tests use a loopback mock
  HTTP server, not a live Nextcloud/ownCloud instance.

Incremental sync, conflict resolution and provider-specific adapters are
documented follow-ups, not implemented features.
