import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../providers/onboarding_provider.dart';

/// Pantalla 2/4 del onboarding: Datos básicos
///
/// Nombre, edad, sexo, peso y altura del usuario
class OnboardingBasicsScreen extends ConsumerStatefulWidget {
  const OnboardingBasicsScreen({super.key});

  @override
  ConsumerState<OnboardingBasicsScreen> createState() =>
      _OnboardingBasicsScreenState();
}

class _OnboardingBasicsScreenState
    extends ConsumerState<OnboardingBasicsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  bool? _isMale;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _handleContinue() {
    if (!_formKey.currentState!.validate()) return;

    if (_isMale == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona tu sexo biológico'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Guardar datos básicos
    ref.read(onboardingControllerProvider.notifier).setBasics(
          name: _nameController.text.trim(),
          age: int.parse(_ageController.text),
          isMale: _isMale!,
          weight: double.parse(_weightController.text),
          height: double.parse(_heightController.text),
        );

    // Navegar al siguiente paso
    context.go('/onboarding/measurements');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paso 2 de 4'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/onboarding/measurements'),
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
                  'Cuéntanos sobre ti',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Necesitamos estos datos para calcular tus métricas',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),

                const SizedBox(height: 32),

                // Nombre
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    hintText: 'Tu nombre',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: Validators.name,
                ),

                const SizedBox(height: 16),

                // Edad
                TextFormField(
                  controller: _ageController,
                  decoration: const InputDecoration(
                    labelText: 'Edad',
                    hintText: '25',
                    suffixText: 'años',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  validator: Validators.age,
                ),

                const SizedBox(height: 24),

                // Sexo biológico
                Text(
                  'Sexo biológico',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Necesario para cálculos de composición corporal',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _SexCard(
                        icon: Icons.male,
                        label: 'Hombre',
                        isSelected: _isMale == true,
                        onTap: () => setState(() => _isMale = true),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SexCard(
                        icon: Icons.female,
                        label: 'Mujer',
                        isSelected: _isMale == false,
                        onTap: () => setState(() => _isMale = false),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Peso
                TextFormField(
                  controller: _weightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso actual',
                    hintText: '70',
                    suffixText: 'kg',
                    prefixIcon: Icon(Icons.monitor_weight_outlined),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.weight,
                ),

                const SizedBox(height: 16),

                // Altura
                TextFormField(
                  controller: _heightController,
                  decoration: const InputDecoration(
                    labelText: 'Altura',
                    hintText: '170',
                    suffixText: 'cm',
                    prefixIcon: Icon(Icons.height_outlined),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: Validators.height,
                ),

                const SizedBox(height: 32),

                // Botón continuar
                ElevatedButton(
                  onPressed: _handleContinue,
                  child: const Text('Continuar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget para selección de sexo
class _SexCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SexCard({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isSelected ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 48,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
