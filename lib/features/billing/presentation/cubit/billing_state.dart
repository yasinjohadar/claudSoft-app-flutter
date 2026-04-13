import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Billing states
abstract class BillingState extends Equatable {
  const BillingState();

  @override
  List<Object?> get props => [];
}

class BillingInitial extends BillingState {}

class BillingLoading extends BillingState {}

class BillingLoaded extends BillingState {
  final List<InvoiceEntity> invoices;
  final List<PaymentEntity> payments;
  final InvoiceStats? invoiceStats;
  final PaginationMeta? invoicePagination;
  final PaymentStats? paymentStats;
  final PaginationMeta? paymentPagination;

  const BillingLoaded({
    required this.invoices,
    required this.payments,
    this.invoiceStats,
    this.invoicePagination,
    this.paymentStats,
    this.paymentPagination,
  });

  /// غير مدفوعة بالكامل: ليست paid وليست cancelled
  List<InvoiceEntity> get pendingInvoices =>
      invoices.where((i) => i.isUnpaidTab).toList();

  List<InvoiceEntity> get paidInvoices =>
      invoices.where((i) => i.isPaid).toList();

  double get totalPaid => payments
      .where((p) => p.isCompleted)
      .fold(0.0, (sum, p) => sum + p.amount);

  int get paidInvoicesCount => paidInvoices.length;
  int get pendingInvoicesCount => pendingInvoices.length;

  bool get canLoadMoreInvoices =>
      invoicePagination != null && invoicePagination!.hasMore;

  bool get canLoadMorePayments =>
      paymentPagination != null && paymentPagination!.hasMore;

  @override
  List<Object?> get props => [
        invoices,
        payments,
        invoiceStats,
        invoicePagination,
        paymentStats,
        paymentPagination,
      ];
}

class BillingError extends BillingState {
  final String message;

  const BillingError(this.message);

  @override
  List<Object?> get props => [message];
}
