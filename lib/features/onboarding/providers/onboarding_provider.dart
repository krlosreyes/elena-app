import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Estado del onboarding (datos que se van recolectando)
class OnboardingState {
  // Paso 1: Objetivo
  final String? goal;
  
  // Paso 2: Datos básicos
  final String? name;
  final int? age;
  final bool? isMale;
  final double? weight;
  final double? height;
  
  // Paso 3: Medidas y estilo de vida
  final double? neckCm;
  final double? waistCm;
  final double? hipCm;
  final int? workoutDaysPerWeek;
  final String? fastingProtocol;
  
  // Paso 4: Resultados calculados (se calculan antes de mostrar)
  final double? bmr;
  final double? tdee;
  final double? calorieGoal;
  final double? proteinTarget;
  final double? bodyFatPercentage;
  final double? fatMass;
  final double? leanMass;
  final double? targetBodyFat;
  final double? targetLeanMass;
  
  const OnboardingState({
    this.goal,
    this.name,
    this.age,
    this.isMale,
    this.weight,
    this.height,
    this.neckCm,
    this.waistCm,
    this.hipCm,
    this.workoutDaysPerWeek,
    this.fastingProtocol,
    this.bmr,
    this.tdee,
    this.calorieGoal,
    this.proteinTarget,
    this.bodyFatPercentage,
    this.fatMass,
    this.leanMass,
    this.targetBodyFat,
    this.targetLeanMass,
  });
  
  OnboardingState copyWith({
    String? goal,
    String? name,
    int? age,
    bool? isMale,
    double? weight,
    double? height,
    double? neckCm,
    double? waistCm,
    double? hipCm,
    int? workoutDaysPerWeek,
    String? fastingProtocol,
    double? bmr,
    double? tdee,
    double? calorieGoal,
    double? proteinTarget,
    double? bodyFatPercentage,
    double? fatMass,
    double? leanMass,
    double? targetBodyFat,
    double? targetLeanMass,
  }) {
    return OnboardingState(
      goal: goal ?? this.goal,
      name: name ?? this.name,
      age: age ?? this.age,
      isMale: isMale ?? this.isMale,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      neckCm: neckCm ?? this.neckCm,
      waistCm: waistCm ?? this.waistCm,
      hipCm: hipCm ?? this.hipCm,
      workoutDaysPerWeek: workoutDaysPerWeek ?? this.workoutDaysPerWeek,
      fastingProtocol: fastingProtocol ?? this.fastingProtocol,
      bmr: bmr ?? this.bmr,
      tdee: tdee ?? this.tdee,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      proteinTarget: proteinTarget ?? this.proteinTarget,
      bodyFatPercentage: bodyFatPercentage ?? this.bodyFatPercentage,
      fatMass: fatMass ?? this.fatMass,
      leanMass: leanMass ?? this.leanMass,
      targetBodyFat: targetBodyFat ?? this.targetBodyFat,
      targetLeanMass: targetLeanMass ?? this.targetLeanMass,
    );
  }
  
  bool get isStep1Complete => goal != null;
  bool get isStep2Complete => 
      name != null && 
      age != null && 
      isMale != null && 
      weight != null && 
      height != null;
  bool get isStep3Complete => 
      neckCm != null && 
      waistCm != null && 
      (isMale == true || hipCm != null) && 
      workoutDaysPerWeek != null && 
      fastingProtocol != null;
}

/// Controller del onboarding
class OnboardingController extends StateNotifier<OnboardingState> {
  OnboardingController() : super(const OnboardingState());
  
  // Paso 1: Guardar objetivo
  void setGoal(String goal) {
    state = state.copyWith(goal: goal);
  }
  
  // Paso 2: Guardar datos básicos
  void setBasics({
    required String name,
    required int age,
    required bool isMale,
    required double weight,
    required double height,
  }) {
    state = state.copyWith(
      name: name,
      age: age,
      isMale: isMale,
      weight: weight,
      height: height,
    );
  }
  
