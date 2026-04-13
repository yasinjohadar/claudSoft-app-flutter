import 'package:equatable/equatable.dart';

/// حالة فاتورة (بيانات وهمية قديمة — لا تُستخدم مع API)
enum InvoiceStatus {
  pending,
  paid,
  overdue,
}

/// نموذج فاتورة للواجهات التجريبية فقط — لا يُسمّى [InvoiceEntity] لتفادي التعارض مع
/// `shared/models/invoice_entity.dart`.
class LegacyBillingInvoice extends Equatable {
  final String id;
  final String title;
  final String description;
  final double totalAmount;
  final double paidAmount;
  final DateTime dueDate;
  final InvoiceStatus status;
  final List<InvoiceItemEntity> items;

  const LegacyBillingInvoice({
    required this.id,
    required this.title,
    required this.description,
    required this.totalAmount,
    required this.paidAmount,
    required this.dueDate,
    required this.status,
    this.items = const [],
  });

  double get remainingAmount => totalAmount - paidAmount;

  bool get isPaid => status == InvoiceStatus.paid;
  bool get isPending => status == InvoiceStatus.pending;
  bool get isOverdue => status == InvoiceStatus.overdue;

  @override
  List<Object?> get props =>
      [id, title, description, totalAmount, paidAmount, dueDate, status, items];
}

/// بند فاتورة للبيانات الوهمية
class InvoiceItemEntity extends Equatable {
  final String id;
  final String name;
  final double amount;

  const InvoiceItemEntity({
    required this.id,
    required this.name,
    required this.amount,
  });

  @override
  List<Object?> get props => [id, name, amount];
}

enum PaymentStatus {
  success,
  failed,
  pending,
}

/// دفعة وهمية — لا تُسمّى [PaymentEntity] لتفادي التعارض مع `shared/models/payment_entity.dart`.
class LegacyBillingPayment extends Equatable {
  final String id;
  final double amount;
  final DateTime date;
  final String method;
  final String invoiceId;
  final PaymentStatus status;

  const LegacyBillingPayment({
    required this.id,
    required this.amount,
    required this.date,
    required this.method,
    required this.invoiceId,
    required this.status,
  });

  @override
  List<Object?> get props => [id, amount, date, method, invoiceId, status];
}
