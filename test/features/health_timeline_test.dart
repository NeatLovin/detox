import 'dart:convert';
import 'dart:io';

import 'package:detox/features/addictions/domain/addiction.dart';
import 'package:detox/features/health_timeline/domain/health_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final json = jsonDecode(File('assets/content/health_timeline_fr.json').readAsStringSync())
      as Map<String, dynamic>;
  final timelines = HealthTimelines.fromJson(json);

  test('every addiction type has a timeline', () {
    for (final type in AddictionType.values) {
      expect(timelines.byType[type], isNotNull, reason: type.name);
      expect(timelines.byType[type]!.milestones, isNotEmpty, reason: type.name);
    }
    expect(timelines.disclaimer, isNotEmpty);
  });

  test('milestones are sorted, unique in time and filled in', () {
    for (final entry in timelines.byType.entries) {
      final ms = entry.value.milestones;
      for (var i = 1; i < ms.length; i++) {
        expect(ms[i].after > ms[i - 1].after, isTrue, reason: '${entry.key} #$i');
      }
      for (final m in ms) {
        expect(m.title.trim(), isNotEmpty);
        expect(m.body.trim(), isNotEmpty);
      }
    }
  });

  test('body timelines cite a source; progress ones make no medical claim', () {
    for (final entry in timelines.byType.entries) {
      final t = entry.value;
      if (t.kind == TimelineKind.body) {
        expect(t.source, isNotNull, reason: entry.key.name);
        expect(t.sourceUrl, startsWith('https://'), reason: entry.key.name);
      }
    }
    expect(timelines.byType[AddictionType.porn]!.kind, TimelineKind.progress);
    expect(timelines.byType[AddictionType.sugar]!.kind, TimelineKind.progress);
  });

  test('alcohol shows the withdrawal safety warning', () {
    expect(timelines.byType[AddictionType.alcohol]!.warning, contains('médecin'));
  });

  test('20 min is the first step of the NHS timeline', () {
    final t = timelines.byType[AddictionType.cigarette]!;
    expect(t.milestones.first.after, const Duration(minutes: 20));
  });
}
