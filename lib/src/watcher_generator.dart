import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:decision_support/src/field_info.dart';
import 'package:decision_support/src/annotations.dart';

/// Generates the watcher class file for sensitivity analysis
class WatcherGenerator {
  /// Generate the watcher file content
  Future<String> generateWatcher(
    String className,
    List<FieldInfo> fieldInfos,
    String sourceLibrary,
    String sourcePath,
  ) async {
    // Read and parse the source file to extract implementations
    final file = File(sourcePath);
    if (!await file.exists()) {
      throw Exception('Source file not found: $sourcePath');
    }

    final content = await file.readAsString();
    final parseResult = parseString(content: content);
    final unit = parseResult.unit;

    // Find the class declaration
    ClassDeclaration? classDecl;
    for (final declaration in unit.declarations) {
      if (declaration is ClassDeclaration &&
          declaration.name.lexeme == className) {
        classDecl = declaration;
        break;
      }
    }

    if (classDecl == null) {
      throw Exception('Class $className not found in source file');
    }

    final buffer = StringBuffer()
      ..writeln('''import \'package:decision_support/decision_support.dart\';
    
    // export \'${sourceLibrary.replaceAll('.dart', '.g.dart')}\';

      // ignore: camel_case_types
      class ${className}Watcher implements MemberAccess {
      ${className}Watcher();
''');

    _generateMemberAccess(classDecl, fieldInfos, buffer);

    _generateMembers(classDecl, fieldInfos, buffer);

    buffer..writeln('''}
      
late OutputMonitor monitor;
      
// cache the value returned by a Chance field
dynamic watch(dynamic getterValue, String fieldName) {
  monitor.watch(getterValue, fieldName);
  return getterValue;
}
''');

    // Add output generators for objective/method fields
    // for (final field in fieldInfos) {
    //   if (field.isMethod || field.role == Role.objective) {
    //     buffer.writeln('    \'${field.name.toTitleCase()}\': ${field.name},');
    //   }
    // }

    buffer
      ..writeln('''// return Map key: outputFieldName value: fetching function
Map<FieldInfo, OutputGenerator> getOutputGenerators() {
  final map = <FieldInfo, OutputGenerator>{};
  for (final fieldInfo in FieldInfo.forRole(Role.objective)) {
    map[fieldInfo] = fetch;
  }
  return map;
  }
  

typedef OutputGenerator = OutputMonitor Function(FieldInfo fieldInfo, int count, {OutputMonitor? previousFetcher}); // This is already here, no change needed.

OutputMonitor fetch(FieldInfo fieldInfo, int count, {OutputMonitor? previousFetcher}) {
  final model = ${className}Watcher();
  monitor = previousFetcher ?? OutputMonitor(fieldInfo.name);
  for (var i = 0; i < count; i++) {
    monitor.output = model.getRawValue(fieldInfo.name);
  }
  monitor.fetchFinished();
  return monitor;
}
''');
    return buffer.toString();
  }

