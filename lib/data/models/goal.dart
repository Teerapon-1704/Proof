import 'enums.dart';

class Goal {
  const Goal({
    required this.id,
    required this.userId,
    required this.title,
    required this.lifeArea,
    this.targetDate,
    this.targetCount,
    this.archived = false,
  });

  final String id;
  final String userId;
  final String title;
  final LifeArea lifeArea;
  final DateTime? targetDate;
  final int? targetCount;
  final bool archived;

  factory Goal.fromJson(Map<String, dynamic> json) {
    final targetDateRaw = json['target_date'] as String?;
    return Goal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      lifeArea: LifeArea.fromString(json['life_area'] as String?),
      targetDate: targetDateRaw != null ? DateTime.tryParse(targetDateRaw) : null,
      targetCount: (json['target_count'] as num?)?.toInt(),
      archived: (json['archived'] as bool?) ?? false,
    );
  }
}
