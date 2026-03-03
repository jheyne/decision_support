import 'package:decision_support/decision_support.dart';

class FieldInfo {
  FieldInfo({
    required this.name,
    required this.type,
    required this.fieldRole,
    this.units,
    this.comment,
    required this.role,
    this.dataSource,
  }) {
    allInstances.add(this);
  }

  static int _idGenerator = 0;
  static List<FieldInfo> allInstances = [];
  // instance with the specified name
  static FieldInfo instanceNamed(String name) =>
      allInstances.where((f) => f.name == name).first;
  // instance with the specified id
  static FieldInfo instanceWithId(int id) =>
      allInstances.where((f) => f.id == id).first;

  static List<FieldInfo> forRole(Role role) =>
      allInstances.where((f) => f.role == role).toList();

  final int id = _idGenerator++;
  final String name;
  final String type;
  final FieldRole fieldRole;
  final String? units;
  String? comment;
  final Role role;
  final DataSource? dataSource;

  // outputMonitor is currently only used for Role.objective
  OutputMonitor? outputMonitor;

  // instances which contribute to the value of the receiver
  final dependencies = <FieldInfo>[];

  bool get isGetter => fieldRole == FieldRole.getter;
  bool get isMethod => fieldRole == FieldRole.method;
  bool get isField => fieldRole == FieldRole.field;

  toTitleCase() => name.toTitleCase();

  static transformValue(FieldInfo fieldInfo, value) {
    switch (fieldInfo.type) {
      case 'String':
        return value.toString();
      case 'int':
        if (value is num) return value.round();
        if (value is String) return int.parse(value);
      case 'double':
        if (value is num) return value;
        if (value is String) return double.parse(value);
      case 'bool':
        return value.toString() == 'true';
      default:
        print(
            'FieldInfo.transformValue cannot convert value "$value" to "fieldInfo.type');
        return value;
    }
  }
}

// enables access to members with String memberName
abstract class MemberAccess {
  OutputMonitor? monitor;

  // return the public getter value
  dynamic getValue(String fieldName);

  // set the public getter value
  void setValue(String fieldName, dynamic value);

  // return the private getter value
  dynamic getRawValue(String fieldName);

  // set the public getter value
  void setRawValue(String fieldName, dynamic value);
}
