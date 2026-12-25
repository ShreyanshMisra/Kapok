# Authentication Feature

## Overview

The authentication system handles user registration, login, password reset, and profile management. It uses Firebase Authentication for identity management and Firestore for user profile storage.

## User Flows

### Login Flow

1. User enters email and password on `LoginPage`
2. `SignInRequested` event dispatched to `AuthBloc`
3. `AuthRepository.signInWithEmailAndPassword()` called
4. Firebase authenticates credentials
5. User profile fetched from Firestore, or from Hive if the server can't be reached
6. Profile cached locally in Hive
7. `AuthAuthenticated` state emitted
8. Navigation is determined by profile state:
   - **First-ever login:** navigate to `/about` (About page as post-login landing)
   - **Needs onboarding** (an account without a saved profile): navigate to `/role-selection`
   - **New signup:** route by role — Team Leader → Create Team, Team Member → Join Team
   - **Otherwise:** navigate to `/home`

### Registration Flow

1. User fills form on `SignupPage`:
   - Full name
   - Email
   - Password (with confirmation)
   - Account type (Team Member or Team Leader)
   - Professional role (Medical, Engineering, etc.)
2. User must accept Terms of Service
3. `SignUpRequested` event dispatched
4. Firebase creates auth account
5. User profile saved to Firestore
6. `AuthAuthenticated` state emitted with `isNewSignup: true`
7. User redirected to role-appropriate setup:
   - Team Leader → Create Team page
   - Team Member → Join Team page
8. **Skip** on either page goes on without a team. They can create or join one later from the Teams tab

### Password Reset Flow

1. User enters email on `ForgotPasswordPage`
2. `PasswordResetRequested` event dispatched
3. Firebase sends reset email
4. `PasswordResetSent` state emitted
5. UI shows success message

### Account Deletion Flow

Required by both the App Store (guideline 5.1.1(v)) and Google Play.

1. User opens **Profile → Settings → Delete Account**, enters their password, and types the confirmation word in the dialog
2. `DeleteAccountRequested` event dispatched to `AuthBloc`
3. `FirebaseSource.deleteAccount()` checks, before touching any data:
   - **Connection**: deletion needs to be online (checked in `AuthRepository.deleteAccount`)
   - **Re-authentication**: the password is verified with `reauthenticateWithCredential`, so Firebase Auth's `requires-recent-login` can't fail the final `delete()` after data is gone. A wrong password stops here with nothing changed
   - **Team leadership**: if the user leads any team with `isActive != false`, deletion is refused until leadership is transferred or the team is closed
4. Tasks the user created or was assigned are anonymized, the user is removed from their teams, and `users/{uid}` and `mapSnapshots/{uid}` are deleted. Large accounts are written in several steps, with the profile last, so a failed deletion can be repeated
5. The Firebase Auth user is deleted, then everything stored on the device
6. `AuthUnauthenticated` is emitted and the app returns to Login. If deletion fails, the user stays signed in and sees why

See [ADR-004](adr/004-account-deletion.md) for what is kept and one known gap.

## Pages

### LoginPage (`lib/features/auth/pages/login_page.dart`)

- Email and password fields with validation
- Password visibility toggle
- "Forgot Password" link
- "Sign Up" link for new users
- Shows loading indicator during authentication
- Displays errors via SnackBar

### SignupPage (`lib/features/auth/pages/signup_page.dart`)

- Form fields: name, email, password, confirm password
- Account type dropdown: Team Member, Team Leader
- Professional role dropdown:
  - Medical
  - Engineering
  - Carpentry
  - Plumbing
  - Construction
  - Electrical
  - Supplies
  - Transportation
  - Other
- Terms of Service dialog with acceptance checkbox
- Form validation using `Validators` class

### ForgotPasswordPage (`lib/features/auth/pages/forgot_password_page.dart`)

- Email input field
- Two-state UI:
  - Before sending: email form
  - After sending: success message with checkmark
- "Back to Login" navigation

### RoleSelectionPage (`lib/features/auth/pages/role_selection_page.dart`)

- Three role cards with icons and descriptions
- Updates user profile with selected role
- Navigates to appropriate team setup page

## Session rules

- **Role selection** is shown when a leader or member has no team, or anyone but an admin has no profession.
- **First sign-in on a device** opens the About page once, then Home.
- **Offline start**: the app opens with the cached profile if the server can't be reached.
- **Failed sign-up**: if the profile can't be saved, the new Auth account is removed so the email can be used again.
- **Switching between Team Member and Team Leader** needs a connection, and leaders of an active team must transfer it first.

### Admins

The security rules don't let anyone make themselves an admin, and the sign-up and role-selection screens don't offer it. Grant it from outside the app: set the `admin: true` custom claim, or set `userRole` to `admin` on their `users` document in the Firebase console.

## Firebase Integration

### Authentication Methods

- Email/password sign-in
- Email/password registration
- Password reset via email

### User Document Structure

Users are stored in Firestore at `users/{userId}`:

```json
{
  "id": "user_123456789",
  "name": "John Doe",
  "email": "john@example.com",
  "userRole": "teamMember",
  "role": "Medical",
  "teamId": "team_987654321",
  "teamIds": ["team_987654321"],
  "createdAt": "2024-01-15T10:30:00Z",
  "updatedAt": "2024-01-15T10:30:00Z"
}
```

## Error Handling

Firebase error codes are mapped to an `AppErrorCode` in `FirebaseSource`, and worded in English and Spanish by `error_message.dart`.

## Form Validation

The `Validators` class provides:

- `validateEmail()`: Valid email format required
- `validatePassword()`: Minimum 6 characters
- `validateName()`: 2-50 characters

Names, emails and team codes are trimmed before they are checked.

The sign-up page also checks that both passwords match.
