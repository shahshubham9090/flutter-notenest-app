import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String description;

  @HiveField(3)
  late DateTime createdAt;

  @HiveField(4)
  late DateTime updatedAt;

  @HiveField(5)
  late bool isFavorite;

  @HiveField(6)
  late int colorIndex;

  @HiveField(7, defaultValue: false)
  late bool isPinned;

  @HiveField(8, defaultValue: <String>[])
  late List<String> labels;

  @HiveField(9, defaultValue: false)
  late bool isArchived;

  @HiveField(10, defaultValue: false)
  late bool isTrashed;

  Note({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.isFavorite = false,
    this.colorIndex = 0,
    this.isPinned = false,
    this.labels = const [],
    this.isArchived = false,
    this.isTrashed = false,
  });

  Note copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isFavorite,
    int? colorIndex,
    bool? isPinned,
    List<String>? labels,
    bool? isArchived,
    bool? isTrashed,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isFavorite: isFavorite ?? this.isFavorite,
      colorIndex: colorIndex ?? this.colorIndex,
      isPinned: isPinned ?? this.isPinned,
      labels: labels ?? this.labels,
      isArchived: isArchived ?? this.isArchived,
      isTrashed: isTrashed ?? this.isTrashed,
    );
  }
}
