import 'package:flutter/material.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/presentation/widgets/order_status_chip.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.isIncoming,
    this.onTap,
  });
  final OrderModel order;
  final bool isIncoming;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final otherName = (isIncoming ? order.buyerName : order.sellerName)?.trim();
    final firstTitle = order.items.isEmpty ? 'Order' : order.items.first.title;
    final extra = order.items.length > 1 ? ' +${order.items.length - 1}' : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
              ),
            ),
            Gap(12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$firstTitle$extra',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Gap(4),
                  Text(
                    '#${order.orderLabel} • ${(otherName == null || otherName.isEmpty) ? 'Unknown' : otherName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            Gap(16),
            OrderStatusChip(status: order.status),
          ],
        ),
      ),
    );
  }
}
