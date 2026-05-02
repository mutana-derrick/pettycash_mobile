import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/approval_provider.dart';

class ApprovalListScreen extends ConsumerStatefulWidget {
  final String role;

  const ApprovalListScreen({super.key, required this.role});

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
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('No pending requests found')),
                ],
              )
            : ListView.builder(
                itemCount: state.requests.length,
                itemBuilder: (context, index) {
                  final req = Map<String, dynamic>.from(
                    state.requests[index] as Map,
                  );

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: ListTile(
                      title: Text(req['form_number']?.toString() ?? 'N/A'),
                      subtitle: Text(
                        '${req['pay_to'] ?? ''}\nStatus: ${req['status'] ?? ''}',
                      ),
                      isThreeLine: true,
                      trailing: Text(req['total_amount']?.toString() ?? '0'),
                      onTap: () async {
                        final changed = await context.push<bool>(
                          '/${widget.role}/request/${req['id']}',
                          extra: widget.role,
                        );

                        if (changed == true) {
                          await _load();
                        }
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
