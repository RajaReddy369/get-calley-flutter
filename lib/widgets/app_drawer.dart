import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/app_utils.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../screens/login_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/welcome_video_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  Future<void> _onLogout(BuildContext context) async {
    final authProvider = context.read<AuthProvider>();
    final dashboardProvider = context.read<DashboardProvider>();
    await authProvider.logout();
    dashboardProvider.reset();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final userName = user?.name ?? 'User';
    final userEmail = user?.email ?? 'user@getcalley.com';
    final initial = user?.initial ?? 'U';

    return Drawer(
      backgroundColor: AppColors.surfaceWhite,
      child: Column(
        children: [
          // Blue header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              left: 20,
              right: 20,
              bottom: 22,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primaryBlue,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    child: Text(
                      initial,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$userName • Personal',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        userEmail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 12.5,
                          color: Colors.white.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Menu Items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 10),
              children: [
                _DrawerMenuItem(
                  icon: Icons.rocket_launch_outlined,
                  title: 'Getting Started',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WelcomeVideoScreen(),
                      ),
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.sync_rounded,
                  title: 'Sync Data',
                  onTap: () async {
                    Navigator.pop(context);
                    final userId =
                        context.read<AuthProvider>().currentUser?.id;
                    await context
                        .read<DashboardProvider>()
                        .fetchCallingLists(userId: userId);
                    if (context.mounted) {
                      AppUtils.showSnackBar(
                        context,
                        'Calling lists synced successfully.',
                      );
                    }
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.emoji_events_outlined,
                  title: 'Gamification',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.showSnackBar(
                      context,
                      'Gamification & leaderboard coming soon!',
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.send_outlined,
                  title: 'Send Logs',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.showSnackBar(
                      context,
                      'Diagnostic logs prepared for support.',
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.settings_outlined,
                  title: 'Settings',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SettingsScreen(),
                      ),
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.help_outline_rounded,
                  title: 'Help?',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.launchExternalUrl(
                      context,
                      AppConstants.whatsappSupportUrl,
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.cancel_outlined,
                  title: 'Cancel Subscription',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.showSnackBar(
                      context,
                      'You are currently on the Personal Free plan.',
                    );
                  },
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Divider(color: AppColors.border),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Text(
                    'App Info',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                _DrawerMenuItem(
                  icon: Icons.info_outline_rounded,
                  title: 'About Us',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.launchExternalUrl(
                      context,
                      AppConstants.webPanelUrl,
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.launchExternalUrl(
                      context,
                      AppConstants.webPanelUrl,
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.verified_outlined,
                  title: 'Version ${AppConstants.appVersion}',
                  onTap: () => Navigator.pop(context),
                ),
                _DrawerMenuItem(
                  icon: Icons.share_outlined,
                  title: 'Share App',
                  onTap: () {
                    Navigator.pop(context);
                    AppUtils.showSnackBar(
                      context,
                      'Share link copied: ${AppConstants.webPanelUrl}',
                    );
                  },
                ),
                _DrawerMenuItem(
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  isDestructive: true,
                  onTap: () => _onLogout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerMenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final badgeBg = isDestructive
        ? AppColors.errorRed.withValues(alpha: 0.1)
        : AppColors.primaryBlueLight;
    final iconColor =
        isDestructive ? AppColors.errorRed : AppColors.primaryBlue;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 14.5,
          fontWeight: FontWeight.w500,
          color: isDestructive ? AppColors.errorRed : AppColors.darkNavy,
        ),
      ),
    );
  }
}
