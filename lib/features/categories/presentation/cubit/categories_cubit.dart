import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/categories/presentation/cubit/categories_state.dart';

class CategoriesCubit extends Cubit<CategoriesState> {
  final CategoriesRepository _categoriesRepository;

  CategoriesCubit(this._categoriesRepository) : super(CategoriesInitial());

  Future<void> loadCategories() async {
    emit(CategoriesLoading());

    final result = await _categoriesRepository.getCategories();

    result.when(
      success: (categories) => emit(CategoriesLoaded(categories)),
      error: (message) => emit(CategoriesError(message)),
    );
  }
}
