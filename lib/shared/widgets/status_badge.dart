import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';

// ─────────────────────────────────────────────────────────
// STATUS MODEL
// ─────────────────────────────────────────────────────────

enum RequisitionStatus {
  pendingHod,
  pendingDaf,
  returnedForModification,
  approved,
  rejected,
}

extension RequisitionStatusX on RequisitionStatus {
  String get label {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return 'Pending HOD';
      case RequisitionStatus.pendingDaf:
        return 'Pending DAF';
      case RequisitionStatus.returnedForModification:
        return 'Returned';
      case RequisitionStatus.approved:
        return 'Approved';
      case RequisitionStatus.rejected:
        return 'Rejected';
    }
  }

  Color get backgroundColor {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return AppColors.warningBg;
      case RequisitionStatus.pendingDaf:
        return AppColors.infoBg;
      case RequisitionStatus.returnedForModification:
        return const Color(0xFFF5F0FF); // soft purple
      case RequisitionStatus.approved:
        return AppColors.successBg;
      case RequisitionStatus.rejected:
        return AppColors.dangerBg;
    }
  }

  Color get borderColor {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return AppColors.warningBorder;
      case RequisitionStatus.pendingDaf:
        return AppColors.infoBorder;
      case RequisitionStatus.returnedForModification:
        return const Color(0xFFD8C8FF);
      case RequisitionStatus.approved:
        return AppColors.successBorder;
      case RequisitionStatus.rejected:
        return AppColors.dangerBorder;
    }
  }

  Color get textColor {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return AppColors.warningText;
      case RequisitionStatus.pendingDaf:
        return AppColors.infoText;
      case RequisitionStatus.returnedForModification:
        return const Color(0xFF5B21B6);
      case RequisitionStatus.approved:
        return AppColors.successText;
      case RequisitionStatus.rejected:
        return AppColors.dangerText;
    }
  }

  Color get dotColor {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return AppColors.warningIcon;
      case RequisitionStatus.pendingDaf:
        return AppColors.infoIcon;
      case RequisitionStatus.returnedForModification:
        return const Color(0xFF7C3AED);
      case RequisitionStatus.approved:
        return AppColors.successIcon;
      case RequisitionStatus.rejected:
        return AppColors.dangerIcon;
    }
  }

  IconData get icon {
    switch (this) {
      case RequisitionStatus.pendingHod:
        return Icons.schedule_rounded;
      case RequisitionStatus.pendingDaf:
        return Icons.pending_actions_rounded;
      case RequisitionStatus.returnedForModification:
        return Icons.undo_rounded;
      case RequisitionStatus.approved:
        return Icons.check_circle_rounded;
      case RequisitionStatus.rejected:
        return Icons.cancel_rounded;
    }
  }

  /// Parse from API string
  static RequisitionStatus fromString(String value) {
    switch (value.toLowerCase().replaceAll(' ', '_')) {
      case 'pending_hod':
      case 'pending_hod_approval':
        return RequisitionStatus.pendingHod;
      case 'pending_daf':
      case 'pending_daf_approval':
        return RequisitionStatus.pendingDaf;
      case 'returned':
      case 'returned_for_modification':
        return RequisitionStatus.returnedForModification;
      case 'approved':
        return RequisitionStatus.approved;
      case 'rejected':
        return RequisitionStatus.rejected;
      default:
        return RequisitionStatus.pendingHod;
    }
  }
}

// ─────────────────────────────────────────────────────────
// STATUS BADGE — Pill chip
// ─────────────────────────────────────────────────────────

enum StatusBadgeSize { sm, md, lg }

