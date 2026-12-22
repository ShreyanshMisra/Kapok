# Review guidance

Report a problem only with the file, the line and what goes wrong for a user. List at most five nits.

Look hardest at:

- **Rules and writes.** Each write in `FirebaseSource` needs a matching clause in `firebase/firestore.rules` and a case in `firebase/rules_test.py`. Check that a rule change doesn't let one team reach another's data.
- **Offline changes.** Would this still be right if it were replayed hours later, after a restart, by the same user? Are entries queued by older builds still readable?
- **Failures.** A failed save must not look like success, and users must not see exception text.
- **Privacy.** No names, emails or task text in logs, analytics or crash reports.
- **Client decisions.** Flag visible changes to color, wording or behavior that the pull request doesn't mention.

Skip `*.g.dart`, `lib/core/localization/generated/`, lock files, and formatting. CI checks those.
