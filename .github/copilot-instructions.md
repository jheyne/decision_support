# Decision Support Package - AI Coding Agent Instructions

## Overview
This is a **Dart code generation package** that creates Flutter widgets and dependency watchers from annotated model classes. The core workflow: annotate fields/methods with `@Role.*` → run `dart run build_runner build` → get auto-generated interactive widgets.

## Architecture Deep Dive

### Code Generation Pipeline (Critical Flow)
1. **Annotations** (`lib/annotations.dart`) - `@Role.variable`, `@Role.chance`, `@Units()`, `@DataSource.*`
2. **Builder System** (`lib/builder.dart`) - Two builders: `VariableBuilder` generates `.g.dart` widgets, `WatcherBuilderGenerator` generates `.watcher.g.dart` watchers
3. **AST Analysis** (`lib/src/ast_dependency_analyzer.dart`) - Parses method bodies to find field dependencies using Dart analyzer
4. **Widget Generation** (`lib/src/variable_widget_generator.dart`) - Creates comprehensive Flutter widgets with tabs for data entry, visualization, sensitivity analysis, and optimization

### Key Components & Their Roles
- **Field Detection**: Fields/methods/getters with `@Role.*` annotations are discovered and processed
- **Dependency Analysis**: Methods are analyzed to find which fields they depend on (e.g., `calculateBMI()` depends on `height` and `weight`)
- **Widget Generation**: Creates tabs for Input, Graph, Data, Sensitivity Analysis, and Optimization
- **Sensitivity Analysis**: Monte Carlo sampling with Spearman correlation for uncertain variables (`@Role.chance`)
- **Google Integration**: OAuth2 + Forms/Sheets API for external data sources

## Development Workflows

### Code Generation Development
```bash
# Primary development cycle
dart run build_runner build --delete-conflicting-outputs

# Watch mode for continuous development
dart run build_runner watch

# Clean generated files
dart run build_runner clean
```

### Testing & Examples
```bash
# Run example (demonstrates complete workflow)
cd example && dart run example_usage.dart

# Test builder generation
dart test test/builder_test.dart
```

## Critical Patterns & Conventions

### Annotation Usage Pattern
```dart
@Role.variable  // Class-level: enables code generation
class MyModel {
  @Role.variable @Role.chance @Units('USD')  // Field: input with uncertainty
  double price = 100.0;
  
  @Role.variable @Units('USD')  // Method: calculated output
  double calculateTotal() => price * 1.1;
}
```

### Generated File Structure
- `*.g.dart` - Main Flutter widget with full UI tabs
- `*.watcher.g.dart` - Dependency watcher for reactive updates
- Always import both in consuming code

### AST Dependency Analysis (Complex Logic)
The system analyzes method bodies to detect field dependencies. Located in `lib/src/ast_dependency_analyzer.dart`, it handles:
- Direct field access: `weight / height`
- Property access: `this.weight`
- Complex expressions: `age > 65 ? 'Senior' : 'Adult'`
- Assignment operations: `weight = newValue`

### Widget Generation Architecture
Generated widgets have consistent structure:
- **Input Tab**: Form fields for all `@Role.variable` fields
- **Graph Tab**: Dependency visualization using GraphView
- **Data Tab**: Monte Carlo sample tables using PivotTable
- **Sensitivity Tab**: Spearman correlation analysis
- **Optimization Tab**: Multi-algorithm optimization engine

## Integration Points

### External Dependencies
- **Flutter**: Material design widgets, state management
- **GraphView**: Network visualization of field dependencies
- **PivotTable**: Data tables for sample visualization
- **Google APIs**: Forms/Sheets integration for external data sources
- **Dart Analyzer**: AST parsing for dependency analysis

### Google Integration Workflow
1. Configure OAuth2 in Google Cloud Console
2. Use `GoogleIntegration` class for authentication
3. Fetch form responses or sheet data
4. Map to model fields via `@DataSource.formRange` or `@DataSource.formList`

## File Organization Logic

### Core Library Structure
- `lib/annotations.dart` - All annotations and utility extensions
- `lib/builder.dart` - Build system integration (uses source_gen)
- `lib/src/` - Implementation details (not directly imported)
- `build.yaml` - Configures two builders for different output types

### Source Directory Breakdown
- `*_analyzer.dart` - AST parsing and dependency analysis
- `*_generator.dart` - Code generation templates
- `form_*.dart` - Google Forms/Sheets integration
- `sensitivity_analyzer.dart` - Statistical analysis (Spearman correlation)
- `optimizer_engine.dart` - Multi-algorithm optimization
- `watcher.dart` - Reactive update system

## Common Gotchas & Solutions

### Build System Issues
- Always use `--delete-conflicting-outputs` when build fails
- Generated files must be imported with exact paths
- Both `.g.dart` and `.watcher.g.dart` files are needed

### Annotation Requirements
- Classes need `@Role.variable` at class level
- Fields/methods need `@Role.variable` to be included
- `@Role.chance` marks uncertain variables for sensitivity analysis
- `@Units()` provides display labels

### Dependency Analysis Limitations
- Only analyzes direct field references in method bodies
- Complex inheritance patterns may not be fully captured
- Method calls to other methods aren't recursively analyzed

## Development Environment Setup
- Requires Flutter SDK and Dart 3.0+
- Google API access requires OAuth2 setup for Forms/Sheets
- Build runner is essential for code generation workflow