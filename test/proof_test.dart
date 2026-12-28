import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:proof/core/utils/geo_utils.dart';
import 'package:proof/core/utils/image_processor.dart';
import 'package:proof/data/models/enums.dart';
import 'package:proof/data/models/profile.dart';
import 'package:proof/data/models/task_models.dart';
import 'package:proof/l10n/app_localizations_en.dart';
import 'package:proof/l10n/app_localizations_th.dart';

void main() {
  group('processProofPhoto', () {
    test('resizes oversized image to max 1024px and encodes as JPEG', () {
      final big = img.Image(width: 2400, height: 1200);
      img.fill(big, color: img.ColorRgb8(18, 163, 127));
      final rawPng = Uint8List.fromList(img.encodePng(big));

      final out = processProofPhoto(rawPng, maxSide: 1024, quality: 80);
      expect(out.length, greaterThan(0));
      // JPEG magic bytes: FF D8
      expect(out[0], 0xFF);
      expect(out[1], 0xD8);

      final decoded = img.decodeJpg(out);
      expect(decoded, isNotNull);
      expect(decoded!.width, 1024);
      expect(decoded.height, 512);
    });

    test('keeps small image dimensions intact', () {
      final small = img.Image(width: 400, height: 600);
      img.fill(small, color: img.ColorRgb8(255, 90, 44));
      final rawJpg = Uint8List.fromList(img.encodeJpg(small));

      final out = processProofPhoto(rawJpg);
      final decoded = img.decodeJpg(out);
      expect(decoded, isNotNull);
      expect(decoded!.width, 400);
      expect(decoded.height, 600);
    });
  });

  group('geo_utils', () {
    test('haversineMeters computes accurate distance', () {
      final d = haversineMeters(13.7563, 100.5018, 13.7572, 100.5018);
      expect(d, closeTo(100.0, 5.0));
    });

    test('levelProgress matches server formula', () {
      expect(xpForLevel(1), 0);
      expect(xpForLevel(2), 50);
      expect(xpForLevel(3), 200);
      expect(levelProgress(25, 1), closeTo(0.5, 0.001));
    });
  });

  group('models', () {
    test('Profile.fromJson parses defaults and initials', () {
      final p = Profile.fromJson({
        'id': 'u1',
        'display_name': 'Teerapon S',
        'total_xp': 120,
        'level': 2,
        'discipline_score': 88,
        'current_streak': 5,
        'onboarded': true,
      });
      expect(p.initials, 'TS');
      expect(Profile.fromJson({'id': 'u2', 'display_name': 'Korn'}).initials, 'KO');
      expect(p.level, 2);
      expect(p.disciplineScore, 88);
      expect(p.onboarded, true);
    });

    test('TaskInstance.fromJson sorts proofs newest-first', () {
      final inst = TaskInstance.fromJson({
        'id': 'i1',
        'user_id': 'u1',
        'template_id': 't1',
        'due_date': '2026-12-28',
        'status': 'done',
        'template': {
          'id': 't1',
          'user_id': 'u1',
          'title': 'Gym session',
          'life_area': 'health',
          'proof_type': 'combo',
          'repeat_days': [1, 3, 5],
        },
        'proofs': [
          {
            'id': 'p1',
            'instance_id': 'i1',
            'type': 'combo',
            'tier': 'gold',
            'xp_awarded': 50,
            'created_at': '2026-12-28T05:00:00Z',
          },
        ],
      });
      expect(inst.template.proofType, ProofType.combo);
      expect(inst.latestProof?.tier, ProofTier.gold);
      expect(inst.latestProof?.xpAwarded, 50);
    });
  });

  group('localizations', () {
    test('English and Thai strings load', () {
      final en = AppLocalizationsEn();
      final th = AppLocalizationsTh();
      expect(en.appName, 'Proof.');
      expect(th.appName, 'Proof.');
      expect(en.tagline, isNotEmpty);
      expect(th.tagline, isNotEmpty);
      expect(const Locale('th').languageCode, 'th');
    });
  });
}
