

// represent a camel case string as a title case string
extension StringExtensions on String {
  String toTitleCase() {
    return replaceAllMapped(RegExp(r'[A-Z]'), (m) => ' ${m.group(0)}')
        .trim()
        .split(' ')
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }
}



