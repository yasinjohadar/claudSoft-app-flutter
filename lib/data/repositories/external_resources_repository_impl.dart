import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';

/// مكتبة الموارد الخارجية — `GET /student/external-resources`
class ExternalResourcesRepositoryImpl implements ExternalResourcesRepository {
  final ApiClient _apiClient;

  ExternalResourcesRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<List<ExternalResourceItem>>> getResources({
    int page = 1,
    String? search,
  }) async {
    try {
      final q = <String, String>{
        'page': '$page',
        'per_page': '24',
      };
      if (search != null && search.trim().isNotEmpty) {
        q['search'] = search.trim();
      }
      final query = q.entries
          .map((e) => '${e.key}=${Uri.encodeQueryComponent(e.value)}')
          .join('&');
      final response = await _apiClient.get(
        '${AppConstants.externalResourcesEndpoint}?$query',
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل الموارد');
      }
      final data = response.data as Map<String, dynamic>;
      final list = data['resources'] as List<dynamic>? ?? [];
      final items = list.map((e) {
        final m = e as Map<String, dynamic>;
        return ExternalResourceItem(
          id: m['id'].toString(),
          title: m['title'] as String? ?? '',
          description: m['description'] as String?,
          resourceType: m['resource_type'] as String? ?? '',
          resourceUrl: m['resource_url'] as String?,
          openUrl: m['open_url'] as String?,
        );
      }).toList();
      return Result.success(items);
    } catch (e) {
      return const Result.error('تعذر تحميل الموارد');
    }
  }
}
