import 'dart:async';
import 'package:analyzer/dart/element/element.dart';
import 'package:build/build.dart';
import 'package:source_gen/source_gen.dart';
import 'package:decision_support/src/annotations.dart';
import 'package:decision_support/src/variable_widget_generator.dart';
import 'package:decision_support/src/field_info.dart';
import 'package:decision_support/src/ast_dependency_analyzer.dart';
import 'package:decision_support/src/watcher_generator.dart';
import 'package:decision_support/src/find_field_comments.dart';

Builder variableBuilder(BuilderOptions options) =>
    LibraryBuilder(VariableBuilder(), generatedExtension: '.g.dart');

Builder watcherBuilder(BuilderOptions options) =>
    LibraryBuilder(WatcherBuilderGenerator(),
        generatedExtension: '.watcher.g.dart');

class VariableBuilder extends GeneratorForAnnotation<Role> {
  @override
  FutureOr<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) async {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        'Variable annotation can only be applied to classes',
        element: element,
      );
    }

    final className = element.name;

    // Find all fields, methods, and getters with @Variable annotation
    final fieldInfos = <FieldInfo>[];
    final dependencies = <String, Set<String>>{};

    for (final member in element.fields) {
      // Check if it's a getter
      // For regular fields: isSynthetic=false, hasInitializer=true
      // For getters: isSynthetic=true, hasInitializer=false
      final isGetter = member.getter != null &&
          member.isSynthetic &&
          member.hasInitializer == false;

      final hasAnnotation = isGetter
          ? _hasRoleAnnotation(member.getter!)
          : _hasRoleAnnotation(member);

      if (hasAnnotation) {
        if (isGetter) {
          // This is a getter - extract as getter info
          final getterInfo = _extractGetterInfo(member.getter!);
          if (getterInfo != null) {
            fieldInfos.add(getterInfo);
            // Analyze dependencies for getters
            final deps = await _analyzeDependencies(member.getter!, buildStep);
            dependencies[member.name!] = deps;
          }
        } else {
          // This is a regular field
          final fieldInfo = _extractFieldInfo(member);
          if (fieldInfo != null) {
            fieldInfos.add(fieldInfo);
          }
        }
      }
    }

    for (final method in element.methods) {
      if (_hasRoleAnnotation(method)) {
        final methodInfo = _extractMethodInfo(method);
        if (methodInfo != null) {
          fieldInfos.add(methodInfo);

          // Analyze dependencies
          final deps = await _analyzeDependencies(method, buildStep);
          dependencies[method.name!] = deps;
        }
      }
    }

    if (fieldInfos.isEmpty) {
      return '';
    }

    await _applyComments(fieldInfos, buildStep.inputId.path);

    // Generate the widget code
    final generator = VariableWidgetGenerator();

    // Get the source library file name
    final sourceLibrary = buildStep.inputId.path.split('/').last;

    return generator.generateWidget(
        className!, fieldInfos, dependencies, sourceLibrary);
  }

  FieldInfo? _extractFieldInfo(FieldElement field) {
    final annotations = _getAnnotations(field);
    return FieldInfo(
      name: field.name!,
      type: field.type.getDisplayString(),
      isMethod: false,
      isGetter: false,
      units: annotations['Units'],
      comment: _getComment(field),
      role: _getRoleAnnotation(field),
      dataSource: _getDataSourceAnnotation(field),
    );
  }

  FieldInfo? _extractMethodInfo(MethodElement method) {
    final annotations = _getAnnotations(method);
    return FieldInfo(
      name: method.name!,
      type: method.returnType.getDisplayString(),
      isMethod: true,
      isGetter: false,
      units: annotations['Units'],
      comment: _getComment(method),
      role: _getRoleAnnotation(method),
      dataSource: _getDataSourceAnnotation(method),
    );
  }

  FieldInfo? _extractGetterInfo(PropertyAccessorElement getter) {
    final annotations = _getAnnotations(getter);
    return FieldInfo(
      name: getter.name!,
      type: getter.returnType.getDisplayString(),
      isMethod: false,
      isGetter: true,
      units: annotations['Units'],
      comment: _getComment(getter),
      role: _getRoleAnnotation(getter),
      dataSource: _getDataSourceAnnotation(getter),
    );
  }

  Map<String, String?> _getAnnotations(Element element) {
    final annotations = <String, String?>{};

    for (final annotation in element.metadata.annotations) {
      final annotationName = annotation.element?.displayName;
      if (annotationName == 'Units') {
        final reader = ConstantReader(annotation.computeConstantValue());
        annotations['Units'] = reader.read('units').stringValue;
      } else if (annotationName == 'Uncertain') {
        annotations['Uncertain'] = ''; // Just mark presence, no value needed
      }
      // Future annotations can be added here easily
    }

    return annotations;
  }

  String? _getComment(Element element) {
    // Extract documentation comment from the element
    final documentation = element.documentationComment;
    if (documentation != null && documentation.isNotEmpty) {
      // Remove comment markers and clean up the text
      return documentation
          .replaceAll(RegExp(r'^\s*///\s*'), '') // Remove /// markers
          .replaceAll(RegExp(r'^\s*//\s*'), '') // Remove // markers
          .replaceAll(RegExp(r'^\s*\*\s*'), '') // Remove * markers
          .trim();
    }
    return null;
  }

  bool _hasRoleAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'Role') {
        return true;
      }
    }
    return false;
  }

  Role _getRoleAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'Role') {
        final enumIndex = annotationValue?.getField('index')?.toIntValue();
        if (enumIndex != null) {
          // Map index to Role enum value
          return Role.values[enumIndex];
        }
      }
    }
    return Role.unknown;
  }

  DataSource? _getDataSourceAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'DataSource') {
        final enumIndex = annotationValue?.getField('index')?.toIntValue();
        if (enumIndex != null) {
          // Map index to DataSource enum value
          return DataSource.values[enumIndex];
        }
      }
    }
    return null;
  }

  Future<Set<String>> _analyzeDependencies(
      ExecutableElement element, BuildStep buildStep) async {
    // Get available field names for dependency analysis
    final availableFields = <String>{};
    if (element.enclosingElement is ClassElement) {
      final classElement = element.enclosingElement as ClassElement;
      for (final field in classElement.fields) {
        availableFields.add(field.name!);
      }
    }

    // Get the source file path from the build step
    final sourcePath = buildStep.inputId.path;

    // Use the AST-based dependency analyzer
    return await AstDependencyAnalyzer.analyzeDependencies(
        element, availableFields, sourcePath);
  }

  Future<void> _applyComments(List<FieldInfo> fieldInfos, String path) async {
    final knownFields = fieldInfos.map((field) => field.name).toList();
    var commentMap = await findFieldCommments(path, knownFields);
    fieldInfos.forEach((fieldInfo) {
      final comment = commentMap[fieldInfo.name];
      if (comment != null) {
        fieldInfo.comment = comment;
      }
    });
  }
}

