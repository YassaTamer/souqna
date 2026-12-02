import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:go_router/go_router.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_sizes.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/core/router/app_router.dart';
import 'package:souqna/core/widgets/app_button.dart';
import 'package:souqna/features/orders/cubit/orders_cubit.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/presentation/widgets/order_card.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: BlocConsumer<OrdersCubit, OrdersState>(
            listenWhen: (_, current) => current is OrdersActionFailed,
            listener: (context, state) {
              if (state is OrdersActionFailed) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.errorMessage)));
              }
            },
            builder: (context, state) {
              if (state is OrdersLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is OrderError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.errorMessage, style: AppTextStyles.caption),
                        Gap(8),
                        AppButton(
                          label: 'Retry',
                          onPressed: () =>
                              context.read<OrdersCubit>().fetchOrders(),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (state is OrdersLoaded) {
                return Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Orders', style: AppTextStyles.h2),
                      Gap(6),
                      Text(
                        'Orders I placed and orders I received',
                        style: AppTextStyles.caption,
                      ),
                      Gap(16),
                      TabBar(
                        overlayColor: WidgetStateColor.transparent,
                        unselectedLabelColor: AppColors.muted,
                        labelColor: AppColors.primary,
                        dividerColor: AppColors.border,
                        indicatorColor: AppColors.primary,
                        tabs: [
                          Tab(text: 'Placed (${state.buyerOrders.length})'),
                          Tab(text: 'Received (${state.sellerOrders.length})'),
                        ],
                      ),
                      Gap(16),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _OrdersList(
                              orders: state.buyerOrders,
                              isIncoming: false,
                              emptyText: 'You have not placed any orders yet',
                            ),
                            _OrdersList(
                              orders: state.sellerOrders,
                              isIncoming: true,
                              emptyText: 'No one has ordered from you yet',
                            ),
                          ],
                        ),
                      ),
                      // TabBarView(children: children)
                    ],
                  ),
                );
              }

              return SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _OrdersList extends StatelessWidget {
  const _OrdersList({
    required this.orders,
    required this.isIncoming,
    required this.emptyText,
  });
  final List<OrderModel> orders;
  final bool isIncoming;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(child: Text(emptyText, style: AppTextStyles.caption));
    }
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: AppSizes.bottomNavClearance),
      separatorBuilder: (_, _) => Gap(12),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return OrderCard(
          order: orders[index],
          isIncoming: isIncoming,
          onTap: () => context.push('${AppRouter.orders}/${orders[index].id}'),
        );
      },
    );
  }
}
