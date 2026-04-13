import 'package:equatable/equatable.dart';

/// دفعة — محاذاة مع [Api\Student\InvoiceController] للقائمة والتفصيل
class PaymentEntity extends Equatable {
  final String id;
  final String paymentNumber;
  final double amount;
  final String currency;
  /// اسم طريقة الدفع للعرض (من `payment_method.name`)
  final String method;
  final String status;
  final String? statusLabelAr;
  final String? description;
  final String? invoiceId;
  /// رقم الفاتورة للعرض (من `invoice.invoice_number`)
  final String? relatedInvoiceNumber;
  final String? courseId;
  final String? courseTitle;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? transactionId;
  final String? receiptNumber;
  final String? reference;
  final String? notes;

  const PaymentEntity({
    required this.id,
    required this.paymentNumber,
    required this.amount,
    this.currency = 'USD',
    required this.method,
    required this.status,
    this.statusLabelAr,
    this.description,
    this.invoiceId,
    this.relatedInvoiceNumber,
    this.courseId,
    this.courseTitle,
    required this.createdAt,
    this.completedAt,
    this.transactionId,
    this.receiptNumber,
    this.reference,
    this.notes,
  });

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';

  String get methodDisplayName => method;

  factory PaymentEntity.fromJson(Map<String, dynamic> json) {
    final pm = json['payment_method'] as Map<String, dynamic>?;
    final methodName = pm != null
        ? (pm['name'] as String? ?? '')
        : (json['method'] as String? ?? 'unknown');

    final inv = json['invoice'] as Map<String, dynamic>?;
    final invNum = inv != null ? inv['invoice_number'] as String? : null;

    final paidAt = json['payment_date'] as String? ??
        json['created_at'] as String? ??
        '';
    final created = DateTime.tryParse(paidAt) ?? DateTime.now();
    final completed = json['completed_at'] != null
        ? DateTime.tryParse(json['completed_at'] as String)
        : (statusIsDone(json['status'] as String?) ? created : null);

    return PaymentEntity(
      id: json['id'].toString(),
      paymentNumber: json['payment_number'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      method: methodName,
      status: json['status'] as String? ?? 'pending',
      statusLabelAr: json['status_label_ar'] as String?,
      description: json['description'] as String? ?? json['notes'] as String?,
      invoiceId: json['invoice_id']?.toString() ?? inv?['id']?.toString(),
      relatedInvoiceNumber: invNum,
      courseId: json['course_id']?.toString(),
      courseTitle: json['course_title'] as String?,
      createdAt: created,
      completedAt: completed,
      transactionId: json['transaction_id'] as String?,
      receiptNumber: json['receipt_number'] as String?,
      reference: json['reference'] as String?,
      notes: json['notes'] as String?,
    );
  }

  static bool statusIsDone(String? s) => s == 'completed';

  @override
  List<Object?> get props => [
        id,
        paymentNumber,
        amount,
        currency,
        method,
        status,
        statusLabelAr,
        description,
        invoiceId,
        relatedInvoiceNumber,
        courseId,
        courseTitle,
        createdAt,
        completedAt,
        transactionId,
        receiptNumber,
        reference,
        notes,
      ];
}
