// lib/app/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:parent_app/presentations/admin/admin_dashboard.dart';
import 'package:parent_app/presentations/drivers/driver_dashboard.dart';
import 'package:parent_app/presentations/parent/addchild_screen.dart';
import 'package:parent_app/presentations/parent/child_details_screen.dart';

import '../../presentations/admin/admin_buses_screen.dart';
import '../../presentations/admin/admin_home.dart';
import '../../presentations/auth/login_screen.dart';
import '../../presentations/auth/register_screen.dart';
import '../../presentations/drivers/driver_number_screen.dart';
import '../../presentations/onborading_screen/onboarding_screen.dart';
import '../../presentations/parent/parent_dashboard.dart';
import '../../presentations/splash_screen/splash_screen.dart';


class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => LoginScreen()),
      GoRoute(path: '/RegisterScreen', builder: (_, __) => RegisterScreen()),
      GoRoute(path: '/AdminDashboard', builder: (_, __) => AdminDashboard()),
      GoRoute(path: '/parent_dashboard', builder: (_, __) => ParentDashboard()),
      GoRoute(path: "/addChild_screen",builder: (_, __) => AddChildScreen(),),
      GoRoute(path: "/AdminBusesScreen", builder: (_, __) => AdminBusesScreen()),
      GoRoute(path: "/admin_home", builder: (_, __) => AdminHome()),
      GoRoute(path: "/DriverNumberScreen", builder: (_, __) => DriverNumberScreen()),
      GoRoute(path: '/driverDashboard/:id', builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DriverDashboard(id:  id,);
        },
      ),
    ],
  );
}
