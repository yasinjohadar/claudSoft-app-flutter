import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Implementation of PaymentsRepository using Laravel API
class PaymentsRepositoryImpl implements PaymentsRepository {
  final ApiClient _apiClient;

  PaymentsRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<PaymentsListResult>> getPayments({
    int page = 1,
    int perPage = 30,
    String? status,
  }) async {
    try {
      final q = <String, String>{
        'page': '$page',
        'per_page': '$perPage',
      };
      if (status != null && status.isNotEmpty) {
        q['status'] = status;
      }
      final query = q.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      final response =
          await _apiClient.get('${AppConstants.paymentsEndpoint}?$query');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final paymentsList = data['payments'] as List<dynamic>? ?? [];

        final payments = paymentsList
            .map(
              (json) => PaymentEntity.fromJson(json as Map<String, dynamic>),
            )
            .toList();

        PaymentStats? stats;
        final statsRaw = data['stats'];
        if (statsRaw is Map<String, dynamic>) {
          stats = PaymentStats.fromJson(statsRaw);
        }

        PaginationMeta? pagination;
        final pagRaw = data['pagination'];
        if (pagRaw is Map<String, dynamic>) {
          pagination = PaginationMeta.fromJson(pagRaw);
        }

        return Result.success(PaymentsListResult(
          payments: payments,
          stats: stats,
          pagination: pagination,
        ));
      }

      return Result.success(
        const PaymentsListResult(payments: []),
      );
    } catch (e) {
      return Result.error('فشل تحميل المدفوعات');
    }
  }

  @override
  Future<Result<PaymentEntity>> getPaymentById(String id) async {
    try {
      final response =
          await _apiClient.get('${AppConstants.paymentsEndpoint}/$id');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final pay = data['payment'] as Map<String, dynamic>?;
        if (pay != null) {
          return Result.success(PaymentEntity.fromJson(pay));
        }
        if (!data.containsKey('payment')) {
          return Result.success(PaymentEntity.fromJson(data));
        }
      }

      return Result.error('الدفعة غير موجودة');
    } catch (e) {
      return Result.error('فشل تحميل الدفعة');
    }
  }
}
