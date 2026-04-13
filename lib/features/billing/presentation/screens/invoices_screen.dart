import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_cubit.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_state.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/invoice_details_screen.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// Invoices screen showing pending and paid invoices
class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BillingCubit(
        invoicesRepository: context.read(),
        paymentsRepository: context.read(),
      )..loadBillingData(),
      child: CommonScaffold(
        title: 'فواتيري',
        showBackButton: true,
        showLogoInTitle: false,
        body: BlocBuilder<BillingCubit, BillingState>(
          builder: (context, state) {
            if (state is BillingLoading) {
              return const LoadingIndicator(message: 'جاري تحميل الفواتير...');
            }

            if (state is BillingError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<BillingCubit>().loadBillingData(),
              );
            }

            if (state is BillingLoaded) {
              final glass = GlassTheme.of(context);
              return DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    if (state.invoiceStats != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
                        child: _InvoiceStatsCard(stats: state.invoiceStats!),
                      ),
                    Container(
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: glass.cardColorStrong,
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(color: glass.borderColor, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: glass.shadowColor,
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ]
                      ),
                      child: TabBar(
                        labelColor: glass.textPrimary,
                        unselectedLabelColor: glass.textHint,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.pending_actions, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'غير مدفوعة (${state.pendingInvoicesCount})',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'مدفوعة (${state.paidInvoicesCount})',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildInvoicesList(
                            context,
                            state.pendingInvoices,
                            state,
                            isPaidTab: false,
                          ),
                          _buildInvoicesList(
                            context,
                            state.paidInvoices,
                            state,
                            isPaidTab: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildInvoicesList(
    BuildContext context,
    List<InvoiceEntity> invoices,
    BillingLoaded state, {
    required bool isPaidTab,
  }) {
    final glass = GlassTheme.of(context);
    
    if (invoices.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: glass.emptyStateIcon,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد فواتير',
              style: AppTextStyles.bodyLarge.copyWith(
                color: glass.emptyStateText,
              ),
            ),
          ],
        ),
      );
    }

    final showLoadMore = !isPaidTab && state.canLoadMoreInvoices;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: invoices.length + (showLoadMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (showLoadMore && index == invoices.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: TextButton(
                onPressed: () =>
                    context.read<BillingCubit>().loadMoreInvoices(),
                child: const Text('تحميل المزيد', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          );
        }
        return _InvoiceCard(invoice: invoices[index]);
      },
    );
  }
}

class _InvoiceStatsCard extends StatelessWidget {
  final InvoiceStats stats;

  const _InvoiceStatsCard({required this.stats});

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
          _cell('الإجمالي', stats.totalAmount.toStringAsFixed(0), glass.textHint, glass.primaryBlue),
          Container(width: 1, height: 30, color: glass.textHint.withValues(alpha: 0.2)),
          _cell('المدفوع', stats.paidAmount.toStringAsFixed(0), glass.textHint, Colors.green),
          Container(width: 1, height: 30, color: glass.textHint.withValues(alpha: 0.2)),
          _cell('المتبقي', stats.remainingAmount.toStringAsFixed(0), glass.textHint, glass.textPrimary),
          Container(width: 1, height: 30, color: glass.textHint.withValues(alpha: 0.2)),
          _cell('متأخرة', stats.overdueCount.toString(), glass.textHint, stats.overdueCount > 0 ? Colors.red : glass.textPrimary),
        ],
      ),
    );
  }

  Widget _cell(String label, String value, Color labelColor, Color valueColor) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.caption.copyWith(color: labelColor, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.heading3.copyWith(fontWeight: FontWeight.bold, color: valueColor)),
      ],
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  final InvoiceEntity invoice;

  const _InvoiceCard({required this.invoice});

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
                builder: (_) => InvoiceDetailsScreen(invoice: invoice),
              ),
            );
          },
          borderRadius: BorderRadius.circular(25),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _getStatusColor().withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        _getStatusIcon(),
                        color: _getStatusColor(),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invoice.courseTitle ?? invoice.description ?? 'فاتورة',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: glass.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            invoice.invoiceNumber,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: glass.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _StatusBadge(
                      status: invoice.status,
                      labelAr: invoice.statusLabelAr,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.attach_money,
                          size: 18,
                          color: glass.textSecondary,
                        ),
                        Text(
                          '${invoice.amount.toStringAsFixed(2)} ${invoice.currency}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: glass.primaryBlue,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: glass.surfaceBackground,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: glass.textHint,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _formatDate(invoice.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: glass.textHint,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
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

  Color _getStatusColor() {
    switch (invoice.status.toLowerCase()) {
      case 'paid':
        return Colors.green;
      case 'issued':
      case 'partial':
      case 'draft':
        return Colors.orange;
      case 'cancelled':
      case 'refunded':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon() {
    switch (invoice.status.toLowerCase()) {
      case 'paid':
        return Icons.check_circle_outline;
      case 'issued':
      case 'partial':
      case 'draft':
        return Icons.pending_actions;
      case 'cancelled':
      case 'refunded':
        return Icons.cancel_outlined;
      default:
        return Icons.receipt_outlined;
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

    if (labelAr != null && labelAr!.isNotEmpty) {
      text = labelAr!;
      switch (status.toLowerCase()) {
        case 'paid':
          color = Colors.green;
          break;
        case 'cancelled':
        case 'refunded':
          color = Colors.red;
          break;
        default:
          color = Colors.orange;
      }
    } else {
      switch (status.toLowerCase()) {
        case 'paid':
          color = Colors.green;
          text = 'مدفوعة';
          break;
        case 'pending':
        case 'issued':
        case 'partial':
        case 'draft':
          color = Colors.orange;
          text = 'غير مدفوعة';
          break;
        case 'cancelled':
        case 'refunded':
          color = Colors.red;
          text = status == 'cancelled' ? 'ملغاة' : 'مرتجعة';
          break;
        default:
          color = Colors.grey;
          text = status;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
