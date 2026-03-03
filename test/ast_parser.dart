import 'dart:io';

import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

class CommentVisitor extends RecursiveAstVisitor<void> {
  // --- Declarations ---
  @override
  void visitClassDeclaration(ClassDeclaration node) {
    print('ClassDeclaration: ${node.namePart}');
    super.visitClassDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    print('MethodDeclaration: ${node.name}');
    super.visitMethodDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    print('FunctionDeclaration: ${node.name}');
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    print('VariableDeclaration: ${node.name}');
    super.visitVariableDeclaration(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    print('FieldDeclaration: ${node.toSource()}');
    super.visitFieldDeclaration(node);
  }

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    print('ConstructorDeclaration: ${node.name ?? "unnamed"}');
    super.visitConstructorDeclaration(node);
  }

  // --- Annotations ---
  @override
  void visitAnnotation(Annotation node) {
    print('Annotation: ${node.name}');
    super.visitAnnotation(node);
  }

  // --- Comments ---
  @override
  void visitComment(Comment node) {
    print('Comment: ${node.toSource()}');
    super.visitComment(node);
  }

  @override
  void visitCommentReference(CommentReference node) {
    print('CommentReference: ${node.toSource()}');
    super.visitCommentReference(node);
  }

  // --- Statements ---
  @override
  void visitBlock(Block node) {
    print('Block: ${node.statements.length} statements');
    super.visitBlock(node);
  }

  @override
  void visitIfStatement(IfStatement node) {
    print('IfStatement');
    super.visitIfStatement(node);
  }

  @override
  void visitForStatement(ForStatement node) {
    print('ForStatement');
    super.visitForStatement(node);
  }

  @override
  void visitWhileStatement(WhileStatement node) {
    print('WhileStatement');
    super.visitWhileStatement(node);
  }

  @override
  void visitDoStatement(DoStatement node) {
    print('DoStatement');
    super.visitDoStatement(node);
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    print('SwitchStatement');
    super.visitSwitchStatement(node);
  }

  @override
  void visitTryStatement(TryStatement node) {
    print('TryStatement');
    super.visitTryStatement(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    print('CatchClause');
    super.visitCatchClause(node);
  }

  @override
  void visitReturnStatement(ReturnStatement node) {
    print('ReturnStatement');
    super.visitReturnStatement(node);
  }

  @override
  void visitThrowExpression(ThrowExpression node) {
    print('ThrowExpression');
    super.visitThrowExpression(node);
  }

  @override
  void visitExpressionStatement(ExpressionStatement node) {
    print('ExpressionStatement: ${node.expression.runtimeType}');
    super.visitExpressionStatement(node);
  }

  // --- Expressions ---
  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    print('AssignmentExpression: ${node.operator}');
    super.visitAssignmentExpression(node);
  }

  @override
  void visitBinaryExpression(BinaryExpression node) {
    print('BinaryExpression: ${node.operator}');
    super.visitBinaryExpression(node);
  }

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    print('ConditionalExpression');
    super.visitConditionalExpression(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    print('FunctionExpression');
    super.visitFunctionExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    print('MethodInvocation: ${node.methodName}');
    super.visitMethodInvocation(node);
  }

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    print('FunctionExpressionInvocation');
    super.visitFunctionExpressionInvocation(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    print('InstanceCreationExpression: ${node.constructorName}');
    super.visitInstanceCreationExpression(node);
  }

