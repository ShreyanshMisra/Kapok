# Architecture

## Overview

```mermaid
flowchart TD
    UI["Pages and widgets<br/>lib/features, lib/app"] -->|events| Bloc["BLoCs and cubits"]
    Bloc -->|states| UI
    Bloc --> Repo["Repositories<br/>lib/data/repositories"]
    Repo -->|reads| FS["FirebaseSource"]
    Repo -->|cache| HS["HiveSource"]
    Repo -->|"changes that can wait"| Sync["SyncService"]
    Repo -->|"changes that need a connection"| FS
    Sync -->|online| FS
    Sync -->|"offline: queue"| Hive[("Hive")]
    HS --> Hive
    FS --> Firestore[("Firestore and Auth")]
    Repo --> Maps["OfflineMapSource"]
    Maps --> Mapbox[("Mapbox SDK tile store")]
```

- **Pages and widgets** show state and send events. They never call Firebase or Hive.
- **BLoCs** turn events into repository calls and states. Failures carry an `AppErrorCode`, never text.
- **Repositories** decide between server, cache and queue, and check permissions.
- **Sources** each wrap one backend.

`lib/injection_container.dart` builds everything with `get_it` and passes dependencies through constructors. Only `main.dart`, `kapok_app.dart` and pages read from the locator.

## State

| BLoC or cubit | Holds |
|---|---|
| `AuthBloc` | The signed-in user |
| `TeamBloc` | The user's teams, and the members of the last opened team |
| `TaskBloc` | The tasks currently loaded |
| `MapBloc` | The camera and the offline map region |
| `ThemeCubit`, `LanguageCubit` | Preferences, saved in Hive |

Each is created once, in `lib/app/kapok_app.dart`, and shared by every page. `TeamState` and `TaskState` carry their lists in every subclass, so a page never loses its data while something loads or fails.

Because the BLoCs are shared, a page that loads a narrower list must restore the full one. `TeamDetailPage` loads one team's tasks and reloads all of the user's teams and tasks when it closes.

## Navigation

Named routes live in `lib/app/router.dart`. `/task-detail` and `/team-detail` check their arguments and show `NotFoundPage` if they are missing, for example after a browser refresh. A listener in `kapok_app.dart` moves the user when they sign in or out:

| Situation | Destination |
|---|---|
| First launch | Onboarding slides, then sign-in |
| New account | Create Team, Join Team or Home, by role |
| No role or team yet | Role selection |
| First sign-in on this device | About, with a Continue button |
| Otherwise | Home |

`/analytics` exists but nothing links to it.

## Offline changes

Every change that is safe to apply late goes through `SyncService.submit`, online or offline, so a replay runs the same write as a live change.

```mermaid
sequenceDiagram
    participant R as Repository
    participant S as SyncService
    participant H as Hive queue
    participant F as Firestore
    R->>S: submit(change)
    alt online and nothing queued
        S->>F: write
        F-->>S: accepted or refused
        S-->>R: result or error
    else offline, unreachable, or older changes waiting
        S->>H: store with the user's ID
        S-->>R: queued
        Note over S,H: on reconnect, launch, return to the app or retry timer
        S->>F: replay, oldest first
        alt accepted
            S->>H: remove
        else refused by the server
            S->>H: move to sync_failed
            Note over S: the banner offers Retry and Discard
        end
    end
```

Joining, leaving, deleting or transferring a team, removing members, changing roles and deleting an account depend on the server's current state, so they need a connection. The reasoning is in [ADR-002](adr/002-offline-write-queue.md).

Lists come from the server when it answers and from Hive when it can't be reached. A refusal, such as `permission-denied`, is shown as an error instead of being hidden behind cached data. Queued task changes are applied on top of what the server returns.

## Joining a team

```mermaid
sequenceDiagram
    participant U as App
    participant F as Firestore
    participant R as Security rules
    U->>F: get teamCodes/{code}
    F-->>U: teamId
    U->>F: one batch: users/{uid}.joinCode = code,<br/>teams/{teamId}.memberIds += uid
    F->>R: evaluate the batch
    R->>R: joinCode after the write == team.teamCode?<br/>team active, 50 members or fewer,<br/>only this user added?
    alt all true
        R-->>U: joined
    else
        R-->>U: permission-denied
    end
```

The team can't be read before joining, and codes can't be listed. See [ADR-001](adr/001-invite-code-proof.md).

## Startup

`main.dart` loads `.env`, starts Firebase and crash reporting, registers dependencies, opens Hive and runs `KapokApp`. If any step fails, `StartupErrorApp` offers a retry instead of a blank screen. Crashlytics is skipped on web, which it doesn't support.

## Errors

`FirebaseSource` and the repositories throw an `AppException` with an `AppErrorCode`. `lib/core/error/error_message.dart` turns the code into English or Spanish text. Exception text and Firebase codes are never shown to users.
`failure_kind.dart` separates failures worth retrying from refusals. `SyncService` and the cache fallback both rely on it.
