import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/utils/app_helper.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:claudsoft_app/features/auth/presentation/screens/login_screen.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:claudsoft_app/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';

/// Profile screen displaying user information
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProfileCubit(context.read())..loadProfile(),
      child: CommonScaffold(
        title: AppStrings.profile,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditProfileScreen()),
              );
            },
          ),
        ],
        body: BlocBuilder<ProfileCubit, ProfileState>(
          builder: (context, state) {
            if (state is ProfileLoading) {
              return const LoadingIndicator(message: AppStrings.loading);
            }

            if (state is ProfileError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<ProfileCubit>().loadProfile(),
              );
            }

            if (state is ProfileLoaded) {
              final user = state.user;
              return SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Profile Header
                    _buildProfileHeader(context, user),
                    const SizedBox(height: 24),
                    // Stats
                    _buildStatsSection(context),
                    const SizedBox(height: 24),
                    // Menu Items
                    _buildMenuSection(context),
                    const SizedBox(height: 24),
                    // Logout Button
                    _buildLogoutButton(context),
                    const SizedBox(height: 32),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
  Widget _buildProfileHeader(BuildContext context, UserEntity user) {
    final glass = GlassTheme.of(context);
    return Column(
      children: [
        // Avatar
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            color: glass.iconCircleBackground,
            shape: BoxShape.circle,
            border: Border.all(color: glass.borderColor, width: 3),
            boxShadow: [
              BoxShadow(
                color: glass.shadowColor,
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.person,
            size: 55,
            color: AppColors.primaryBlueLight,
          ),
        ),
        const SizedBox(height: 16),
        Text(user.name, style: AppTextStyles.heading2.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(user.email, style: AppTextStyles.bodyMedium),
        if (user.bio != null) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              user.bio!,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(context, Icons.school_outlined, '12', 'دورة'),
          _buildStatItem(context, Icons.timer_outlined, '48', 'ساعة'),
          _buildStatItem(context, Icons.emoji_events_outlined, '5', 'شهادة'),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Icon(icon, color: colorScheme.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMenuItem(
            context,
            icon: Icons.help_outline,
            title: AppStrings.help,
            onTap: () {},
          ),
          _buildDivider(context),
          _buildMenuItem(
            context,
            icon: Icons.info_outline,
            title: AppStrings.about,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: colorScheme.onSurface),
        textAlign: TextAlign.right,
      ),
      trailing: Icon(
        Icons.arrow_back_ios_new,
        size: 16,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Divider(
      color: colorScheme.outlineVariant,
      height: 1,
      indent: 16,
      endIndent: 16,
    );
  }
  Widget _buildLogoutButton(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
          } else if (state is AuthError) {
            AppHelper.showErrorSnackBar(context, state.message);
          }
        },
        child: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.error.withValues(alpha: 0.1),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await AppHelper.showConfirmationDialog(
                context,
                title: AppStrings.logout,
                message: AppStrings.logoutConfirmation,
              );
              if (confirmed && context.mounted) {
                context.read<AuthCubit>().logout();
              }
            },
            icon: const Icon(Icons.logout, color: AppColors.error),
            label: Text(
              AppStrings.logout,
              style: AppTextStyles.buttonMedium.copyWith(color: AppColors.error, fontWeight: FontWeight.bold),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: glass.cardColorStrong,
              side: const BorderSide(color: AppColors.error, width: 1.5),
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
