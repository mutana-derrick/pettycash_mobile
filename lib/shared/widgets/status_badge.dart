import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../helpers/requisition_helpers.dart';

class StatusBadge extends StatelessWidget {
  final String? status;

  const StatusBadge({
    super.key,
    required this.status,
  });

  Color get _color {
    switch (status) {
      case 'approved':
        return AppColors.success;
      case 'rejected':
        return AppColors.danger;
      case 'returned_for_modification':
        return AppColors.warning;
      case 'pending_daf':
        return AppColors.info;
      case 'pending_hod':
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        RequisitionHelpers.statusLabel(status),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}