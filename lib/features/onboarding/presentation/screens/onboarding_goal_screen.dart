import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/onboarding_provider.dart';

/// Pantalla 1/4 del onboarding: Selección de objetivo
///
/// Usuario elige entre perder grasa, ganar músculo o recomposición
class OnboardingGoalScreen extends ConsumerStatefulWidget {
  const OnboardingGoalScreen({super.key});

  @override
  ConsumerState<OnboardingGoalScreen> createState() =>
      _OnboardingGoalScreenState();
}

class _OnboardingGoalScreenState extends ConsumerState<OnboardingGoalScreen> {
  String? _selectedGoal;

  void _handleContinue() {
    if (_selectedGoal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un objetivo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Guardar objetivo en estado
    ref.read(onboardingControllerProvider.notifier).setGoal(_selectedGoal!);

    // Navegar al siguiente paso
    context.go('/onboarding/basics');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paso 1 de 4'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Título y subtítulo
              Text(
                '¿Cuál es tu objetivo?',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Esto nos ayudará a personalizar tu plan',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),

              const SizedBox(height: 32),

              // Opciones de objetivo
              Expanded(
                child: ListView(
                  children: [
                    _GoalCard(
                      icon: Icons.trending_down,
                      title: 'Perder Grasa',
                      description:
                          'Reducir % de grasa corporal manteniendo músculo',
                      value: 'lose_fat',
                      isSelected: _selectedGoal == 'lose_fat',
                      onTap: () => setState(() => _selectedGoal = 'lose_fat'),
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 16),
                    _GoalCard(
                      icon: Icons.trending_up,
                      title: 'Ganar Músculo',
                      description:
                          'Aumentar masa muscular con superávit controlado',
                      value: 'gain_muscle',
                      isSelected: _selectedGoal == 'gain_muscle',
                      onTap: () =>
                          setState(() => _selectedGoal = 'gain_muscle'),
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 16),
                    _GoalCard(
                      icon: Icons.sync_alt,
                      title: 'Recomposición',
                      description:
                          'Perder grasa Y ganar músculo simultáneamente (recomendado)',
                      value: 'recomposition',
                      isSelected: _selectedGoal == 'recomposition',
                      onTap: () =>
                          setState(() => _selectedGoal = 'recomposition'),
                      color: AppColors.primary,
                      isRecommended: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Botón continuar
              ElevatedButton(
                onPressed: _handleContinue,
                child: const Text('Continuar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget de tarjeta para cada opción de objetivo
class _GoalCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;
  final Color color;
  final bool isRecommended;

  const _GoalCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.isSelected,
    required this.onTap,
    required this.color,
    this.isRecommended = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected ? color : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Ícono
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Título y badge recomendado
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? color
                                        : AppColors.textPrimary,
                                  ),
                            ),
                            if (isRecommended) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.success.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'RECOMENDADO',
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Checkbox
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? color : AppColors.border,
                        width: 2,
                      ),
                      color: isSelected ? color : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Descripción
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
