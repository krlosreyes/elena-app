import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/models/user_profile.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../providers/onboarding_provider.dart';

/// Pantalla 4/4 del onboarding: Resultados calculados
///
/// Muestra BMR, TDEE, calorías objetivo, composición corporal y crea perfil
class OnboardingResultsScreen extends ConsumerStatefulWidget {
  const OnboardingResultsScreen({super.key});

  @override
  ConsumerState<OnboardingResultsScreen> createState() =>
      _OnboardingResultsScreenState();
}

class _OnboardingResultsScreenState
    extends ConsumerState<OnboardingResultsScreen> {
  bool _isCreatingProfile = false;

  Future<void> _handleFinish() async {
    setState(() => _isCreatingProfile = true);

    try {
      // Obtener estado completo del onboarding
      final state = ref.read(onboardingControllerProvider);
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw 'Usuario no autenticado';
      }

      // Crear perfil de usuario
      final profile = UserProfile(
        uid: currentUser.uid,
        email: currentUser.email ?? '',
        name: state.name!,
        age: state.age!,
        isMale: state.isMale!,
        goal: state.goal!,
        workoutDaysPerWeek: state.workoutDaysPerWeek!,
        fastingProtocol: state.fastingProtocol!,
        initialWeight: state.weight!,
        heightCm: state.height!,
        neckCm: state.neckCm!,
        waistCm: state.waistCm!,
        hipCm: state.hipCm,
        bmr: state.bmr!,
        tdee: state.tdee!,
        calorieGoal: state.calorieGoal!,
        proteinTarget: state.proteinTarget!,
        initialBodyFatPercentage: state.bodyFatPercentage!,
        initialFatMass: state.fatMass!,
        initialLeanMass: state.leanMass!,
        targetBodyFat: state.targetBodyFat!,
        targetLeanMass: state.targetLeanMass!,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Guardar en Firestore
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.createUserProfile(profile);

      // Limpiar estado de onboarding
      ref.read(onboardingControllerProvider.notifier).reset();

      if (mounted) {
        // Navegar al dashboard
        context.go('/dashboard');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear perfil: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCreatingProfile = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paso 4 de 4 - Tus Resultados'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Título celebratorio
              Text(
                '¡Todo listo, ${state.name}!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Aquí está tu plan personalizado de recomposición corporal',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 32),

              // Composición corporal actual
              _SectionCard(
                title: 'Tu Composición Corporal Actual',
                icon: Icons.pie_chart_outline,
                color: AppColors.primary,
                children: [
                  _MetricRow(
                    label: 'Grasa corporal',
                    value: '${state.bodyFatPercentage!.toStringAsFixed(1)}%',
                    sublabel: '${state.fatMass!.toStringAsFixed(1)} kg',
                    color: AppColors.error,
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Masa magra (músculo)',
                    value: '${state.leanMass!.toStringAsFixed(1)} kg',
                    color: AppColors.success,
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Peso total',
                    value: '${state.weight!.toStringAsFixed(1)} kg',
                    color: AppColors.textPrimary,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Metas
              _SectionCard(
                title: 'Tus Metas (12 semanas)',
                icon: Icons.flag_outlined,
                color: AppColors.success,
                children: [
                  _MetricRow(
                    label: 'Meta de grasa',
                    value: '${state.targetBodyFat!.toStringAsFixed(1)}%',
                    sublabel:
                        '${(state.targetBodyFat! - state.bodyFatPercentage!).toStringAsFixed(1)}% menos',
                    color: AppColors.error,
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Meta de músculo',
                    value: '${state.targetLeanMass!.toStringAsFixed(1)} kg',
                    sublabel:
                        '+${(state.targetLeanMass! - state.leanMass!).toStringAsFixed(1)} kg',
                    color: AppColors.success,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Plan nutricional
              _SectionCard(
                title: 'Tu Plan Nutricional',
                icon: Icons.restaurant_outlined,
                color: AppColors.warning,
                children: [
                  _MetricRow(
                    label: 'Metabolismo basal (BMR)',
                    value: '${state.bmr!.toStringAsFixed(0)} cal',
                    sublabel: 'Calorías que quemas en reposo',
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Gasto total (TDEE)',
                    value: '${state.tdee!.toStringAsFixed(0)} cal',
                    sublabel: 'Con tu nivel de actividad',
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Calorías objetivo',
                    value: '${state.calorieGoal!.toStringAsFixed(0)} cal/día',
                    sublabel: 'Para lograr tu meta',
                    color: AppColors.primary,
                    isBold: true,
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Proteína objetivo',
                    value: '${state.proteinTarget!.toStringAsFixed(0)} g/día',
                    sublabel: 'Para preservar/ganar músculo',
                    color: AppColors.primary,
                    isBold: true,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Protocolo de ayuno
              _SectionCard(
                title: 'Tu Protocolo de Ayuno',
                icon: Icons.timer_outlined,
                color: AppColors.info,
                children: [
                  _MetricRow(
                    label: 'Protocolo seleccionado',
                    value: state.fastingProtocol!,
                    sublabel:
                        '${state.fastingProtocol == 'omad' ? '23' : state.fastingProtocol!.split(':')[0]} horas de ayuno',
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Mensaje motivacional
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.success.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 48,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '¡Estás a punto de comenzar tu transformación!',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Elena te acompañará cada día con tracking inteligente, '
                      'ajustes personalizados y gamificación para mantener tu motivación.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Botón comenzar
              ElevatedButton(
                onPressed: _isCreatingProfile ? null : _handleFinish,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                ),
                child: _isCreatingProfile
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Comenzar mi transformación',
                        style: TextStyle(fontSize: 16),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget de tarjeta de sección
class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Widget de fila de métrica
class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final String? sublabel;
  final Color? color;
  final bool isBold;

  const _MetricRow({
    required this.label,
    required this.value,
    this.sublabel,
    this.color,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                if (sublabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    sublabel!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textHint,
                          fontSize: 11,
                        ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                  color: color ?? AppColors.textPrimary,
                ),
          ),
        ],
      ),
    );
  }
}
