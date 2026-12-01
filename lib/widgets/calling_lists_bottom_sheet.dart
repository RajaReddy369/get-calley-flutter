import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/app_utils.dart';
import '../providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';

class CallingListsBottomSheet extends StatefulWidget {
  const CallingListsBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CallingListsBottomSheet(),
    );
  }

  @override
  State<CallingListsBottomSheet> createState() =>
      _CallingListsBottomSheetState();
}

class _CallingListsBottomSheetState extends State<CallingListsBottomSheet> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dashboard = context.read<DashboardProvider>();
      if (dashboard.callingLists.isEmpty) {
        _refreshLists();
      }
    });
  }

  Future<void> _refreshLists() async {
    final userId = context.read<AuthProvider>().currentUser?.id;
    await context.read<DashboardProvider>().fetchCallingLists(userId: userId);
  }

  Future<void> _onSelectList(String listId) async {
    final dashboard = context.read<DashboardProvider>();
    final success = await dashboard.selectCallingList(listId);
    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      AppUtils.showSnackBar(
        context,
        dashboard.errorMessage ?? 'Could not load list details.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();
    final lists = dashboard.callingLists;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.62,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Dark navy header bar
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              color: AppColors.headerNavy,
              borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Text(
              'CALLING LISTS',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
                color: Colors.white,
              ),
            ),
          ),
          // White body
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select Calling List',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkNavy,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: dashboard.isLoadingLists ? null : _refreshLists,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: dashboard.isLoadingLists
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.refresh_rounded, size: 17),
                  label: Text(
                    'Refresh',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (dashboard.isLoadingLists && lists.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: CircularProgressIndicator(),
            )
          else if (lists.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
              child: Text(
                'No calling lists found. Upload a list from the Calley Web Panel and tap Refresh.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: AppColors.mutedSlate,
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: lists.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final list = lists[index];
                  final isSelected = dashboard.selectedList?.id == list.id;

                  return InkWell(
                    onTap: dashboard.isLoadingStats
                        ? null
                        : () => _onSelectList(list.id),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryBlueLight
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primaryBlue
                              : AppColors.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  list.name,
                                  style: GoogleFonts.inter(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.darkNavy,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${list.totalCalls} Calls',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.5,
                                    color: AppColors.mutedSlate,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.darkNavy,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
