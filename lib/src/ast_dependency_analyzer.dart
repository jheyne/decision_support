import 'dart:async';
import 'dart:io';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/analysis/utilities.dart';

/// AST-based dependency analyzer for finding field references in method bodies
class AstDependencyAnalyzer {
  /// Analyzes dependencies for a given executable element
  static Future<Set<String>> analyzeDependencies(
    ExecutableElement element,
    Set<String> availableFields,
    String sourcePath,
  ) async {
    final dependencies = <String>{};

    try {
      // Read the source file directly
      final file = File(sourcePath);
      if (!await file.exists()) {
        print('Warning: Source file not found: $sourcePath');
        return <String>{};
      }

      final content = await file.readAsString();

      // Parse the file content
      final parseResult = parseString(content: content);
      final unit = parseResult.unit;

      // Find the declaration node for this element
      AstNode? node;
      if (element is MethodElement) {
        // Find the method declaration
        for (final declaration in unit.declarations) {
          if (declaration is ClassDeclaration) {
            for (final member in declaration.body.childEntities) {
              if (member is MethodDeclaration &&
                  member.name.lexeme == element.name) {
                node = member;
                break;
              }
            }
          }
          if (node != null) break;
        }
      } else if (element is PropertyAccessorElement) {
        // Find the getter declaration
        for (final declaration in unit.declarations) {
          if (declaration is ClassDeclaration) {
            for (final member in declaration.body.childEntities) {
              if (member is MethodDeclaration &&
                  member.isGetter &&
                  member.name.lexeme == element.name) {
                node = member;
                break;
              }
            }
          }
          if (node != null) break;
        }
      }

      if (node != null) {
        // Visit the AST and collect simple identifier references
        final visitor = _DependencyVisitor(availableFields);
        node.visitChildren(visitor);
        dependencies.addAll(visitor.dependencies);
      } else {
        print('Warning: Could not find AST node for ${element.name}');
      }
    } catch (e, stackTrace) {
      // If AST analysis fails, fall back to empty dependencies
      print('Warning: Could not analyze dependencies for ${element.name}: $e');
      print('Stack trace: $stackTrace');
    }

    return dependencies;
  }
}

/// Visitor that collects simple identifier references
class _DependencyVisitor extends RecursiveAstVisitor<void> {
  final Set<String> availableFields;
  final Set<String> dependencies = {};

  _DependencyVisitor(this.availableFields);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    // Check if this identifier matches one of the available fields
    final name = node.name;
    if (availableFields.contains(name)) {
      // Make sure it's not a declaration (e.g., parameter name)
      // and it's not the method/getter name itself
      final parent = node.parent;
      if (parent is! FormalParameter &&
          parent is! MethodDeclaration &&
          parent is! FunctionExpression) {
        dependencies.add(name);
      }
    }
    super.visitSimpleIdentifier(node);
  }
}
