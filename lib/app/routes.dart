import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:unibooker_classify/presentation/screens/common_use/splash/initial_screen.dart';
import 'package:unibooker_classify/presentation/screens/common_use/splash/splash_screen.dart';

import '../core/extensions/workspace.dart';
import '../presentation/screens/auth/login_screen.dart';
import '../presentation/widgets/user/animated_routes/blur_page_routes.dart';

class Routes {
  static const splash = 'splash';
  static const initial = 'initial';
  static const onboarding = 'onboarding';
  static const login = 'login';

  static Route onGenerateRouted(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return BlurredRouter(builder: ((context) => const SplashScreen()));
      case initial:
        return BlurredRouter(builder: ((context) => const InitialScreen()));
      case login:
        return BlurredRouter(builder: ((context) => LoginScreen(fromInside: false,)));
      default:
        return CupertinoPageRoute(builder: (context) => const Scaffold());
    }
  }
}

void goToWithClear(Widget screen) {
  navigatorKey.currentState!.pushAndRemoveUntil(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    ),
    (route) => false, // Clear all previous routes
  );
}

void goToWithReplacement(Widget screen) {
  navigatorKey.currentState!.pushReplacement(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween =
            Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);

        return SlideTransition(
          position: offsetAnimation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    ),
  );
}

Future<void> goTo(Widget screen) async {
  navigatorKey.currentState!.push(
    PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    ),
  );
}

void goBack() {
  navigatorKey.currentState!.pop();
}
