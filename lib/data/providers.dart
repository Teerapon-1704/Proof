import 'dart:ui';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models/enums.dart';
import 'models/goal.dart';
import 'models/place.dart';
import 'models/profile.dart';
import 'models/task_models.dart';
import 'repositories/proof_repository.dart';

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final proofRepositoryProvider = Provider<ProofRepository>(
  (ref) => ProofRepository(ref.watch(supabaseProvider)),
);

final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(supabaseProvider).auth.onAuthStateChange,
);

final currentUserProvider = Provider<User?>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(supabaseProvider).auth.currentUser;
});

const _kLocalePrefKey = 'proof_locale';

class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    _loadSaved();
    final sys = PlatformDispatcher.instance.locale;
    return sys.languageCode == 'th' ? const Locale('th') : const Locale('en');
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kLocalePrefKey);
    if (saved != null && (saved == 'th' || saved == 'en')) {
      state = Locale(saved);
    }
  }

  Future<void> setLocale(Locale locale, {bool syncProfile = true}) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocalePrefKey, locale.languageCode);
    if (syncProfile && ref.read(currentUserProvider) != null) {
      try {
        await ref
            .read(proofRepositoryProvider)
            .updateProfile(locale: locale.languageCode);
      } catch (_) {
        // ignore background sync failure
      }
    }
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(
  LocaleController.new,
);

final profileProvider = FutureProvider<Profile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final profile = await ref.read(proofRepositoryProvider).fetchProfile();
  return profile;
});

final localDateProvider = FutureProvider<DateTime>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return DateTime.now();
  return ref.read(proofRepositoryProvider).fetchLocalDate();
});

final todayInstancesProvider = FutureProvider<List<TaskInstance>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  final repo = ref.read(proofRepositoryProvider);
  final today = await repo.fetchLocalDate();
  await repo.ensureInstances(today);
  return repo.fetchInstancesForDate(today);
});

class AreaFilterController extends Notifier<LifeArea?> {
  @override
  LifeArea? build() => null;

  void select(LifeArea? area) => state = area;
}

final areaFilterProvider = NotifierProvider<AreaFilterController, LifeArea?>(
  AreaFilterController.new,
);

final placesProvider = FutureProvider<List<SavedPlace>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.read(proofRepositoryProvider).fetchPlaces();
});

final goalsProvider = FutureProvider<List<Goal>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.read(proofRepositoryProvider).fetchGoals();
});

final goalProvenCountsProvider = FutureProvider<Map<String, int>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const {};
  return ref.read(proofRepositoryProvider).fetchGoalProvenCounts();
});

final galleryProvider =
    FutureProvider<({List<ProofRecord> proofs, Map<String, String> signedUrls})>(
        (ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return (proofs: const <ProofRecord>[], signedUrls: const <String, String>{});
  final repo = ref.read(proofRepositoryProvider);
  final proofs = await repo.fetchPhotoProofs();
  final paths = proofs
      .map((p) => p.photoPath)
      .whereType<String>()
      .where((p) => p.isNotEmpty)
      .toList();
  final urls = await repo.createSignedUrls(paths);
  return (proofs: proofs, signedUrls: urls);
});

final statsProvider = FutureProvider<StatsData>((ref) async {
  final repo = ref.read(proofRepositoryProvider);
  final today = await repo.fetchLocalDate();
  return repo.fetchStats(today);
});
