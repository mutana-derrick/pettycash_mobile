import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import 'package:pettycash_mobile/shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/staff_requisition_provider.dart';

class StaffDashboardScreen extends ConsumerStatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  ConsumerState<StaffDashboardScreen> createState() =>
      _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends ConsumerState<StaffDashboardScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Fetch data immediately when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadRequests();
    }
  }

  Future<void> _loadRequests() async {
    ref.read(staffRequisitionProvider.notifier).loadMyRequests();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final requisitionState = ref.watch(staffRequisitionProvider);

    // Calculate stats from requests
    final pendingHod = requisitionState.myRequests
        .where(
          (r) => RequisitionStatusX.fromString(
            r['status'] ?? '',
          ).toString().contains('pendingHod'),
        )
        .length;
    final pendingDaf = requisitionState.myRequests
        .where(
          (r) => RequisitionStatusX.fromString(
            r['status'] ?? '',
          ).toString().contains('pendingDaf'),
        )
        .length;
    final approved = requisitionState.myRequests
        .where(
          (r) => RequisitionStatusX.fromString(
            r['status'] ?? '',
          ).toString().contains('approved'),
        )
        .length;
    final returned = requisitionState.myRequests
        .where(
          (r) => RequisitionStatusX.fromString(
            r['status'] ?? '',
          ).toString().contains('returnedForModification'),
        )
        .length;

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppColors.pageBackground,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning,',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  user?.fullName ?? 'Staff',
                  style: AppTextStyles.headingMedium,
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.x2),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.brand200,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                    border: Border.all(color: AppColors.brand400, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      user != null
                          ? user.fullName
                                .split(' ')
                                .map((e) => e[0])
                                .join('')
                                .toUpperCase()
                          : 'ST',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.brand800,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.x2),
                child: IconButton(
                  onPressed: () => ref.read(authProvider.notifier).logout(),
                  icon: const Icon(Icons.logout_rounded),
                ),
              ),
            ],
          ),

          // Body
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Banner Card
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.brand500, AppColors.brand600],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    boxShadow: AppShadows.card,
                  ),
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Need a payment?',
                              style: AppTextStyles.headingMedium.copyWith(
                                color: AppColors.textOnBrand,
                              ),
                            ),
                            Text(
                              'Create a new requisition',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textOnBrand,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.x4),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.neutral800,
                                  foregroundColor: AppColors.neutral0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.x3,
                                  ),
                                ),
                                onPressed: () => context.push('/staff/create'),
                                child: Text(
                                  'New request',
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: AppColors.neutral0,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 64,
                        color: const Color(0x33343129),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // Overview section
                Text('OVERVIEW', style: AppTextStyles.overline),
                const SizedBox(height: AppSpacing.x3),

                // Stats Grid
                SizedBox(
                  height: 380,
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppSpacing.x3,
                    mainAxisSpacing: AppSpacing.x3,
                    childAspectRatio: 1.1,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      DashboardStatCard(
                        label: 'Pending HOD',
                        value: pendingHod.toString(),
                        icon: Icons.schedule_rounded,
                        iconColor: AppColors.warningText,
                        iconBg: AppColors.warningBg,
                      ),
                      DashboardStatCard(
                        label: 'Pending DAF',
                        value: pendingDaf.toString(),
                        icon: Icons.pending_actions_rounded,
                        iconColor: AppColors.infoText,
                        iconBg: AppColors.infoBg,
                      ),
                      DashboardStatCard(
                        label: 'Approved',
                        value: approved.toString(),
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.successText,
                        iconBg: AppColors.successBg,
                      ),
                      DashboardStatCard(
                        label: 'Returned',
                        value: returned.toString(),
                        icon: Icons.undo_rounded,
                        iconColor: const Color(0xFF5B21B6),
                        iconBg: const Color(0xFFF5F0FF),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // Recent requests header
                Row(
                  children: [
                    Text('Recent requests', style: AppTextStyles.headingSmall),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.push('/staff/requests'),
                      child: Text(
                        'View all',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.brand700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.x3),

                // Recent requests list
                if (requisitionState.isLoading)
                  const PageLoadingState()
                else if (requisitionState.error != null)
                  ErrorState(
                    onRetry: () => ref.invalidate(staffRequisitionProvider),
                  )
                else if (requisitionState.myRequests.isEmpty)
                  EmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'No requests yet',
                    subtitle: 'Create your first payment requisition',
                  )
                else
                  Column(
                    children: [
                      for (
                        int i = 0;
                        i <
                            (requisitionState.myRequests.length > 3
                                ? 3
                                : requisitionState.myRequests.length);
                        i++
                      )
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.itemGap,
                          ),
                          child: RequisitionListCard(
                            requisitionId:
                                '#${requisitionState.myRequests[i]['id']}',
                            title:
                                requisitionState
                                    .myRequests[i]['cost_center_project'] ??
                                'Untitled',
                            amount:
                                requisitionState.myRequests[i]['total_amount']
                                    ?.toString() ??
                                '0',
                            currency: 'RWF',
                            date: _formatDate(
                              requisitionState.myRequests[i]['created_at'],
                            ),
                            statusBadge: StatusBadge(
                              status: RequisitionStatusX.fromString(
                                requisitionState.myRequests[i]['status'] ?? '',
                              ),
                            ),
                            onTap: () => context.push(
                              '/staff/request/${requisitionState.myRequests[i]['id']}',
                            ),
                          ),
                        ),
                    ],
                  ),

                const SizedBox(height: AppSpacing.x12),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.brand500,
        foregroundColor: AppColors.textOnBrand,
        onPressed: () => context.push('/staff/create'),
        label: const Text('New Request'),
        icon: const Icon(Icons.add_rounded),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '';
    try {
      if (date is String) {
        final parsed = DateTime.parse(date);
        return '${parsed.day}/${parsed.month}/${parsed.year}';
      }
      return '';
    } catch (e) {
      return '';
    }
  }
}
