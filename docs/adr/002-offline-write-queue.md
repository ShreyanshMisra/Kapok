# 002: Queue offline changes, and record who made them

**Status:** accepted, rewritten in 1.0.0+6

## Context

Volunteers work where there is no signal, often on shared phones. Changes made offline have to survive a restart and reach the server later, under the right account.

Firestore has its own offline queue, but it doesn't run transactions offline, can't tell the user that a change was refused, and gives no way to see what is waiting.

Before 1.0.0+6, replayed changes used different code from live ones. After a restart Hive returned the queued data in a shape that failed to parse, and those changes were dropped without a word.

## Decision

`SyncService` keeps a queue in Hive.

- **One path.** Repositories submit online and offline changes the same way, so a replay is the same write.
- **In order.** If anything is waiting, new changes wait behind it. Otherwise an older edit could overwrite a newer one.
- **Owned.** Each entry stores the user's ID and is replayed only while that user is signed in.
- **Nothing dropped silently.** Changes the server refuses move to a second box. A banner offers Retry and Discard. Connection failures are retried after 1 second, 5 seconds, 30 seconds and then every 5 minutes until they succeed, and right away on reconnect, launch or return to the app. The timer matters: a phone with a network but no working internet may never report a reconnect.
- **Only what can wait.** Tasks, team details, new teams and profile edits can be queued. Joining, leaving, removing members, transferring leadership, changing roles and deleting teams or accounts need a connection, because replaying them late could undo someone else's change.

## Consequences

- The last write wins. If two people edit the same task offline, the later upload replaces the earlier one.
- Signing out with unsent changes warns the user, then discards them. Keeping them would leave one person's data on a shared phone.
- Queue entries outlive app updates. When an operation is renamed or removed, `SyncOperation.fromStored` still has to handle the old name.
