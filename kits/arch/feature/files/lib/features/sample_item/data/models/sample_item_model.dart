import '../../domain/entities/sample_item_entity.dart';

class SampleItemModel extends SampleItemEntity {
  const SampleItemModel({required super.id, required super.title});

  factory SampleItemModel.fromJson(Map<String, Object?> json) =>
      SampleItemModel(
        id: '${json['id']}',
        title: json['title'] as String? ?? '',
      );

  Map<String, Object?> toJson() => {'id': id, 'title': title};
}
