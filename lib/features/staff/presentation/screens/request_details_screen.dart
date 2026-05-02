import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/staff_requisition_provider.dart';
import 'package:go_router/go_router.dart';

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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

    if (state.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final req = state.currentRequisition;
    if (req == null) {
      return const Scaffold(
        body: Center(child: Text('No requisition data found')),
      );
    }

    final items = (req['items'] as List?) ?? [];
    final status = req['status']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(title: Text(req['form_number']?.toString() ?? 'Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text(req['pay_to']?.toString() ?? ''),
                subtitle: Text('Status: $status'),
                trailing: Text(req['total_amount']?.toString() ?? '0'),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Items',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final item in items)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(item['description']?.toString() ?? ''),
                        subtitle: Text(
                          'Qty: ${item['quantity']} • Unit: ${item['unit_price']}',
                        ),
                        trailing: Text(item['amount']?.toString() ?? ''),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (status == 'returned_for_modification')
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    final updated = await context.push<bool>(
                      '/staff/request/${widget.requisitionId}/edit',
                    );

                    if (updated == true) {
                      await ref
                          .read(staffRequisitionProvider.notifier)
                          .loadDetails(widget.requisitionId);
                    }
                  },
                  child: const Text('Edit Returned Request'),
                ),
              ),
            if (status == 'pending_hod' ||
                status == 'returned_for_modification')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: state.isLoading
                      ? null
                      : () async {
                          final ok = await ref
                              .read(staffRequisitionProvider.notifier)
                              .submit(widget.requisitionId);

                          if (!mounted) return;

                          if (ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Requisition submitted'),
                              ),
                            );

                            await ref
                                .read(staffRequisitionProvider.notifier)
                                .loadDetails(widget.requisitionId);
                          }
                        },
                  child: state.isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Submit / Resubmit'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
