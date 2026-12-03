import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/core/router/app_router.dart';
import 'package:souqna/features/orders/cubit/orders_cubit.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';
import 'package:souqna/features/products/cubit/products_cubit.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  @override
  Widget build(BuildContext context) {
    final pendingIncoming = context.select<OrdersCubit, int>((cubit) {
      final state = cubit.state;
      if (state is! OrdersLoaded) return 0;
      return state.sellerOrders
          .where((order) => order.status == OrderStatus.pending)
          .length;
    });
    return Stack(
      children: [
        Scaffold(
          extendBody: true,
          body: widget.navigationShell,
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),

                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      index: 0,
                    ),
                    _buildNavItem(
                      icon: Icons.search,
                      label: 'Search',
                      index: 1,
                    ),
                    const SizedBox(width: 56),
                    _buildNavItem(
                      icon: Icons.receipt_long_outlined,
                      label: 'Orders',
                      index: 2,
                      badge: pendingIncoming,
                    ),
                    _buildNavItem(
                      icon: Icons.person_outline,
                      label: 'Profile',
                      index: 3,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 0,
          right: 0,

          child: Center(
            child: GestureDetector(
              onTap: () async {
                final productsCubit = context.read<ProductsCubit>();
                final saved = await context.push(AppRouter.addEditProduct);
                if (saved != true || !context.mounted) return;
                productsCubit.fetchProducts();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Product saved successfully')),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                width: 56,
                height: 56,
                child: Icon(Icons.add),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    int badge = 0,
  }) {
    final bool isSelected = widget.navigationShell.currentIndex == index;
    return GestureDetector(
      onTap: () {
        widget.navigationShell.goBranch(
          index,
          initialLocation: index == widget.navigationShell.currentIndex,
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: isSelected ? 1.2 : 1.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            child: Badge(
              isLabelVisible: badge > 0,
              label: Text('$badge'),
              backgroundColor: AppColors.error,
              child: Icon(
                icon,
                color: isSelected ? AppColors.primary : AppColors.muted,
              ),
            ),
          ),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: isSelected ? AppColors.primary : AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
