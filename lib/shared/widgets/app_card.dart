import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';

// ─────────────────────────────────────────────────────────
// APP CARD — base surface card
// ─────────────────────────────────────────────────────────

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool hasBorder;
  final bool hasShadow;
  final double? borderRadius;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.hasBorder = true,
    this.hasShadow = true,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadius.card;

    return Material(
      color: backgroundColor ?? AppColors.surfaceCard,
      borderRadius: BorderRadius.circular(radius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        splashColor: AppColors.brand100,
        highlightColor: AppColors.brand100.withOpacity(0.5),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: hasBorder
                ? Border.all(color: AppColors.divider, width: 1)
                : null,
            boxShadow: hasShadow ? AppShadows.card : null,
          ),
          padding: padding ?? const EdgeInsets.all(AppSpacing.cardPadding),
          child: child,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// REQUISITION CARD — for My Requests list
// ─────────────────────────────────────────────────────────

class RequisitionListCard extends StatelessWidget {
  final String requisitionId;
  final String title;
  final String amount;
  final String currency;
  final String date;
  final Widget statusBadge;
  final VoidCallback? onTap;

  const RequisitionListCard({
    super.key,
    required this.requisitionId,
    required this.title,
    required this.amount,
    required this.currency,
    required this.date,
    required this.statusBadge,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: ID + status
          Row(
            children: [
              Text(
                requisitionId,
                style: AppTextStyles.overline.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              const Spacer(),
              statusBadge,
            ],
          ),
          const SizedBox(height: AppSpacing.x2),

          // Title
          Text(
            title,
            style: AppTextStyles.headingSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.x3),

          // Bottom row: amount + date
          Row(
            children: [
              Text(
                '$currency $amount',
                style: AppTextStyles.amountSmall,
              ),
              const Spacer(),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 12,
                    color: AppColors.iconSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    date,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// DASHBOARD STAT CARD
// ─────────────────────────────────────────────────────────

class DashboardStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final VoidCallback? onTap;

  const DashboardStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.iconColor = AppColors.brand700,
    this.iconBg = AppColors.brand200,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.cardPaddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.x3),
          Text(
            value,
            style: AppTextStyles.headingXL.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: AppSpacing.x1),
          Text(label, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// INFO ROW — label + value row used in detail screens
// ─────────────────────────────────────────────────────────

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? trailing;
  final bool isLast;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.x3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  label,
                  style: AppTextStyles.labelSmall,
                ),
              ),
              Expanded(
                child: trailing ??
                    Text(
                      value,
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.end,
                    ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, color: AppColors.divider),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────
// SECTION CARD — labeled card section
// ─────────────────────────────────────────────────────────

class SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final Widget? action;
  final EdgeInsetsGeometry? padding;

  const SectionCard({
    super.key,
    this.title,
    required this.child,
    this.action,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.cardPaddingLarge,
                AppSpacing.cardPaddingLarge,
                AppSpacing.cardPaddingLarge,
                AppSpacing.x3,
              ),
              child: Row(
                children: [
                  Text(title!, style: AppTextStyles.headingSmall),
                  if (action != null) ...[
                    const Spacer(),
                    action!,
                  ],
                ],
              ),
            ),
          if (title != null) const Divider(height: 1, color: AppColors.divider),
          Padding(
            padding: padding ??
                const EdgeInsets.all(AppSpacing.cardPaddingLarge),
            child: child,
          ),
        ],
      ),
    );
  }
}