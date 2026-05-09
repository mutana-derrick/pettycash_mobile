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
import '../../../approvals/presentation/providers/approval_provider.dart';

class DafDashboardScreen extends ConsumerStatefulWidget {
  const DafDashboardScreen({super.key});

  @override
  ConsumerState<DafDashboardScreen> createState() => _DafDashboardScreenState();
}

class _DafDashboardScreenState extends ConsumerState<DafDashboardScreen>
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
    final notifier = ref.read(approvalProvider.notifier);
    await notifier.loadDafRequests();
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

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final approvalsState = ref.watch(approvalProvider);

    // Calculate stats from approvals
    final pending = approvalsState.requests
        .where(
          (a) =>
              a['status']?.toString().toLowerCase().contains('pending') ??
              false,
        )
        .length;
    final approved = approvalsState.requests
        .where((a) => a['status']?.toString().toLowerCase() == 'approved')
        .length;
    final rejected = approvalsState.requests
        .where((a) => a['status']?.toString().toLowerCase() == 'rejected')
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
                Text('DAF Dashboard', style: AppTextStyles.headingMedium),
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
                          : 'DF',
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
                // Summary Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    border: Border.all(color: AppColors.successBorder),
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.account_balance_outlined,
                        color: AppColors.successIcon,
                        size: 24,
                      ),
                      const SizedBox(width: AppSpacing.x3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Final approval authority',
                              style: AppTextStyles.headingSmall.copyWith(
                                color: AppColors.successText,
                              ),
                            ),
                            Text(
                              '$pending requests waiting',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.successText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // Stats Grid
                SizedBox(
                  height: 190,
                  child: GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: AppSpacing.x2,
                    mainAxisSpacing: AppSpacing.x2,
                    childAspectRatio: 0.75,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      DashboardStatCard(
                        label: 'Pending',
                        value: pending.toString(),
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
                        label: 'Rejected',
                        value: rejected.toString(),
                        icon: Icons.cancel_rounded,
                        iconColor: AppColors.dangerText,
                        iconBg: AppColors.dangerBg,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionGap),

                // Recent approvals header
                Row(
                  children: [
                    Text('Recent approvals', style: AppTextStyles.headingSmall),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.push('/daf/approvals'),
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

                if (approvalsState.isLoading)
                  const PageLoadingState()
                else if (approvalsState.error != null)
                  ErrorState(onRetry: () => ref.invalidate(approvalProvider))
                else if (approvalsState.requests.isEmpty)
                  EmptyState(
                    icon: Icons.task_alt_rounded,
                    title: 'All caught up',
                    subtitle: 'No requests pending your approval.',
                  )
                else
                  Column(
                    children: [
                      for (
                        int i = 0;
                        i <
                            (approvalsState.requests.length > 3
                                ? 3
                                : approvalsState.requests.length);
                        i++
                      )
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.itemGap,
                          ),
                          child: RequisitionListCard(
                            requisitionId:
                                '#${approvalsState.requests[i]['id']}',
                            title:
                                approvalsState
                                    .requests[i]['cost_center_project'] ??
                                'Untitled',
                            amount:
                                approvalsState.requests[i]['total_amount']
                                    ?.toString() ??
                                '0',
                            currency: 'RWF',
                            date: _formatDate(
                              approvalsState.requests[i]['created_at'],
                            ),
                            statusBadge: StatusBadge(
                              status: RequisitionStatusX.fromString(
                                approvalsState.requests[i]['status'] ?? '',
                              ),
                            ),
                            onTap: () => context.push(
                              '/daf/request/${approvalsState.requests[i]['id']}',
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
    );
  }
}
