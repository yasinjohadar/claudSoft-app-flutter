import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Implementation of InvoicesRepository using Laravel API
class InvoicesRepositoryImpl implements InvoicesRepository {
  final ApiClient _apiClient;

  InvoicesRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<InvoicesListResult>> getInvoices({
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
          await _apiClient.get('${AppConstants.invoicesEndpoint}?$query');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final invoicesList = data['invoices'] as List<dynamic>? ?? [];

        final invoices = invoicesList
            .map((json) => InvoiceEntity.fromJson(json as Map<String, dynamic>))
            .toList();

        InvoiceStats? stats;
        final statsRaw = data['stats'];
        if (statsRaw is Map<String, dynamic>) {
          stats = InvoiceStats.fromJson(statsRaw);
        }

        PaginationMeta? pagination;
        final pagRaw = data['pagination'];
        if (pagRaw is Map<String, dynamic>) {
          pagination = PaginationMeta.fromJson(pagRaw);
        }

        return Result.success(InvoicesListResult(
          invoices: invoices,
          stats: stats,
          pagination: pagination,
        ));
      }

      return Result.success(
        const InvoicesListResult(invoices: []),
      );
    } catch (e) {
      return Result.error('فشل تحميل الفواتير');
    }
  }

  @override
  Future<Result<InvoiceEntity>> getInvoiceById(String id) async {
    try {
      final response =
          await _apiClient.get('${AppConstants.invoicesEndpoint}/$id');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final inv = data['invoice'] as Map<String, dynamic>?;
        if (inv != null) {
          return Result.success(InvoiceEntity.fromJson(inv));
        }
        if (!data.containsKey('invoice')) {
          return Result.success(InvoiceEntity.fromJson(data));
        }
      }

      return Result.error('الفاتورة غير موجودة');
    } catch (e) {
      return Result.error('فشل تحميل الفاتورة');
    }
  }
}
