import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class DependencyAnalyzer extends RecursiveAstVisitor<void> {
  DependencyAnalyzer(this._availableFields);

  final Set<String> _availableFields;
  final Set<String> _dependencies = <String>{};

  Set<String> get dependencies => _dependencies;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final name = node.name;
    if (_availableFields.contains(name)) {
      _dependencies.add(name);
    }
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    // Handle cases like this.fieldName
    if (node.target is ThisExpression) {
      final name = node.propertyName.name;
      if (_availableFields.contains(name)) {
        _dependencies.add(name);
      }
    }
    super.visitPropertyAccess(node);
  }
}
