import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import 'package:pettycash_mobile/shared/widgets/status_badge.dart';
import '../providers/staff_requisition_provider.dart';

class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(staffRequisitionProvider.notifier).loadMyRequests();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await ref.read(staffRequisitionProvider.notifier).loadMyRequests();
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

  List<Map<String, dynamic>> _filterRequests(
    List<dynamic> requests,
    String type,
  ) {
    return requests.cast<Map<String, dynamic>>().where((req) {
      final status = req['status']?.toString().toLowerCase() ?? '';

      switch (type) {
        case 'pending':
          return status.contains('pending');

        case 'approved':
          return status == 'approved';

        case 'returned':
          return status == 'returned_for_modification';

        default:
          return false;
      }
    }).toList();
  }

  Widget _buildList(List<Map<String, dynamic>> requests) {
    if (requests.isEmpty) {
      return EmptyState(
        icon: Icons.inbox_outlined,
        title: 'No requests found',
        subtitle: 'No requisitions available in this section.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        AppSpacing.pageTop,
        AppSpacing.pagePadding,
        AppSpacing.x12,
      ),
      itemCount: requests.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.itemGap),
      itemBuilder: (context, index) {
        final req = requests[index];

        return RequisitionListCard(
          requisitionId: '#${req['id']}',
          title: req['cost_center_project'] ?? req['pay_to'] ?? 'Untitled',
          amount: req['total_amount']?.toString() ?? '0',
          currency: 'RWF',
          date: _formatDate(req['created_at']),
          statusBadge: StatusBadge(
            status: RequisitionStatusX.fromString(req['status'] ?? ''),
          ),
          onTap: () => context.push('/staff/request/${req['id']}'),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

    final pendingRequests = _filterRequests(state.myRequests, 'pending');

    final approvedRequests = _filterRequests(state.myRequests, 'approved');

    final returnedRequests = _filterRequests(state.myRequests, 'returned');

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text('My Requests', style: AppTextStyles.headingMedium),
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
                  const Text('Returned'),
                  const SizedBox(width: AppSpacing.x1),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.x2,
                      vertical: AppSpacing.x1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F0FF),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      returnedRequests.length.toString(),
                      style: AppTextStyles.labelSmall.copyWith(
                        color: const Color(0xFF5B21B6),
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
        onRefresh: _refresh,
        child: state.isLoading
            ? const PageLoadingState()
            : state.error != null
            ? ErrorState(onRetry: _refresh)
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildList(pendingRequests),
                  _buildList(approvedRequests),
                  _buildList(returnedRequests),
                ],
              ),
      ),
    );
  }
}
