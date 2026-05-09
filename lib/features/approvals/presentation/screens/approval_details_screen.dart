import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import 'package:pettycash_mobile/shared/widgets/status_badge.dart';
import '../providers/approval_provider.dart';
import '../widgets/approval_action_sheet.dart';

class ApprovalDetailsScreen extends ConsumerStatefulWidget {
  final int requisitionId;
  final String role;

  const ApprovalDetailsScreen({
    super.key,
    required this.requisitionId,
    required this.role,
  });

  @override
  ConsumerState<ApprovalDetailsScreen> createState() =>
      _ApprovalDetailsScreenState();
}

class _ApprovalDetailsScreenState extends ConsumerState<ApprovalDetailsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_refresh);
  }

  Future<void> _refresh() async {
    await ref.read(approvalProvider.notifier).loadDetails(widget.requisitionId);
  }

  Future<void> _performAction(String type, String comment) async {
    final ok = await ref
        .read(approvalProvider.notifier)
        .performAction(id: widget.requisitionId,type: type,comment: comment,role: widget.role,);

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Action completed: $type')));

      await _refresh();

      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  void _showActionSheet(String type) {
    final label = switch (type) {
      'approve' => 'Approve',
      'reject' => 'Reject',
      'return' => 'Return',
      _ => 'Submit',
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return ApprovalActionSheet(
          title: '$label Requisition',
          actionLabel: label,
          onSubmit: (comment) => _performAction(type, comment),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(approvalProvider);

    if (state.isLoading && state.currentRequest == null) {
      return Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.neutral0,
          elevation: 0,
          title: Text('Request details', style: AppTextStyles.headingMedium),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final req = state.currentRequest;

    if (req == null) {
      return Scaffold(
        backgroundColor: AppColors.pageBackground,
        appBar: AppBar(
          backgroundColor: AppColors.neutral0,
          elevation: 0,
          title: Text('Request details', style: AppTextStyles.headingMedium),
        ),
        body: const Center(child: Text('No request details found')),
      );
    }

    final items = (req['items'] as List?) ?? [];
    final histories = (req['status_histories'] as List?) ?? [];
    final status = req['status']?.toString() ?? '';
    final requisitionStatus = RequisitionStatusX.fromString(status);

    final canAct = widget.role == 'hod'
        ? status == 'pending_hod'
        : status == 'pending_daf';

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text('Request details', style: AppTextStyles.headingMedium),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pagePadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.x4),

              // Error message
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.x4),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.x3),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      border: Border.all(color: AppColors.dangerBorder),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          color: AppColors.dangerIcon,
                          size: 16,
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: Text(
                            state.error!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.dangerText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Approval Stage Tracker
              ApprovalStageTracker(status: requisitionStatus),
              const SizedBox(height: AppSpacing.sectionGap),

              // Payment Information
              SectionCard(
                title: 'Payment information',
                child: Column(
                  children: [
                    InfoRow(
                      label: 'Ref number',
                      value: req['form_number']?.toString() ?? '#${req['id']}',
                    ),

                    InfoRow(
                      label: 'Prepared by',
                      value: (() {
                        final preparedBy = req['prepared_by'];

                        if (preparedBy is Map) {
                          final first =
                              preparedBy['first_name']?.toString() ?? '';
                          final last =
                              preparedBy['last_name']?.toString() ?? '';
                          final fullName = '$first $last'.trim();

                          return fullName.isEmpty ? 'N/A' : fullName;
                        }

                        return 'N/A';
                      }()),
                    ),

                    InfoRow(
                      label: 'Department',
                      value: (() {
                        final department = req['department'];

                        if (department is Map) {
                          return department['name']?.toString() ?? 'N/A';
                        }

                        return department?.toString() ?? 'N/A';
                      }()),
                    ),

                    InfoRow(
                      label: 'Date submitted',
                      value: _formatDate(
                        req['submitted_at'] ?? req['created_at'],
                      ),
                    ),

                    InfoRow(
                      label: 'Pay to',
                      value: req['pay_to']?.toString() ?? 'N/A',
                    ),

                    InfoRow(
                      label: 'Purpose / Cost center',
                      value: req['cost_center_project']?.toString() ?? 'N/A',
                      isLast: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x3),

              // Items
              SectionCard(
                title: 'Items',
                child: items.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.x4,
                        ),
                        child: Center(
                          child: Text(
                            'No items',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      )
                    : Column(
                        children: [
                          for (int i = 0; i < items.length; i++)
                            Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        items[i]['description']?.toString() ??
                                            '',
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ),
                                    Text(
                                      'RWF ${items[i]['amount']?.toString() ?? '0'}',
                                      style: AppTextStyles.amountSmall,
                                    ),
                                  ],
                                ),
                                if (i < items.length - 1)
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: AppSpacing.x2,
                                    ),
                                    child: Divider(height: 1),
                                  ),
                              ],
                            ),
                          const SizedBox(height: AppSpacing.x3),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.x3),
                            decoration: BoxDecoration(
                              color: AppColors.brand100,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Total',
                                  style: AppTextStyles.headingSmall,
                                ),
                                Text(
                                  'RWF ${req['total_amount']?.toString() ?? '0'}',
                                  style: AppTextStyles.amountMedium.copyWith(
                                    color: AppColors.brand700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.x3),

              // Workflow History
              SectionCard(
                title: 'Workflow history',
                padding: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
                  child: histories.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.x4,
                          ),
                          child: Center(
                            child: Text(
                              'No history yet',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < histories.length; i++)
                              WorkflowHistoryTile(
                                actor: _historyActorName(histories[i]),
                                role: _historyActorRole(histories[i]),
                                action: _getActionLabel(
                                  histories[i]['action']?.toString(),
                                ),
                                date: _formatDate(
                                  histories[i]['acted_at'] ??
                                      histories[i]['created_at'],
                                ),
                                comment: histories[i]['comment']?.toString(),
                                actionColor: _getActionColor(
                                  histories[i]['action']?.toString(),
                                ),
                                actionIcon: _getActionIcon(
                                  histories[i]['action']?.toString(),
                                ),
                                isLast: i == histories.length - 1,
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),

              // Action buttons
              if (canAct)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  decoration: BoxDecoration(
                    color: AppColors.neutral0,
                    border: Border(top: BorderSide(color: AppColors.divider)),
                  ),
                  child: Column(
                    children: [
                      PrimaryButton(
                        label: 'Approve',
                        onPressed: state.isLoading
                            ? null
                            : () => _showActionSheet('approve'),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      SecondaryButton(
                        label: 'Return for modification',
                        onPressed: state.isLoading
                            ? null
                            : () => _showActionSheet('return'),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      DestructiveButton(
                        label: 'Reject',
                        onPressed: state.isLoading
                            ? null
                            : () => _showActionSheet('reject'),
                      ),
                    ],
                  ),
                )
              else if (status == 'rejected')
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pagePadding,
                    0,
                    AppSpacing.pagePadding,
                    AppSpacing.x4,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.x4),
                    decoration: BoxDecoration(
                      color: AppColors.dangerBg,
                      border: Border.all(color: AppColors.dangerBorder),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: AppColors.dangerIcon,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.x3),
                        Expanded(
                          child: Text(
                            'This request has been rejected and cannot be resubmitted.',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.dangerText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox(height: AppSpacing.x12),
            ],
          ),
        ),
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

  String _getActionLabel(String? action) {
    return switch (action?.toLowerCase()) {
      'created' => 'Created',
      'submitted' => 'Submitted',
      'resubmitted' => 'Resubmitted',
      'approved_by_hod' => 'Approved by HOD',
      'rejected_by_hod' => 'Rejected by HOD',
      'returned_by_hod' => 'Returned by HOD',
      'approved_by_daf' => 'Approved by DAF',
      'rejected_by_daf' => 'Rejected by DAF',
      'returned_by_daf' => 'Returned by DAF',
      _ => action ?? 'Unknown action',
    };
  }

  Color _getActionColor(String? action) {
    return switch (action?.toLowerCase()) {
      'approved_by_hod' => AppColors.successIcon,
      'rejected_by_hod' => AppColors.dangerIcon,
      'returned_by_hod' => const Color(0xFF7C3AED),
      'approved_by_daf' => AppColors.successIcon,
      'rejected_by_daf' => AppColors.dangerIcon,
      'returned_by_daf' => const Color(0xFF7C3AED),
      'submitted' => AppColors.brand600,
      _ => AppColors.textSecondary,
    };
  }

  IconData _getActionIcon(String? action) {
    return switch (action?.toLowerCase()) {
      'approved' => Icons.check_circle_rounded,
      'rejected' => Icons.cancel_rounded,
      'returned' => Icons.undo_rounded,
      'submitted' => Icons.upload_rounded,
      _ => Icons.info_outline_rounded,
    };
  }

  String _historyActorName(dynamic history) {
    if (history is! Map) return 'Unknown';

    final actor = history['acted_by'] ?? history['actor'] ?? history['user'];

    if (actor is Map) {
      final first = actor['first_name']?.toString() ?? '';
      final last = actor['last_name']?.toString() ?? '';
      final fullName = '$first $last'.trim();

      if (fullName.isNotEmpty) return fullName;

      return actor['name']?.toString() ?? 'Unknown';
    }

    return history['actor_name']?.toString() ??
        history['acted_by_name']?.toString() ??
        'User #${history['acted_by_user_id'] ?? 'Unknown'}';
  }

  String _historyActorRole(dynamic history) {
    if (history is! Map) return '';

    final actor = history['acted_by'] ?? history['actor'] ?? history['user'];

    if (actor is Map) {
      return actor['role']?.toString().toUpperCase() ?? '';
    }

    return history['actor_role']?.toString().toUpperCase() ??
        history['acted_by_role']?.toString().toUpperCase() ??
        '';
  }
}
