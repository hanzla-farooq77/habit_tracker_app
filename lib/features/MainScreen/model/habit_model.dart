import 'package:hive/hive.dart';
part 'habit_model.g.dart';
@HiveType(typeId: 0)
class HabitModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  List<String> customDays;

  @HiveField(4)
  List<String> completedDates;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime lastModified;

  @HiveField(7)
  String status;

  @HiveField(8)
  String iconName;

  @HiveField(9)
  String frequency;

  HabitModel({
    required this.id,
    required this.title,
    required this.description,
    this.customDays = const [],
    this.completedDates = const [],
    required this.createdAt,
    required this.lastModified,
    this.status = 'pending',
    this.iconName = 'water_drop_outlined',
    this.frequency = 'Daily',
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "description": description,
      "customDays": customDays,
      "completedDates": completedDates,
      "createdAt": createdAt.toIso8601String(),
      "lastModified": lastModified.toIso8601String(),
      "status": status,
      "iconName": iconName,
      "frequency": frequency,
    };
  }

  factory HabitModel.fromMap(Map<String, dynamic> map) {
    return HabitModel(
      id: map["id"],
      title: map["title"],
      description: map["description"],
      customDays: List<String>.from(map["customDays"] ?? []),
      completedDates: List<String>.from(map["completedDates"] ?? []),
      createdAt: DateTime.parse(map["createdAt"]),
      lastModified: DateTime.parse(map["lastModified"]),
      status: 'synced',
      iconName: map["iconName"] ?? 'water_drop_outlined',
      frequency: map["frequency"] ?? 'Daily',
    );
  }
}