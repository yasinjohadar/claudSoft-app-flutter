import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_theme.dart';
import 'package:claudsoft_app/data/repositories/repositories.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/screens/splash_screen.dart';

void main() {
  testWidgets('App loads with splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<AuthRepository>(
            create: (_) => AuthRepositoryImpl(),
          ),
          RepositoryProvider<CategoriesRepository>(
            create: (_) => CategoriesRepositoryImpl(),
          ),
          RepositoryProvider<CoursesRepository>(
            create: (_) => CoursesRepositoryImpl(),
          ),
          RepositoryProvider<ProfileRepository>(
            create: (_) => ProfileRepositoryImpl(),
          ),
        ],
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthCubit>(
              create: (context) => AuthCubit(context.read<AuthRepository>()),
            ),
          ],
          child: MaterialApp(
            title: 'Cloud Soft Academy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child!,
              );
            },
            home: const SplashScreen(),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
  });
}
