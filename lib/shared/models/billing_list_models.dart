import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/invoice_entity.dart';
import 'package:claudsoft_app/shared/models/payment_entity.dart';

/// إحصائيات الفواتير من `GET /student/invoices`
class InvoiceStats extends Equatable {
  final int totalInvoices;
  final double totalAmount;
  final double paidAmount;
  final double remainingAmount;
  final int overdueCount;

  const InvoiceStats({
    required this.totalInvoices,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.overdueCount,
  });

  factory InvoiceStats.fromJson(Map<String, dynamic> json) {
    return InvoiceStats(
      totalInvoices: (json['total_invoices'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      remainingAmount: (json['remaining_amount'] as num?)?.toDouble() ?? 0,
      overdueCount: (json['overdue_count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props =>
      [totalInvoices, totalAmount, paidAmount, remainingAmount, overdueCount];
}

/// إحصائيات المدفوعات من `GET /student/payments`
class PaymentStats extends Equatable {
  final int totalPayments;
  final double totalPaid;

  const PaymentStats({
    required this.totalPayments,
    required this.totalPaid,
  });

  factory PaymentStats.fromJson(Map<String, dynamic> json) {
    return PaymentStats(
      totalPayments: (json['total_payments'] as num?)?.toInt() ?? 0,
      totalPaid: (json['total_paid'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => [totalPayments, totalPaid];
}

class PaginationMeta extends Equatable {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginationMeta({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      perPage: (json['per_page'] as num?)?.toInt() ?? 10,
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  List<Object?> get props => [currentPage, lastPage, perPage, total];
}

class InvoicesListResult extends Equatable {
  final List<InvoiceEntity> invoices;
  final InvoiceStats? stats;
  final PaginationMeta? pagination;

  const InvoicesListResult({
    required this.invoices,
    this.stats,
    this.pagination,
  });

  @override
  List<Object?> get props => [invoices, stats, pagination];
}

class PaymentsListResult extends Equatable {
  final List<PaymentEntity> payments;
  final PaymentStats? stats;
  final PaginationMeta? pagination;

  const PaymentsListResult({
    required this.payments,
    this.stats,
    this.pagination,
  });

  @override
  List<Object?> get props => [payments, stats, pagination];
}
