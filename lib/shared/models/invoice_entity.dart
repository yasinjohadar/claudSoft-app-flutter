import 'package:equatable/equatable.dart';

/// بند فاتورة من Laravel API (`items[]`)
class InvoiceLineItemEntity extends Equatable {
  final String id;
  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? campName;

  const InvoiceLineItemEntity({
    required this.id,
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.campName,
  });

  factory InvoiceLineItemEntity.fromJson(Map<String, dynamic> json) {
    final camp = json['camp'] as Map<String, dynamic>?;
    return InvoiceLineItemEntity(
      id: json['id'].toString(),
      description: json['description'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
      totalPrice: (json['total_price'] as num?)?.toDouble() ?? 0,
      campName: camp != null ? camp['name'] as String? : null,
    );
  }

  @override
  List<Object?> get props =>
      [id, description, quantity, unitPrice, totalPrice, campName];
}

/// ملخص دفعة مضمّن في الفاتورة (`payments[]`)
class InvoiceEmbeddedPaymentEntity extends Equatable {
  final String id;
  final String paymentNumber;
  final double amount;
  final String status;
  final String? statusLabelAr;
  final String? paymentDateIso;

  const InvoiceEmbeddedPaymentEntity({
    required this.id,
    required this.paymentNumber,
    required this.amount,
    required this.status,
    this.statusLabelAr,
    this.paymentDateIso,
  });

  factory InvoiceEmbeddedPaymentEntity.fromJson(Map<String, dynamic> json) {
    return InvoiceEmbeddedPaymentEntity(
      id: json['id'].toString(),
      paymentNumber: json['payment_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? '',
      statusLabelAr: json['status_label_ar'] as String?,
      paymentDateIso: json['payment_date'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [id, paymentNumber, amount, status, statusLabelAr, paymentDateIso];
}

/// فاتورة طالب — محاذاة مع [Api\Student\InvoiceController::serializeInvoice]
class InvoiceEntity extends Equatable {
  final String id;
  final String invoiceNumber;
  final String status;
  final String? _statusLabelAr;
  final double totalAmount;
  final double paidAmount;
  final double remainingAmount;
  final String currency;
  final DateTime? issueDate;
  final DateTime? dueDate;
  final bool isOverdue;
  final bool isPaid;
  final bool isPartial;
  final String? notes;
  final List<InvoiceLineItemEntity> lineItems;
  final List<InvoiceEmbeddedPaymentEntity> embeddedPayments;

  /// للتوافق مع واجهات قديمة (المبلغ الإجمالي)
  double get amount => totalAmount;

  DateTime get createdAt => issueDate ?? DateTime.now();

  DateTime? get paidAt =>
      isPaid && embeddedPayments.isNotEmpty
          ? DateTime.tryParse(
              embeddedPayments.last.paymentDateIso ?? '',
            )
          : null;

  String? get description => notes;

  /// تسمية الحالة بالعربية من API (`status_label_ar`)
  String? get statusLabelAr => _statusLabelAr;

  /// تبويب «غير مدفوعة»: ليست مدفوعة وليست ملغاة
  bool get isUnpaidTab => !isPaid && status.toLowerCase() != 'cancelled';

  String? get courseTitle {
    for (final line in lineItems) {
      if (line.campName != null && line.campName!.isNotEmpty) {
        return line.campName;
      }
    }
    final first = lineItems.isNotEmpty ? lineItems.first.description : null;
    return first;
  }

  const InvoiceEntity({
    required this.id,
    required this.invoiceNumber,
    required this.status,
    String? statusLabelAr,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    this.currency = 'USD',
    this.issueDate,
    this.dueDate,
    this.isOverdue = false,
    this.isPaid = false,
    this.isPartial = false,
    this.notes,
    this.lineItems = const [],
    this.embeddedPayments = const [],
  }) : _statusLabelAr = statusLabelAr;

  factory InvoiceEntity.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['items'] as List<dynamic>? ?? [];
    final lineItems = itemsRaw
        .map((e) => InvoiceLineItemEntity.fromJson(e as Map<String, dynamic>))
        .toList();

    final payRaw = json['payments'] as List<dynamic>? ?? [];
    final embedded = payRaw
        .map(
          (e) =>
              InvoiceEmbeddedPaymentEntity.fromJson(e as Map<String, dynamic>),
        )
        .toList();

    final issue =
        DateTime.tryParse(json['issue_date'] as String? ?? '') ??
        DateTime.tryParse(json['created_at'] as String? ?? '');
    final due = DateTime.tryParse(json['due_date'] as String? ?? '');

    final total =
        (json['total_amount'] as num?)?.toDouble() ??
        (json['amount'] as num?)?.toDouble() ??
        0.0;
    final paid =
        (json['paid_amount'] as num?)?.toDouble() ?? 0.0;
    final remaining =
        (json['remaining_amount'] as num?)?.toDouble() ??
        (total - paid);

    final statusStr = json['status'] as String? ?? 'issued';

    return InvoiceEntity(
      id: json['id'].toString(),
      invoiceNumber: json['invoice_number'] as String? ?? '',
      status: statusStr,
      statusLabelAr: json['status_label_ar'] as String?,
      totalAmount: total,
      paidAmount: paid,
      remainingAmount: remaining,
      currency: json['currency'] as String? ?? 'USD',
      issueDate: issue,
      dueDate: due,
      isOverdue: json['is_overdue'] as bool? ?? false,
      isPaid: json['is_paid'] as bool? ?? statusStr == 'paid',
      isPartial: json['is_partial'] as bool? ?? statusStr == 'partial',
      notes: json['notes'] as String?,
      lineItems: lineItems,
      embeddedPayments: embedded,
    );
  }

  @override
  List<Object?> get props => [
        id,
        invoiceNumber,
        status,
        _statusLabelAr,
        totalAmount,
        paidAmount,
        remainingAmount,
        currency,
        issueDate,
        dueDate,
        isOverdue,
        isPaid,
        isPartial,
        notes,
        lineItems,
        embeddedPayments,
      ];
}
