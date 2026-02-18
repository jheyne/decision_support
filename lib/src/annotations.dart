import 'dart:math';

class Units {
  const Units(this.units);
  final String units;
}

final random = Random();

// return a random element from the list
extension ListExtension<T> on List<T> {
  T randomElement() => this[random.nextInt(length)];
}

// return a random number between start and end with a step
T randomValue<T extends num>(T start, T end, {int step = 1}) =>
    start + (random.nextInt((end - start) ~/ step)) as T;

// return a random number from a normal distribution
double normalDistribution(double mean, double stdDev) =>
    sqrt(-2 * log(random.nextDouble())) *
        cos(2 * pi * random.nextDouble()) *
        stdDev +
    mean;

// return a random DateTime between start and end with a step
DateTime randomDate(DateTime start, DateTime end, {int step = 1}) =>
    DateTime.fromMillisecondsSinceEpoch(
        randomValue(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch));

// return a random uniformally distributed number between start and end
double uniformDistribution(double start, double end) =>
    random.nextDouble() * (end - start) + start;

enum Role {
  decision('#5CCDA3'), // rectangle
  variable('#5CCDA3'), //rectangle rounded corners
  chance('#50B4BE'), //oval
  objective('#DF758F'), //hexagon rectangle
  module('#246AC1'), // rectangle rounded corners
  indexRole('#9299DF'), // leaning trapezoid (renamed to avoid conflict with enum.index)
  constant('#EEA665'), //pyramid trapezoid
  function('#B58CB5'), // right arrow trapezoid
  unknown('#D3D3D3'); 

  final String color;

  const Role(this.color);
}

/// Data source annotation for field value generation
enum DataSource {
  /// Fixed hardcoded value
  fixed,

  /// Uniform distribution from Google Forms response ranges (min/max)
  formRange,

  /// Random pick from Google Forms response list options
  formList,
}
