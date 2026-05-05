import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../providers/approval_provider.dart';

class ApprovalListScreen extends ConsumerStatefulWidget {
  final String role;

  const ApprovalListScreen({
    super.key,
    required this.role,
  });

  @override
  ConsumerState<ApprovalListScreen> createState() => _ApprovalListScreenState();
}

class _ApprovalListScreenState extends ConsumerState<ApprovalListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final notifier = ref.read(approvalProvider.notifier);

    if (widget.role == 'hod') {
      await notifier.loadHodRequests();
    } else {
      await notifier.loadDafRequests();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(approvalProvider);
    final title = widget.role == 'hod' ? 'HOD Approvals' : 'DAF Approvals';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: state.isLoading
            ? const Center(child: CircularProgressIndicator())
            : state.requests.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(16),
                    children: const [
                      SizedBox(height: 140),
                      Icon(Icons.fact_check_outlined, size: 56),
                      SizedBox(height: 12),
                      Center(
                        child: Text(
                          'No pending requests',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(height: 6),
                      Center(child: Text('There is nothing to approve now.')),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: state.requests.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final req = Map<String, dynamic>.from(
                        state.requests[index] as Map,
                      );

                      return AppCard(
                        onTap: () async {
                          final changed = await context.push<bool>(
                            '/${widget.role}/request/${req['id']}',
                            extra: widget.role,
                          );

                          if (changed == true) {
                            await _load();
                          }
                        },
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
                              '${req['total_amount'] ?? 0} RWF',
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