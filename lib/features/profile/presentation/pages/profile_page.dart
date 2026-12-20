import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:thuta_learn/core/core.dart';
import 'package:thuta_learn/features/profile/profile.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<ProfileBloc>()..add(OnGetProfile()),
        ),
        BlocProvider(
          create: (_) => getIt<LogoutBloc>(),
        ),
      ],
      child: BlocConsumer<LogoutBloc, LogoutState>(
        listener: (context, state) {
          if (state.status == LogoutStatus.failure) {
            context.showSnackBar(
              state.message ?? 'Unable to logout. Please try again.',
              snackBarType: SnackBarType.error,
            );
          }

          if (state.status == LogoutStatus.success) {
            context.go(Routes.login);
          }
        },
        builder: (context, state) {
          return Stack(
            children: [
              const _ProfileView(),
              if (state.isLoading)
                const Positioned.fill(
                  child: _LogoutLoadingOverlay(),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _LogoutLoadingOverlay extends StatelessWidget {
  const _LogoutLoadingOverlay();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black38,
      child: PopScope(
        canPop: false,
        child: Center(
          child: Container(
            width: 110,
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 22,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(
                  color: ColorUtils.secondaryColor,
                ),
                SizedBox(height: 14),
                TtText(
                  'Logging out...',
                  fontSize: 14,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileView extends StatefulWidget {
  const _ProfileView();

  @override
  State<_ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<_ProfileView> {
  static final Uri _accountDeletionUri = Uri.parse(
    'https://thutalearn.com/account-deletion',
  );

  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  void _showLogoutDialog() {
    final logoutBloc = context.read<LogoutBloc>();

    if (logoutBloc.state.isLoading) return;

    context.showTtAnimatedDialog<void>(
      dialog: ProfileLogoutDialog(
        onContinue: () {
          logoutBloc.add(OnLogout());
        },
      ),
    );
  }

  Future<void> _showDeleteAccountDialog() async {
    final confirmed = await context.showTtAnimatedDialog<bool>(
      barrierDismissible: false,
      dialog: const ProfileAccountDeletionConfirmationDialog(),
    );

    if (!mounted || confirmed != true) return;

    await context.showTtAnimatedDialog<void>(
      barrierDismissible: false,
      dialog: ProfileAccountDeletionContactDialog(
        onOpenLink: _openAccountDeletionPage,
      ),
    );
  }

  Future<void> _openAccountDeletionPage() async {
    try {
      final opened = await launchUrl(
        _accountDeletionUri,
        mode: LaunchMode.externalApplication,
      );

      if (!opened && mounted) {
        context.showSnackBar(
          'Unable to open the account deletion page.',
          snackBarType: SnackBarType.error,
        );
      }
    } catch (_) {
      if (!mounted) return;

      context.showSnackBar(
        'Unable to open the account deletion page.',
        snackBarType: SnackBarType.error,
      );
    }
  }

  Future<void> _refreshProfile() async {
    final profileBloc = context.read<ProfileBloc>();

    if (profileBloc.state.isRefreshing) {
      await profileBloc.stream.firstWhere(
            (state) => !state.isRefreshing,
      );
      return;
    }

    final refreshCompleted = profileBloc.stream.firstWhere(
          (state) {
        return !state.isRefreshing &&
            (state.status == ProfileStatus.success ||
                state.status == ProfileStatus.failure);
      },
    );

    profileBloc.add(OnGetProfile());
    await refreshCompleted;
  }

  Future<void> _editProfile(ProfileModel profile) async {
    final updatedProfile = await context.push<ProfileModel>(
      Routes.editProfile,
      extra: profile,
    );

    if (!mounted || updatedProfile == null) return;

    context.read<ProfileBloc>().add(OnGetProfile());

    await Future<void>.delayed(const Duration(milliseconds: 350));

    if (!mounted) return;
    context.showSnackBar('Profile updated successfully.');
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) {
        return previous.message != current.message && current.message != null;
      },
      listener: (context, state) {
        context.showSnackBar(
          state.message!,
          margin: const EdgeInsets.only(
            bottom: 100,
            left: 16,
            right: 16,
          ),
          snackBarType: SnackBarType.error,
        );
      },
      builder: (context, state) {
        final profile = state.profile;

        if (state.isLoading && profile == null) {
          return const Scaffold(
            backgroundColor: ColorUtils.scaffoldBackgroundColor,
            body: Center(
              child: CircularProgressIndicator(
                color: ColorUtils.secondaryColor,
              ),
            ),
          );
        }

        if (state.status == ProfileStatus.failure && profile == null) {
          return _ProfileErrorView(
            message: state.message ?? 'Unable to load your profile.',
            onRetry: () => context.read<ProfileBloc>().add(OnGetProfile()),
          );
        }

        if (profile == null) {
          return const Scaffold(
            backgroundColor: ColorUtils.scaffoldBackgroundColor,
            body: SizedBox.shrink(),
          );
        }

        return Scaffold(
          backgroundColor: ColorUtils.scaffoldBackgroundColor,
          body: Stack(
            children: [
              RefreshIndicator(
                color: ColorUtils.secondaryColor,
                onRefresh: _refreshProfile,
                child: _buildProfileContent(profile),
              ),
              if (state.isRefreshing)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    minHeight: 2,
                    color: ColorUtils.secondaryColor,
                    backgroundColor: Colors.transparent,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProfileContent(ProfileModel profile) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 120),
      children: [
        ProfileHeaderSectionView(
          profile: profile,
          onEdit: () => _editProfile(profile),
        ),
        14.gh,
        ProfileSettingsCard(
          children: [
            if (FeatureFlags.learningProgressEnabled)
              ProfileSettingTile(
                title: 'Learning Progress',
                onTap: () => context.push(Routes.learningProgress),
              ),
            ProfileSettingTile(
              title: 'Saved Vocabulary',
              onTap: () => context.push(Routes.savedVocabulary),
            ),
          ],
        ),
        14.gh,
        ProfileSettingsCard(
          children: [
            ProfileSettingTile(
              title: 'Privacy Policy',
              onTap: () => context.push(Routes.privacyPolicy),
            ),
            ProfileSettingTile(
              title: 'Terms of Use',
              onTap: () => context.push(Routes.termsOfUse),
            ),
            ProfileSettingTile(
              title: 'Feedback',
              onTap: () => context.push(Routes.feedback),
            ),
          ],
        ),
        14.gh,
        ProfileSettingsCard(
          children: [
            ProfileSettingTile(
              title: 'Logout',
              titleColor: Colors.red,
              onTap: _showLogoutDialog,
            ),
            ProfileSettingTile(
              title: 'Account Deletion',
              titleColor: Colors.red,
              onTap: _showDeleteAccountDialog,
            ),
          ],
        ),
        FutureBuilder<PackageInfo>(
          future: _packageInfo,
          builder: (context, snapshot) {
            final version = snapshot.data?.version.trim();

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (version != null && version.isNotEmpty) ...[
                    TtText(
                      'Version $version',
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: ColorUtils.greyTextColor,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                  ],
                  TtText(
                    '© ${DateTime.now().year} ThuTa Learn. All rights reserved.',
                    fontSize: 12,
                    color: ColorUtils.greyTextColor,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ProfileErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ProfileErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorUtils.scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 56,
                color: Colors.red,
              ),
              16.gh,
              const TtText(
                'Unable to load profile',
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              8.gh,
              TtText(
                message,
                fontSize: 14,
                color: ColorUtils.greyTextColor,
                textAlign: TextAlign.center,
              ),
              20.gh,
              SizedBox(
                width: 160,
                child: TtButton(
                  onTap: onRetry,
                  child: const TtText(
                    'Try Again',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
