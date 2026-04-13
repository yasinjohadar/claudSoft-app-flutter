import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/features/billing/presentation/cubit/billing_state.dart';

/// Cubit for managing billing (invoices & payments)
class BillingCubit extends Cubit<BillingState> {
  final InvoicesRepository _invoicesRepository;
  final PaymentsRepository _paymentsRepository;

  BillingCubit({
    required InvoicesRepository invoicesRepository,
    required PaymentsRepository paymentsRepository,
  })  : _invoicesRepository = invoicesRepository,
        _paymentsRepository = paymentsRepository,
        super(BillingInitial());

  Future<void> loadBillingData() async {
    emit(BillingLoading());

    final invoicesResult = await _invoicesRepository.getInvoices(
      page: 1,
      perPage: 30,
    );
    final paymentsResult = await _paymentsRepository.getPayments(
      page: 1,
      perPage: 30,
    );

    if (invoicesResult.isError && paymentsResult.isError) {
      emit(BillingError(
        invoicesResult.error ??
            paymentsResult.error ??
            'فشل تحميل الفواتير والمدفوعات',
      ));
      return;
    }

    final inv = invoicesResult.isSuccess
        ? invoicesResult.data!
        : const InvoicesListResult(invoices: []);
    final pay = paymentsResult.isSuccess
        ? paymentsResult.data!
        : const PaymentsListResult(payments: []);

    emit(BillingLoaded(
      invoices: inv.invoices,
      payments: pay.payments,
      invoiceStats: inv.stats,
      invoicePagination: inv.pagination,
      paymentStats: pay.stats,
      paymentPagination: pay.pagination,
    ));
  }

  Future<void> loadMoreInvoices() async {
    final s = state;
    if (s is! BillingLoaded || !s.canLoadMoreInvoices) return;

    final nextPage = (s.invoicePagination?.currentPage ?? 1) + 1;
    final result = await _invoicesRepository.getInvoices(
      page: nextPage,
      perPage: s.invoicePagination?.perPage ?? 30,
    );

    result.when(
      success: (data) {
        emit(BillingLoaded(
          invoices: [...s.invoices, ...data.invoices],
          payments: s.payments,
          invoiceStats: data.stats ?? s.invoiceStats,
          invoicePagination: data.pagination ?? s.invoicePagination,
          paymentStats: s.paymentStats,
          paymentPagination: s.paymentPagination,
        ));
      },
      error: (_) {},
    );
  }

  Future<void> loadMorePayments() async {
    final s = state;
    if (s is! BillingLoaded || !s.canLoadMorePayments) return;

    final nextPage = (s.paymentPagination?.currentPage ?? 1) + 1;
    final result = await _paymentsRepository.getPayments(
      page: nextPage,
      perPage: s.paymentPagination?.perPage ?? 30,
    );

    result.when(
      success: (data) {
        emit(BillingLoaded(
          invoices: s.invoices,
          payments: [...s.payments, ...data.payments],
          invoiceStats: s.invoiceStats,
          invoicePagination: s.invoicePagination,
          paymentStats: data.stats ?? s.paymentStats,
          paymentPagination: data.pagination ?? s.paymentPagination,
        ));
      },
      error: (_) {},
    );
  }

  Future<void> refreshBilling() async {
    await loadBillingData();
  }
}
