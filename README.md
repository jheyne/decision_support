# Decision Support

Code generation tools for decision support models and Flutter widgets.

## Features

- Generate Flutter widgets from annotated Dart classes
- Support for variable annotations with units
- Automatic dependency analysis
- Graph visualization of model dependencies
- Data sampling and table generation
- Sensitivity analysis with Spearman correlation
- Support for uncertain input variables

## Usage

Add to your `pubspec.yaml`:

```yaml
dependencies:
  decision_support:
    path: ../decision_support
```

Annotate your model class:

```dart
// ignore_for_file: unused_import

import 'package:decision_support/decision_support.dart';
import 'package:flutter/material.dart';
import 'package:graphview/graphview.dart';
import 'package:interactive_viewer_2/interactive_viewer_2.dart';
import 'package:pivot_table/pivot_table.dart';

@Role.variable
class MyModel {
  @Role.variable
  @Role.chance
  @Units('USD')
  double price = 100.0;
  
  @Role.variable
  @Units('USD')
  double calculateTotal() {
    return price * 1.1; // 10% markup
  }
}
```

Run code generation:

```bash
dart run build_runner build
```

## Sensitivity Analysis

The generated widget includes a Sensitivity Analysis tab that performs Spearman rank correlation analysis between uncertain input variables and output methods.

### Annotations

- `@Role.variable` - Marks fields and methods for inclusion in the widget
- `@Role.chance` - Marks input fields that can vary for sensitivity testing (uncertain variables)
- `@Role.decision`, `@Role.objective`, `@Role.indexRole`, etc. - Other role types for future features
- `@Units('unit')` - Specifies units for display

### Sensitivity Analysis Features

- **Monte Carlo Sampling**: Generates 1000 samples by varying uncertain inputs
- **Spearman Correlation**: Computes rank correlation between inputs and outputs
- **Interactive UI**: Select output variable and run analysis
- **Color-coded Results**: Visual indication of correlation strength
- **Sorted Results**: Shows most influential inputs first

### Example Usage

```dart
@Role.variable
class MyModel {
  @Role.variable
  @Role.chance
  @Units('USD')
  double price = 100.0;
  
  @Role.variable
  @Role.chance
  @Units('units')
  int quantity = 10;
  
  @Role.variable
  @Units('USD')
  double calculateTotal() {
    return price * quantity * 1.1;
  }
}
```

The sensitivity analysis will show how `price` and `quantity` correlate with `calculateTotal()`.