class StatusBadge extends StatelessWidget {
  final RequisitionStatus status;
  final StatusBadgeSize size;
  final bool showIcon;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.status,
    this.size = StatusBadgeSize.md,
    this.showIcon = false,
    this.showDot = true,
  });

  double get _fontSize {
    switch (size) {
      case StatusBadgeSize.sm: return 11;
      case StatusBadgeSize.md: return 12;
      case StatusBadgeSize.lg: return 13;
    }
  }

  EdgeInsets get _padding {
    switch (size) {
      case StatusBadgeSize.sm:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 3);
      case StatusBadgeSize.md:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 4);
      case StatusBadgeSize.lg:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
    }
  }

  double get _dotSize {
    switch (size) {
      case StatusBadgeSize.sm: return 5;
      case StatusBadgeSize.md: return 6;
      case StatusBadgeSize.lg: return 7;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: _padding,
      decoration: BoxDecoration(
        color: status.backgroundColor,
        border: Border.all(color: status.borderColor, width: 1),
        borderRadius: AppRadius.badgeBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: _dotSize,
              height: _dotSize,
              decoration: BoxDecoration(
                color: status.dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5),
          ],
          if (showIcon) ...[
            Icon(status.icon, size: _fontSize + 2, color: status.textColor),
            const SizedBox(width: 4),
          ],
          Text(
            status.label,
            style: AppTextStyles.overline.copyWith(
              fontSize: _fontSize,
              color: status.textColor,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// APPROVAL STAGE TRACKER
// Shows the 3-step workflow: HOD → DAF → Done
// ─────────────────────────────────────────────────────────

class ApprovalStageTracker extends StatelessWidget {
  final RequisitionStatus status;

  const ApprovalStageTracker({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final stages = _buildStages();

    return Row(
      children: [
        for (int i = 0; i < stages.length; i++) ...[
          _StageNode(
            label: stages[i].label,
            state: stages[i].state,
          ),
          if (i < stages.length - 1)
            _StageLine(active: stages[i].state == _StageState.done),
        ],
      ],
    );
  }

  List<_StageData> _buildStages() {
    switch (status) {
      case RequisitionStatus.pendingHod:
        return [
          _StageData('HOD', _StageState.active),
          _StageData('DAF', _StageState.upcoming),
          _StageData('Done', _StageState.upcoming),
        ];
      case RequisitionStatus.pendingDaf:
        return [
          _StageData('HOD', _StageState.done),
          _StageData('DAF', _StageState.active),
          _StageData('Done', _StageState.upcoming),
        ];
      case RequisitionStatus.approved:
        return [
          _StageData('HOD', _StageState.done),
          _StageData('DAF', _StageState.done),
          _StageData('Done', _StageState.done),
        ];
      case RequisitionStatus.rejected:
        return [
          _StageData('HOD', _StageState.done),
          _StageData('DAF', _StageState.error),
          _StageData('Done', _StageState.upcoming),
        ];
      case RequisitionStatus.returnedForModification:
        return [
          _StageData('HOD', _StageState.warn),
          _StageData('DAF', _StageState.upcoming),
          _StageData('Done', _StageState.upcoming),
        ];
    }
  }
}

enum _StageState { upcoming, active, done, error, warn }

class _StageData {
  final String label;
  final _StageState state;
  _StageData(this.label, this.state);
}

class _StageNode extends StatelessWidget {
  final String label;
  final _StageState state;

  const _StageNode({required this.label, required this.state});

  Color get _circleColor {
    switch (state) {
      case _StageState.upcoming: return AppColors.neutral200;
      case _StageState.active:   return AppColors.brand500;
      case _StageState.done:     return AppColors.successIcon;
      case _StageState.error:    return AppColors.dangerIcon;
      case _StageState.warn:     return AppColors.warningIcon;
    }
  }

  Color get _labelColor {
    switch (state) {
      case _StageState.upcoming: return AppColors.textTertiary;
      case _StageState.active:   return AppColors.brand700;
      case _StageState.done:     return AppColors.successText;
      case _StageState.error:    return AppColors.dangerText;
      case _StageState.warn:     return AppColors.warningText;
    }
  }

  Widget get _icon {
    switch (state) {
      case _StageState.done:
        return const Icon(Icons.check_rounded, size: 12, color: Colors.white);
      case _StageState.error:
        return const Icon(Icons.close_rounded, size: 12, color: Colors.white);
      case _StageState.warn:
        return const Icon(Icons.undo_rounded, size: 10, color: Colors.white);
      default:
        return Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: state == _StageState.active
                ? AppColors.neutral800
                : AppColors.neutral400,
            shape: BoxShape.circle,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: _circleColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: _icon),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: _labelColor,
            fontWeight: state == _StageState.active
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

class _StageLine extends StatelessWidget {
  final bool active;
  const _StageLine({required this.active});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.only(bottom: 16),
        color: active ? AppColors.successIcon : AppColors.neutral200,
      ),
    );
  }
}