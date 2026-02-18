import 'package:decision_support/decision_support.dart';

void main() {
  final generator = VariableWidgetGenerator();
  final fieldInfos = [
    FieldInfo(
      name: 'fuelPrice',
      type: 'double',
      isMethod: false,
      isGetter: false,
      units: 'USD/gallon',
      comment: 'Average price of fuel per gallon',
      role: Role.variable,
    ),
    FieldInfo(
      name: 'annualMiles',
      type: 'int',
      isMethod: false,
      isGetter: false,
      units: 'miles/year',
      comment: 'Average number of miles driven per year',
      role: Role.variable,
    ),
    FieldInfo(
      name: 'fuelCost',
      type: 'double',
      isMethod: true,
      isGetter: false,
      units: 'USD',
      comment: 'Cost of fuel per year',
      role: Role.variable,
    ),
  ];

  final dependencies = {
    'fuelCost': {'fuelPrice', 'annualMiles'},
  };

  final generatedCode = generator.generateWidget(
      'CarCostModel', fieldInfos, dependencies, 'car_cost_model.dart');
  print('Generated code:');
  print(generatedCode);
}
