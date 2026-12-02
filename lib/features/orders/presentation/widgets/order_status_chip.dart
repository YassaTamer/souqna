import 'package:flutter/material.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';

class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip({super.key, required this.status});
  final OrderStatus status;
  @override
  Widget build(BuildContext context) {
    final (label, color, textColor) = switch (status) {
      OrderStatus.pending => (
        'Pending',
        AppColors.accent,
        const Color(0xFF8A6414),
      ),
      OrderStatus.preparing => (
        'Preparing',
        AppColors.primary,
        AppColors.primary,
      ),
      OrderStatus.delivered => (
        'Delivered',
        AppColors.success,
        AppColors.success,
      ),
      OrderStatus.cancelled => ('Cancelled', AppColors.error, AppColors.error),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),

      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
