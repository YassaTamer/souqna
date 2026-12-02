import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/widgets/app_button.dart';
import 'package:souqna/features/orders/cubit/orders_cubit.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';

class OrderActions extends StatefulWidget {
  const OrderActions({super.key, required this.order, required this.isBuyer});
  final OrderModel order;
  final bool isBuyer;

  @override
  State<OrderActions> createState() => _OrderActionsState();
}

class _OrderActionsState extends State<OrderActions> {
  bool _busy = false;

  Future<void> _run(OrderStatus status, {String? confirmMessage}) async {
    if (_busy) return;
    if (confirmMessage != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(confirmMessage),
          title: Text('Are You Sure'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Yes',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() {
      _busy = true;
    });
    await context.read<OrdersCubit>().updateStatus(widget.order.id, status);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.order.status;
    final List<Widget> buttons = [];
    if (widget.isBuyer) {
      if (status == OrderStatus.pending) {
        buttons.add(
          AppButton(
            label: 'Cancel Request',
            onPressed: () => _run(
              OrderStatus.cancelled,
              confirmMessage: 'Cancel this order request?',
            ),
          ),
        );
      }
    } else {
      if (status == OrderStatus.pending) {
        buttons.addAll([
          AppButton(
            label: 'Accept & start preparing',
            isLoading: _busy,
            onPressed: () => _run(OrderStatus.preparing),
          ),
          AppButton(
            label: 'Decline',
            type: AppButtonType.outlineDanger,
            isLoading: _busy,
            onPressed: () => _run(
              OrderStatus.cancelled,
              confirmMessage: 'Decline this order?',
            ),
          ),
        ]);
      } else if (status == OrderStatus.preparing) {
        buttons.addAll([
          AppButton(
            label: 'Mark as delivered',
            isLoading: _busy,
            onPressed: () => _run(OrderStatus.delivered),
          ),
          AppButton(
            label: 'Cancel order',
            type: AppButtonType.outlineDanger,
            isLoading: _busy,
            onPressed: () => _run(
              OrderStatus.cancelled,
              confirmMessage: 'Cancel this order?',
            ),
          ),
        ]);
      }
    }
    if (buttons.isEmpty) return SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        children: [
          for (int i = 0; i < buttons.length; i++) ...[
            if (i > 0) Gap(8),
            buttons[i],
          ],
        ],
      ),
    );
  }
}
