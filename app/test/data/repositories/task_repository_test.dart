import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/enums/task_category.dart';
import 'package:kapok_app/core/enums/task_priority.dart';
import 'package:kapok_app/core/enums/task_status.dart';
import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/error/exceptions.dart';
import 'package:kapok_app/data/models/task_model.dart';

import '../../helpers/test_app.dart';

Matcher failsWith(AppErrorCode code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.start();
    when(() => app.firebase.createTask(any())).thenAnswer((_) async {});
    when(() => app.firebase.updateTask(any())).thenAnswer((_) async {});
    when(
      () => app.firebase.deleteTask(any(), teamId: any(named: 'teamId')),
    ).thenAnswer((_) async {});
  });

  tearDown(() => app.stop());

  void serverHas(TaskModel task) =>
      when(() => app.firebase.getTask(task.id)).thenAnswer((_) async => task);

  Future<TaskModel> edit(
    TaskModel task, {
    String userId = 'leader',
    UserRole role = UserRole.teamLeader,
    TaskStatus? status,
    String? assignedTo,
  }) => app.tasks.editTask(
    taskId: task.id,
    userId: userId,
    userRole: role.value,
    title: 'Edited',
    description: '',
    priority: TaskPriority.high,
    status: status ?? task.status,
    category: TaskCategory.other,
    assignedTo: assignedTo,
  );

  group('createTask', () {
    test('online: saves on the server and in the cache', () async {
      await app.tasks.createTask(makeTask('t1'));

      verify(() => app.firebase.createTask(any())).called(1);
      expect(await app.cache.getTask('t1'), isNotNull);
    });

    test('offline: queues it and shows it in lists', () async {
      app.online = false;
      await app.tasks.createTask(makeTask('t1'));

      expect(app.sync.pendingCount, 1);
      final tasks = await app.tasks.getTasksByTeam('team1');
      expect(tasks.single.id, 't1');
    });

    test('refused: tells why and leaves nothing behind', () async {
      when(
        () => app.firebase.createTask(any()),
      ).thenThrow(firestoreError('permission-denied'));

      await expectLater(
        app.tasks.createTask(makeTask('t1')),
        failsWith(AppErrorCode.taskCreateDenied),
      );
      expect(await app.cache.getTask('t1'), isNull);
      expect(app.sync.pendingCount, 0);
    });

    test('admins can create tasks in teams they are not in', () async {
      app.userId = 'admin';
      await app.cache.saveUser(makeUser('admin', userRole: UserRole.admin));

      await app.tasks.createTask(makeTask('t1', createdBy: 'admin'));

      verify(() => app.firebase.createTask(any())).called(1);
    });
  });

  group('editTask', () {
    test('keeps an in-progress task in progress', () async {
      final task = makeTask('t1', status: TaskStatus.inProgress);
      serverHas(task);

      final edited = await edit(task);

      expect(edited.status, TaskStatus.inProgress);
      expect(edited.title, 'Edited');
      expect(edited.statusHistory, isEmpty);
    });

    test('can unassign a task', () async {
      final task = makeTask('t1', assignedTo: 'member');
      serverHas(task);

      expect((await edit(task)).assignedTo, isNull);
      expect((await app.cache.getTask('t1'))!.assignedTo, isNull);
    });

    test('is refused for a member who is not the assignee', () async {
      final task = makeTask('t1', assignedTo: 'someone');
      serverHas(task);

      await expectLater(
        edit(task, userId: 'member', role: UserRole.teamMember),
        failsWith(AppErrorCode.taskEditDenied),
      );
      verifyNever(() => app.firebase.updateTask(any()));
    });

    test('a Team Leader account counts as a member in other teams', () async {
      final task = makeTask('t1', assignedTo: 'someone');
      serverHas(task);
      await app.cache.saveTeam(makeTeam(memberIds: ['leader', 'other-leader']));

      await expectLater(
        edit(task, userId: 'other-leader', role: UserRole.teamLeader),
        failsWith(AppErrorCode.taskEditDenied),
      );
      verifyNever(() => app.firebase.updateTask(any()));
      await edit(task, userId: 'leader', role: UserRole.teamLeader);
    });

    test('reports a server refusal instead of pretending it worked', () async {
      final task = makeTask('t1', assignedTo: 'member');
      serverHas(task);
      when(
        () => app.firebase.updateTask(any()),
      ).thenThrow(firestoreError('permission-denied'));

      await expectLater(edit(task), failsWith(AppErrorCode.taskEditDenied));
      expect((await app.cache.getTask('t1'))!.title, 'Task t1');
    });
  });

  group('changeTaskStatus', () {
    Future<TaskModel> change(TaskStatus status, UserRole role) =>
        app.tasks.changeTaskStatus(
          taskId: 't1',
          newStatus: status,
          userId: 'member',
          userRole: role.value,
        );

    test('members go one step forward, and it is recorded', () async {
      serverHas(makeTask('t1', assignedTo: 'member'));

      final task = await change(TaskStatus.inProgress, UserRole.teamMember);

      expect(task.status, TaskStatus.inProgress);
      expect(task.completedAt, isNull);
      expect(task.statusHistory.single, containsPair('changedBy', 'member'));
    });

    test('members cannot move a task that is not theirs', () async {
      serverHas(makeTask('t1', assignedTo: 'someone'));

      await expectLater(
        change(TaskStatus.inProgress, UserRole.teamMember),
        failsWith(AppErrorCode.taskEditDenied),
      );
      verifyNever(() => app.firebase.updateTask(any()));
    });

    test('members cannot skip or go back, leaders can', () async {
      serverHas(
        makeTask('t1', assignedTo: 'member', status: TaskStatus.completed),
      );

      await expectLater(
        change(TaskStatus.pending, UserRole.teamMember),
        failsWith(AppErrorCode.statusChangeNotAllowed),
      );
      final task = await change(TaskStatus.pending, UserRole.teamLeader);
      expect(task.status, TaskStatus.pending);
    });
  });

  group('loading', () {
    test('falls back to the cache when the server fails', () async {
      await app.cache.saveTask(makeTask('cached'));
      when(
        () => app.firebase.getTasksByTeam('team1'),
      ).thenThrow(firestoreError('unavailable'));

      final tasks = await app.tasks.getTasksByTeam('team1');
      expect(tasks.single.id, 'cached');
    });

    test('forgets tasks deleted by others', () async {
      await app.cache.saveTask(makeTask('deleted'));
      await app.cache.saveTask(makeTask('other_team', teamId: 'team2'));
      when(
        () => app.firebase.getTasksByTeam('team1'),
      ).thenAnswer((_) async => [makeTask('t1')]);

      await app.tasks.getTasksByTeam('team1');

      final cached = (await app.cache.getTasks()).map((task) => task.id);
      expect(cached, unorderedEquals(['t1', 'other_team']));
    });

    test('keeps edits that have not been uploaded', () async {
      await app.cache.saveTask(makeTask('t1', assignedTo: 'member'));
      app.online = false;
      await app.tasks.changeTaskStatus(
        taskId: 't1',
        newStatus: TaskStatus.inProgress,
        userId: 'member',
        userRole: UserRole.teamMember.value,
      );
      await pumpEventQueue();
      app.online = true;
      when(
        () => app.firebase.getTasksByTeam('team1'),
      ).thenAnswer((_) async => [makeTask('t1', assignedTo: 'member')]);

      final tasks = await app.tasks.getTasksByTeam('team1');
      expect(tasks.single.status, TaskStatus.inProgress);
    });

    test('admins get every task', () async {
      await app.cache.saveUser(makeUser('admin', userRole: UserRole.admin));
      when(app.firebase.getAllTasks).thenAnswer(
        (_) async => [makeTask('t1'), makeTask('t2', teamId: 'team2')],
      );

      final tasks = await app.tasks.getTasksForUserTeams([], userId: 'admin');
      expect(tasks, hasLength(2));
    });
  });

  test('deleteTask removes it from the server and the cache', () async {
    serverHas(makeTask('t1'));

    await app.tasks.deleteTask('t1');

    verify(() => app.firebase.deleteTask('t1', teamId: 'team1')).called(1);
    expect(await app.cache.getTask('t1'), isNull);
  });
}
