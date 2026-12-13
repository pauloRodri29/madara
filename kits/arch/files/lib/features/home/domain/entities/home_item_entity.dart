import 'package:flutter/foundation.dart';

@immutable
class HomeItemEntity {
  const HomeItemEntity({required this.id, required this.title, this.subtitle});

  final String id;
  final String title;
  final String? subtitle;

  @override
  bool operator ==(Object other) =>
      other is HomeItemEntity &&
      other.id == id &&
      other.title == title &&
      other.subtitle == subtitle;

  @override
  int get hashCode => Object.hash(id, title, subtitle);
}
