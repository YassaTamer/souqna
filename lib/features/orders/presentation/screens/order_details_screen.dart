import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:intl/intl.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_sizes.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/core/widgets/app_back_app_bar.dart';
import 'package:souqna/features/orders/cubit/orders_cubit.dart';
import 'package:souqna/features/orders/data/models/order_item_model.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/presentation/widgets/order_actions.dart';
import 'package:souqna/features/orders/presentation/widgets/order_timeline.dart';

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final String orderId;
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrdersCubit, OrdersState>(
      builder: (context, state) {
        if (state is! OrdersLoaded) {
          return Center(child: CircularProgressIndicator());
        }
        final order = state.orders.where((o) => o.id == orderId).firstOrNull;
        if (order == null) {
          return Center(child: Text('Order not found'));
        }
        final isBuyer = order.buyerId == state.userId;
        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBackAppBar(
            title: 'Order #${order.orderLabel}',
            subtitle: isBuyer ? 'order you placed' : 'order you received',
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                24,
                24,
                24,
                AppSizes.bottomNavClearance,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CardBox(child: OrderTimeline(order: order)),
                  Gap(16),
                  _ItemsCard(order: order),
                  Gap(16),
                  _ContactCard(order: order, isBuyer: isBuyer),
                  OrderActions(order: order, isBuyer: isBuyer),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.order, required this.isBuyer});
  final OrderModel order;
  final bool isBuyer;
  @override
  Widget build(BuildContext context) {
    final name = (isBuyer ? order.sellerName : order.buyerName)?.trim();
    final phone = (isBuyer ? order.sellerPhone : order.buyerPhone)?.trim();
    return _CardBox(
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
              Icons.chat_bubble_outline,
              color: AppColors.primary,
              size: 20,
            ),
          ),
          Gap(8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBuyer ? 'Seller contact' : 'Buyer contact',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Gap(4),
              Text(
                '${name == null || name.isEmpty ? 'Unknown' : name} • ${phone == null || phone.isEmpty ? 'Unknown' : phone}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.order});
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,##0');
    return _CardBox(
      child: Column(
        children: [
          for (final item in order.items) ...[_ItemRow(item: item), Gap(8)],

          const Divider(color: AppColors.border),
          Gap(8),

          Row(
            children: [
              Text(
                'Total',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Gap(2),
              Text(
                ' ${money.format(order.total)} EGP',
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardBox extends StatelessWidget {
  const _CardBox({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.item});
  final OrderItemModel item;

  @override
  Widget build(BuildContext context) {
    final image = item.image;

    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 48,
            height: 48,
            child: image == null
                ? ColoredBox(
                    color: AppColors.background,
                    child: Icon(Icons.image_not_supported_outlined),
                  )
                : CachedNetworkImage(
                    imageUrl: image,
                    fit: BoxFit.cover,
                    memCacheWidth: 150,
                    errorWidget: (context, url, error) =>
                        Icon(Icons.image_not_supported_outlined),
                  ),
          ),
        ),
        Gap(8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
              Gap(8),
              Text(
                'EGP ${NumberFormat('#,##0').format(item.price)} × ${item.quantity}',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
