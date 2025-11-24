import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:elena_app/core/theme/app_theme.dart'; // ✅ CAMBIO
import 'package:elena_app/core/router/app_router.dart'; // ✅ CAMBIO

/// Aplicación principal Elena
///
/// Configura el MaterialApp con tema personalizado y router
class ElenaApp extends ConsumerWidget {
  const ElenaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Obtener router desde provider
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      // Configuración general
      title: 'Elena - Recomposición Corporal',
      debugShowCheckedModeBanner: false,

      // Tema personalizado con colores Elena
      theme: AppTheme.lightTheme,

      // Configuración de router (GoRouter)
      routerConfig: router,

      // Locale español
      locale: const Locale('es', 'ES'),
    );
  }
}
