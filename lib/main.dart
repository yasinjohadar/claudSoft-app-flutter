import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_theme.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/data/repositories/repositories.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/auth/auth.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:claudsoft_app/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:claudsoft_app/shared/cubit/navigation_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize API client and load stored token
  await ApiClient.instance.loadToken();

  final themeCubit = ThemeCubit();
  await themeCubit.loadTheme();

  runApp(CloudSoftApp(themeCubit: themeCubit));
}

class CloudSoftApp extends StatelessWidget {
  final ThemeCubit themeCubit;

  const CloudSoftApp({super.key, required this.themeCubit});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        // All repositories use the SAME apiClient instance with shared token
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<CategoriesRepository>(
          create: (_) => CategoriesRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<CoursesRepository>(
          create: (_) => CoursesRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<ProfileRepository>(
          create: (_) => ProfileRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<InvoicesRepository>(
          create: (_) => InvoicesRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<PaymentsRepository>(
          create: (_) => PaymentsRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<NotificationsRepository>(
          create: (_) =>
              NotificationsRepositoryImpl(externalClient: ApiClient.instance),
        ),
        RepositoryProvider<ExternalResourcesRepository>(
          create: (_) => ExternalResourcesRepositoryImpl(
            externalClient: ApiClient.instance,
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: themeCubit),
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<UnreadNotificationsCubit>(
            create: (context) => UnreadNotificationsCubit(
              context.read<NotificationsRepository>(),
            ),
          ),
          BlocProvider<NavigationCubit>(
            create: (context) => NavigationCubit(),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Cloud Soft Academy',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeState.themeMode,
              builder: (context, child) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: child!,
                );
              },
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
