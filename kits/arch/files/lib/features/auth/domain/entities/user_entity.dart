import 'package:flutter/foundation.dart';

@immutable
class UserEntity {
  const UserEntity({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is UserEntity &&
      other.id == id &&
      other.name == name &&
      other.email == email;

  @override
  int get hashCode => Object.hash(id, name, email);
}
