import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import 'package:pettycash_mobile/shared/widgets/status_badge.dart';
import '../providers/approval_provider.dart';

class ApprovalListScreen extends ConsumerStatefulWidget {
  final String role;

  const ApprovalListScreen({super.key, required this.role});

  @override
  ConsumerState<ApprovalListScreen> createState() => _ApprovalListScreenState();
}

class _ApprovalListScreenState extends ConsumerState<ApprovalListScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _load();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tabController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _load();
    }
  }

  Future<void> _load() async {
    final notifier = ref.read(approvalProvider.notifier);

    if (widget.role == 'hod') {
      await notifier.loadHodRequests();
    } else {
      await notifier.loadDafRequests();
    }
  }

  List<Map<String, dynamic>> _filterRequests(
    List<dynamic> requests,
    String status,
  ) {
    return requests.cast<Map<String, dynamic>>().where((req) {
      final reqStatus = req['status']?.toString().toLowerCase() ?? '';
      switch (status) {
        case 'pending':
          return reqStatus.contains('pending');
        case 'approved':
          return reqStatus == 'approved';
        case 'rejected':
          return reqStatus == 'rejected';
        default:
          return false;
      }
    }).toList();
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

  Widget _buildTabContent(
    List<Map<String, dynamic>> filteredRequests,
    bool isLoading,
    String? error,
  ) {
    if (isLoading) {
      return const PageLoadingState();
    }

    if (error != null) {
      return ErrorState(onRetry: _load);
    }

    if (filteredRequests.isEmpty) {
      return EmptyState(
        icon: Icons.checklist_rounded,
        title: 'No requests found',
        subtitle: 'There are no requests to review at this time.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.pageTop,
        AppSpacing.pagePadding,
        AppSpacing.x12,
      ),
      itemCount: filteredRequests.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.itemGap),
      itemBuilder: (context, index) {
        final req = filteredRequests[index];

        return RequisitionListCard(
          requisitionId: '#${req['id']}',
          title: req['purpose'] ?? 'Untitled',
          amount: req['total_amount']?.toString() ?? '0',
          currency: 'RWF',
          date: _formatDate(req['created_at']),
          statusBadge: StatusBadge(
            status: RequisitionStatusX.fromString(req['status'] ?? ''),
          ),
          onTap: () async {
            final changed = await context.push<bool>(
              '/${widget.role}/request/${req['id']}',
              extra: widget.role,
            );

            if (changed == true) {
              await _load();
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(approvalProvider);
    final title = widget.role == 'hod' ? 'HOD Approvals' : 'DAF Approvals';

    final pendingRequests = _filterRequests(state.requests, 'pending');
    final approvedRequests = _filterRequests(state.requests, 'approved');
    final rejectedRequests = _filterRequests(state.requests, 'rejected');

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text(title, style: AppTextStyles.headingMedium),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.brand600,
          indicatorWeight: 3,
          labelColor: AppColors.brand600,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.labelMedium,
          tabs: [
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Pending'),
                  const SizedBox(width: AppSpacing.x1),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.warningBg,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      pendingRequests.length.toString(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.warningText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Approved'),
                  const SizedBox(width: AppSpacing.x1),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.successBg,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      approvedRequests.length.toString(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.successText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Tab(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Rejected'),
                  const SizedBox(width: AppSpacing.x1),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      rejectedRequests.length.toString(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.dangerText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildTabContent(pendingRequests, state.isLoading, state.error),
            _buildTabContent(approvedRequests, state.isLoading, state.error),
            _buildTabContent(rejectedRequests, state.isLoading, state.error),
          ],
        ),
      ),
    );
  }
}
