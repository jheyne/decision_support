import 'dart:math';
import 'field_info.dart';

/// Result of an optimization run
class OptimizationResult {
  final Map<FieldInfo, dynamic> optimalValues;
  final double objectiveValue;
  final int evaluations;

  OptimizationResult({
    required this.optimalValues,
    required this.objectiveValue,
    required this.evaluations,
  });
}

/// Engine for running optimization algorithms
class OptimizerEngine {
  /// Run grid search optimization
  static Future<OptimizationResult> gridSearch({
    required Function modelFactory,
    required FieldInfo objectiveField,
    required bool minimize,
    required Map<FieldInfo, (num, num)> variableBounds,
    required int stepsPerVariable,
    required void Function(MemberAccess, FieldInfo, dynamic) fieldSetter,
    required dynamic Function(MemberAccess, FieldInfo) fieldGetter,
  }) async {
    Map<FieldInfo, dynamic>? bestValues;
    double? bestScore;
    int evaluations = 0;

    // Generate all combinations
    await _generateCombinationsAsync(
      variableBounds,
      stepsPerVariable,
      (values) async {
        final model = modelFactory();

        // Set variable values
        values.forEach((fieldInfo, value) {
          fieldSetter(model, fieldInfo, value);
        });

        // Evaluate objective
        final result = fieldGetter(model, objectiveField);
        if (result == null) {
          throw Exception(
              'Objective field "$objectiveField" returned null. Check if the field exists and is properly implemented.');
        }
        final score = (result as num).toDouble();
        evaluations++;

        // Track best
        if (bestScore == null ||
            (minimize && score < bestScore!) ||
            (!minimize && score > bestScore!)) {
          bestScore = score;
          bestValues = Map.from(values);
        }

        // Yield control periodically
        if (evaluations % 100 == 0) {
          await Future.delayed(Duration.zero);
        }
      },
    );

    return OptimizationResult(
      optimalValues: bestValues ?? {},
      objectiveValue: bestScore ?? 0.0,
      evaluations: evaluations,
    );
  }

  /// Run random search optimization
  static Future<OptimizationResult> randomSearch({
    required Function modelFactory,
    required FieldInfo objectiveField,
    required bool minimize,
    required Map<FieldInfo, (num, num)> variableBounds,
    required int samples,
    required void Function(MemberAccess, FieldInfo, dynamic) fieldSetter,
    required dynamic Function(MemberAccess, FieldInfo) fieldGetter,
  }) async {
    final random = Random();
    Map<FieldInfo, dynamic>? bestValues;
    double? bestScore;

    for (int i = 0; i < samples; i++) {
      final values = <FieldInfo, dynamic>{};

      // Generate random values within bounds
      variableBounds.forEach((name, bounds) {
        final min = bounds.$1.toDouble();
        final max = bounds.$2.toDouble();
        values[name] = min + random.nextDouble() * (max - min);
      });

      final model = modelFactory()();

      // Set variable values
      values.forEach((fieldInfo, value) {
        fieldSetter(model, fieldInfo, value);
      });

      // Evaluate objective
      final result = fieldGetter(model, objectiveField);
      if (result == null) {
        throw Exception(
            'Objective field "$objectiveField" returned null. Check if the field exists and is properly implemented.');
      }
      final score = (result as num).toDouble();

      // Track best
      if (bestScore == null ||
          (minimize && score < bestScore) ||
          (!minimize && score > bestScore)) {
        bestScore = score;
        bestValues = Map.from(values);
      }

      // Yield control periodically to keep UI responsive
      if (i % 100 == 0) {
        await Future.delayed(Duration.zero);
      }
    }

    return OptimizationResult(
      optimalValues: bestValues ?? {},
      objectiveValue: bestScore ?? 0.0,
      evaluations: samples,
    );
  }

  /// Generate all combinations for grid search (async version)
  static Future<void> _generateCombinationsAsync(
    Map<FieldInfo, (num, num)> bounds,
    int steps,
    Future<void> Function(Map<FieldInfo, dynamic>) callback,
  ) async {
    final variables = bounds.keys.toList();
    final values = <FieldInfo, dynamic>{};

    Future<void> recurse(int index) async {
      if (index >= variables.length) {
        await callback(values);
        return;
      }

      final varName = variables[index];
      final (min, max) = bounds[varName]!;
      final minD = min.toDouble();
      final maxD = max.toDouble();

      for (int i = 0; i < steps; i++) {
        final t = steps > 1 ? i / (steps - 1) : 0.5;
        values[varName] = minD + t * (maxD - minD);
        await recurse(index + 1);
      }
    }

    await recurse(0);
  }
}
