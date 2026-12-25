import 'package:flutter_test/flutter_test.dart';

import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/data/models/task_access.dart';
import 'package:kapok_app/data/models/team_model.dart';

import '../../helpers/test_app.dart';

void main() {
  TaskAccess access(
    String userId,
    UserRole role, {
    TaskStatus status = TaskStatus.pending,
    TeamModel? team,
  }) => TaskAccess(
    task: makeTask(
      't1',
      createdBy: 'creator',
      assignedTo: 'member',
      status: status,
    ),
    userId: userId,
    userRole: role,
    team: team ?? makeTeam(),
  );

  test('members complete a task only once it is in progress', () {
    expect(access('member', UserRole.teamMember).canComplete, isFalse);
    expect(
      access(
        'member',
        UserRole.teamMember,
        status: TaskStatus.inProgress,
      ).canComplete,
      isTrue,
    );
  });

  test('people unrelated to a task cannot change it', () {
    final other = access(
      'other',
      UserRole.teamMember,
      status: TaskStatus.inProgress,
    );
    expect(other.canEdit, isFalse);
    expect(other.canDelete, isFalse);
    expect(other.canComplete, isFalse);
  });

  test('only the leader of the task\'s team manages it', () {
    expect(access('leader', UserRole.teamLeader).isManager, isTrue);
    expect(access('leader', UserRole.teamLeader).canComplete, isTrue);
    expect(access('other', UserRole.teamLeader).isManager, isFalse);
    expect(access('other', UserRole.teamLeader).canDelete, isFalse);
    expect(access('admin', UserRole.admin).isManager, isTrue);
  });

  test('the creator can delete a task', () {
    expect(access('creator', UserRole.teamMember).canDelete, isTrue);
  });

  test('the account type decides while the team is unknown', () {
    final unknown = TaskAccess(
      task: makeTask('t1'),
      userId: 'leader',
      userRole: UserRole.teamLeader,
      team: null,
    );
    expect(unknown.isManager, isTrue);
  });
}
