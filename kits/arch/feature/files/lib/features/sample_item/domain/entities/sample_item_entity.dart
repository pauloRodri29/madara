import 'package:flutter/foundation.dart';

@immutable
class SampleItemEntity {
  const SampleItemEntity({required this.id, required this.title});

  final String id;
  final String title;

  @override
  bool operator ==(Object other) =>
      other is SampleItemEntity && other.id == id && other.title == title;

  @override
  int get hashCode => Object.hash(id, title);
}
