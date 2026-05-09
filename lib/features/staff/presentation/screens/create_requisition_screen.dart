import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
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
        'unit_price':
            double.tryParse(_unitPriceControllers[i].text.trim()) ?? 0,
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
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text('Create Requisition', style: AppTextStyles.headingMedium),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.pageTop,
          AppSpacing.pagePadding,
          AppSpacing.x12,
        ),
        children: [
          _stepHeader(),
          const SizedBox(height: AppSpacing.x4),
          if (_step == 0) _basicInfoStep(),
          if (_step == 1) _itemsStep(),
          if (_step == 2) _reviewStep(),
          if (state.error != null) ...[
            const SizedBox(height: AppSpacing.x3),
            Container(
              padding: const EdgeInsets.all(AppSpacing.x3),
              decoration: BoxDecoration(
                color: AppColors.dangerBg,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.dangerBorder),
              ),
              child: Text(
                state.error!,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.dangerText,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.x8),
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
            margin: EdgeInsets.only(
              right: index == labels.length - 1 ? 0 : AppSpacing.x2,
            ),
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
            decoration: BoxDecoration(
              color: active || completed
                  ? AppColors.brand500
                  : AppColors.neutral200,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Center(
              child: Text(
                labels[index],
                style: AppTextStyles.labelSmall.copyWith(
                  color: active || completed
                      ? AppColors.neutral0
                      : AppColors.neutral600,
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
    return SectionCard(
      title: 'Basic Information',
      child: Column(
        children: [
          AppTextField(controller: _dateController, label: 'Requisition Date'),
          const SizedBox(height: AppSpacing.x3),
          AppTextField(controller: _payToController, label: 'Pay To'),
          const SizedBox(height: AppSpacing.x3),
          AppTextField(
            controller: _costCenterController,
            label: 'Cost Center / Project',
          ),
        ],
      ),
    );
  }

  Widget _itemsStep() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.x3),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.divider),
            borderRadius: BorderRadius.circular(AppRadius.md),
            color: AppColors.neutral0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text('Expense Items', style: AppTextStyles.headingSmall),
              ),
              const SizedBox(width: AppSpacing.x2),
              SizedBox(
                width: 120,
                height: 44,
                child: ElevatedButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        for (int i = 0; i < _descriptionControllers.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
            child: ItemInputCard(
              index: i,
              descriptionController: _descriptionControllers[i],
              quantityController: _quantityControllers[i],
              unitPriceController: _unitPriceControllers[i],
              onRemove: () => _removeItem(i),
            ),
          ),
      ],
    );
  }

  Widget _reviewStep() {
    final items = _items();

    return Column(
      children: [
        SectionCard(
          title: 'Review Request',
          child: Column(
            children: [
              InfoRow(label: 'Date', value: _dateController.text),
              InfoRow(label: 'Pay To', value: _payToController.text),
              InfoRow(label: 'Cost Center', value: _costCenterController.text),
              const SizedBox(height: AppSpacing.x2),
              Container(
                padding: const EdgeInsets.all(AppSpacing.x3),
                decoration: BoxDecoration(
                  color: AppColors.brand100,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Amount:',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'RWF ${_total().toStringAsFixed(2)}',
                      style: AppTextStyles.headingSmall.copyWith(
                        color: AppColors.brand700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.x3),
        SectionCard(
          title: 'Items',
          child: Column(
            children: [
              if (items.isEmpty)
                Text(
                  'No items added',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.neutral500,
                  ),
                )
              else
                ...items.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  return Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['description'].toString(),
                                  style: AppTextStyles.bodyMedium,
                                ),
                                Text(
                                  'Qty: ${item['quantity']} • Unit: RWF ${item['unit_price']}',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.neutral500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            'RWF ${((item['quantity'] as double) * (item['unit_price'] as double)).toStringAsFixed(2)}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      if (index < items.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.x2,
                          ),
                          child: Divider(height: 1),
                        ),
                    ],
                  );
                }).toList(),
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
            child: SecondaryButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() => _step--);
                    },
              label: 'Back',
            ),
          ),
        if (_step > 0) const SizedBox(width: AppSpacing.x3),
        Expanded(
          child: PrimaryButton(
            onPressed: isLoading ? null : _nextOrCreate,
            isLoading: isLoading,
            label: _step == 2 ? 'Create' : 'Next',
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

    final id = await ref
        .read(staffRequisitionProvider.notifier)
        .createRequisition(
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
