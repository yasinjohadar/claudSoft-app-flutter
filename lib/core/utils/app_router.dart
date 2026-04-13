import 'package:flutter/material.dart';

/// Navigation helper for the application
class AppRouter {
  AppRouter._();

  // Route names
  static const String splash = '/splash';
  static const String login = '/login';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String courses = '/courses';
  static const String courseDetails = '/course-details';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';

  // Generate routes
  static Route<dynamic>? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildRoute(settings, const Scaffold());
      case login:
        return _buildRoute(settings, const Scaffold());
      case home:
        return _buildRoute(settings, const Scaffold());
      case categories:
        return _buildRoute(settings, const Scaffold());
      case courses:
        return _buildRoute(settings, const Scaffold());
      case courseDetails:
        return _buildRoute(settings, const Scaffold());
      case profile:
        return _buildRoute(settings, const Scaffold());
      case editProfile:
        return _buildRoute(settings, const Scaffold());
      default:
        return _buildRoute(settings, const Scaffold());
    }
  }

  static PageRouteBuilder _buildRoute(RouteSettings settings, Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, animation, __, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      settings: settings,
    );
  }

  // Navigation helpers
  static void pushNamed(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamed(context, routeName, arguments: arguments);
  }

  static void pushReplacementNamed(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
  }

  static void pushAndRemoveUntil(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  static void pop(BuildContext context) {
    Navigator.pop(context);
  }
}
