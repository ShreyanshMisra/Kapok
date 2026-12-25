# Tasks Feature

## Overview

The task management system allows users to create, assign, and track location-based tasks. Tasks are associated with teams and can be assigned to specific team members.

## Task Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | String | Unique identifier (`task_` plus time and random characters) |
| `title` | String | Task name (3–100 characters) |
| `description` | String? | Optional description (max 500 characters) |
| `createdBy` | String | User ID of creator |
| `assignedTo` | String? | User ID of assignee (optional) |
| `teamId` | String | Associated team ID |
| `geoLocation` | GeoPoint | Latitude/longitude coordinates |
| `address` | String? | Text from the Location field at creation (reverse-geocoded address, or `lat, lon` when geocoding fails) |
| `status` | TaskStatus | Current status |
| `priority` | TaskPriority | Task priority level |
| `category` | TaskCategory | Task category (defaults to `other`) |
| `statusHistory` | List | Audit log of status changes |
| `dueDate` | DateTime? | Stored on the model but **not exposed in UI** (Phase 4.1) |
| `createdAt` | DateTime | Creation timestamp |
| `updatedAt` | DateTime | Last modification |
| `completedAt` | DateTime? | Completion timestamp |

## Task Status

Defined in `lib/core/enums/task_status.dart`:

| Status | Display Name | Description |
|--------|--------------|-------------|
| `pending` | Pending | Not yet started |
| `inProgress` | In Progress | Currently being worked on |
| `completed` | Completed | Task finished |

## Task Priority

Defined in `lib/core/enums/task_priority.dart`:

| Priority | Display Name | Shown as |
|----------|--------------|----------|
| `low` | Low | ★ |
| `medium` | Medium | ★★ |
| `high` | High | ★★★ |

Priority is always rendered with the `PriorityStars` widget (`lib/core/widgets/priority_stars.dart`), never by color.

## Pages

### TasksPage (`lib/features/tasks/pages/tasks_page.dart`)

Main task list view with filtering capabilities.

**Features:**
- Displays all tasks from user's teams
- Filter by status (Pending, In Progress, Completed)
- Filter by priority (Low, Medium, High)
- Filter by category (TaskCategory values)
- Filter by assignment (All, My Tasks, Unassigned)
- Filter by date created (Any date, Past day, Past week, Custom range)
- Search by title or description; **Clear Filters** resets everything
- Filter choices persist across launches (Hive settings)
- Tasks grouped by status (Pending / In Progress / Completed) with counts
- Task cards (`EnhancedTaskCard`) show priority stars, category, time in status, status chip, location, team, and assignee. Unassigned tasks show **"Assigned to none"**; for leaders/admins it is a quick-assign button
- Refresh button in the app bar re-fetches teams and tasks
- Tap card to view task details

**Filtering:**
- All filtering happens client-side on cached data
- No network request required to filter
- Supports multiple simultaneous filters

### CreateTaskPage (`lib/features/tasks/pages/create_task_page.dart`)

Full-screen map interface for creating tasks with location.

**Features:**
- Interactive Mapbox map
- Tap the map to select a location (triggers reverse geocoding)
- Manual address entry with a search button (forward geocoding)
- Draggable form sheet from the bottom (wrapped in `PointerInterceptor` so taps on the form don't move the pin on web)
- Team selection dropdown
- Assignee selection (loads team members dynamically; team members can only pick themselves)
- Category and priority selection
- Help overlay (`?` in the app bar)

**Location Selection Methods:**
1. Tap on the map → reverse geocodes to an address (falls back to `lat, lon`)
2. Enter an address and tap search → forward geocodes to coordinates

The Location field's text is saved as the task's `address`.

### TaskDetailPage (`lib/features/tasks/pages/task_detail_page.dart`)

Detailed task view with editing capabilities.

**Features:**
- Map display showing task location with a blue pin; an eye button hides/shows the map
- Task information display (created/updated dates, time in current status)
- Edit mode toggle (pencil icon, permission-based); the map is hidden while editing
- Editable fields: title, description, status, category, priority, assignee
- Delete button (trash icon, permission-based) with confirmation dialog
- Share button and help overlay
- Confetti animation when a task is changed to Completed

**Permissions:**
- Edit: **assigned user, team leader, or admin only** (Phase 6.1). Team members who created a task but are not assigned to it cannot edit it.
- Delete: Task creator, admin, or team leader
- Status: members go one step forward at a time; the leader and admins can skip steps and go back

"Team leader" means the leader of the task's team. A Team Leader account that is only a member of the team counts as a member. `TaskAccess` (`lib/data/models/task_access.dart`) decides this for the screens and `TaskRepository`, and matches `firestore.rules`.

## Saving changes

Creating, editing and deleting tasks works offline (see [Architecture](03_architecture.md#offline-changes)). A task's ID is added to and removed from its team's `taskIds` in the same Firestore transaction.

The page stays open until the server accepts the change or it is queued. If the server refuses, the form keeps what the user typed and explains why. A change queued offline that is refused later appears in the banner on the home screen, with Retry and Discard.

## Firestore Structure

Tasks are stored at `tasks/{taskId}`:

```json
{
  "id": "task_1234567890",
  "title": "Deliver supplies to shelter",
  "description": "Medical supplies needed at main shelter",
  "createdBy": "user_abc",
  "assignedTo": "user_xyz",
  "teamId": "team_123",
  "geoLocation": {
    "latitude": 42.3736,
    "longitude": -72.5199
  },
  "address": "123 Main St, Amherst, MA",
  "status": "pending",
  "priority": "high",
  "category": "medical",
  "statusHistory": [],
  "dueDate": null,
  "createdAt": "2024-01-15T10:00:00Z",
  "updatedAt": "2024-01-15T10:00:00Z",
  "completedAt": null
}
```

## Permission Model

| Action | Who Can Perform |
|--------|-----------------|
| Create Task | Any member of the active team, or an admin |
| View Task | Any team member |
| Edit Task | Assigned user, team leader, or admin |
| Delete Task | Creator OR admin/team leader |
| Assign Task | Admin or team leader (team members can only assign to themselves when creating) |
| Complete Task | Anyone who can edit it: assigned user (once it is In Progress), team leader, or admin |

## Map Integration

Tasks display on the map as single-color markers: blue (`AppColors.primary`) for active tasks and grey for completed tasks. Priority is indicated via star count on the marker rather than by pin color. Tapping a marker opens a preview sheet with an **Open Task** button. The map and the Tasks tab share one list.
