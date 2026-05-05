import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/helpers/requisition_helpers.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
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

    if (state.isLoading && state.currentRequisition == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final req = state.currentRequisition;
    if (req == null) {
      return const Scaffold(
        body: Center(child: Text('No requisition data found')),
      );
    }

    final items = (req['items'] as List?) ?? [];
    final histories = (req['status_histories'] as List?) ?? [];
    final status = req['status']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(req['form_number']?.toString() ?? 'Details')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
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
                  _row('Cost Center', req['cost_center_project']),
                  _row('Amount', '${req['total_amount']} RWF'),
                  _row('Status', RequisitionHelpers.statusLabel(status)),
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
                    'Workflow History',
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

            if (status == 'returned_for_modification')
              OutlinedButton(
                onPressed: () async {
                  final updated = await context.push<bool>(
                    '/staff/request/${widget.requisitionId}/edit',
                  );

                  if (updated == true) {
                    await _refresh();
                  }
                },
                child: const Text('Edit Returned Request'),
              ),

            if (status == 'pending_hod' || status == 'returned_for_modification')
              ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final ok = await ref
                            .read(staffRequisitionProvider.notifier)
                            .submit(widget.requisitionId);

                        if (!mounted) return;

                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Requisition submitted')),
                          );
                          await _refresh();
                        }
                      },
                child: state.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Submit / Resubmit'),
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