import 'package:flutter/material.dart';

import '../screens/edit_screen.dart';
import '../screens/home_screen.dart';

/// Arguments for the edit screen. A null [todoId] means "create a new task".
class EditArgs {
  const EditArgs({this.todoId});
  final String? todoId;
}

/// Central route table. Every navigation in the app goes through a named
/// route, and [onGenerateRoute] decides which screen and which transition
/// animation to use.
class AppRoutes {
  static const home = '/';
  static const edit = '/edit';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case edit:
        final args = settings.arguments as EditArgs? ?? const EditArgs();
        return _slideUpRoute(EditScreen(todoId: args.todoId), settings);
      case home:
      default:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );
    }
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
            position: Tween(begin: const Offset(0, 0.12), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
