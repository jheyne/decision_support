import 'dart:io';

Future<Map<String, String>> findFieldCommments(String sourcePath, List<String> knownFields) async {
  final file = File(sourcePath);
  if (!await file.exists()) {
    print('Warning: Source file not found: $sourcePath');
    return {};
  }
  var dartCode = await file.readAsString();
  var map = <String, String>{};
  var regex = RegExp(r"(?:^\s*@.*\n?)*\s*(?<comment>(?:^\s*\/\/[^\n]*\n?)+)\s*[\w\?<>.]+\s+(?:get\s+)?(?<memberName>\w+)", multiLine: true);

  void applyMatch(RegExpMatch match) {
    map['${match.namedGroup('memberName')?.trim()}'] = '${match.namedGroup('comment')?.trim()}';
  }

  regex.allMatches(dartCode).forEach(applyMatch);
  return map;
 }


void main() async {
  String sourcePath =
      '/Users/jimheyne/decision_support_experiments/lib/models/car_cost_model.dart';
  var knownFields = ['fuelCostPerYear','costPerMile','fuelPrice','annualMiles','milesPerGallon', 'bonusPoints'];
  var map = await findFieldCommments(sourcePath, knownFields);
  knownFields.removeWhere((field) => map.containsKey(field));
}

