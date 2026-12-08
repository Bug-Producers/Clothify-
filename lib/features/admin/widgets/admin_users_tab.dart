import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/core/widgets/app_error_view.dart';
import 'package:clothify/domain/enums/user_role.dart';
import 'package:clothify/domain/models/user_profile.dart';
import 'package:clothify/features/admin/viewmodels/admin_viewmodel.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Admin user and RBAC role management tab View bound to [AdminViewModel].
 */
class AdminUsersTab extends ConsumerWidget {
  const AdminUsersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(adminUsersProvider);
    final currentUser = ref.watch(currentUserProvider);
    final busy = ref.watch(adminViewModelProvider).isLoading;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 720;
        final horizontalPad = isDesktop ? AppSpacing.lg : AppSpacing.md;

        return Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            AppSpacing.md,
            horizontalPad,
            AppSpacing.lg,
          ),
          child: usersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => AppErrorView(
              message: error.toString(),
              onRetry: () => ref.invalidate(adminUsersProvider),
            ),
            data: (users) {
              final adminCount = users.where((u) => u.isAdmin).length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(
                        'Users & Permissions',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${users.length} users • $adminCount admins',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: !isDesktop
                        ? ListView.separated(
                            itemCount: users.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) => _CompactUserCard(
                              user: users[index],
                              isSelf:
                                  users[index].userId == currentUser?.userId,
                              busy: busy,
                            ),
                          )
                        : Card(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                Container(
                                  color: theme
                                      .colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.45),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.md,
                                    vertical: 12,
                                  ),
                                  child: const Row(
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: _UsersHeader('User'),
                                      ),
                                      Expanded(
                                        flex: 4,
                                        child: _UsersHeader('Account'),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: _UsersHeader('Role'),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: _UsersHeader('Access'),
                                      ),
                                    ],
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  color: theme.colorScheme.outline
                                      .withValues(alpha: 0.35),
                                ),
                                Expanded(
                                  child: ListView.separated(
                                    itemCount: users.length,
                                    separatorBuilder: (_, _) => Divider(
                                      height: 1,
                                      color: theme.colorScheme.outline
                                          .withValues(alpha: 0.25),
                                    ),
                                    itemBuilder: (context, index) =>
                                        _DesktopUserRow(
                                      user: users[index],
                                      isSelf: users[index].userId ==
                                          currentUser?.userId,
                                      busy: busy,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _UsersHeader extends StatelessWidget {
  const _UsersHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _DesktopUserRow extends ConsumerWidget {
  const _DesktopUserRow({
    required this.user,
    required this.isSelf,
    required this.busy,
  });

  final UserProfile user;
  final bool isSelf;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: user.isAdmin
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  child: Icon(
                    user.isAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.person_outline_rounded,
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    user.fullName.isEmpty ? user.email : user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(
              '${user.email} • ${user.role.label}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: user.isAdmin
                      ? theme.colorScheme.secondaryContainer
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  user.role.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: user.isAdmin
                        ? theme.colorScheme.onSecondaryContainer
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: isSelf
                  ? const Chip(label: Text('You'))
                  : _RoleToggleButton(user: user, busy: busy),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactUserCard extends StatelessWidget {
  const _CompactUserCard({
    required this.user,
    required this.isSelf,
    required this.busy,
  });

  final UserProfile user;
  final bool isSelf;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: user.isAdmin
              ? theme.colorScheme.secondaryContainer
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            user.isAdmin
                ? Icons.admin_panel_settings_rounded
                : Icons.person_outline_rounded,
          ),
        ),
        title: Text(user.fullName.isEmpty ? user.email : user.fullName),
        subtitle: Text('${user.email} • ${user.role.label}'),
        trailing: isSelf
            ? const Chip(label: Text('You'))
            : _RoleToggleButton(user: user, busy: busy),
      ),
    );
  }
}

class _RoleToggleButton extends ConsumerWidget {
  const _RoleToggleButton({
    required this.user,
    required this.busy,
  });

  final UserProfile user;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nextRole = user.isAdmin ? UserRole.customer : UserRole.admin;

    return OutlinedButton(
      key: ValueKey('toggle-role-${user.userId}'),
      onPressed: busy
          ? null
          : () async {
              final ok = await ref
                  .read(adminViewModelProvider.notifier)
                  .setUserRole(
                    userId: user.userId,
                    role: nextRole,
                  );
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? '${user.email} is now ${nextRole.label}'
                        : 'Unable to update user role',
                  ),
                ),
              );
            },
      child: Text(user.isAdmin ? 'Make Customer' : 'Make Admin'),
    );
  }
}
