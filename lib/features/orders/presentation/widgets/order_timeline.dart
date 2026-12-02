import 'package:flutter/material.dart';
import 'package:flutter_gap/flutter_gap.dart';
import 'package:intl/intl.dart';
import 'package:souqna/core/constants/app_colors.dart';
import 'package:souqna/core/constants/app_text_styles.dart';
import 'package:souqna/features/orders/data/models/order_model.dart';
import 'package:souqna/features/orders/data/models/order_status.dart';

enum _StepState { done, current, upcoming, cancelled }

class _Step {
  const _Step(this.title, this.time, this.state);

  final String title;
  final String? time;
  final _StepState state;
}

class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.order});
  final OrderModel order;
  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM, h:mm a');
    final List<_Step> steps;
    if (order.status == OrderStatus.cancelled) {
      steps = [
        _Step('Requested', fmt.format(order.createdAt), _StepState.done),
        _Step('Cancelled', fmt.format(order.updatedAt), _StepState.cancelled),
      ];
    } else {
      const labels = ['Pending', 'Preparing', 'Delivered'];

      final current = order.status.index;
      steps = List.generate(labels.length, (i) {
        final state = i < current
            ? _StepState.done
            : i == current
            ? _StepState.current
            : _StepState.upcoming;
        final time = i == 0
            ? fmt.format(order.createdAt)
            : (i == current ? fmt.format(order.updatedAt) : null);
        return _Step(labels[i], time, state);
      });
    }
    return Column(
      //crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < steps.length; i++)
          _StepRow(step: steps[i], isLast: i == steps.length - 1),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast});
  final _Step step;
  final bool isLast;
  @override
  Widget build(BuildContext context) {
    final dotColor = switch (step.state) {
      _StepState.done || _StepState.current => AppColors.primary,
      _StepState.upcoming => AppColors.border,
      _StepState.cancelled => AppColors.error,
    };
    final lineColor = step.state == _StepState.done
        ? AppColors.primary
        : AppColors.border;
    final labelColor = switch (step.state) {
      _StepState.upcoming => AppColors.muted,
      _StepState.cancelled => AppColors.error,
      _ => AppColors.text,
    };
    return IntrinsicHeight(
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 12,
                height: 12,
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              if (!isLast)
                Expanded(child: Container(width: 1, color: lineColor)),
            ],
          ),
          Gap(16),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: AppTextStyles.body.copyWith(
                      color: labelColor,
                      fontWeight: step.state == _StepState.current
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  if (step.time != null)
                    Text(step.time!, style: AppTextStyles.caption),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
