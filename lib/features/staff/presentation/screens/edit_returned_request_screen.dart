import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pettycash_mobile/core/theme/app_colors.dart';
import 'package:pettycash_mobile/core/theme/app_spacing.dart';
import 'package:pettycash_mobile/core/theme/app_text_styles.dart';
import 'package:pettycash_mobile/shared/widgets/app_card.dart';
import 'package:pettycash_mobile/shared/widgets/app_widgets.dart';
import '../providers/staff_requisition_provider.dart';
import '../widgets/item_input_card.dart';

class EditReturnedRequestScreen extends ConsumerStatefulWidget {
  final int requisitionId;

  const EditReturnedRequestScreen({super.key, required this.requisitionId});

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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.pageBackground,
      appBar: AppBar(
        backgroundColor: AppColors.neutral0,
        elevation: 0,
        title: Text(
          'Edit Returned Request',
          style: AppTextStyles.headingMedium,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.pageTop,
          AppSpacing.pagePadding,
          AppSpacing.x12,
        ),
        children: [
          SectionCard(
            title: 'Update Items',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update the returned request items, then save and resubmit.',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x6),
                Row(
                  children: [
                    Expanded(
                      child: Text('Items', style: AppTextStyles.labelMedium),
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    SizedBox(
                      width: 120,
                      height: 44,
                      child: ElevatedButton.icon(
                        onPressed: _addItem,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.x3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          for (int i = 0; i < _descriptionControllers.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x4),
              child: ItemInputCard(
                index: i,
                descriptionController: _descriptionControllers[i],
                quantityController: _quantityControllers[i],
                unitPriceController: _unitPriceControllers[i],
                onRemove: () => _removeItem(i),
              ),
            ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.x4),
              child: Container(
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
            ),
          const SizedBox(height: AppSpacing.x8),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Cancel',
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: AppSpacing.x3),
              Expanded(
                child: PrimaryButton(
                  label: state.isLoading ? 'Saving...' : 'Save Changes',
                  isLoading: state.isLoading,
                  onPressed: state.isLoading
                      ? null
                      : () async {
                          final items = <Map<String, dynamic>>[];

                          for (
                            int i = 0;
                            i < _descriptionControllers.length;
                            i++
                          ) {
                            items.add({
                              'description': _descriptionControllers[i].text
                                  .trim(),
                              'quantity':
                                  double.tryParse(
                                    _quantityControllers[i].text.trim(),
                                  ) ??
                                  0,
                              'unit_price':
                                  double.tryParse(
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
                              SnackBar(
                                content: const Text('Returned request updated'),
                                backgroundColor: AppColors.successBg,
                              ),
                            );

                            Navigator.pop(context, true);
                          }
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x8),
        ],
      ),
    );
  }
}
