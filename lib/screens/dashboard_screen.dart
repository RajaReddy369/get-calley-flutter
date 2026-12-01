import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/app_utils.dart';
import '../models/calling_list_model.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/calling_lists_bottom_sheet.dart';
import '../widgets/user_banner_card.dart';
import '../widgets/whatsapp_action_bar.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _handleStartCalling() {
    final dashboard = context.read<DashboardProvider>();
    final selectedList = dashboard.selectedList;

    if (selectedList == null) {
      CallingListsBottomSheet.show(context);
      return;
    }

    final contact = dashboard.nextPendingContact;
    if (contact == null) {
      AppUtils.showSnackBar(
        context,
        'No contacts available in ${selectedList.name}.',
      );
      return;
    }

    _showDialerSheet(contact);
  }

  void _showDialerSheet(CallContactModel contact) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 18),
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primaryBlueLight,
                child: Text(
                  contact.name.isNotEmpty
                      ? contact.name[0].toUpperCase()
                      : 'C',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                contact.name,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                contact.phoneNumber,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedSlate,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () {
                  AppUtils.dialPhoneNumber(context, contact.phoneNumber);
                },
                icon: const Icon(Icons.call_rounded),
                label: const Text('Call Now'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<DashboardProvider>().updateContactStatus(
                              contact.id,
                              CallStatus.done,
                            );
                        Navigator.pop(sheetContext);
                        AppUtils.showSnackBar(
                          context,
                          'Marked ${contact.name} as Done',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.doneGreen,
                        side: const BorderSide(color: AppColors.doneGreen),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: const Text('Mark Done'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<DashboardProvider>().updateContactStatus(
                              contact.id,
                              CallStatus.scheduled,
                            );
                        Navigator.pop(sheetContext);
                        AppUtils.showSnackBar(
                          context,
                          'Scheduled follow-up for ${contact.name}',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.schedulePurple,
                        side: const BorderSide(color: AppColors.schedulePurple),
                        minimumSize: const Size(0, 44),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: const Text('Schedule'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final dashboard = context.watch<DashboardProvider>();
    final userName = user?.name ?? 'User';
    final initial = user?.initial ?? 'U';
    final selectedList = dashboard.selectedList;
    final navIndex = dashboard.currentNavIndex;

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: AppColors.darkNavy),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          navIndex == 3
              ? 'Call Logs'
              : navIndex == 4
                  ? 'Scheduled Calls'
                  : 'Dashboard',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.darkNavy,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Support',
            icon: const Icon(
              Icons.headset_mic_outlined,
              color: AppColors.darkNavy,
            ),
            onPressed: () => AppUtils.launchExternalUrl(
              context,
              AppConstants.whatsappSupportUrl,
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.darkNavy,
            ),
            onPressed: () {
              AppUtils.showSnackBar(context, 'You have no new notifications.');
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(
        navIndex: navIndex,
        userName: userName,
        initial: initial,
        selectedList: selectedList,
        isLoadingStats: dashboard.isLoadingStats,
      ),
      bottomNavigationBar: _DashboardBottomNav(
        currentIndex: navIndex,
        onTap: (index) {
          if (index == 1) {
            CallingListsBottomSheet.show(context);
            return;
          }
          if (index == 2) {
            _handleStartCalling();
            return;
          }
          dashboard.setNavIndex(index);
        },
      ),
    );
  }

  Widget _buildBody({
    required int navIndex,
    required String userName,
    required String initial,
    required CallingListModel? selectedList,
    required bool isLoadingStats,
  }) {
    if (navIndex == 3 || navIndex == 4) {
      return _ContactsTabView(
        selectedList: selectedList,
        filterStatus: navIndex == 4 ? CallStatus.scheduled : null,
        onSelectListTap: () => CallingListsBottomSheet.show(context),
        onCallTap: (contact) => AppUtils.dialPhoneNumber(
          context,
          contact.phoneNumber,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        children: [
          UserBannerCard(
            userName: userName,
            subtitle: 'Welcome to Calley!',
            initial: initial,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isLoadingStats
                ? const Center(child: CircularProgressIndicator())
                : selectedList == null
                    ? const _EmptyLoadNumberState()
                    : _AnalyticsDashboardState(
                        callingList: selectedList,
                        userInitial: initial,
                      ),
          ),
          const SizedBox(height: 14),
          WhatsappActionBar(
            onStartCalling: _handleStartCalling,
          ),
        ],
      ),
    );
  }
}

/// State A: No List Selected - Empty State
class _EmptyLoadNumberState extends StatelessWidget {
  const _EmptyLoadNumberState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: const BoxDecoration(
              color: AppColors.headerNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Text(
              'LOAD NUMBER TO CALL',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: Colors.white,
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        color: AppColors.mutedSlate,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'Visit '),
                        TextSpan(
                          text: AppConstants.webPanelUrl,
                          style: GoogleFonts.inter(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryBlue,
                            decoration: TextDecoration.underline,
                          ),
                          recognizer: TapGestureRecognizer()
                            ..onTap = () => AppUtils.launchExternalUrl(
                                  context,
                                  AppConstants.webPanelUrl,
                                ),
                        ),
                        const TextSpan(
                          text:
                              ' to upload numbers that you wish to call using Calley Mobile App.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Clean vector-style customer support illustration
                  Container(
                    width: 170,
                    height: 170,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryBlueLight,
                      shape: BoxShape.circle,
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Icon(
                          Icons.support_agent_rounded,
                          size: 92,
                          color: AppColors.primaryBlue,
                        ),
                        Positioned(
                          bottom: 24,
                          right: 24,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceWhite,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.phone_forwarded_rounded,
                              size: 20,
                              color: AppColors.doneGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// State B: Calling List Selected - Analytics State
class _AnalyticsDashboardState extends StatelessWidget {
  final CallingListModel callingList;
  final String userInitial;

  const _AnalyticsDashboardState({
    required this.callingList,
    required this.userInitial,
  });

  @override
  Widget build(BuildContext context) {
    final pending = callingList.pendingCount.toDouble();
    final done = callingList.doneCount.toDouble();
    final schedule = callingList.scheduleCount.toDouble();
    final hasAny = (pending + done + schedule) > 0;

    return SingleChildScrollView(
      child: Column(
        children: [
          // Top Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.surfaceWhite,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        callingList.name,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.darkNavy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${callingList.totalCalls} CALLS',
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryBlue,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primaryBlue,
                  child: Text(
                    userInitial,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          // Centered Thick-Ring Donut Chart
          SizedBox(
            height: 195,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 56,
                sectionsSpace: 3,
                startDegreeOffset: -90,
                sections: hasAny
                    ? [
                        PieChartSectionData(
                          value: pending > 0 ? pending : 0.01,
                          color: AppColors.pendingOrange,
                          radius: 34,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: done > 0 ? done : 0.01,
                          color: AppColors.doneGreen,
                          radius: 34,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: schedule > 0 ? schedule : 0.01,
                          color: AppColors.schedulePurple,
                          radius: 34,
                          showTitle: false,
                        ),
                      ]
                    : [
                        PieChartSectionData(
                          value: 1,
                          color: AppColors.border,
                          radius: 34,
                          showTitle: false,
                        ),
                      ],
              ),
            ),
          ),

          const SizedBox(height: 22),

          // Row of 3 tinted rounded stat cards
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Pending',
                  count: callingList.pendingCount,
                  backgroundColor: AppColors.pendingTint,
                  accentColor: AppColors.pendingOrange,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Done',
                  count: callingList.doneCount,
                  backgroundColor: AppColors.doneTint,
                  accentColor: AppColors.doneGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  label: 'Schedule',
                  count: callingList.scheduleCount,
                  backgroundColor: AppColors.scheduleTint,
                  accentColor: AppColors.schedulePurple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color backgroundColor;
  final Color accentColor;

  const _StatCard({
    required this.label,
    required this.count,
    required this.backgroundColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: accentColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkNavy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$count Calls',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkNavy,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactsTabView extends StatelessWidget {
  final CallingListModel? selectedList;
  final CallStatus? filterStatus;
  final VoidCallback onSelectListTap;
  final ValueChanged<CallContactModel> onCallTap;

  const _ContactsTabView({
    required this.selectedList,
    required this.filterStatus,
    required this.onSelectListTap,
    required this.onCallTap,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedList == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.playlist_play_rounded,
                size: 64,
                color: AppColors.primaryBlue,
              ),
              const SizedBox(height: 12),
              Text(
                'No Calling List Selected',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Select a calling list to view your call logs and scheduled follow-ups.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: AppColors.mutedSlate,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onSelectListTap,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 46),
                ),
                child: const Text('Select Calling List'),
              ),
            ],
          ),
        ),
      );
    }

    final contacts = filterStatus == null
        ? selectedList!.contacts
        : selectedList!.contacts
            .where((c) => c.status == filterStatus)
            .toList();

    if (contacts.isEmpty) {
      return Center(
        child: Text(
          filterStatus == CallStatus.scheduled
              ? 'No scheduled calls in ${selectedList!.name}.'
              : 'No call logs available in ${selectedList!.name}.',
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.mutedSlate,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: contacts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final contact = contacts[index];
        final Color statusColor;
        final String statusLabel;

        switch (contact.status) {
          case CallStatus.pending:
            statusColor = AppColors.pendingOrange;
            statusLabel = 'Pending';
          case CallStatus.done:
            statusColor = AppColors.doneGreen;
            statusLabel = 'Done';
          case CallStatus.scheduled:
            statusColor = AppColors.schedulePurple;
            statusLabel = contact.scheduledTime ?? 'Scheduled';
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: statusColor.withValues(alpha: 0.15),
                child: Text(
                  contact.name.isNotEmpty
                      ? contact.name[0].toUpperCase()
                      : 'C',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contact.name,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkNavy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      contact.phoneNumber,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: AppColors.mutedSlate,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: GoogleFonts.inter(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                icon: const Icon(
                  Icons.call_rounded,
                  color: AppColors.primaryBlue,
                ),
                onPressed: () => onCallTap(contact),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DashboardBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _DashboardBottomNav({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        border: const Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Home',
            isSelected: currentIndex == 0,
            onTap: () => onTap(0),
          ),
          _NavItem(
            icon: Icons.contact_phone_outlined,
            activeIcon: Icons.contact_phone_rounded,
            label: 'Lists',
            isSelected: currentIndex == 1,
            onTap: () => onTap(1),
          ),
          // Elevated circular blue Play button in center
          GestureDetector(
            onTap: () => onTap(2),
            child: Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryBlue.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          _NavItem(
            icon: Icons.call_outlined,
            activeIcon: Icons.call_rounded,
            label: 'Call Logs',
            isSelected: currentIndex == 3,
            onTap: () => onTap(3),
          ),
          _NavItem(
            icon: Icons.calendar_today_outlined,
            activeIcon: Icons.calendar_today_rounded,
            label: 'Schedule',
            isSelected: currentIndex == 4,
            onTap: () => onTap(4),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primaryBlue : AppColors.mutedSlate;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? activeIcon : icon, color: color, size: 23),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
