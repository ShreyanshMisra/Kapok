import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:kapok_app/core/enums/user_role.dart';
import 'package:kapok_app/core/error/exceptions.dart';
import 'package:kapok_app/data/models/team_model.dart';

import '../../helpers/test_app.dart';

Matcher failsWith(AppErrorCode code) =>
    throwsA(isA<AppException>().having((e) => e.code, 'code', code));

void main() {
  late TestApp app;

  setUp(() async {
    app = await TestApp.start();
    app.userId = 'leader';
    when(
      () => app.firebase.ensureTeamCodeIndexed(any()),
    ).thenAnswer((_) async {});
    when(
      () => app.firebase.getTeam('team1'),
    ).thenAnswer((_) async => makeTeam());
  });

  tearDown(() => app.stop());

  group('getUserTeams', () {
    test('forgets a team the user was removed from, and its tasks', () async {
      app.userId = 'member';
      when(
        () => app.firebase.getUserTeams('member'),
      ).thenAnswer((_) async => [makeTeam(), makeTeam(id: 'team2')]);
      await app.teams.getUserTeams('member');
      await app.cache.saveTask(makeTask('t1'));
      await app.cache.saveTask(makeTask('t2', teamId: 'team2'));

      when(
        () => app.firebase.getUserTeams('member'),
      ).thenAnswer((_) async => [makeTeam(id: 'team2')]);
      await app.teams.getUserTeams('member');

      app.online = false;
      final offline = await app.teams.getUserTeams('member');
      expect(offline.map((t) => t.id), ['team2']);
      expect((await app.cache.getTasks()).map((t) => t.id), ['t2']);
    });
  });

  group('createTeam', () {
    test('online: keeps the code the server settled on', () async {
      await app.cache.saveUser(makeUser('leader', teamIds: ['old']));
      when(() => app.firebase.createTeam(any())).thenAnswer((call) async {
        final team = call.positionalArguments.single as TeamModel;
        return team.copyWith(teamCode: 'FRESH1');
      });

      final team = await app.teams.createTeam(
        teamName: 'Bravo',
        leaderId: 'leader',
      );

      expect(team.teamCode, 'FRESH1');
      final user = await app.cache.getUser('leader');
      expect(user!.teamIds, ['old', team.id]);
      expect(user.teamId, team.id);
    });

    test('offline: shows up in the team list until it is uploaded', () async {
      app.online = false;
      final team = await app.teams.createTeam(
        teamName: 'Bravo',
        leaderId: 'leader',
      );
      await pumpEventQueue();

      app.online = true;
      when(
        () => app.firebase.getUserTeams('leader'),
      ).thenAnswer((_) async => [makeTeam()]);
      final teams = await app.teams.getUserTeams('leader');
      expect(teams.map((t) => t.id), ['team1', team.id]);
    });
  });

  group('joinTeam', () {
    Future<TeamModel> join() =>
        app.teams.joinTeam(teamCode: ' alpha1 ', userId: 'newbie');

    void codeResolvesTo(String? teamId) => when(
      () => app.firebase.lookupTeamIdByCode('ALPHA1'),
    ).thenAnswer((_) async => teamId);

    test('needs a connection and is never queued', () async {
      app.online = false;
      await expectLater(join(), failsWith(AppErrorCode.offline));
      expect(app.sync.pendingCount, 0);
    });

    test('explains an unknown code', () async {
      codeResolvesTo(null);
      await expectLater(join(), failsWith(AppErrorCode.invalidTeamCode));
    });

    test('explains being a member already', () async {
      codeResolvesTo('team1');
      await expectLater(
        app.teams.joinTeam(teamCode: 'ALPHA1', userId: 'member'),
        failsWith(AppErrorCode.alreadyTeamMember),
      );
    });

    test('keeps earlier teams in the profile', () async {
      codeResolvesTo('team1');
      await app.cache.saveUser(makeUser('newbie', teamIds: ['team0']));
      when(
        () => app.firebase.joinTeam(
          teamId: 'team1',
          teamCode: 'ALPHA1',
          userId: 'newbie',
        ),
      ).thenAnswer((_) async {});

      await join();

      final user = await app.cache.getUser('newbie');
      expect(user!.teamIds, ['team0', 'team1']);
    });
  });

  test('leaving drops the team and its tasks from the device', () async {
    await app.cache.saveTeam(makeTeam());
    await app.cache.saveTask(makeTask('t1'));
    await app.cache.saveUser(makeUser('member', teamIds: ['team0', 'team1']));
    when(
      () => app.firebase.leaveTeam(teamId: 'team1', userId: 'member'),
    ).thenAnswer((_) async {});

    await app.teams.leaveTeam(teamId: 'team1', userId: 'member');

    expect(await app.cache.getTeam('team1'), isNull);
    expect(await app.cache.getTasks(), isEmpty);
    expect((await app.cache.getUser('member'))!.teamId, 'team0');
  });

  test('removing a member unassigns their cached tasks', () async {
    await app.cache.saveTask(makeTask('t1', assignedTo: 'member'));
    when(
      () => app.firebase.removeMember(
        teamId: 'team1',
        memberId: 'member',
        leaderId: 'leader',
      ),
    ).thenAnswer((_) async {});

    await app.teams.removeMember(
      teamId: 'team1',
      memberId: 'member',
      leaderId: 'leader',
    );

    expect((await app.cache.getTask('t1'))!.assignedTo, isNull);
  });

  group('permissions', () {
    setUp(() async {
      await app.cache.saveUser(
        makeUser('other', userRole: UserRole.teamLeader),
      );
      await app.cache.saveUser(makeUser('admin', userRole: UserRole.admin));
      when(() => app.firebase.deleteTeam(any())).thenAnswer((_) async {});
    });

    test("only a team's leader or an admin can delete it", () async {
      await expectLater(
        app.teams.deleteTeam(teamId: 'team1', userId: 'other'),
        failsWith(AppErrorCode.leaderOrAdminOnly),
      );
      await app.teams.deleteTeam(teamId: 'team1', userId: 'admin');
      await app.teams.deleteTeam(teamId: 'team1', userId: 'leader');
      verify(() => app.firebase.deleteTeam(any())).called(2);
    });

    test("only a team's leader can close it, not even an admin", () async {
      for (final userId in ['other', 'admin']) {
        await expectLater(
          app.teams.closeTeam(teamId: 'team1', userId: userId),
          failsWith(AppErrorCode.leaderOnly),
        );
      }
    });

    test('a server refusal is explained', () async {
      when(
        () => app.firebase.removeMember(
          teamId: any(named: 'teamId'),
          memberId: any(named: 'memberId'),
          leaderId: any(named: 'leaderId'),
        ),
      ).thenThrow(firestoreError('permission-denied'));

      await expectLater(
        app.teams.removeMember(
          teamId: 'team1',
          memberId: 'member',
          leaderId: 'other',
        ),
        failsWith(AppErrorCode.permissionDenied),
      );
    });
  });

  group('getTeamMembers', () {
    test('includes members whose current team is another one', () async {
      when(() => app.firebase.getUsers(['leader', 'member'])).thenAnswer(
        (_) async => [
          makeUser('leader', teamIds: ['team1']),
          makeUser('member', teamIds: ['team1', 'team2']),
        ],
      );

      final members = await app.teams.getTeamMembers('team1');
      expect(members.map((m) => m.id), ['leader', 'member']);
    });

    test('reports a refusal instead of an empty team', () async {
      when(
        () => app.firebase.getUsers(any()),
      ).thenThrow(firestoreError('permission-denied'));

      await expectLater(
        app.teams.getTeamMembers('team1'),
        failsWith(AppErrorCode.permissionDenied),
      );
    });
  });

  test('admins get every team, offline too', () async {
    app.userId = 'admin';
    await app.cache.saveUser(makeUser('admin', userRole: UserRole.admin));
    when(
      app.firebase.getAllTeams,
    ).thenAnswer((_) async => [makeTeam(), makeTeam(id: 'team2')]);

    expect(await app.teams.getUserTeams('admin'), hasLength(2));
    app.online = false;
    expect(await app.teams.getUserTeams('admin'), hasLength(2));
  });
}
