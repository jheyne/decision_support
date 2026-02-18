# AST-Based Dependency Analysis

This document explains the AST-based dependency analysis system implemented in the decision support package.

## Overview

The dependency analysis system uses the Dart Analyzer's AST (Abstract Syntax Tree) to identify field dependencies within method bodies. This is crucial for understanding which fields a method depends on, enabling proper widget generation and dependency tracking.

## Architecture

### Core Components

1. **`AstDependencyAnalyzer`** - Main analyzer class
2. **`_DependencyVisitor`** - AST visitor for finding field references
3. **`VariableBuilder`** - Integration with the code generation system

### How It Works

1. **Field Collection**: Collects all available field names from the class
2. **AST Parsing**: Uses `AnalysisContextCollection` to get resolved AST
3. **Method Location**: Finds the specific method declaration in the AST
4. **Dependency Analysis**: Uses visitor pattern to traverse method body
5. **Field Reference Detection**: Identifies field references through various AST nodes

## Supported Field Reference Patterns

The analyzer detects field dependencies in the following patterns:

### Direct Field Access
```dart
@Role.variable
double calculateBMI() {
  return weight / (height * height);  // Detects: weight, height
}
```

### Property Access with `this`
```dart
@Role.variable
String getStatus() {
  if (this.age < 18) {  // Detects: age
    return 'Minor';
  }
  return 'Adult';
}
```

### Field Assignments
```dart
@Role.variable
void updateWeight(double newWeight) {
  weight = newWeight;  // Detects: weight
  this.height = 1.8;   // Detects: height
}
```

### Postfix/Prefix Operations
```dart
@Role.variable
void incrementAge() {
  age++;     // Detects: age
  ++weight;  // Detects: weight
}
```

### Complex Expressions
```dart
@Role.variable
String getHealthStatus() {
  final bmi = weight / (height * height);  // Detects: weight, height
  final status = age > 65 ? 'Senior' : 'Adult';  // Detects: age
  return status;
}
```

## AST Visitor Implementation

The `_DependencyVisitor` extends `GeneralizingAstVisitor` and overrides key methods:

- `visitSimpleIdentifier()` - Direct field references
- `visitPropertyAccess()` - `this.fieldName` patterns
- `visitAssignmentExpression()` - Field assignments
- `visitPostfixExpression()` - Postfix operations (`field++`)
- `visitPrefixExpression()` - Prefix operations (`++field`)
- `visitBinaryExpression()` - Binary operations involving fields
- `visitConditionalExpression()` - Ternary expressions
- `visitForStatement()` - For loops using fields
- `visitWhileStatement()` - While loops using fields
- `visitIfStatement()` - If statements using fields
- `visitSwitchStatement()` - Switch statements using fields
- `visitTryStatement()` - Try-catch blocks using fields

## Usage Example

```dart
@Role.variable
class ExampleModel {
  @Role.variable
  double height = 1.75;

  @Role.variable
  double weight = 70.0;

  @Role.variable
  int age = 25;

  /// This method depends on height and weight
  @Role.variable
  double calculateBMI() {
    return weight / (height * height);
  }

  /// This method depends on age and calls calculateBMI()
  @Role.variable
  String getHealthStatus() {
    final bmi = calculateBMI();  // Indirect dependency on height, weight
    if (age < 18) return 'Minor';  // Direct dependency on age
    return 'Adult';
  }
}
```

## Current Status

The dependency analysis system is implemented with:

✅ **Complete AST Visitor**: Handles all major field reference patterns
✅ **Integration**: Properly integrated with the code generation system
✅ **Error Handling**: Robust error handling with fallbacks
✅ **Extensibility**: Easy to extend for additional patterns

⚠️ **Source File Access**: Currently uses simplified approach due to analyzer API complexity
⚠️ **Full AST Resolution**: Requires proper `AnalysisContextCollection` setup for production use

## Future Enhancements

1. **Complete AST Resolution**: Implement full source file access
2. **Method Call Analysis**: Analyze dependencies in called methods
3. **Inheritance Support**: Handle inherited field dependencies
4. **Performance Optimization**: Cache analysis results
5. **Advanced Patterns**: Support for more complex dependency patterns

## Testing

The system can be tested with the provided example in `example/example_usage.dart`:

```bash
dart run example/example_usage.dart
```

This demonstrates the dependency analysis working with real method implementations and field references.

## Integration

The dependency analysis is automatically integrated into the code generation process:

1. When processing `@Role.variable` annotated methods
2. Dependencies are collected and passed to the widget generator
3. Widgets are generated with proper dependency information
4. UI components can react to changes in dependent fields

This enables reactive UI generation where widgets automatically update when their dependencies change.
