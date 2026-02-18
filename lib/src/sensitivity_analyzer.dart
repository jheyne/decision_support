import 'dart:math';
import 'watcher.dart';

class SensitivityAnalyzer {
  static const int defaultSampleSize = 1000;

  /// Calculate Spearman's rank correlation coefficient between two lists of values
  /// Returns a value between -1 and 1, where:
  /// -1 = perfect negative correlation
  /// 0 = no correlation
  /// 1 = perfect positive correlation
  static double calculateSpearmanCorrelation(List<dynamic> x, List<dynamic> y) {
    if (x.length != y.length || x.isEmpty) {
      throw ArgumentError('Lists must have the same non-zero length');
    }

    // Convert values to ranks
    final xRanks = _rankData(x);
    final yRanks = _rankData(y);

    // Calculate Pearson correlation on ranks
    return _calculatePearsonCorrelation(xRanks, yRanks);
  }

  /// Convert a list of values to ranks, handling ties by averaging
  static List<double> _rankData(List<dynamic> data) {
    final indexedData = <MapEntry<int, double>>[];
    for (int i = 0; i < data.length; i++) {
      var datum = data[i];
      var converted = datum is int ? datum.toDouble() : datum;
      indexedData.add(MapEntry(i, converted));
    }

    // Sort by value
    indexedData.sort((a, b) => a.value.compareTo(b.value));

    final ranks = List<double>.filled(data.length, 0.0);

    int i = 0;
    while (i < indexedData.length) {
      int j = i;
      double sum = 0;

      // Find all values with the same rank (ties)
      while (j < indexedData.length &&
          indexedData[j].value == indexedData[i].value) {
        sum += j + 1; // +1 because ranks start from 1
        j++;
      }

      // Average rank for tied values
      final averageRank = sum / (j - i);

      // Assign average rank to all tied values
      for (int k = i; k < j; k++) {
        ranks[indexedData[k].key] = averageRank;
      }

      i = j;
    }

    return ranks;
  }

  /// Calculate Pearson correlation coefficient
  static double _calculatePearsonCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.isEmpty) {
      throw ArgumentError('Lists must have the same non-zero length');
    }

    final n = x.length;
    final sumX = x.reduce((a, b) => a + b);
    final sumY = y.reduce((a, b) => a + b);
    final sumXY = x
        .asMap()
        .entries
        .map((e) => e.value * y[e.key])
        .reduce((a, b) => a + b);
    final sumX2 = x.map((e) => e * e).reduce((a, b) => a + b);
    final sumY2 = y.map((e) => e * e).reduce((a, b) => a + b);

    final numerator = n * sumXY - sumX * sumY;
    final denominator =
        sqrt((n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY));

    if (denominator == 0) return 0.0;

    return numerator / denominator;
  }

  /// Run sensitivity analysis by sampling uncertain inputs and computing correlations
  /// Returns a map of input field names to their correlation coefficients with the output
  static Map<String, double> runSensitivityAnalysis({
    required OutputMonitor outputMonitor,
  }) {
    final correlations = <String, double>{};
    final outputValues = <dynamic>[];
    final inputValues = <String, List<dynamic>>{};

    void prepareData(MapEntry<String, List> entry) {
      if (entry.key == outputMonitor.outputField) {
        outputValues.addAll(entry.value);
      } else {
        inputValues[entry.key] = entry.value;
      }
    }

    // map values from outputMonitor
    outputMonitor.getValuesMap().entries.forEach(prepareData);

    // Calculate correlations
    for (final inputFieldName in inputValues.keys) {
      calculateSpearmanCorrelation(inputValues[inputFieldName]!, outputValues);
      if (inputValues[inputFieldName]!.length == outputValues.length &&
          inputValues[inputFieldName]!.length > 1) {
        try {
          final correlation = calculateSpearmanCorrelation(
              inputValues[inputFieldName]!, outputValues);
          correlations[inputFieldName] = correlation;
        } catch (e) {
          // Skip fields that can't be correlated
          print(
              'Warning: Could not calculate correlation for $inputFieldName: $e');
        }
      }
    }
    outputMonitor.correlations..clear..addAll(correlations);
    return correlations;
  }

  /// Interpret correlation strength
  static String interpretCorrelation(double correlation) {
    final abs = correlation.abs();

    if (abs >= 0.7) {
      return correlation > 0 ? 'Strong positive' : 'Strong negative';
    } else if (abs >= 0.3) {
      return correlation > 0 ? 'Moderate positive' : 'Moderate negative';
    } else if (abs >= 0.1) {
      return correlation > 0 ? 'Weak positive' : 'Weak negative';
    } else {
      return 'Very weak';
    }
  }
}
