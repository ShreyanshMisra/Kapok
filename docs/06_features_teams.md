# Teams Feature

## Overview

Teams are the organizational unit for task coordination. Each team has a leader who manages members and task assignments. Teams use unique 6-character codes for joining.

## Team Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | String | Unique identifier (`team_` plus time and random characters) |
| `teamName` | String | Display name of the team |
| `leaderId` | String | User ID of the team leader (changes only via Transfer Leadership) |
| `teamCode` | String | 6-character alphanumeric join code |
| `memberIds` | List<String> | User IDs of all members (includes leader) |
| `taskIds` | List<String> | IDs of tasks associated with the team |
| `description` | String? | Optional description (max 200 characters) |
| `createdAt` | DateTime | Creation timestamp |
| `updatedAt` | DateTime | Last modification |
| `isActive` | bool | `false` once the team is closed (defaults to `true` when missing) |

## Team Code Generation

- 6 uppercase alphanumeric characters (A-Z, 0-9)
- Generated using `Random.secure()` for cryptographic randomness
- Uniqueness verified against Firestore before acceptance
- Retries up to 5 times if collision occurs
- Example: `ABC123`, `X7YZ9K`

## Team Limits

- Maximum 50 members per team
- Join code is permanent once created
- Only one leader per team; leadership can be transferred to a member whose account type is Team Leader

## Pages

### TeamsPage (`lib/features/teams/pages/teams_page.dart`)

Main teams list view.

**Features:**
- Displays all teams user belongs to
- Team cards show name, member count, active status
- Role-based action buttons in app bar:
  - Team Leaders/Admins: "Create Team" button
  - Team Members/Team Leaders: "Join Team" button
- Empty state with contextual action based on user role:
  - Team Members: Join Team button
  - Team Leaders: Create Team + Join Team buttons
  - Admins: Create Team button
- Pull-to-refresh support

### CreateTeamPage (`lib/features/teams/pages/create_team_page.dart`)

Form for creating new teams.

**Features:**
- Team name field (required)
- Description field (optional, max 200 characters)
- Role verification (only Team Leaders or Admins)
- Info card explaining team leader benefits
- Success dialog displays generated team code
- Copy-to-clipboard functionality

**Success Flow:**
1. Form validates
2. Team created with unique code
3. Modal shows team code
4. User copies code to share with members
5. Navigate to teams list

### JoinTeamPage (`lib/features/teams/pages/join_team_page.dart`)

Form for joining existing teams.

**Features:**
- Team code input (6 characters, auto-uppercase)
- Validation (required, exactly 6 characters)
- Team Members and Team Leaders can join; Admins are sent back (they already see all teams)
- Info card explaining how to get team code
- **Skip** (`SkipTeamButton`, also on Create Team) when the page was opened by sign-up, which leaves no page to go back to

**Error Handling:**
- Invalid code → "Invalid team code"
- Already member → "Already a member of this team"
- Team full → "Team is full (max 50 members)"

### TeamDetailPage (`lib/features/teams/pages/team_detail_page.dart`)

Detailed team view with management capabilities.

**Sections:**

1. **Team Info Card**
   - Team name and member count
   - Active/Inactive status badge
   - Optional description

2. **Team Code Card** (Leader only)
   - Large display of 6-character code
   - Copy-to-clipboard button

3. **Members Section**
   - Info note explaining that leadership can only be transferred to members with a Team Leader account
   - Expandable member cards showing:
     - Member name, role, email
     - Assigned tasks list
     - Leader badge (star icon)
     - Remove button (leader only)

4. **Tasks Section**
   - List of team tasks
   - Create Task button
   - Task cards with priority/status badges
   - Tap to view task detail

**Leader Actions (Popup Menu):**
- Edit Team → opens full-screen `EditTeamPage` (pushed with `MaterialPageRoute`)
- Transfer Leadership → pick an eligible member
- Close Team → sets `isActive: false` (soft close; data kept)
- Delete Team → permanent, with confirmation
- Remove Member → confirmation dialog (from the member card)
- Copy Code / Share → on the Team Code card (`share_plus` share sheet)

**Data note:** this page loads only this team's tasks into the shared `TaskBloc`. On exit it re-dispatches `LoadUserTeams` so the rest of the app reloads all of the user's tasks.

**Member Actions:**
- Leave Team → Confirmation dialog

## Offline

Creating and editing a team works offline. The invite code of a team created offline is confirmed when it uploads, and changes if someone else took it first. Everything else about membership needs a connection: joining, leaving, removing members, transferring leadership, closing and deleting.

## People in several teams

`users/{uid}.teamIds` lists every team someone belongs to, and `teamId` the latest. The rules let teammates read a profile through either one. They check only the first five entries of `teamIds`, because rules can't loop.

Profiles from before 1.0.0+6 have no `teamIds`, so people in two teams are missing from the first team's member list. `firebase/backfill_team_ids.py` filled it in on 2026-12-22.

## Firestore Structure

Teams are stored at `teams/{teamId}`:

```json
{
  "id": "team_1234567890",
  "teamName": "Relief Squad Alpha",
  "leaderId": "user_abc",
  "teamCode": "ABC123",
  "memberIds": ["user_abc", "user_xyz", "user_123"],
  "taskIds": ["task_001", "task_002"],
  "description": "First response team for downtown area",
  "createdAt": "2024-01-15T09:00:00Z",
  "updatedAt": "2024-01-15T10:30:00Z",
  "isActive": true
}
```

## Permission Model

| Action | Who Can Perform |
|--------|-----------------|
| Create Team | Team Leaders, Admins |
| Join Team | Team Members, Team Leaders (Admins already see all teams) |
| View Team | Any team member |
| Edit Team | Team Leader, Admin |
| Close Team | Team Leader, Admin |
| Transfer Leadership | Team Leader (to a member with a Team Leader account) |
| Delete Team | Team Leader, Admin |
| Remove Member | Team Leader only |
| Leave Team | Any member (except leader) |
| View All Teams | Admin only |

## Closing vs. Deleting

**Close Team** (soft): sets `isActive` to `false`. The team document, members, and tasks are kept; closed teams can't be updated or joined (enforced in `firestore.rules`).

**Delete Team** (hard), leader or admin only: deletes the team and its invite code, removes it from each member's profile, and deletes its tasks. To keep the tasks, close the team instead.
