import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/shared/screens/simple_webview_screen.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// تفاصيل فاتورة مع تحميل كامل من الـ API وطباعة WebView
class InvoiceDetailsScreen extends StatefulWidget {
  final InvoiceEntity invoice;

  const InvoiceDetailsScreen({super.key, required this.invoice});

  @override
  State<InvoiceDetailsScreen> createState() => _InvoiceDetailsScreenState();
}

class _InvoiceDetailsScreenState extends State<InvoiceDetailsScreen> {
  InvoiceEntity? _invoice;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    if (!mounted) return;
    final repo = context.read<InvoicesRepository>();
    final r = await repo.getInvoiceById(widget.invoice.id);
    if (!mounted) return;
    r.when(
      success: (inv) {
        setState(() {
          _invoice = inv;
          _loading = false;
          _error = null;
        });
      },
      error: (msg) {
        setState(() {
          _invoice = widget.invoice;
          _loading = false;
          _error = msg;
        });
      },
    );
  }

  void _openPrint(BuildContext context) {
    final token = ApiClient.instance.authToken;
    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب تسجيل الدخول للطباعة')),
      );
      return;
    }
    final inv = _invoice ?? widget.invoice;
    final url = AppConstants.invoicePrintUrl(inv.id, token);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SimpleWebViewScreen(
          title: 'فاتورة #${inv.invoiceNumber}',
          url: url,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final glass = GlassTheme.of(context);
    final inv = _invoice ?? widget.invoice;

    return CommonScaffold(
      title: 'فاتورة #${inv.invoiceNumber}',
      showBackButton: true,
      showLogoInTitle: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.print_outlined),
          onPressed: () => _openPrint(context),
          tooltip: 'طباعة',
        ),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _error!,
                        style: TextStyle(color: colorScheme.error),
                      ),
                    ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _gradientFor(inv),
                        begin: Alignment.topRight,
                        end: Alignment.bottomLeft,
                      ),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          _iconFor(inv),
                          size: 48,
                          color: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          inv.statusLabelAr ?? inv.status,
                          style: AppTextStyles.heading3.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '${inv.totalAmount.toStringAsFixed(2)} ${inv.currency}',
                          style: AppTextStyles.heading2.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'المدفوع: ${inv.paidAmount.toStringAsFixed(2)} • المتبقي: ${inv.remainingAmount.toStringAsFixed(2)}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('تفاصيل الفاتورة', style: AppTextStyles.heading3.copyWith(color: glass.textPrimary)),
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
                      ]
                    ),
                    child: Column(
                      children: [
                        _row('رقم الفاتورة', inv.invoiceNumber, context),
                        _divider(context),
                        if (inv.issueDate != null) ...[
                          _row('تاريخ الإصدار', _fmt(inv.issueDate!), context),
                          _divider(context),
                        ],
                        if (inv.dueDate != null) ...[
                          _row('تاريخ الاستحقاق', _fmt(inv.dueDate!), context),
                          _divider(context),
                        ],
                        if (inv.isOverdue)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              'فاتورة متأخرة',
                              style: TextStyle(
                                color: colorScheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                          _row('ملاحظات', inv.notes!, context),
                          _divider(context),
                        ],
                      ],
                    ),
                  ),
                  if (inv.lineItems.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('البنود', style: AppTextStyles.heading3.copyWith(color: glass.textPrimary)),
                    const SizedBox(height: 8),
                    ...inv.lineItems.map((line) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: glass.cardColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: glass.borderColorSubtle),
                        ),
                        child: ListTile(
                          title: Text(line.description, style: TextStyle(color: glass.textPrimary)),
                          subtitle: line.campName != null
                              ? Text(line.campName!, style: TextStyle(color: glass.textSecondary))
                              : null,
                          trailing: Text(
                            line.totalPrice.toStringAsFixed(2),
                            style: TextStyle(fontWeight: FontWeight.w700, color: glass.primaryBlue),
                          ),
                        ),
                      );
                    }),
                  ],
                  if (inv.embeddedPayments.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('المدفوعات على الفاتورة', style: AppTextStyles.heading3.copyWith(color: glass.textPrimary)),
                    const SizedBox(height: 8),
                    ...inv.embeddedPayments.map((p) {
                      return ListTile(
                        dense: true,
                        title: Text(p.paymentNumber, style: TextStyle(color: glass.textPrimary)),
                        subtitle: Text(
                          p.statusLabelAr ?? p.status,
                          style: TextStyle(color: glass.textSecondary)
                        ),
                        trailing: Text(p.amount.toStringAsFixed(2), style: TextStyle(color: glass.textPrimary)),
                      );
                    }),
                  ],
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

  Widget _row(String label, String value, BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: glass.textHint, fontSize: 13)),
          Flexible(
            child: Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: glass.textPrimary),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';

  List<Color> _gradientFor(InvoiceEntity i) {
    if (i.isPaid) return [Colors.green.shade600, Colors.green.shade800];
    if (i.status == 'cancelled') return [Colors.red.shade600, Colors.red.shade800];
    return [Colors.orange.shade600, Colors.orange.shade800];
  }

  IconData _iconFor(InvoiceEntity i) {
    if (i.isPaid) return Icons.check_circle;
    if (i.status == 'cancelled') return Icons.cancel;
    return Icons.pending_actions;
  }
}