class WatcherBuilderGenerator extends GeneratorForAnnotation<Role> {
  @override
  FutureOr<String> generateForAnnotatedElement(
    Element element,
    ConstantReader annotation,
    BuildStep buildStep,
  ) async {
    if (element is! ClassElement) {
      throw InvalidGenerationSourceError(
        'Role annotation can only be applied to classes',
        element: element,
      );
    }

    final className = element.name;

    // Collect all fields with Role annotations
    final fieldInfos = <FieldInfo>[];

    for (final member in element.fields) {
      final isGetter = member.getter != null &&
          member.isSynthetic &&
          member.hasInitializer == false;

      final hasAnnotation = isGetter
          ? _hasRoleAnnotation(member.getter!)
          : _hasRoleAnnotation(member);

      if (hasAnnotation) {
        if (isGetter) {
          final getterInfo = _extractGetterInfo(member.getter!);
          if (getterInfo != null) {
            fieldInfos.add(getterInfo);
          }
        } else {
          final fieldInfo = _extractFieldInfo(member);
          if (fieldInfo != null) {
            fieldInfos.add(fieldInfo);
          }
        }
      }
    }

    for (final method in element.methods) {
      if (_hasRoleAnnotation(method)) {
        final methodInfo = _extractMethodInfo(method);
        if (methodInfo != null) {
          fieldInfos.add(methodInfo);
        }
      }
    }

    if (fieldInfos.isEmpty) {
      return '';
    }

    // Get the source library file name
    final sourceLibrary = buildStep.inputId.path.split('/').last;
    final sourcePath = buildStep.inputId.path;

    final generator = WatcherGenerator();
    return await generator.generateWatcher(
        className!, fieldInfos, sourceLibrary, sourcePath);
  }

