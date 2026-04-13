import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_state.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/payment_details_screen.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// Payments screen showing all payments
class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BillingCubit(
        invoicesRepository: context.read(),
        paymentsRepository: context.read(),
      )..loadBillingData(),
      child: CommonScaffold(
        title: 'مدفوعاتي',
        showBackButton: true,
        showLogoInTitle: false,
        body: BlocBuilder<BillingCubit, BillingState>(
          builder: (context, state) {
            if (state is BillingLoading) {
              return const LoadingIndicator(message: 'جاري تحميل المدفوعات...');
            }

            if (state is BillingError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<BillingCubit>().loadBillingData(),
              );
            }

            if (state is BillingLoaded) {
              final glass = GlassTheme.of(context);
              if (state.payments.isEmpty) {
                return Column(
                  children: [
                    if (state.paymentStats != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                        child: _PaymentStatsCard(stats: state.paymentStats!),
                      ),
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.payment,
                              size: 64,
                              color: glass.emptyStateIcon,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'لا توجد مدفوعات',
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: glass.emptyStateText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }

              final showMore = state.canLoadMorePayments;

              return Column(
                children: [
                  if (state.paymentStats != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                      child: _PaymentStatsCard(stats: state.paymentStats!),
                    ),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          state.payments.length + (showMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (showMore && index == state.payments.length) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: TextButton(
                                onPressed: () => context
                                    .read<BillingCubit>()
                                    .loadMorePayments(),
                                child: const Text('تحميل المزيد', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          );
                        }
                        return _PaymentCard(
                          payment: state.payments[index],
                        );
                      },
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _PaymentStatsCard extends StatelessWidget {
  final PaymentStats stats;

  const _PaymentStatsCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _cell('عدد الدفعات', stats.totalPayments.toString(), glass),
          Container(width: 1, height: 30, color: glass.dividerColor),
          _cell('إجمالي المدفوع', stats.totalPaid.toStringAsFixed(0), glass),
        ],
      ),
    );
  }

  Widget _cell(String label, String value, GlassTheme glass) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: glass.textHint, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value, 
          style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold, color: glass.primaryBlue),
        ),
      ],
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final PaymentEntity payment;

  const _PaymentCard({required this.payment});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: glass.borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PaymentDetailsScreen(payment: payment),
              ),
            );
          },
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _getMethodColor().withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    _getMethodIcon(),
                    color: _getMethodColor(),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${payment.amount.toStringAsFixed(2)} ${payment.currency}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: glass.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        payment.courseTitle ?? payment.description ?? 'دفعة',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: glass.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: glass.textHint,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(payment.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: glass.textHint,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StatusBadge(
                      status: payment.status,
                      labelAr: payment.statusLabelAr,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: glass.surfaceBackground,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        payment.methodDisplayName,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: glass.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getMethodColor() {
    switch (payment.method.toLowerCase()) {
      case 'apple_pay':
        return Colors.black;
      case 'credit_card':
        return AppColors.primaryBlue;
      case 'paypal':
        return Colors.blue;
      case 'bank_transfer':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getMethodIcon() {
    switch (payment.method.toLowerCase()) {
      case 'apple_pay':
        return Icons.apple;
      case 'credit_card':
        return Icons.credit_card;
      case 'paypal':
        return Icons.payment;
      case 'bank_transfer':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final String? labelAr;

  const _StatusBadge({required this.status, this.labelAr});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    if (labelAr != null && labelAr!.isNotEmpty) {
      text = labelAr!;
      switch (status.toLowerCase()) {
        case 'completed':
          color = Colors.green;
          icon = Icons.check_circle;
          break;
        case 'failed':
          color = Colors.red;
          icon = Icons.cancel;
          break;
        case 'pending':
          color = Colors.orange;
          icon = Icons.pending;
          break;
        default:
          color = Colors.grey;
          icon = Icons.help;
      }
    } else {
      switch (status.toLowerCase()) {
        case 'completed':
          color = Colors.green;
          text = 'نجاح';
          icon = Icons.check_circle;
          break;
        case 'failed':
          color = Colors.red;
          text = 'فشل';
          icon = Icons.cancel;
          break;
        case 'pending':
          color = Colors.orange;
          text = 'قيد الانتظار';
          icon = Icons.pending;
          break;
        default:
          color = Colors.grey;
          text = status;
          icon = Icons.help;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
