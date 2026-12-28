import 'enums.dart';
import 'place.dart';
import 'profile.dart';

class TaskTemplate {
  const TaskTemplate({
    required this.id,
    required this.userId,
    this.goalId,
    required this.title,
    this.notes,
    required this.lifeArea,
    required this.proofType,
    this.placeId,
    this.place,
    required this.repeatDays,
    this.oneOffDate,
    this.timeOfDay,
    this.focusMinutes,
    this.minChars,
    this.archived = false,
  });

  final String id;
  final String userId;
  final String? goalId;
  final String title;
  final String? notes;
  final LifeArea lifeArea;
  final ProofType proofType;
  final String? placeId;
  final SavedPlace? place;
  final List<int> repeatDays;
  final DateTime? oneOffDate;
  final String? timeOfDay; // "HH:mm:ss"
  final int? focusMinutes;
  final int? minChars;
  final bool archived;

  factory TaskTemplate.fromJson(Map<String, dynamic> json) {
    final placeJson = json['place'];
    final oneOffRaw = json['one_off_date'] as String?;
    final rawDays = json['repeat_days'];
    return TaskTemplate(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      goalId: json['goal_id'] as String?,
      title: json['title'] as String,
      notes: json['notes'] as String?,
      lifeArea: LifeArea.fromString(json['life_area'] as String?),
      proofType: ProofType.fromString(json['proof_type'] as String?),
      placeId: json['place_id'] as String?,
      place: placeJson is Map<String, dynamic> ? SavedPlace.fromJson(placeJson) : null,
      repeatDays: rawDays is List
          ? rawDays.map((e) => (e as num).toInt()).toList()
          : const [],
      oneOffDate: oneOffRaw != null ? DateTime.tryParse(oneOffRaw) : null,
      timeOfDay: json['time_of_day'] as String?,
      focusMinutes: (json['focus_minutes'] as num?)?.toInt(),
      minChars: (json['min_chars'] as num?)?.toInt(),
      archived: (json['archived'] as bool?) ?? false,
    );
  }

  String? get formattedTime {
    final t = timeOfDay;
    if (t == null || t.length < 5) return null;
    return t.substring(0, 5);
  }
}

class ProofRecord {
  const ProofRecord({
    required this.id,
    required this.instanceId,
    required this.type,
    this.photoPath,
    this.aiVerdict,
    this.aiConfidence,
    this.aiReason,
    this.distanceM,
    this.gpsAccuracyM,
    this.focusMinutes,
    this.reflection,
    required this.tier,
    required this.xpAwarded,
    required this.createdAt,
    this.taskTitle,
    this.lifeArea,
  });

  final String id;
  final String instanceId;
  final ProofType type;
  final String? photoPath;
  final String? aiVerdict;
  final double? aiConfidence;
  final String? aiReason;
  final double? distanceM;
  final double? gpsAccuracyM;
  final int? focusMinutes;
  final String? reflection;
  final ProofTier tier;
  final int xpAwarded;
  final DateTime createdAt;
  final String? taskTitle;
  final LifeArea? lifeArea;

  factory ProofRecord.fromJson(Map<String, dynamic> json) {
    final inst = json['instance'];
    String? title;
    LifeArea? area;
    if (inst is Map<String, dynamic>) {
      final tpl = inst['template'];
      if (tpl is Map<String, dynamic>) {
        title = tpl['title'] as String?;
        final rawArea = tpl['life_area'] as String?;
        if (rawArea != null) area = LifeArea.fromString(rawArea);
      }
    }

    return ProofRecord(
      id: json['id'] as String,
      instanceId: json['instance_id'] as String,
      type: ProofType.fromString(json['type'] as String?),
      photoPath: json['photo_path'] as String?,
      aiVerdict: json['ai_verdict'] as String?,
      aiConfidence: (json['ai_confidence'] as num?)?.toDouble(),
      aiReason: json['ai_reason'] as String?,
      distanceM: (json['distance_m'] as num?)?.toDouble(),
      gpsAccuracyM: (json['gps_accuracy_m'] as num?)?.toDouble(),
      focusMinutes: (json['focus_minutes'] as num?)?.toInt(),
      reflection: json['reflection'] as String?,
      tier: ProofTier.fromString(json['tier'] as String?),
      xpAwarded: (json['xp_awarded'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      taskTitle: title,
      lifeArea: area,
    );
  }
}

class TaskInstance {
  const TaskInstance({
    required this.id,
    required this.userId,
    required this.templateId,
    required this.dueDate,
    required this.status,
    this.completedAt,
    required this.template,
    this.proofs = const [],
  });

  final String id;
  final String userId;
  final String templateId;
  final DateTime dueDate;
  final InstanceStatus status;
  final DateTime? completedAt;
  final TaskTemplate template;
  final List<ProofRecord> proofs;

  ProofRecord? get latestProof => proofs.isEmpty ? null : proofs.first;

  factory TaskInstance.fromJson(Map<String, dynamic> json) {
    final proofsRaw = json['proofs'];
    final proofsList = proofsRaw is List
        ? proofsRaw
            .whereType<Map<String, dynamic>>()
            .map(ProofRecord.fromJson)
            .toList()
        : <ProofRecord>[];
    proofsList.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return TaskInstance(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      templateId: json['template_id'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      status: InstanceStatus.fromString(json['status'] as String?),
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
      template: TaskTemplate.fromJson(json['template'] as Map<String, dynamic>),
      proofs: proofsList,
    );
  }
}

class SubmitProofResult {
  const SubmitProofResult({
    required this.accepted,
    this.tier,
    this.xp,
    this.aiReason,
    this.profile,
    this.errorCode,
    this.distanceM,
    this.radiusM,
    this.accuracyM,
  });

  final bool accepted;
  final ProofTier? tier;
  final int? xp;
  final String? aiReason;
  final Profile? profile;
  final String? errorCode;
  final int? distanceM;
  final int? radiusM;
  final int? accuracyM;
}