  @override
  void visitListLiteral(ListLiteral node) {
    print('ListLiteral: ${node.elements.length} elements');
    super.visitListLiteral(node);
  }

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    print('IntegerLiteral: ${node.value}');
    super.visitIntegerLiteral(node);
  }

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    print('DoubleLiteral: ${node.value}');
    super.visitDoubleLiteral(node);
  }

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    print('BooleanLiteral: ${node.value}');
    super.visitBooleanLiteral(node);
  }

  @override
  void visitNullLiteral(NullLiteral node) {
    print('NullLiteral');
    super.visitNullLiteral(node);
  }

  @override
  void visitSymbolLiteral(SymbolLiteral node) {
    print('SymbolLiteral: ${node.components.join(".")}');
    super.visitSymbolLiteral(node);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    print('SimpleIdentifier: ${node.name}');
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    print('PrefixedIdentifier: ${node.name}');
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    print('PropertyAccess: ${node.propertyName}');
    super.visitPropertyAccess(node);
  }

  @override
  void visitIndexExpression(IndexExpression node) {
    print('IndexExpression');
    super.visitIndexExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    print('PrefixExpression: ${node.operator}');
    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    print('PostfixExpression: ${node.operator}');
    super.visitPostfixExpression(node);
  }

  @override
  void visitParenthesizedExpression(ParenthesizedExpression node) {
    print('ParenthesizedExpression');
    super.visitParenthesizedExpression(node);
  }

  @override
  void visitAsExpression(AsExpression node) {
    print('AsExpression');
    super.visitAsExpression(node);
  }

  @override
  void visitIsExpression(IsExpression node) {
    print('IsExpression');
    super.visitIsExpression(node);
  }

  @override
  void visitCascadeExpression(CascadeExpression node) {
    print('CascadeExpression');
    super.visitCascadeExpression(node);
  }

  @override
  void visitArgumentList(ArgumentList node) {
    print('ArgumentList: ${node.arguments.length} arguments');
    super.visitArgumentList(node);
  }

  // --- Types ---
  @override
  void visitNamedType(NamedType node) {
    print('NamedType: ${node.name}');
    super.visitNamedType(node);
  }

  @override
  void visitTypeArgumentList(TypeArgumentList node) {
    print('TypeArgumentList: ${node.arguments.length} arguments');
    super.visitTypeArgumentList(node);
  }

  @override
  void visitGenericTypeAlias(GenericTypeAlias node) {
    print('GenericTypeAlias: ${node.name}');
    super.visitGenericTypeAlias(node);
  }

  // --- Parameters ---
  @override
  void visitFormalParameterList(FormalParameterList node) {
    print('FormalParameterList: ${node.parameters.length} parameters');
    super.visitFormalParameterList(node);
  }

  @override
  void visitSimpleFormalParameter(SimpleFormalParameter node) {
    print('SimpleFormalParameter: ${node.name}');
    super.visitSimpleFormalParameter(node);
  }

  @override
  void visitDefaultFormalParameter(DefaultFormalParameter node) {
    print('DefaultFormalParameter: ${node.parameter}');
    super.visitDefaultFormalParameter(node);
  }

  // --- Top-level declarations ---
  @override
  void visitCompilationUnit(CompilationUnit node) {
    print('CompilationUnit: ${node.declarations.length} declarations');
    super.visitCompilationUnit(node);
  }

  @override
  void visitImportDirective(ImportDirective node) {
    print('ImportDirective: ${node.uri}');
    super.visitImportDirective(node);
  }

  @override
  void visitExportDirective(ExportDirective node) {
    print('ExportDirective: ${node.uri}');
    super.visitExportDirective(node);
  }

  @override
  void visitLibraryDirective(LibraryDirective node) {
    print('LibraryDirective: ${node.name}');
    super.visitLibraryDirective(node);
  }

  @override
  void visitPartDirective(PartDirective node) {
    print('PartDirective: ${node.uri}');
    super.visitPartDirective(node);
  }

  @override
  void visitPartOfDirective(PartOfDirective node) {
    print('PartOfDirective: ${node.uri}');
    super.visitPartOfDirective(node);
  }
}

void main() async {

      // Read the source file directly
      String  sourcePath =
        '/Users/jimheyne/decision_support_experiments/lib/models/car_cost_model.dart';
      final file = File(sourcePath);
      if (!await file.exists()) {
        print('Warning: Source file not found: $sourcePath');
        return;
      }

      var dartCode = await file.readAsString();

  // Parse the Dart code to get the AST
  final parseResult = parseString(
    content: dartCode,
    featureSet: FeatureSet.latestLanguageVersion(), // Use default features 
  );

  final compilationUnit = parseResult.unit;

  // Create an instance of the visitor and traverse the AST
  final visitor = CommentVisitor();
  compilationUnit.accept(visitor);

}