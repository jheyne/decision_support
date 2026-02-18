
import 'dart:io';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/analysis/results.dart';

Future<void> main() async {
  // Replace with the path to your package's root directory.
  final packagePath = Directory.current.path;
  final collection = AnalysisContextCollection(includedPaths: [packagePath]);

  final analysisSession = collection.contextFor(packagePath).currentSession;

  final resolvedUnit = await analysisSession.getResolvedLibrary(
      '/Users/jimheyne/decision_support_experiments/lib/models/car_cost_model.dart'); 
      
  if (resolvedUnit is ResolvedLibraryResult) {
    final unit = resolvedUnit.units.first;

    // Find the class 'Llama' in the compilation unit.
    unit.libraryElement.classes
        .whereType<ClassElement>().forEach(processClass);
        

    // You can also get documentation for a method.
    // final feedMethod = llamaClass.methods.firstWhere((method) => method.name == 'feed');
    // if (feedMethod.documentationComment != null) {
    //   print('\nDocumentation for feed method:');
    //   print(feedMethod.documentationComment);
    // }
  }
}

void processClass(ClassElement element) {
    print('Class: ${element.name}');
  for (var method in element.methods) {
    processMethod(method);
  }
  for (var field in element.fields) {
    print('Field: ${field.name}');
  } 
  for (var constructor in element.constructors) {
    print('Constructor: ${constructor.name}');
  }
  for (var getter in element.getters) {
    print('Getter: ${getter.name}');
  }
  for (var setter in element.setters) {
    print('Setter: ${setter.name}');
  }
}

void processMethod(MethodElement method) {
  print('''Method: ${method.name}
  Documentation: ${method.documentationComment}''');
}

