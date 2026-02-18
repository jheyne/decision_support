import 'package:decision_support/decision_support.dart';

// part 'example_usage.g.dart';

/// Example class demonstrating the decision support system
@Role.variable
class ExampleDecisionModel {
  @Role.variable
  @Role.chance
  @Units('meters')
  double height = 1.75;

  @Role.variable
  @Role.chance
  @Units('kg')
  double weight = 70.0;

  @Role.variable
  @Units('years')
  int age = 25;

  @Role.variable
  bool isActive = true;

  /// This method depends on height and weight fields
  @Role.variable
  double calculateBMI() {
    return weight / (height * height);
  }

  /// This method depends on age and isActive fields
  @Role.variable
  String getStatus() {
    if (age < 18) {
      return 'Minor';
    } else if (age >= 65) {
      return 'Senior';
    } else if (isActive) {
      return 'Active Adult';
    } else {
      return 'Inactive Adult';
    }
  }

  /// This method depends on height, weight, and age fields
  @Role.variable
  String getHealthRecommendation() {
    final bmi = calculateBMI();
    final status = getStatus();
    print('status: $status');
    print('bmi: $bmi');

    if (bmi < 18.5) {
      return 'Underweight - Consider gaining weight';
    } else if (bmi <= 24.9) {
      return 'Normal weight - Maintain current lifestyle';
    } else if (bmi <= 29.9) {
      return 'Overweight - Consider diet and exercise';
    } else {
      return 'Obese - Consult healthcare provider';
    }
  }

  /// This method has complex dependencies
  @Role.variable
  Map<String, dynamic> getFullProfile() {
    return {
      'bmi': calculateBMI(),
      'status': getStatus(),
      'recommendation': getHealthRecommendation(),
      'height': height,
      'weight': weight,
      'age': age,
      'isActive': isActive,
    };
  }
}

void main() {
  final model = ExampleDecisionModel();

  print('Height: ${model.height} meters');
  print('Weight: ${model.weight} kg');
  print('Age: ${model.age} years');
  print('BMI: ${model.calculateBMI().toStringAsFixed(2)}');
  print('Status: ${model.getStatus()}');
  print('Recommendation: ${model.getHealthRecommendation()}');

  final profile = model.getFullProfile();
  print('\nFull Profile:');
  profile.forEach((key, value) {
    print('  $key: $value');
  });
}
