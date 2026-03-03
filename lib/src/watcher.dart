import 'field_info.dart';
import 'sensitivity_analyzer.dart';

class Watcher {
  final map = <String, List>{};
  dynamic output;
  void watch(dynamic value, String fieldName) {
    map.putIfAbsent(fieldName, () => []);
    map[fieldName]?.add(value);
  }
}

class OutputMonitor {
  OutputMonitor(this.outputField) {
    FieldInfo.instanceNamed(outputField).outputMonitor = this;
  }

  var currentWatcher = Watcher();
  final String outputField;

  // cache the watchers -- one per execution
  final allWatchers = <Watcher>[];

  final correlations = <String, double>{};

  Map<String, double> getCorrelations() {
    if (correlations.isEmpty) {
      // fetch'em
      fetchCorrelations();
    }
    return correlations;
  }

  Future<void> fetchCorrelations() async {
    await SensitivityAnalyzer.runSensitivityAnalysis(outputMonitor: this);
    return null;
  }

  // capture the accessed value
  dynamic watch(dynamic value, String fieldName) {
    currentWatcher.watch(value, fieldName);
  }

  // after running a fetch, set the result value
  set output(dynamic output) {
    currentWatcher.output = output;
    allWatchers.add(currentWatcher);
    currentWatcher = Watcher();
    correlations.clear();
  }

  // return Map keys: fieldNames values: List of values from fetches
  Map<String, List<dynamic>> getValuesMap() {
    final map = <String, List<dynamic>>{};
    void addEntry(MapEntry<String, List<dynamic>> entry) {
      map.putIfAbsent(entry.key, () => []);
      if (entry.value.isNotEmpty) {
        map[entry.key]?.add(entry.value.first);
      }
    }

// this presumes no nested lists of Chance elements
    void addWatcher(Watcher w) {
      w.map.entries.forEach(addEntry);
      map
        ..putIfAbsent(outputField, () => [])
        ..[outputField]?.add(w.output);
    }

    allWatchers.forEach(addWatcher);
    return map;
  }

  void fetchFinished() {
    fetchCorrelations();
  }
}

// Return an ObjectMonitor which captures and caches the result the specified count of executions
typedef OutputGenerator = OutputMonitor Function(
    FieldInfo fieldInfo, int fetchCount,
    {OutputMonitor? previousFetcher});
