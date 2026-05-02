import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/staff_requisition_provider.dart';
import '../widgets/item_input_card.dart';

class EditReturnedRequestScreen extends ConsumerStatefulWidget {
  final int requisitionId;

  const EditReturnedRequestScreen({
    super.key,
    required this.requisitionId,
  });

  @override
  ConsumerState<EditReturnedRequestScreen> createState() =>
      _EditReturnedRequestScreenState();
}

class _EditReturnedRequestScreenState
    extends ConsumerState<EditReturnedRequestScreen> {
  final List<TextEditingController> _descriptionControllers = [];
  final List<TextEditingController> _quantityControllers = [];
  final List<TextEditingController> _unitPriceControllers = [];

  bool _initialized = false;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await ref
          .read(staffRequisitionProvider.notifier)
          .loadDetails(widget.requisitionId);
      _populateFields();
    });
  }

  void _populateFields() {
    if (_initialized) return;

    final req = ref.read(staffRequisitionProvider).currentRequisition;
    final items = (req?['items'] as List?) ?? [];

    for (final rawItem in items) {
      final item = Map<String, dynamic>.from(rawItem as Map);

      _descriptionControllers.add(
        TextEditingController(text: item['description']?.toString() ?? ''),
      );
      _quantityControllers.add(
        TextEditingController(text: item['quantity']?.toString() ?? ''),
      );
      _unitPriceControllers.add(
        TextEditingController(text: item['unit_price']?.toString() ?? ''),
      );
    }

    if (_descriptionControllers.isEmpty) {
      _addItem();
    }

    setState(() {
      _initialized = true;
    });
  }

  void _addItem() {
    setState(() {
      _descriptionControllers.add(TextEditingController());
      _quantityControllers.add(TextEditingController());
      _unitPriceControllers.add(TextEditingController());
    });
  }

  void _removeItem(int index) {
    if (_descriptionControllers.length == 1) return;

    setState(() {
      _descriptionControllers[index].dispose();
      _quantityControllers[index].dispose();
      _unitPriceControllers[index].dispose();

      _descriptionControllers.removeAt(index);
      _quantityControllers.removeAt(index);
      _unitPriceControllers.removeAt(index);
    });
  }

  @override
  void dispose() {
    for (final c in _descriptionControllers) {
      c.dispose();
    }
    for (final c in _quantityControllers) {
      c.dispose();
    }
    for (final c in _unitPriceControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(staffRequisitionProvider);

    if (state.isLoading && !_initialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Returned Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Card(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Update the returned request items, then save and resubmit.',
                ),
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                const Text(
                  'Items',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: _addItem,
                  child: const Text('Add Item'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            for (int i = 0; i < _descriptionControllers.length; i++)
              ItemInputCard(
                index: i,
                descriptionController: _descriptionControllers[i],
                quantityController: _quantityControllers[i],
                unitPriceController: _unitPriceControllers[i],
                onRemove: () => _removeItem(i),
              ),

            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final items = <Map<String, dynamic>>[];

                        for (int i = 0; i < _descriptionControllers.length; i++) {
                          items.add({
                            'description':
                                _descriptionControllers[i].text.trim(),
                            'quantity': double.tryParse(
                                  _quantityControllers[i].text.trim(),
                                ) ??
                                0,
                            'unit_price': double.tryParse(
                                  _unitPriceControllers[i].text.trim(),
                                ) ??
                                0,
                          });
                        }

                        final ok = await ref
                            .read(staffRequisitionProvider.notifier)
                            .updateReturned(
                              id: widget.requisitionId,
                              items: items,
                            );

                        if (!mounted) return;

                        if (ok) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Returned request updated'),
                            ),
                          );

                          Navigator.pop(context, true);
                        }
                      },
                child: state.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}