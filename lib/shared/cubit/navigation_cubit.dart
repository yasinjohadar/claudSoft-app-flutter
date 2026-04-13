import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit to manage global navigation state (active tab index)
class NavigationCubit extends Cubit<int> {
  NavigationCubit() : super(0);

  /// Change the current tab index
  void setIndex(int index) => emit(index);

  /// Reset to home tab
  void reset() => emit(0);
}
