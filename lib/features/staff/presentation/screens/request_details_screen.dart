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

class RequestDetailsScreen extends ConsumerStatefulWidget {
  final int requisitionId;

  const RequestDetailsScreen({super.key, required this.requisitionId});

  @override
  ConsumerState<RequestDetailsScreen> createState() =>
      _RequestDetailsScreenState();
}

class _RequestDetailsScreenState extends ConsumerState<RequestDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref
          .read(staffRequisitionProvider.notifier)
          .loadDetails(widget.requisitionId);
    });
  }

  Future<void> _refresh() async {
    await ref
        .read(staffRequisitionProvider.notifier)
        .loadDetails(widget.requisitionId);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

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

    if (state.isLoading && state.currentRequisition == null) {
      return const Scaffold(body: PageLoadingState());
    }

    final req = state.currentRequisition;
    if (req == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.neutral0, elevation: 0),
        body: ErrorState(onRetry: _refresh),
      );
    }

    final items = (req['items'] as List?) ?? [];
    final histories = (req['status_histories'] as List?) ?? [];
    final status = req['status']?.toString() ?? '';

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text(
          req['form_number']?.toString() ?? 'Request Details',
          style: AppTextStyles.headingMedium,
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pagePadding,
            AppSpacing.pageTop,
            AppSpacing.pagePadding,
            AppSpacing.x12,
          ),
          children: [
            SectionCard(
              title: 'Request Information',
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        req['form_number']?.toString() ?? 'N/A',
                        style: AppTextStyles.headingSmall,
                      ),
                      StatusBadge(
                        status: RequisitionStatusX.fromString(status),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x8),
                  InfoRow(
                    label: 'Pay To',
                    value: req['pay_to']?.toString() ?? '-',
                  ),
                  InfoRow(
                    label: 'Cost Center',
                    value: req['cost_center_project']?.toString() ?? '-',
                  ),
                  InfoRow(
                    label: 'Amount',
                    value: 'RWF ${req['total_amount'] ?? 0}',
                  ),
                  InfoRow(
                    label: 'Date Submitted',
                    value: _formatDate(req['created_at']),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x12),
            SectionCard(
              title: 'Items',
              child: Column(
                children: [
                  if (items.isEmpty)
                    Text(
                      'No items',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.neutral500,
                      ),
                    )
                  else
                    ...items.map((rawItem) {
                      final item = Map<String, dynamic>.from(rawItem as Map);
                      return Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['description']?.toString() ?? '',
                                      style: AppTextStyles.bodyMedium,
                                    ),
                                    Text(
                                      'Qty: ${item['quantity']} • Unit: RWF ${item['unit_price']}',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.neutral500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                'RWF ${item['amount']}',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (items.indexOf(rawItem) < items.length - 1)
                            const Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: AppSpacing.x8,
                              ),
                              child: Divider(height: 1),
                            ),
                        ],
                      );
                    }).toList(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x12),
            SectionCard(
              title: 'Workflow History',
              child: Column(
                children: [
                  if (histories.isEmpty)
                    Text(
                      'No history',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.neutral500,
                      ),
                    )
                  else
                    ...histories.asMap().entries.map((entry) {
                      final index = entry.key;
                      final rawHistory = entry.value;
                      final history = Map<String, dynamic>.from(
                        rawHistory as Map,
                      );

                      final action = history['action']?.toString() ?? '';
                      Color actionColor = AppColors.neutral500;
                      IconData actionIcon = Icons.check_circle;

                      if (action.contains('approved') ||
                          action.contains('Approved')) {
                        actionColor = AppColors.successIcon;
                        actionIcon = Icons.check_circle;
                      } else if (action.contains('rejected') ||
                          action.contains('Rejected')) {
                        actionColor = AppColors.dangerBg;
                        actionIcon = Icons.cancel;
                      } else if (action.contains('returned') ||
                          action.contains('Returned')) {
                        actionColor = AppColors.neutral500;
                        actionIcon = Icons.undo;
                      }

                      return WorkflowHistoryTile(
                        actor: history['actor']?.toString() ?? 'System',
                        role: history['role']?.toString() ?? '',
                        action: action,
                        date: _formatDate(history['created_at']),
                        comment: history['comment']?.toString(),
                        actionColor: actionColor,
                        actionIcon: actionIcon,
                        isLast: index == histories.length - 1,
                      );
                    }).toList(),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.x16),
            if (status == 'returned_for_modification')
              SizedBox(
                width:
                    MediaQuery.of(context).size.width -
                    (AppSpacing.pagePadding * 2),
                child: SecondaryButton(
                  onPressed: () async {
                    final updated = await context.push<bool>(
                      '/staff/request/${widget.requisitionId}/edit',
                    );
                    if (updated == true) {
                      await _refresh();
                    }
                  },
                  label: 'Edit Returned Request',
                ),
              ),
            if (status == 'returned_for_modification')
              const SizedBox(height: AppSpacing.x8),
            if (status == 'pending_hod' ||
                status == 'returned_for_modification')
              SizedBox(
                width:
                    MediaQuery.of(context).size.width -
                    (AppSpacing.pagePadding * 2),
                child: PrimaryButton(
                  onPressed: state.isLoading ? null : _submitRequest,
                  isLoading: state.isLoading,
                  label: 'Submit / Resubmit',
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitRequest() async {
    final ok = await ref
        .read(staffRequisitionProvider.notifier)
        .submit(widget.requisitionId);

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Requisition submitted')));
      await _refresh();
    }
  }
}
