import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/enums.dart';
import '../models/goal.dart';
import '../models/place.dart';
import '../models/profile.dart';
import '../models/task_models.dart';

class ProofRepository {
  ProofRepository(this._client);

  final SupabaseClient _client;
  final _uuid = const Uuid();

  static String _fmtDate(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

  String? get currentUserId => _client.auth.currentUser?.id;

  // --- Profile ---
  Future<Profile?> fetchProfile() async {
    final uid = currentUserId;
    if (uid == null) return null;
    final data = await _client.from('profiles').select().eq('id', uid).maybeSingle();
    if (data == null) return null;
    return Profile.fromJson(data);
  }

  Future<Profile> updateProfile({
    String? displayName,
    String? locale,
    String? timezone,
    bool? onboarded,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw const AuthException('Not signed in');
    final patch = <String, dynamic>{};
    if (displayName != null) patch['display_name'] = displayName.trim();
    if (locale != null) patch['locale'] = locale;
    if (timezone != null) patch['timezone'] = timezone;
    if (onboarded != null) patch['onboarded'] = onboarded;
    final data = await _client
        .from('profiles')
        .update(patch)
        .eq('id', uid)
        .select()
        .single();
    return Profile.fromJson(data);
  }

  // --- Local date & Today ---
  Future<DateTime> fetchLocalDate() async {
    final res = await _client.rpc('user_local_date');
    if (res is String) {
      return DateTime.parse(res);
    }
    return DateTime.now();
  }

  Future<void> ensureInstances(DateTime date) async {
    await _client.rpc('ensure_instances', params: {'p_date': _fmtDate(date)});
  }

  Future<List<TaskInstance>> fetchInstancesForDate(DateTime date) async {
    final data = await _client
        .from('task_instances')
        .select(
          'id, user_id, template_id, due_date, status, completed_at, '
          'template:task_templates(id, user_id, goal_id, title, notes, life_area, proof_type, place_id, repeat_days, one_off_date, time_of_day, focus_minutes, min_chars, archived, place:places(id, user_id, name, lat, lng, radius_m)), '
          'proofs(id, instance_id, type, photo_path, ai_verdict, ai_confidence, ai_reason, distance_m, gps_accuracy_m, focus_minutes, reflection, tier, xp_awarded, created_at)',
        )
        .eq('due_date', _fmtDate(date))
        .order('created_at', ascending: true);

    final list = (data as List)
        .whereType<Map<String, dynamic>>()
        .map(TaskInstance.fromJson)
        .toList();

    // Sort: pending first, then by time_of_day, then title
    list.sort((a, b) {
      if (a.status != b.status) {
        return a.status == InstanceStatus.pending ? -1 : 1;
      }
      final ta = a.template.timeOfDay ?? '99:99';
      final tb = b.template.timeOfDay ?? '99:99';
      final cmp = ta.compareTo(tb);
      if (cmp != 0) return cmp;
      return a.template.title.compareTo(b.template.title);
    });
    return list;
  }

  Future<TaskInstance?> fetchInstanceById(String instanceId) async {
    final data = await _client
        .from('task_instances')
        .select(
          'id, user_id, template_id, due_date, status, completed_at, '
          'template:task_templates(id, user_id, goal_id, title, notes, life_area, proof_type, place_id, repeat_days, one_off_date, time_of_day, focus_minutes, min_chars, archived, place:places(id, user_id, name, lat, lng, radius_m)), '
          'proofs(id, instance_id, type, photo_path, ai_verdict, ai_confidence, ai_reason, distance_m, gps_accuracy_m, focus_minutes, reflection, tier, xp_awarded, created_at)',
        )
        .eq('id', instanceId)
        .maybeSingle();
    if (data == null) return null;
    return TaskInstance.fromJson(data);
  }

  // --- Task Templates ---
  Future<List<TaskTemplate>> fetchTemplates({String? goalId}) async {
    var query = _client
        .from('task_templates')
        .select(
          'id, user_id, goal_id, title, notes, life_area, proof_type, place_id, repeat_days, one_off_date, time_of_day, focus_minutes, min_chars, archived, place:places(id, user_id, name, lat, lng, radius_m)',
        )
        .eq('archived', false);
    if (goalId != null) {
      query = query.eq('goal_id', goalId);
    }
    final data = await query.order('created_at', ascending: false);
    return (data as List)
        .whereType<Map<String, dynamic>>()
        .map(TaskTemplate.fromJson)
        .toList();
  }

  Future<void> saveTemplate({
    String? id,
    required String title,
    String? notes,
    required LifeArea lifeArea,
    required ProofType proofType,
    String? placeId,
    String? goalId,
    required List<int> repeatDays,
    DateTime? oneOffDate,
    String? timeOfDay,
    int? focusMinutes,
    int? minChars,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw const AuthException('Not signed in');
    final payload = <String, dynamic>{
      'title': title.trim(),
      'notes': (notes ?? '').trim().isEmpty ? null : notes!.trim(),
      'life_area': lifeArea.value,
      'proof_type': proofType.value,
      'place_id': proofType.needsLocation ? placeId : null,
      'goal_id': goalId,
      'repeat_days': repeatDays,
      'one_off_date': repeatDays.isEmpty && oneOffDate != null ? _fmtDate(oneOffDate) : null,
      'time_of_day': timeOfDay,
      'focus_minutes': proofType == ProofType.timer ? (focusMinutes ?? 25) : null,
      'min_chars': proofType == ProofType.reflection ? (minChars ?? 100) : null,
    };
    if (id == null) {
      payload['user_id'] = uid;
      await _client.from('task_templates').insert(payload);
    } else {
      await _client.from('task_templates').update(payload).eq('id', id).eq('user_id', uid);
    }
  }

  Future<void> archiveTemplate(String id) async {
    await _client.from('task_templates').update({'archived': true}).eq('id', id);
  }

  // --- Photo Upload & Proof Submission ---
  Future<String> uploadProofPhoto(Uint8List jpegBytes) async {
    final uid = currentUserId;
    if (uid == null) throw const AuthException('Not signed in');
    final path = '$uid/${_uuid.v4()}.jpg';
    await _client.storage.from('proofs').uploadBinary(
          path,
          jpegBytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: false),
        );
    return path;
  }

  Future<SubmitProofResult> submitProof({
    required String instanceId,
    required ProofType type,
    String? photoPath,
    double? lat,
    double? lng,
    double? accuracy,
    int? focusMinutes,
    String? reflection,
    required String locale,
  }) async {
    final body = <String, dynamic>{
      'instance_id': instanceId,
      'type': type.value,
      'locale': locale,
    };
    if (photoPath != null) body['photo_path'] = photoPath;
    if (lat != null) body['lat'] = lat;
    if (lng != null) body['lng'] = lng;
    if (accuracy != null) body['accuracy'] = accuracy;
    if (focusMinutes != null) body['focus_minutes'] = focusMinutes;
    if (reflection != null) body['reflection'] = reflection;

    try {
      final res = await _client.functions.invoke('submit-proof', body: body);
      final data = res.data is Map<String, dynamic>
          ? res.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (data['result'] == 'accepted') {
        return SubmitProofResult(
          accepted: true,
          tier: ProofTier.fromString(data['tier'] as String?),
          xp: (data['xp'] as num?)?.toInt() ?? 0,
          aiReason: data['ai_reason'] as String?,
          profile: data['profile'] is Map<String, dynamic>
              ? Profile.fromJson(data['profile'] as Map<String, dynamic>)
              : null,
        );
      }
      if (data['result'] == 'rejected') {
        return SubmitProofResult(
          accepted: false,
          aiReason: data['reason'] as String?,
          errorCode: 'rejected',
        );
      }
      return SubmitProofResult(
        accepted: false,
        errorCode: data['code'] as String? ?? 'unknown',
        distanceM: (data['distance_m'] as num?)?.toInt(),
        radiusM: (data['radius_m'] as num?)?.toInt(),
        accuracyM: (data['accuracy_m'] as num?)?.toInt(),
      );
    } on FunctionException catch (e) {
      final details = e.details;
      if (details is Map) {
        return SubmitProofResult(
          accepted: false,
          errorCode: details['code'] as String? ?? 'error_${e.status}',
          distanceM: (details['distance_m'] as num?)?.toInt(),
          radiusM: (details['radius_m'] as num?)?.toInt(),
          accuracyM: (details['accuracy_m'] as num?)?.toInt(),
        );
      }
      return SubmitProofResult(accepted: false, errorCode: 'error_${e.status}');
    }
  }

  // --- Gallery ---
  Future<List<ProofRecord>> fetchPhotoProofs() async {
    final data = await _client
        .from('proofs')
        .select(
          'id, instance_id, type, photo_path, ai_verdict, ai_confidence, ai_reason, distance_m, gps_accuracy_m, focus_minutes, reflection, tier, xp_awarded, created_at, '
          'instance:task_instances(template:task_templates(title, life_area))',
        )
        .not('photo_path', 'is', null)
        .order('created_at', ascending: false)
        .limit(120);

    return (data as List)
        .whereType<Map<String, dynamic>>()
        .map(ProofRecord.fromJson)
        .toList();
  }

  Future<Map<String, String>> createSignedUrls(List<String> paths) async {
    if (paths.isEmpty) return {};
    final results = await _client.storage.from('proofs').createSignedUrls(paths, 3600);
    final map = <String, String>{};
    for (final item in results) {
      if (item.signedUrl.isNotEmpty) {
        map[item.path] = item.signedUrl;
      }
    }
    return map;
  }

  // --- Places ---
  Future<List<SavedPlace>> fetchPlaces() async {
    final data = await _client.from('places').select().order('created_at', ascending: false);
    return (data as List)
        .whereType<Map<String, dynamic>>()
        .map(SavedPlace.fromJson)
        .toList();
  }

  Future<SavedPlace> savePlace({
    String? id,
    required String name,
    required double lat,
    required double lng,
    required int radiusM,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw const AuthException('Not signed in');
    final payload = <String, dynamic>{
      'name': name.trim(),
      'lat': lat,
      'lng': lng,
      'radius_m': radiusM,
    };
    if (id == null) {
      payload['user_id'] = uid;
      final res = await _client.from('places').insert(payload).select().single();
      return SavedPlace.fromJson(res);
    } else {
      final res = await _client
          .from('places')
          .update(payload)
          .eq('id', id)
          .eq('user_id', uid)
          .select()
          .single();
      return SavedPlace.fromJson(res);
    }
  }

  Future<void> deletePlace(String id) async {
    await _client.from('places').delete().eq('id', id);
  }

  // --- Goals ---
  Future<List<Goal>> fetchGoals() async {
    final data = await _client
        .from('goals')
        .select()
        .eq('archived', false)
        .order('created_at', ascending: false);
    return (data as List)
        .whereType<Map<String, dynamic>>()
        .map(Goal.fromJson)
        .toList();
  }

  Future<Map<String, int>> fetchGoalProvenCounts() async {
    final data = await _client
        .from('task_instances')
        .select('status, template:task_templates(goal_id)')
        .eq('status', 'done');
    final counts = <String, int>{};
    for (final row in (data as List).whereType<Map<String, dynamic>>()) {
      final tpl = row['template'];
      if (tpl is Map<String, dynamic>) {
        final gid = tpl['goal_id'] as String?;
        if (gid != null) {
          counts[gid] = (counts[gid] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  Future<void> saveGoal({
    String? id,
    required String title,
    required LifeArea lifeArea,
    DateTime? targetDate,
    int? targetCount,
  }) async {
    final uid = currentUserId;
    if (uid == null) throw const AuthException('Not signed in');
    final payload = <String, dynamic>{
      'title': title.trim(),
      'life_area': lifeArea.value,
      'target_date': targetDate != null ? _fmtDate(targetDate) : null,
      'target_count': targetCount,
    };
    if (id == null) {
      payload['user_id'] = uid;
      await _client.from('goals').insert(payload);
    } else {
      await _client.from('goals').update(payload).eq('id', id).eq('user_id', uid);
    }
  }

  Future<void> archiveGoal(String id) async {
    await _client.from('goals').update({'archived': true}).eq('id', id);
  }

  // --- Stats ---
  Future<StatsData> fetchStats(DateTime localToday) async {
    final monthStart = DateTime(localToday.year, localToday.month, 1);
    final thirtyDaysAgo = localToday.subtract(const Duration(days: 29));
    final fromDate = monthStart.isBefore(thirtyDaysAgo) ? monthStart : thirtyDaysAgo;

    final instancesRaw = await _client
        .from('task_instances')
        .select('due_date, status')
        .gte('due_date', _fmtDate(fromDate))
        .lte('due_date', _fmtDate(localToday));

    final dayTotals = <String, ({int due, int done})>{};
    for (final row in (instancesRaw as List).whereType<Map<String, dynamic>>()) {
      final d = row['due_date'] as String;
      final isDone = row['status'] == 'done';
      final prev = dayTotals[d] ?? (due: 0, done: 0);
      dayTotals[d] = (due: prev.due + 1, done: prev.done + (isDone ? 1 : 0));
    }

    final sinceIso = thirtyDaysAgo.toUtc().toIso8601String();
    final proofsRaw = await _client
        .from('proofs')
        .select('xp_awarded, instance:task_instances(template:task_templates(life_area))')
        .gte('created_at', sinceIso);

    final xpByArea = <LifeArea, int>{for (final a in LifeArea.values) a: 0};
    for (final row in (proofsRaw as List).whereType<Map<String, dynamic>>()) {
      final xp = (row['xp_awarded'] as num?)?.toInt() ?? 0;
      final inst = row['instance'];
      if (inst is Map<String, dynamic>) {
        final tpl = inst['template'];
        if (tpl is Map<String, dynamic>) {
          final area = LifeArea.fromString(tpl['life_area'] as String?);
          xpByArea[area] = (xpByArea[area] ?? 0) + xp;
        }
      }
    }

    return StatsData(
      today: localToday,
      dayTotals: dayTotals,
      xpByArea: xpByArea,
    );
  }

  // --- Account deletion ---
  Future<void> deleteAccount() async {
    final res = await _client.functions.invoke('delete-account');
    if (res.status >= 400) {
      throw Exception('Account deletion failed');
    }
    await _client.auth.signOut();
  }
}

class StatsData {
  const StatsData({
    required this.today,
    required this.dayTotals,
    required this.xpByArea,
  });

  final DateTime today;
  final Map<String, ({int due, int done})> dayTotals;
  final Map<LifeArea, int> xpByArea;
}
