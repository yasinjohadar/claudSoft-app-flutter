import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/invoice_details_screen.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/shared/screens/simple_webview_screen.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// Payment details screen
class PaymentDetailsScreen extends StatelessWidget {
  final PaymentEntity payment;

  const PaymentDetailsScreen({super.key, required this.payment});

  void _openPrint(BuildContext context) {
    final token = ApiClient.instance.authToken;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول للطباعة')),
      );
      return;
    }
    final url = AppConstants.paymentPrintUrl(payment.id, token);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleWebViewScreen(
          title: 'إيصال #${payment.paymentNumber}',
          url: url,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);

    return CommonScaffold(
      title: 'دفعة #${payment.paymentNumber}',
      showBackButton: true,
      showLogoInTitle: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.print_outlined),
          onPressed: () => _openPrint(context),
          tooltip: 'طباعة',
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Payment header card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getStatusGradient(),
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'المبلغ المدفوع',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          Text(
                            '${payment.amount.toStringAsFixed(2)} ${payment.currency}',
                            style: AppTextStyles.heading2.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      _StatusBadge(
                        status: payment.status,
                        labelAr: payment.statusLabelAr,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getMethodIcon(),
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          payment.methodDisplayName,
                          style: AppTextStyles.heading3.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment details section
            Text(
              'تفاصيل الدفع',
              style: AppTextStyles.heading3.copyWith(color: glass.textPrimary),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: glass.cardColorStrong,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: glass.borderColor,
                ),
                boxShadow: [
                  BoxShadow(color: glass.shadowColor, blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: Column(
                children: [
                  _buildDetailRow('رقم الدفعة', payment.paymentNumber, context),
                  _divider(context),
                  _buildDetailRow(
                    'رقم الفاتورة',
                    payment.relatedInvoiceNumber ??
                        payment.invoiceId ??
                        '-',
                    context,
                  ),
                  _divider(context),
                  _buildDetailRow('تاريخ الدفع', _formatDate(payment.createdAt), context),
                  _divider(context),
                  _buildDetailRow('طريقة الدفع', payment.methodDisplayName, context),
                  if (payment.courseTitle != null) ...[
                    _divider(context),
                    _buildDetailRow('الدورة', payment.courseTitle!, context),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Related invoice button
            if (payment.invoiceId != null && payment.invoiceId!.isNotEmpty)
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    final stub = InvoiceEntity(
                      id: payment.invoiceId!,
                      invoiceNumber:
                          payment.relatedInvoiceNumber ?? payment.invoiceId!,
                      status: 'issued',
                      totalAmount: 0,
                      paidAmount: 0,
                      remainingAmount: 0,
                    );
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InvoiceDetailsScreen(invoice: stub),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: glass.cardColor,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: glass.borderColorSubtle,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: glass.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.receipt_long,
                            color: glass.primaryBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الفاتورة المرتبطة',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: glass.textSecondary,
                                ),
                              ),
                              Text(
                                payment.relatedInvoiceNumber ??
                                    payment.invoiceId!,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: glass.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: glass.primaryBlue,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _divider(BuildContext context) {
    return Divider(
      color: GlassTheme.of(context).borderColorSubtle,
    );
  }

  Widget _buildDetailRow(String label, String value, BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: glass.textHint,
              fontSize: 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: glass.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  List<Color> _getStatusGradient() {
    switch (payment.status.toLowerCase()) {
      case 'completed':
        return [Colors.green.shade600, Colors.green.shade800];
      case 'failed':
        return [Colors.red.shade600, Colors.red.shade800];
      case 'pending':
        return [Colors.orange.shade600, Colors.orange.shade800];
      default:
        return [Colors.grey.shade600, Colors.grey.shade800];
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
          color = Colors.white;
          icon = Icons.check_circle;
          break;
        case 'failed':
          color = Colors.white;
          icon = Icons.cancel;
          break;
        case 'pending':
          color = Colors.white;
          icon = Icons.pending;
          break;
        default:
          color = Colors.white;
          icon = Icons.help;
      }
    } else {
      switch (status.toLowerCase()) {
        case 'completed':
          color = Colors.white;
          text = 'نجاح';
          icon = Icons.check_circle;
          break;
        case 'failed':
          color = Colors.white;
          text = 'فشل';
          icon = Icons.cancel;
          break;
        case 'pending':
          color = Colors.white;
          text = 'قيد الانتظار';
          icon = Icons.pending;
          break;
        default:
          color = Colors.white;
          text = status;
          icon = Icons.help;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