  // Paso 3: Guardar medidas y estilo de vida
  void setMeasurements({
    required double neckCm,
    required double waistCm,
    double? hipCm,
    required int workoutDaysPerWeek,
    required String fastingProtocol,
  }) {
    state = state.copyWith(
      neckCm: neckCm,
      waistCm: waistCm,
      hipCm: hipCm,
      workoutDaysPerWeek: workoutDaysPerWeek,
      fastingProtocol: fastingProtocol,
    );
  }
  
  // Calcular resultados (antes del paso 4)
  void calculateResults() {
    if (!state.isStep3Complete) return;
    
    // Importar calculators
    final bmr = _calculateBMR();
    final activityFactor = _getActivityFactor();
    final tdee = bmr * activityFactor;
    final calorieGoal = _calculateCalorieGoal(tdee);
    final bodyFatPercentage = _calculateBodyFat();
    final fatMass = state.weight! * (bodyFatPercentage / 100);
    final leanMass = state.weight! - fatMass;
    final proteinTarget = leanMass * 2.0;
    final targetBodyFat = _calculateTargetBodyFat(bodyFatPercentage);
    final targetLeanMass = _calculateTargetLeanMass(leanMass);
    
    state = state.copyWith(
      bmr: bmr,
      tdee: tdee,
      calorieGoal: calorieGoal,
      proteinTarget: proteinTarget,
      bodyFatPercentage: bodyFatPercentage,
      fatMass: fatMass,
      leanMass: leanMass,
      targetBodyFat: targetBodyFat,
      targetLeanMass: targetLeanMass,
    );
  }
  
  // Helpers privados (fórmulas simplificadas aquí)
  double _calculateBMR() {
    final weight = state.weight!;
    final height = state.height!;
    final age = state.age!;
    final isMale = state.isMale!;
    
    final base = (10 * weight) + (6.25 * height) - (5 * age);
    return isMale ? base + 5 : base - 161;
  }
  
  double _getActivityFactor() {
    final days = state.workoutDaysPerWeek!;
    if (days <= 1) return 1.2;
    if (days <= 2) return 1.375;
    if (days <= 4) return 1.55;
    if (days <= 6) return 1.725;
    return 1.9;
  }
  
  double _calculateCalorieGoal(double tdee) {
    final goal = state.goal!;
    switch (goal) {
      case 'lose_fat':
        return tdee - 500;
      case 'gain_muscle':
        return tdee + 300;
      case 'recomposition':
      default:
        return tdee - 200;
    }
  }
  
  double _calculateBodyFat() {
    final height = state.height!;
    final waist = state.waistCm!;
    final neck = state.neckCm!;
    final hip = state.hipCm;
    final isMale = state.isMale!;
    
    // Navy Method simplificado
    if (isMale) {
      final value = (86.010 * (waist - neck).abs() / height) - 450;
      return value.clamp(5.0, 50.0);
    } else {
      final hipValue = hip ?? waist;
      final value = (163.205 * (waist + hipValue - neck) / height) - 450;
      return value.clamp(10.0, 60.0);
    }
  }
  
  double _calculateTargetBodyFat(double current) {
    final goal = state.goal!;
    final isMale = state.isMale!;
    
    if (goal == 'lose_fat') {
      return isMale ? 12.0 : 20.0;
    } else if (goal == 'gain_muscle') {
      return current;
    } else {
      return isMale ? 15.0 : 23.0;
    }
  }
  
  double _calculateTargetLeanMass(double current) {
    final goal = state.goal!;
    const weeks = 12;
    
    if (goal == 'gain_muscle') {
      return current + (0.2 * weeks);
    } else if (goal == 'recomposition') {
      return current + (0.1 * weeks);
    }
    return current;
  }
  
  // Reset estado
  void reset() {
    state = const OnboardingState();
  }
}

/// Provider del controller
final onboardingControllerProvider = 
    StateNotifierProvider<OnboardingController, OnboardingState>((ref) {
  return OnboardingController();
});
