import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/enums/user_role.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/team_bloc.dart';
import '../bloc/team_event.dart';
import '../bloc/team_state.dart';
import 'create_team_page.dart';
import 'join_team_page.dart';
import '../widgets/no_teams.dart';
import '../widgets/team_card.dart';
import '../../../core/widgets/kapok_logo.dart';

/// Teams page showing user's teams
class TeamsPage extends StatefulWidget {
  const TeamsPage({super.key});

  @override
  State<TeamsPage> createState() => _TeamsPageState();
}

class _TeamsPageState extends State<TeamsPage> {
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadTeams();
        _hasInitialized = true;
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload teams when page becomes visible and the current state carries no
    // team data — covers TeamInitial, empty TeamLoaded, empty TeamLoading (left
    // by a detail action), and empty TeamError (e.g. after a failed remove).
    if (_hasInitialized && mounted) {
      final teamState = context.read<TeamBloc>().state;
      if (teamState.teams.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _loadTeams();
        });
      }
    }
  }

  /// Load user teams
  void _loadTeams() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<TeamBloc>().add(LoadUserTeams(userId: authState.user.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: theme.appBarTheme.foregroundColor,
        title: Text(AppLocalizations.of(context).myTeams),
        centerTitle: true,
        automaticallyImplyLeading: false,
        elevation: 0,
        actions: [
          // Only show create team button for team leaders and admins
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is AuthAuthenticated) {
                final userRole = authState.user.userRole;
                if (userRole == UserRole.teamLeader ||
                    userRole == UserRole.admin) {
                  return IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const CreateTeamPage(),
                        ),
                      );
                    },
                    tooltip: AppLocalizations.of(context).createTeam,
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
          // Join team button for team members and team leaders (not admins)
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, authState) {
              if (authState is AuthAuthenticated) {
                final userRole = authState.user.userRole;
                // Show join button for team members and team leaders
                // Admins don't need to join teams (they see all teams)
                if (userRole == UserRole.teamMember ||
                    userRole == UserRole.teamLeader) {
                  return IconButton(
                    icon: const Icon(Icons.group_add),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const JoinTeamPage(),
                        ),
                      );
                    },
                    tooltip: AppLocalizations.of(context).joinTeam,
                  );
                }
              }
              return const SizedBox.shrink();
            },
          ),
          const KapokLogo(),
        ],
      ),
      body: BlocListener<TeamBloc, TeamState>(
        listener: (context, state) {
          // When teams are joined/created, reload the list
          if (state is TeamJoined || state is TeamCreated) {
            final authState = context.read<AuthBloc>().state;
            if (authState is AuthAuthenticated) {
              context.read<TeamBloc>().add(
                LoadUserTeams(userId: authState.user.id),
              );
            }
          }
        },
        child: BlocBuilder<TeamBloc, TeamState>(
          builder: (context, state) {
            // Loading state with no teams yet
            if (state is TeamLoading &&
                state.teams.isEmpty &&
                !_hasInitialized) {
              return const Center(child: CircularProgressIndicator());
            }

            // Error state - show error but still display teams if available
            if (state is TeamError) {
              if (state.teams.isNotEmpty) {
                // Show teams with error banner
                return Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: AppColors.error.withValues(alpha: 0.1),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: AppColors.error),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).errorMessage(state.code),
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => _loadTeams(),
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.teams.length,
                          itemBuilder: (context, index) {
                            final team = state.teams[index];
                            return TeamCard(team: team);
                          },
                        ),
                      ),
                    ),
                  ],
                );
              }

              // No teams, show full error state
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context).errorLoadingTeams,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context).errorMessage(state.code),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _loadTeams,
                      child: Text(AppLocalizations.of(context).retry),
                    ),
                  ],
                ),
              );
            }

            // Any state with teams - show them
            if (state.teams.isNotEmpty) {
              return RefreshIndicator(
                onRefresh: () async => _loadTeams(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.teams.length,
                  itemBuilder: (context, index) {
                    final team = state.teams[index];
                    return TeamCard(team: team);
                  },
                ),
              );
            }

            // Empty state - no teams
            return const NoTeams();
          },
        ),
      ),
    );
  }
}
