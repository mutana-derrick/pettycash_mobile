import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Requests')),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: state.myRequests.length,
              itemBuilder: (context, index) {
                final req = state.myRequests[index] as Map<String, dynamic>;
                return ListTile(
                  title: Text(req['form_number']?.toString() ?? 'N/A'),
                  subtitle: Text(
                    '${req['pay_to'] ?? ''} • ${req['status'] ?? ''}',
                  ),
                  trailing: Text(req['total_amount']?.toString() ?? '0'),
                  onTap: () => context.push('/staff/request/${req['id']}'),
                );
              },
            ),
    );
  }
}