import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import 'package:elena_app/core/constants/elena_constants.dart';
import '../../providers/onboarding_provider.dart';

/// Pantalla 3/4 del onboarding: Medidas corporales y estilo de vida
///
/// Circunferencias (cuello, cintura, cadera), días de ejercicio y protocolo de ayuno
class OnboardingMeasurementsScreen extends ConsumerStatefulWidget {
  const OnboardingMeasurementsScreen({super.key});

  @override
  ConsumerState<OnboardingMeasurementsScreen> createState() =>
      _OnboardingMeasurementsScreenState();
}

class _OnboardingMeasurementsScreenState
    extends ConsumerState<OnboardingMeasurementsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _neckController = TextEditingController();
  final _waistController = TextEditingController();
  final _hipController = TextEditingController();

  int _workoutDays = 3;
  String _fastingProtocol = '16:8';

  @override
  void dispose() {
    _neckController.dispose();
    _waistController.dispose();
    _hipController.dispose();
    super.dispose();
  }

  void _handleContinue() {
    if (!_formKey.currentState!.validate()) return;

    // Obtener estado actual para saber si es mujer
    final state = ref.read(onboardingControllerProvider);
    final isMale = state.isMale ?? true;

    // Guardar medidas y estilo de vida
    ref.read(onboardingControllerProvider.notifier).setMeasurements(
          neckCm: double.parse(_neckController.text),
          waistCm: double.parse(_waistController.text),
          hipCm: !isMale && _hipController.text.isNotEmpty
              ? double.parse(_hipController.text)
              : null,
          workoutDaysPerWeek: _workoutDays,
          fastingProtocol: _fastingProtocol,
        );

    // Calcular resultados antes de mostrar pantalla final
    ref.read(onboardingControllerProvider.notifier).calculateResults();

    // Navegar a pantalla de resultados
    context.go('/onboarding/results');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final isMale = state.isMale ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Paso 3 de 4'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/basics'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Título
                Text(
                  'Medidas corporales',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Para calcular tu % de grasa corporal con el Navy Method',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),

                const SizedBox(height: 24),

                // Guía de medición
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.info.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.info.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: AppColors.info, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Cómo medir correctamente',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.info,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '• Cuello: Parte más angosta\n'
                        '• Cintura: A nivel del ombligo\n'
                        '${!isMale ? '• Cadera: Parte más ancha\n' : ''}'
                        '• Usa una cinta métrica flexible',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.info,
                            ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Cuello
                TextFormField(
                  controller: _neckController,
                  decoration: const InputDecoration(
                    labelText: 'Circunferencia del cuello',
                    hintText: '35',
                    suffixText: 'cm',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      Validators.circumference(value, 'Cuello'),
                ),

                const SizedBox(height: 16),

                // Cintura
                TextFormField(
                  controller: _waistController,
                  decoration: const InputDecoration(
                    labelText: 'Circunferencia de cintura',
                    hintText: '80',
                    suffixText: 'cm',
                    helperText: 'A nivel del ombligo',
                    prefixIcon: Icon(Icons.straighten),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) =>
                      Validators.circumference(value, 'Cintura'),
                ),

                // Cadera (solo mujeres)
                if (!isMale) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _hipController,
                    decoration: const InputDecoration(
                      labelText: 'Circunferencia de cadera',
                      hintText: '95',
                      suffixText: 'cm',
                      helperText: 'Parte más ancha',
                      prefixIcon: Icon(Icons.straighten),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) =>
                        Validators.circumference(value, 'Cadera'),
                  ),
                ],

                const SizedBox(height: 32),

                // Días de ejercicio
                Text(
                  'Estilo de vida',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                Text(
                  '¿Cuántos días por semana haces ejercicio?',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '$_workoutDays días/semana',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Slider(
                  value: _workoutDays.toDouble(),
                  min: 2,
                  max: 7,
                  divisions: 5,
                  label: '$_workoutDays días',
                  onChanged: (value) =>
                      setState(() => _workoutDays = value.toInt()),
                ),

                const SizedBox(height: 24),

                // Protocolo de ayuno
                Text(
                  'Protocolo de ayuno intermitente',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),

                ...ElenaConstants.fastingProtocols.map((protocol) {
                  final hours = ElenaConstants.fastingHours[protocol]!;
                  final eatWindow = 24 - hours;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: RadioListTile<String>(
                      title: Text(
                        protocol == 'omad'
                            ? 'OMAD (Una comida al día)'
                            : protocol,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                          '$hours horas ayuno / $eatWindow horas alimentación'),
                      value: protocol,
                      groupValue: _fastingProtocol,
                      onChanged: (value) =>
                          setState(() => _fastingProtocol = value!),
                      activeColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: _fastingProtocol == protocol
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 32),

                // Botón continuar
                ElevatedButton(
                  onPressed: _handleContinue,
                  child: const Text('Ver mis resultados'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
