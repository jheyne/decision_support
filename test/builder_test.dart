import 'package:decision_support/decision_support.dart';

void main() {
  final generator = VariableWidgetGenerator();
  final fieldInfos = [
    FieldInfo(
      name: 'fuelPrice',
      type: 'double',
      fieldRole: FieldRole.field,
      units: 'USD/gallon',
      comment: 'Average price of fuel per gallon',
      role: Role.variable,
    ),
    FieldInfo(
      name: 'annualMiles',
      type: 'int',
      fieldRole: FieldRole.field,
      units: 'miles/year',
      comment: 'Average number of miles driven per year',
      role: Role.variable,
    ),
    FieldInfo(
      name: 'fuelCost',
      type: 'double',
      fieldRole: FieldRole.method,
      units: 'USD',
      comment: 'Cost of fuel per year',
      role: Role.variable,
    ),
  ];

  final dependencies = {
    'fuelCost': {'fuelPrice', 'annualMiles'},
  };

  final generatedCode = generator.generateWidget(
      'CarCostModel', fieldInfos, dependencies, 'car_cost_model.dart', [
    "import 'package:flutter/material.dart';",
    "import 'package:decision_support/decision_support.dart';"
  ]);
  print('Generated code:');
  print(generatedCode);
}
