import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/helpers/requisition_helpers.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../providers/staff_requisition_provider.dart';

class MyRequestsScreen extends ConsumerStatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  ConsumerState<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends ConsumerState<MyRequestsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(staffRequisitionProvider.notifier).loadMyRequests();
    });
  }

  Future<void> _refresh() async {
    await ref.read(staffRequisitionProvider.notifier).loadMyRequests();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Requests')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.myRequests.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
                      SizedBox(height: 140),
                      Icon(Icons.receipt_long, size: 56),
                      SizedBox(height: 12),
                      Center(
                        child: Text(
                          'No requests yet',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(height: 6),
                      Center(
                        child: Text('Create your first requisition from the dashboard.'),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.myRequests.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final req = Map<String, dynamic>.from(
                        state.myRequests[index] as Map,
                      );

                      return AppCard(
                        onTap: () => context.push('/staff/request/${req['id']}'),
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
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                                StatusBadge(status: req['status']?.toString()),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(req['pay_to']?.toString() ?? '-'),
                            const SizedBox(height: 6),
                            Text(
                              '${RequisitionHelpers.statusLabel(req['status']?.toString())} • ${req['total_amount'] ?? 0} RWF',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}