import 'package:claudsoft_app/features/billing/data/models/billing_models.dart';

/// Mock data for billing module (غير مستخدم في مسار API الحالي)
class MockBillingData {
  static final List<LegacyBillingInvoice> invoices = [
    LegacyBillingInvoice(
      id: 'INV-001',
      title: 'اشتراك شهري - الخطة الاحترافية',
      description: 'اشتراك شهري للباقة الاحترافية تتضمن جميع الميزات المتقدمة',
      totalAmount: 299.00,
      paidAmount: 299.00,
      dueDate: DateTime(2026, 3, 15),
      status: InvoiceStatus.paid,
      items: const [
        InvoiceItemEntity(id: '1', name: 'اشتراك شهري', amount: 249.00),
        InvoiceItemEntity(id: '2', name: 'ضريبة القيمة المضافة', amount: 50.00),
      ],
    ),
    LegacyBillingInvoice(
      id: 'INV-002',
      title: 'شراء دورة Flutter المتقدمة',
      description: 'دورة تطوير تطبيقات Flutter المتقدمة مع الشهادة',
      totalAmount: 349.00,
      paidAmount: 0.00,
      dueDate: DateTime(2026, 4, 20),
      status: InvoiceStatus.pending,
      items: const [
        InvoiceItemEntity(id: '1', name: 'دورة Flutter المتقدمة', amount: 299.00),
        InvoiceItemEntity(id: '2', name: 'ضريبة القيمة المضافة', amount: 50.00),
      ],
    ),
    LegacyBillingInvoice(
      id: 'INV-003',
      title: 'اشتراك سنوي - الباقة الذهبية',
      description: 'اشتراك سنوي للباقة الذهبية مع خصم 20%',
      totalAmount: 1199.00,
      paidAmount: 1199.00,
      dueDate: DateTime(2026, 2, 28),
      status: InvoiceStatus.paid,
      items: const [
        InvoiceItemEntity(id: '1', name: 'اشتراك سنوي', amount: 999.00),
        InvoiceItemEntity(id: '2', name: 'خصم', amount: -199.00),
        InvoiceItemEntity(id: '3', name: 'ضريبة القيمة المضافة', amount: 399.00),
      ],
    ),
    LegacyBillingInvoice(
      id: 'INV-004',
      title: 'شهادة إتمام الدورة',
      description: 'رسوم شهادة إتمام دورة تطوير الويب',
      totalAmount: 99.00,
      paidAmount: 0.00,
      dueDate: DateTime(2026, 3, 1),
      status: InvoiceStatus.overdue,
      items: const [
        InvoiceItemEntity(id: '1', name: 'شهادة إتمام', amount: 75.00),
        InvoiceItemEntity(id: '2', name: 'ضريبة القيمة المضافة', amount: 24.00),
      ],
    ),
    LegacyBillingInvoice(
      id: 'INV-005',
      title: 'ورشة عمل UX/UI',
      description: 'ورشة عمل تصميم واجهات المستخدم وتجربة المستخدم',
      totalAmount: 199.00,
      paidAmount: 199.00,
      dueDate: DateTime(2026, 3, 10),
      status: InvoiceStatus.paid,
      items: const [
        InvoiceItemEntity(id: '1', name: 'ورشة عمل UX/UI', amount: 150.00),
        InvoiceItemEntity(id: '2', name: 'ضريبة القيمة المضافة', amount: 49.00),
      ],
    ),
    LegacyBillingInvoice(
      id: 'INV-006',
      title: 'اشتراك شهري - أبريل',
      description: 'اشتراك شهري للباقة الأساسية',
      totalAmount: 99.00,
      paidAmount: 50.00,
      dueDate: DateTime(2026, 4, 5),
      status: InvoiceStatus.pending,
      items: const [
        InvoiceItemEntity(id: '1', name: 'اشتراك شهري', amount: 79.00),
        InvoiceItemEntity(id: '2', name: 'ضريبة القيمة المضافة', amount: 20.00),
      ],
    ),
  ];

  static final List<LegacyBillingPayment> payments = [
    LegacyBillingPayment(
      id: 'PAY-001',
      amount: 299.00,
      date: DateTime(2026, 3, 15),
      method: 'بطاقة ائتمان',
      invoiceId: 'INV-001',
      status: PaymentStatus.success,
    ),
    LegacyBillingPayment(
      id: 'PAY-002',
      amount: 1199.00,
      date: DateTime(2026, 2, 28),
      method: 'Apple Pay',
      invoiceId: 'INV-003',
      status: PaymentStatus.success,
    ),
    LegacyBillingPayment(
      id: 'PAY-003',
      amount: 199.00,
      date: DateTime(2026, 3, 10),
      method: 'بطاقة ائتمان',
      invoiceId: 'INV-005',
      status: PaymentStatus.success,
    ),
  ];

  static List<LegacyBillingInvoice> get pendingInvoices => invoices
      .where((i) =>
          i.status == InvoiceStatus.pending ||
          i.status == InvoiceStatus.overdue)
      .toList();

  static List<LegacyBillingInvoice> get paidInvoices =>
      invoices.where((i) => i.status == InvoiceStatus.paid).toList();

  static LegacyBillingInvoice? getInvoiceById(String id) {
    try {
      return invoices.firstWhere((i) => i.id == id);
    } catch (_) {
      return null;
    }
  }

  static List<LegacyBillingPayment> getPaymentsForInvoice(String invoiceId) {
    return payments.where((p) => p.invoiceId == invoiceId).toList();
  }

  static LegacyBillingPayment? getPaymentById(String id) {
    try {
      return payments.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
