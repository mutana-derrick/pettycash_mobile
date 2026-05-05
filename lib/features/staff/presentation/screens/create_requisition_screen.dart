import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/app_card.dart';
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
  int _step = 0;

  final _dateController = TextEditingController();
  final _payToController = TextEditingController();
  final _costCenterController = TextEditingController();

  final List<TextEditingController> _descriptionControllers = [];
  final List<TextEditingController> _quantityControllers = [];
  final List<TextEditingController> _unitPriceControllers = [];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateController.text =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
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

  List<Map<String, dynamic>> _items() {
    final items = <Map<String, dynamic>>[];

    for (int i = 0; i < _descriptionControllers.length; i++) {
      items.add({
        'description': _descriptionControllers[i].text.trim(),
        'quantity': double.tryParse(_quantityControllers[i].text.trim()) ?? 0,
        'unit_price': double.tryParse(_unitPriceControllers[i].text.trim()) ?? 0,
      });
    }

    return items;
  }

  double _total() {
    double total = 0;

    for (final item in _items()) {
      total += (item['quantity'] as double) * (item['unit_price'] as double);
    }

    return total;
  }

  bool _basicInfoValid() {
    return _dateController.text.trim().isNotEmpty &&
        _payToController.text.trim().isNotEmpty &&
        _costCenterController.text.trim().isNotEmpty;
  }

  bool _itemsValid() {
    return _items().every((item) {
      return item['description'].toString().isNotEmpty &&
          (item['quantity'] as double) > 0 &&
          (item['unit_price'] as double) >= 0;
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _stepHeader(),
          const SizedBox(height: 16),
          if (_step == 0) _basicInfoStep(),
          if (_step == 1) _itemsStep(),
          if (_step == 2) _reviewStep(),
          if (state.error != null) ...[
            const SizedBox(height: 12),
            Text(
              state.error!,
              style: const TextStyle(color: Colors.red),
            ),
          ],
          const SizedBox(height: 20),
          _actions(state.isLoading),
        ],
      ),
    );
  }

  Widget _stepHeader() {
    final labels = ['Info', 'Items', 'Review'];

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index == _step;
        final completed = index < _step;

        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: index == labels.length - 1 ? 0 : 8),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active || completed
                  ? const Color(0xFF1F2937)
                  : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: Text(
                labels[index],
                style: TextStyle(
                  color: active || completed ? Colors.white : Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _basicInfoStep() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Basic Information',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 14),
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
        ],
      ),
    );
  }

  Widget _itemsStep() {
    return Column(
      children: [
        AppCard(
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Expense Items',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _addItem,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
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
      ],
    );
  }

  Widget _reviewStep() {
    final items = _items();

    return Column(
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Review Request',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 12),
              _row('Date', _dateController.text),
              _row('Pay To', _payToController.text),
              _row('Cost Center', _costCenterController.text),
              _row('Total', '${_total().toStringAsFixed(2)} RWF'),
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
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final item in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item['description'].toString()),
                  subtitle: Text(
                    'Qty: ${item['quantity']} • Unit: ${item['unit_price']}',
                  ),
                  trailing: Text(
                    '${((item['quantity'] as double) * (item['unit_price'] as double)).toStringAsFixed(2)}',
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actions(bool isLoading) {
    return Row(
      children: [
        if (_step > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() => _step--);
                    },
              child: const Text('Back'),
            ),
          ),
        if (_step > 0) const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading ? null : _nextOrCreate,
            child: isLoading
                ? const CircularProgressIndicator()
                : Text(_step == 2 ? 'Create' : 'Next'),
          ),
        ),
      ],
    );
  }

  Future<void> _nextOrCreate() async {
    if (_step == 0) {
      if (!_basicInfoValid()) {
        _showMessage('Please fill all basic information.');
        return;
      }

      setState(() => _step = 1);
      return;
    }

    if (_step == 1) {
      if (!_itemsValid()) {
        _showMessage('Please fill all item details correctly.');
        return;
      }

      setState(() => _step = 2);
      return;
    }

    final id = await ref.read(staffRequisitionProvider.notifier).createRequisition(
          requisitionDate: _dateController.text.trim(),
          payTo: _payToController.text.trim(),
          costCenterProject: _costCenterController.text.trim(),
          items: _items(),
        );

    if (!mounted) return;

    if (id != null) {
      _showMessage('Requisition created successfully.');
      Navigator.pop(context);
    }
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}