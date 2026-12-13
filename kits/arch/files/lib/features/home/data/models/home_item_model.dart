import '../../domain/entities/home_item_entity.dart';

class HomeItemModel extends HomeItemEntity {
  const HomeItemModel(
      {required super.id, required super.title, super.subtitle});

  factory HomeItemModel.fromJson(Map<String, Object?> json) => HomeItemModel(
        id: '${json['id']}',
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String?,
      );

  Map<String, Object?> toJson() =>
      {'id': id, 'title': title, 'subtitle': subtitle};
}
