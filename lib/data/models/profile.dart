class Profile {
  const Profile({
    required this.id,
    this.displayName,
    this.locale = 'en',
    this.timezone = 'Asia/Bangkok',
    this.totalXp = 0,
    this.level = 1,
    this.disciplineScore = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastProvenDate,
    this.streakFreezes = 1,
    this.onboarded = false,
  });

  final String id;
  final String? displayName;
  final String locale;
  final String timezone;
  final int totalXp;
  final int level;
  final int disciplineScore;
  final int currentStreak;
  final int bestStreak;
  final DateTime? lastProvenDate;
  final int streakFreezes;
  final bool onboarded;

  factory Profile.fromJson(Map<String, dynamic> json) {
    final lastDateRaw = json['last_proven_date'] as String?;
    return Profile(
      id: json['id'] as String,
      displayName: json['display_name'] as String?,
      locale: (json['locale'] as String?) ?? 'en',
      timezone: (json['timezone'] as String?) ?? 'Asia/Bangkok',
      totalXp: (json['total_xp'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      disciplineScore: (json['discipline_score'] as num?)?.toInt() ?? 0,
      currentStreak: (json['current_streak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['best_streak'] as num?)?.toInt() ?? 0,
      lastProvenDate: lastDateRaw != null ? DateTime.tryParse(lastDateRaw) : null,
      streakFreezes: (json['streak_freezes'] as num?)?.toInt() ?? 1,
      onboarded: (json['onboarded'] as bool?) ?? false,
    );
  }

  String get initials {
    final name = (displayName ?? '').trim();
    if (name.isEmpty) return 'P';
    final parts = name.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.take(2).toString().toUpperCase();
    }
    return '${parts.first.characters.first}${parts.last.characters.first}'.toUpperCase();
  }
}

extension _StringChars on String {
  Iterable<String> get characters => runes.map((r) => String.fromCharCode(r));
}
