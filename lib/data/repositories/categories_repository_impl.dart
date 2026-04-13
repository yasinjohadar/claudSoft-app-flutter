import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/data/mock/mock.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Implementation of CategoriesRepository using Laravel API
class CategoriesRepositoryImpl implements CategoriesRepository {
  final ApiClient _apiClient;

  CategoriesRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<List<CategoryEntity>>> getCategories() async {
    try {
      // Call GET /api/student/catalog or categories endpoint
      // Try the catalog endpoint first as it might include categories
      final response = await _apiClient.get(AppConstants.catalogEndpoint);

      if (response.isUnauthorized) {
        return _getMockCategories();
      }

      if (response.success && response.data != null) {
        final raw = response.data;
        final List<dynamic> dataList;
        if (raw is Map && raw.containsKey('courses')) {
          dataList = raw['courses'] as List<dynamic>;
        } else if (raw is List) {
          dataList = raw;
        } else {
          dataList = [];
        }
        // Extract unique categories from courses
        final categoriesMap = <String, CategoryEntity>{};
        for (final item in dataList) {
          final json = item as Map<String, dynamic>;
          final categoryId = json['category_id']?.toString() ?? '';
          final categoryName = json['category'] is String
              ? json['category']
              : json['category']?['name'] ?? 'أخرى';

          if (categoryId.isNotEmpty && !categoriesMap.containsKey(categoryId)) {
            categoriesMap[categoryId] = CategoryEntity(
              id: categoryId,
              name: categoryName,
              coursesCount: 0,
            );
          }
        }

        if (categoriesMap.isNotEmpty) {
          return Result.success(categoriesMap.values.toList());
        }
      }

      // Fallback to mock data if API doesn't return categories
      return _getMockCategories();
    } catch (e) {
      // Fallback to mock on connection error
      return _getMockCategories();
    }
  }

  @override
  Future<Result<CategoryEntity>> getCategoryById(String id) async {
    try {
      final response = await _apiClient.get('${AppConstants.catalogEndpoint}/$id');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        return Result.success(
          CategoryEntity(
            id: data['id'].toString(),
            name: data['name'] ?? data['title'] ?? '',
            coursesCount: data['courses_count'] ?? 0,
          ),
        );
      }

      return _getMockCategoryById(id);
    } catch (e) {
      return _getMockCategoryById(id);
    }
  }

  // Fallback to mock data
  Future<Result<List<CategoryEntity>>> _getMockCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Result.success(MockCategories.categories);
  }

  Future<Result<CategoryEntity>> _getMockCategoryById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final category = MockCategories.categories.firstWhere(
        (c) => c.id == id,
        orElse: () => throw Exception('Category not found'),
      );
      return Result.success(category);
    } catch (e) {
      return Result.error('القسم غير موجود');
    }
  }
}
