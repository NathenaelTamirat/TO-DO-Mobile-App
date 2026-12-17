import 'package:flutter/material.dart';

import '../screens/detail_screen.dart';
import '../screens/home_screen.dart';

/// Central route table. Every navigation in the app goes through a named
/// route, and [onGenerateRoute] decides which screen and which transition
/// animation to use.
///
/// Routes:
/// * `/`           – todo list
/// * `/todo/new`   – detail screen for a new todo
/// * `/todo/:id`   – detail screen for an existing todo
class AppRoutes {
  static const home = '/';
  static const newTodo = '/todo/new';
  static String todo(String id) => '/todo/${Uri.encodeComponent(id)}';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final segments = Uri.parse(settings.name ?? home).pathSegments;

    if (segments.length == 2 && segments[0] == 'todo') {
      final id = segments[1];
      return _slideUpRoute(
        TodoDetailScreen(todoId: id == 'new' ? null : id),
        settings,
      );
    }
    return MaterialPageRoute(
      builder: (_) => const HomeScreen(),
      settings: const RouteSettings(name: home),
    );
  }

  /// When the app is opened directly at `/todo/...` (e.g. a web URL), put the
  /// list underneath so the back button returns to it.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    final homeRoute = onGenerateRoute(const RouteSettings(name: home));
    if (initialRoute == home || initialRoute.isEmpty) return [homeRoute];
    return [homeRoute, onGenerateRoute(RouteSettings(name: initialRoute))];
  }

  /// Custom transition: the new screen slides up from the bottom while
  /// fading in; the reverse plays when going back.
  static Route<T> _slideUpRoute<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.12),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
