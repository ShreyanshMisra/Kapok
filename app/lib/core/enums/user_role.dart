/// User role enum for permission management
enum UserRole {
  teamLeader('teamLeader', 'Team Leader'),
  teamMember('teamMember', 'Team Member'),
  admin('admin', 'Admin');

  final String value;
  final String displayName;

  const UserRole(this.value, this.displayName);

  /// Reads a stored role. Older records spell roles differently, such as
  /// "TeamLeader" or "team_leader". Unknown values get the fewest permissions.
  static UserRole fromString(String? value) {
    final normalized = (value ?? '').toLowerCase();
    if (normalized.contains('leader')) return UserRole.teamLeader;
    if (normalized.contains('member')) return UserRole.teamMember;
    if (normalized.contains('admin')) return UserRole.admin;
    return UserRole.teamMember;
  }
}