  // Generate fields, getters, and methods from the parsed AST
  void _generateMembers(ClassDeclaration classDecl, List<FieldInfo> fieldInfos,
      StringBuffer buffer) {
    for (final member in classDecl.members) {
      if (member is FieldDeclaration) {
        // Regular field - copy as-is without annotations
        for (final variable in member.fields.variables) {
          final fieldName = variable.name.lexeme;
          final fieldInfo = fieldInfos.firstWhere(
            (f) => f.name == fieldName,
            orElse: () => FieldInfo(
              name: fieldName,
              type: member.fields.type?.toSource() ?? 'dynamic',
              isMethod: false,
              isGetter: false,
              role: Role.unknown,
            ),
          );

          // Wrap variable and constant fields with watch() on access
          if (fieldInfo.role == Role.variable ||
              fieldInfo.role == Role.chance ||
              fieldInfo.role == Role.constant) {
            if (variable.initializer != null) {
              buffer.writeln(
                  '  ${fieldInfo.type} _$fieldName = ${variable.initializer!.toSource()};');
              buffer.writeln(
                  '  ${fieldInfo.type} get $fieldName => watch(_$fieldName, \'$fieldName\');');
              buffer.writeln(
                  '  set $fieldName(${fieldInfo.type} value) => _$fieldName = value;');
            } else {
              buffer.writeln('  ${fieldInfo.type} _$fieldName;');
              buffer.writeln(
                  '  ${fieldInfo.type} get $fieldName => watch(_$fieldName, \'$fieldName\');');
              buffer.writeln(
                  '  set $fieldName(${fieldInfo.type} value) => _$fieldName = value;');
            }
          } else {
            if (variable.initializer != null) {
              buffer.writeln(
                  '  ${fieldInfo.type} $fieldName = ${variable.initializer!.toSource()};');
            } else {
              buffer.writeln('  ${fieldInfo.type} $fieldName;');
            }
          }
          buffer.writeln();
        }
      } else if (member is MethodDeclaration) {
        final methodName = member.name.lexeme;
        final fieldInfo = fieldInfos.firstWhere(
          (f) => f.name == methodName,
          orElse: () => FieldInfo(
            name: methodName,
            type: member.returnType?.toSource() ?? 'dynamic',
            isMethod: !member.isGetter,
            isGetter: member.isGetter,
            role: Role.unknown,
          ),
        );

        if (member.isGetter) {
          // Getter - wrap with watch() if it's a Chance field
          final implementation = member.body.toSource();
          // Remove the braces and arrow/return syntax
          String cleanImpl = implementation
              .replaceAll(RegExp(r'^\s*=>\s*'), '')
              .replaceAll(RegExp(r'^\s*\{\s*return\s*'), '')
              .replaceAll(RegExp(r';\s*\}\s*$'), '')
              .replaceAll(RegExp(r';\s*$'), '')
              .trim();

          if (fieldInfo.role == Role.chance ||
              fieldInfo.role == Role.variable ||
              fieldInfo.role == Role.constant) {
            buffer.writeln(
                '  ${fieldInfo.type} get $methodName => watch($cleanImpl, \'$methodName\');');
          } else {
            buffer
                .writeln('  ${fieldInfo.type} get $methodName => $cleanImpl;');
          }
        } else {
          // Method - copy implementation as-is
          final implementation = member.body.toSource();
          buffer.writeln(
              '  ${fieldInfo.type} $methodName${member.parameters?.toSource() ?? '()'} $implementation');
        }
        buffer.writeln();
      }
    }
  }

  void _generateMemberAccess(ClassDeclaration classDecl,
      List<FieldInfo> fieldInfos, StringBuffer buffer) {
    final accessorNames = [
      'getRawValue',
      'getValue',
      'setRawValue',
      'setValue'
    ];
    for (final accessorName in accessorNames) {
      final bool isSet = accessorName.startsWith('set');
      final secondParameter = isSet ? ', dynamic value' : '';
      final returnType = isSet ? 'void' : 'dynamic';
      buffer.writeln('''@override
  $returnType $accessorName(String fieldName$secondParameter) {
    switch (fieldName) {''');
      final bool isRaw = accessorName.contains('Raw');
      for (final fieldInfo in FieldInfo.allInstances) {
        if (isSet && fieldInfo.isGetter) {
          break;
        }
        final postFix = fieldInfo.isMethod ? '()' : '';
        var useUnderscore = false;
        switch (fieldInfo.role) {
          case Role.variable:
            // case Role.chance:
            useUnderscore = true;
          default:
            useUnderscore = false;
        }
        final prefix = useUnderscore && isRaw ? '_' : '';
        var template = '''case '${fieldInfo.name}':
        return $prefix${fieldInfo.name}$postFix;''';
        if (isSet) {
          template = '''case '${fieldInfo.name}':
        $prefix${fieldInfo.name} = value;
        break;''';
        }
        buffer.writeln(template);
      }
      var defaultError = r'''default:
        throw ArgumentError('Unknown field: $fieldName');
    }
  }''';
      if (isSet) {
        defaultError = r'''default:
        throw ArgumentError('Cannot set field: $fieldName');
    }
  }''';
      }
      buffer
        ..writeln(defaultError)
        ..writeln();
    }
  }
}
