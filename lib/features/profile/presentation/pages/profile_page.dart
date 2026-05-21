import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lumora/core/di/injection.dart';
import 'package:lumora/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:lumora/features/bookmarks/presentation/cubit/bookmarks_cubit.dart';
import 'package:lumora/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:lumora/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:lumora/routing/app_routes.dart';
import 'package:lumora/shared/widgets/lumora_button.dart';
import 'package:lumora/shared/widgets/lumora_surface.dart';
import 'package:lumora/theme/app_colors.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() {
    final auth = getIt<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      final userId = auth.user.id;
      context.read<ProfileCubit>().load(
            userId: userId,
            email: auth.user.email ?? '',
            username: auth.user.userMetadata?['username'] as String?,
          );
      getIt<BookmarksCubit>().refresh(userId: userId);
      context.read<ThemeCubit>().syncFromProfile(userId);
    }
  }

  Future<void> _openEditSheet() async {
    final cubit = context.read<ProfileCubit>();
    final profile = cubit.state.profile;
    final auth = getIt<AuthCubit>().state;
    if (profile == null || auth is! AuthAuthenticated) return;

    final displayController =
        TextEditingController(text: profile.displayName ?? '');
    final usernameController =
        TextEditingController(text: profile.username ?? '');
    final bioController = TextEditingController(text: profile.bio ?? '');

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            24 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit profile', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 20),
              TextField(
                controller: displayController,
                decoration: const InputDecoration(labelText: 'Display name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioController,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Bio'),
              ),
              const SizedBox(height: 24),
              LumoraButton(
                label: 'Save',
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ],
          ),
        );
      },
    );

    if (saved == true && mounted) {
      await cubit.save(
        userId: auth.user.id,
        displayName: displayController.text.trim(),
        username: usernameController.text.trim(),
        bio: bioController.text.trim(),
      );
    }

    displayController.dispose();
    usernameController.dispose();
    bioController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authCubit = getIt<AuthCubit>();

    return BlocBuilder<AuthCubit, AuthState>(
      bloc: authCubit,
      builder: (context, authState) {
        final user = authState is AuthAuthenticated ? authState.user : null;

        if (user == null) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Profile', style: Theme.of(context).textTheme.displayMedium),
              const SizedBox(height: 24),
              LumoraButton(
                label: 'Sign in',
                onPressed: () => context.go(AppRoutes.login),
              ),
            ],
          );
        }

        return BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, profileState) {
            final profile = profileState.profile;
            final loading = profileState.status == ProfileStatus.loading &&
                profile == null;

            if (loading) {
              return const Center(child: CircularProgressIndicator(strokeWidth: 2));
            }

            final headline = profile?.headline ??
                user.userMetadata?['username'] as String? ??
                'User';
            final email = profile?.email ?? user.email ?? '';
            final bio = profile?.bio;
            final username = profile?.username;

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 120),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Profile',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ),
                    if (profile != null)
                      TextButton(
                        onPressed: profileState.status == ProfileStatus.saving
                            ? null
                            : _openEditSheet,
                        child: profileState.status == ProfileStatus.saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Edit'),
                      ),
                  ],
                ),
                if (profileState.error != null) ...[
                  const SizedBox(height: 12),
                  LumoraSurface(
                    child: Text(
                      profileState.error!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                LumoraSurface(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.accent,
                        backgroundImage: profile?.avatarUrl != null
                            ? NetworkImage(profile!.avatarUrl!)
                            : null,
                        child: profile?.avatarUrl == null
                            ? Text(
                                profile?.initials ?? headline[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(headline,
                                style: Theme.of(context).textTheme.titleLarge),
                            if (username != null && username != headline)
                              Text('@$username',
                                  style: Theme.of(context).textTheme.bodyMedium),
                            Text(email,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (bio != null && bio.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  LumoraSurface(
                    child: Text(bio, style: Theme.of(context).textTheme.bodyLarge),
                  ),
                ],
                const SizedBox(height: 12),
                LumoraSurface(
                  padding: EdgeInsets.zero,
                  child: BlocBuilder<ThemeCubit, ThemeState>(
                    builder: (context, themeState) {
                      return SwitchListTile(
                        title: const Text('Dark theme'),
                        subtitle: themeState.isSyncing
                            ? const Text('Saving…')
                            : null,
                        value: themeState.isDark,
                        activeThumbColor: AppColors.accent,
                        onChanged: themeState.isSyncing
                            ? null
                            : (_) => context.read<ThemeCubit>().toggleTheme(),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                _Tile(
                  icon: Icons.bookmark_rounded,
                  title: 'Bookmarks',
                  onTap: () => context.go(AppRoutes.bookmarks),
                ),
                const SizedBox(height: 12),
                LumoraSurface(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Interests',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        profile?.interests.isNotEmpty == true
                            ? 'Used later for personalized recommendations.'
                            : 'Add genres and favorites soon — powers your recommendation feed.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (profile?.interests.isNotEmpty == true) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: profile!.interests
                              .map(
                                (i) => Chip(
                                  label: Text('${i.label} (${i.category})'),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                LumoraButton(
                  label: 'Sign out',
                  variant: LumoraButtonVariant.secondary,
                  onPressed: () async {
                    await authCubit.signOut();
                    if (!context.mounted) return;
                    context.read<ProfileCubit>().clear();
                    getIt<BookmarksCubit>().loadLocal();
                    context.go(AppRoutes.login);
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Data provided by TMDB',
                  style: Theme.of(context).textTheme.labelSmall,
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LumoraSurface(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(icon, color: AppColors.accent),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