  FieldInfo? _extractFieldInfo(FieldElement field) {
    final annotations = _getAnnotations(field);
    return FieldInfo(
      name: field.name!,
      type: field.type.getDisplayString(),
      isMethod: false,
      isGetter: false,
      units: annotations['Units'],
      comment: _getComment(field),
      role: _getRoleAnnotation(field),
      dataSource: _getDataSourceAnnotation(field),
    );
  }

  FieldInfo? _extractMethodInfo(MethodElement method) {
    final annotations = _getAnnotations(method);
    return FieldInfo(
      name: method.name!,
      type: method.returnType.getDisplayString(),
      isMethod: true,
      isGetter: false,
      units: annotations['Units'],
      comment: _getComment(method),
      role: _getRoleAnnotation(method),
      dataSource: _getDataSourceAnnotation(method),
    );
  }

  FieldInfo? _extractGetterInfo(PropertyAccessorElement getter) {
    final annotations = _getAnnotations(getter);
    return FieldInfo(
      name: getter.name!,
      type: getter.returnType.getDisplayString(),
      isMethod: false,
      isGetter: true,
      units: annotations['Units'],
      comment: _getComment(getter),
      role: _getRoleAnnotation(getter),
      dataSource: _getDataSourceAnnotation(getter),
    );
  }

  Map<String, String?> _getAnnotations(Element element) {
    final annotations = <String, String?>{};

    for (final annotation in element.metadata.annotations) {
      final annotationName = annotation.element?.displayName;
      if (annotationName == 'Units') {
        final reader = ConstantReader(annotation.computeConstantValue());
        annotations['Units'] = reader.read('units').stringValue;
      } else if (annotationName == 'Uncertain') {
        annotations['Uncertain'] = ''; // Just mark presence, no value needed
      }
      // Future annotations can be added here easily
    }

    return annotations;
  }

  String? _getComment(Element element) {
    final documentation = element.documentationComment;
    if (documentation != null && documentation.isNotEmpty) {
      return documentation
          .replaceAll(RegExp(r'^\s*///\s*'), '')
          .replaceAll(RegExp(r'^\s*//\s*'), '')
          .replaceAll(RegExp(r'^\s*\*\s*'), '')
          .trim();
    }
    return null;
  }

  bool _hasRoleAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'Role') {
        return true;
      }
    }
    return false;
  }

  Role _getRoleAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'Role') {
        final enumIndex = annotationValue?.getField('index')?.toIntValue();
        if (enumIndex != null) {
          return Role.values[enumIndex];
        }
      }
    }
    return Role.unknown;
  }

  DataSource? _getDataSourceAnnotation(Element element) {
    for (final annotation in element.metadata.annotations) {
      final annotationValue = annotation.computeConstantValue();
      if (annotationValue?.type?.element?.name == 'DataSource') {
        final enumIndex = annotationValue?.getField('index')?.toIntValue();
        if (enumIndex != null) {
          return DataSource.values[enumIndex];
        }
      }
    }
    return null;
  }
}
