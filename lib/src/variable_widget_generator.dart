import 'field_info.dart';
import 'extensions.dart';
class VariableWidgetGenerator {
  String generateWidget(
    String className,
    List<FieldInfo> fieldInfos,
    Map<String, Set<String>> dependencies,
    String sourceLibrary,
  ) {

  String deps = dependencies.toString().replaceAllMapped(RegExp(r'(\w+)'), (Match m) => "'${m[0]}'");

    final buffer = StringBuffer()

      // Add header comment
      ..writeln('''
      // **************************************************************************
      // Generator: Model Builder'
      // **************************************************************************
    ''')

      // Generate imports for standalone .g.dart file
      ..writeln('''
import 'package:flutter/material.dart';
import 'package:decision_support/decision_support.dart';
import 'package:decision_support_experiments/src/base_model_widget_state.dart';
import 'package:decision_support_experiments/models/car_cost_model.watcher.g.dart';
 
abstract class BaseModelWidget extends StatefulWidget {
  BaseModelWidget({
    super.key,
  }) {
    _initializeFieldInfo();
  }

  late final Map<String, FieldInfo> fieldInfoMap;

  // Abstract methods to be implemented by subclasses
  Map<String, FieldInfo> getFieldInfoMap();
  Map<String, Set<String>> get dependencies;

  void _initializeFieldInfo() {
    fieldInfoMap = getFieldInfoMap();
    for (var entry in dependencies.entries) {
      final parent = FieldInfo.instanceNamed(entry.key);
      for (var childName in entry.value) {
        parent.dependencies.add(FieldInfo.instanceNamed(childName));
      }
    }
  }
}

// Generate the main widget class
class ${className}Widget extends BaseModelWidget {
  ${className}Widget({
    super.key,
  });

  @override
  final Map<String, Set<String>> dependencies = const $deps;

  @override
  State<${className}Widget> createState() => ${className}WidgetState();

  @override
  Map<String, FieldInfo> getFieldInfoMap() {
    return {
''');
  print('FieldInfo count: ${fieldInfos.length}');
  for (final field in fieldInfos) {
    final roleValue = 'Role.${field.role.toString().split('.').last}';
    final dataSourceValue = field.dataSource != null
        ? 'DataSource.${field.dataSource.toString().split('.').last}'
        : 'null';

    buffer.writeln("      '${field.name}': FieldInfo("
        "name: '${field.name}', "
        "type: '${field.type}', "
        "isMethod: ${field.isMethod}, "
        "isGetter: ${field.isGetter}, "
        "units: ${field.units != null ? "'${field.units}'" : 'null'}, "
        "comment: ${field.comment != null ? "'${field.comment?.replaceAll("'", "\\'").replaceAll('\n', '\\n')}'" : 'null'}, "
        "role: $roleValue, "
        "dataSource: $dataSourceValue"
        "),");
  }
  buffer..
    writeln('''  };
      }
    }''');

buffer.writeln('''

class ${className}WidgetState 
    extends BaseModelWidgetState<${className}Widget, ${className}Watcher> {

  @override
  ${className}Watcher createModel() => ${className}Watcher();

  @override
  String modelName = '${className.toTitleCase()}';

}
''');
return buffer.toString();
  }}
  