# 001: Prove the invite code in security rules

**Status:** in production since 2026-11-20

## Context

People join a team by typing a six-character code. The first version let any signed-in user read every team and add themselves, so the code protected nothing.

The usual fix is a server function that checks the code. Kapok has no server code, and adding some would mean a paid Firebase plan and one more thing for the client to run.

## Decision

The security rules check the code.

- `teamCodes/{code}` holds the team's ID. Anyone signed in can get a code they know. Nobody can list them.
- Joining writes two documents in one batch: `users/{uid}.joinCode`, and the team's `memberIds` with that user added.
- The rules accept the team write only if `joinCode`, read with `getAfter`, equals the team's code. They also require the team to be active, no more than 50 members, and no other change.

## Consequences

- No server code to deploy or pay for.
- Someone who knows a code can learn a team's ID, but can't read the team before joining.
- Guessing isn't rate limited. There are about 2 billion codes, and App Check would be the next step if guessing becomes a concern.
- A code can't be changed once the team exists. Leaders can remove members but not revoke a leaked code.
- The join is tied to the exact batch in `FirebaseSource.joinTeam`. Change it together with the rules, and run `firebase/rules_test.py`.
