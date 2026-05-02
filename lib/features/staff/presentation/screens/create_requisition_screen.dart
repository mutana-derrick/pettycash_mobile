import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/staff_requisition_provider.dart';
import '../widgets/item_input_card.dart';

class CreateRequisitionScreen extends ConsumerStatefulWidget {
  const CreateRequisitionScreen({super.key});

  @override
  ConsumerState<CreateRequisitionScreen> createState() =>
      _CreateRequisitionScreenState();
}

class _CreateRequisitionScreenState
    extends ConsumerState<CreateRequisitionScreen> {
  final _dateController = TextEditingController(text: '2026-04-23');
  final _payToController = TextEditingController();
  final _costCenterController = TextEditingController();

  final List<TextEditingController> _descriptionControllers = [];
  final List<TextEditingController> _quantityControllers = [];
  final List<TextEditingController> _unitPriceControllers = [];

  @override
  void initState() {
    super.initState();
    _addItem();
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
    _dateController.dispose();
    _payToController.dispose();
    _costCenterController.dispose();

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

    return Scaffold(
      appBar: AppBar(title: const Text('Create Requisition')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _dateController,
              decoration: const InputDecoration(
                labelText: 'Requisition Date',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _payToController,
              decoration: const InputDecoration(
                labelText: 'Pay To',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _costCenterController,
              decoration: const InputDecoration(
                labelText: 'Cost Center / Project',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 12),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  state.error!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: state.isLoading
                    ? null
                    : () async {
                        final items = <Map<String, dynamic>>[];

                        for (int i = 0; i < _descriptionControllers.length; i++) {
                          items.add({
                            'description': _descriptionControllers[i].text.trim(),
                            'quantity': double.tryParse(_quantityControllers[i].text.trim()) ?? 0,
                            'unit_price': double.tryParse(_unitPriceControllers[i].text.trim()) ?? 0,
                          });
                        }

                        final id = await ref
                            .read(staffRequisitionProvider.notifier)
                            .createRequisition(
                              requisitionDate: _dateController.text.trim(),
                              payTo: _payToController.text.trim(),
                              costCenterProject: _costCenterController.text.trim(),
                              items: items,
                            );

                        if (!mounted) return;

                        if (id != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Requisition created successfully')),
                          );
                        }
                      },
                child: state.isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Create Requisition'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}