import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_goal_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_basics_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_measurements_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_results_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/fasting/presentation/screens/fasting_timer_screen.dart';
import '../../features/nutrition/presentation/screens/meal_register_screen.dart';
import '../../features/workout/presentation/screens/workout_register_screen.dart';
import '../../features/body_composition/presentation/screens/weekly_checkin_screen.dart';
import '../../features/history/presentation/screens/history_screen.dart';

/// Provider del router de la aplicación
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      // Verificar si el usuario está autenticado
      final user = FirebaseAuth.instance.currentUser;
      final isAuth = user != null;

      // Rutas públicas (no requieren autenticación)
      final publicRoutes = ['/login', '/register'];
      final isPublicRoute = publicRoutes.contains(state.matchedLocation);

      // Si no está autenticado y intenta acceder a ruta privada
      if (!isAuth && !isPublicRoute) {
        return '/login';
      }

      // Si está autenticado e intenta acceder a login/register
      if (isAuth && isPublicRoute) {
        return '/dashboard';
      }

      return null; // No redirigir
    },
    routes: [
      // Auth routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // Onboarding routes
      GoRoute(
        path: '/onboarding/goal',
        builder: (context, state) => const OnboardingGoalScreen(),
      ),
      GoRoute(
        path: '/onboarding/basics',
        builder: (context, state) => const OnboardingBasicsScreen(),
      ),
      GoRoute(
        path: '/onboarding/measurements',
        builder: (context, state) => const OnboardingMeasurementsScreen(),
      ),
      GoRoute(
        path: '/onboarding/results',
        builder: (context, state) => const OnboardingResultsScreen(),
      ),

      // Main app routes
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/fasting',
        builder: (context, state) => const FastingTimerScreen(),
      ),
      GoRoute(
        path: '/register-meal',
        builder: (context, state) => const MealRegisterScreen(),
      ),
      GoRoute(
        path: '/register-workout',
        builder: (context, state) => const WorkoutRegisterScreen(),
      ),
      GoRoute(
        path: '/weekly-checkin',
        builder: (context, state) => const WeeklyCheckinScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Página no encontrada: ${state.matchedLocation}'),
      ),
    ),
  );
});
