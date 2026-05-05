import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/helpers/requisition_helpers.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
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
    final ok = await ref.read(approvalProvider.notifier).performAction(
          id: widget.requisitionId,
          type: type,
          comment: comment,
        );

    if (!mounted) return;

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Action completed: $type')),
      );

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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final req = state.currentRequest;

    if (req == null) {
      return const Scaffold(
        body: Center(child: Text('No request details found')),
      );
    }

    final items = (req['items'] as List?) ?? [];
    final histories = (req['status_histories'] as List?) ?? [];
    final status = req['status']?.toString() ?? '';

    final canAct = widget.role == 'hod'
        ? status == 'pending_hod'
        : status == 'pending_daf';

    return Scaffold(
      appBar: AppBar(title: Text(req['form_number']?.toString() ?? 'Details')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          req['form_number']?.toString() ?? 'N/A',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      StatusBadge(status: status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _row('Pay To', req['pay_to']),
                  _row('Status', RequisitionHelpers.statusLabel(status)),
                  _row('Amount', '${req['total_amount']} RWF'),
                  _row('Cost Center', req['cost_center_project']),
                  _row('Date', req['requisition_date']),
                ],
              ),
            ),

            const SizedBox(height: 12),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Items',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  for (final rawItem in items)
                    Builder(
                      builder: (_) {
                        final item = Map<String, dynamic>.from(rawItem as Map);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item['description']?.toString() ?? ''),
                          subtitle: Text(
                            'Qty: ${item['quantity']} • Unit: ${item['unit_price']}',
                          ),
                          trailing: Text('${item['amount']}'),
                        );
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'History',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  for (final rawHistory in histories)
                    Builder(
                      builder: (_) {
                        final history = Map<String, dynamic>.from(rawHistory as Map);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            RequisitionHelpers.actionLabel(
                              history['action']?.toString(),
                            ),
                          ),
                          subtitle: Text(
                            '${RequisitionHelpers.statusLabel(history['from_status']?.toString())} → ${RequisitionHelpers.statusLabel(history['to_status']?.toString())}\n${history['comment'] ?? ''}',
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (canAct)
              Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: state.isLoading
                          ? null
                          : () => _showActionSheet('approve'),
                      child: const Text('Approve'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: state.isLoading
                          ? null
                          : () => _showActionSheet('return'),
                      child: const Text('Return for Modification'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: state.isLoading
                          ? null
                          : () => _showActionSheet('reject'),
                      child: const Text('Reject'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value?.toString() ?? '-')),
        ],
      ),
    );
  }
}