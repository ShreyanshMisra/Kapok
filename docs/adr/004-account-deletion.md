# 004: Keep a team's tasks when an account is deleted

**Status:** accepted

## Context

Apple and Google require deletion inside the app. A volunteer's tasks belong to the team's work, so deleting them would leave gaps in the middle of a response.

## Decision

Deletion removes the person and keeps the work.

1. The user enters their password again. This comes first, because Firebase refuses to delete an account after an old sign-in, and by then its data would be gone.
2. Leaders of an active team have to transfer or close it first.
3. Their ID on tasks becomes `deleted_user`, and they leave every team.
4. `users/{uid}` and `mapSnapshots/{uid}` are deleted, together with the last of those changes.
5. The Firebase account is deleted, then everything stored on the device.

## Consequences

- No name or email stays on tasks, and `createdBy` and `assignedTo` no longer identify anyone. Titles and descriptions are kept as written, and the create-task form tells people not to enter names.
- **Gap:** each entry in a task's `statusHistory` keeps the user ID of whoever changed the status (`changedBy`). It leads to no profile, but it still links that person's changes together, and the privacy policy says tasks are kept without linkage to the user. Closing it needs a new rules clause, and a way to find tasks where someone only changed the status. Settle it with the legal review.
- Large accounts need more than one write. If one fails, the profile still exists and deleting again finishes the job.
- A closed team keeps its former leader's user ID in `leaderId`, `memberIds` and task history. The ID no longer leads to a profile.
- The rules allow exactly these changes, even for teams the user has left. Data in Firebase Analytics and Crashlytics follows Google's retention settings.
