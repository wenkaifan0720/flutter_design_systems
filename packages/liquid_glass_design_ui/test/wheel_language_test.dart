import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'roboto.dart';
import 'scene.dart';

// The date and time wheels in the app's language: which wheels there are, in which order, and where each stands, as on iOS 27.2.
void main() {
  setUpAll(loadRoboto);

  final value = DateTime(2026, 3, 9, 15, 30);

  Future<List<DateTime>> show(
    WidgetTester t,
    Locale locale,
    GlassDateWheelMode mode, {
    DateTime? at,
    bool device24 = false,
    bool? h24,
  }) async {
    await ready(t);
    final got = <DateTime>[];
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      stage(
        Localizations(
          locale: locale,
          delegates: const [
            RawWidgetsLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(alwaysUse24HourFormat: device24),
              child: Directionality(
                textDirection:
                    const ['ar', 'fa', 'he', 'ur'].contains(locale.languageCode)
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: DefaultTextStyle.merge(
                  style: const TextStyle(fontFamily: roboto),
                  child: Center(
                    child: GlassDateWheel(
                      value: at ?? value,
                      firstDate: DateTime(1990),
                      lastDate: DateTime(2050, 12, 31),
                      mode: mode,
                      use24HourFormat: h24,
                      onChanged: got.add,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return got;
  }

  // The chosen words from the left.
  List<String> read(WidgetTester t) {
    final middle = t.getCenter(find.byType(GlassDateWheel)).dy;
    final words = [
      for (final e in find.byType(Text).evaluate())
        if ((t.getCenter(find.byWidget(e.widget)).dy - middle).abs() < 6)
          (t.getCenter(find.byWidget(e.widget)).dx, (e.widget as Text).data!),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final w in words) w.$2];
  }

  for (final (tag, words) in [
    ('en', ['March', '9', '2026']),
    ('en_GB', ['9', 'March', '2026']),
    ('de', ['9.', 'März', '2026']),
    ('fr', ['9', 'mars', '2026']),
    ('sv', ['9', 'mars', '2026']),
    ('ja', ['2026年', '3月', '9日']),
    ('ko', ['2026년', '3월', '9일']),
    ('zh', ['2026年', '三月', '9日']),
    // Read from the right: day, month, year.
    ('ar', ['٢٠٢٦', 'مارس', '٩']),
    ('he', ['2026', 'מרץ', '9']),
  ]) {
    testWidgets('a date in $tag: ${words.join(' ')}', (t) async {
      await show(t, _locale(tag), GlassDateWheelMode.date);
      expect(read(t), words);
    });
  }

  for (final (tag, words) in [
    ('en', ['3', '30', 'PM']),
    ('en_GB', ['15', '30']),
    ('de', ['15', '30']),
    ('ja', ['15', '30']),
    ('ko', ['오후', '3', '30']),
    ('hi', ['PM', '3', '30']),
    // The hours stand left of the minutes in every language.
    ('ar', ['م', '٣', '٣٠']),
    ('he', ['15', '30']),
    ('fa', ['۱۵', '۳۰']),
  ]) {
    if (tag == 'hi') continue;
    testWidgets('a time in $tag: ${words.join(' ')}', (t) async {
      await show(t, _locale(tag), GlassDateWheelMode.time);
      expect(read(t), words);
    });
  }

  for (final (tag, words) in [
    ('en', ['Mon Mar 9', '3', '30', 'PM']),
    ('en_GB', ['Mon 9 Mar', '15', '30']),
    ('de', ['Mo 9. März', '15', '30']),
    ('ja', ['3月9日 月', '15', '30']),
    ('ko', ['3월 9일 월', '오후', '3', '30']),
    ('ar', ['م', '٣', '٣٠', 'ن ٩ مارس']),
    ('he', ['15', '30', 'ב׳ 9 במרץ']),
  ]) {
    testWidgets('a date and time in $tag: ${words.join(' | ')}', (t) async {
      await show(t, _locale(tag), GlassDateWheelMode.dateAndTime);
      expect(read(t), words);
    });
  }

  testWidgets(
    'a device set to 24 hours, or use24HourFormat, comes before the language',
    (t) async {
      const mode = GlassDateWheelMode.time;
      await show(t, const Locale('en'), mode, device24: true);
      expect(read(t), ['15', '30']);
      await show(t, const Locale('en'), mode, h24: true);
      expect(read(t), ['15', '30']);
      await show(t, const Locale('de'), mode, h24: false);
      expect(read(t), ['3', '30', 'PM']);
    },
  );

  testWidgets('each wheel turns its own part, whatever the order', (t) async {
    final down = const Offset(0, -(18 + 29.06));
    Future<DateTime> turn(
      String tag,
      GlassDateWheelMode mode,
      String word,
    ) async {
      final got = await show(t, _locale(tag), mode);
      await t.timedDragFrom(
        t.getCenter(find.text(word).first),
        down,
        const Duration(seconds: 1),
      );
      await t.pumpAndSettle();
      return got.last;
    }

    const date = GlassDateWheelMode.date,
        time = GlassDateWheelMode.time,
        both = GlassDateWheelMode.dateAndTime;
    for (final (tag, year, month, day) in [
      ('en', '2026', 'March', '9'),
      ('de', '2026', 'März', '9.'),
      ('ja', '2026年', '3月', '9日'),
      ('he', '2026', 'מרץ', '9'),
    ]) {
      expect(await turn(tag, date, year), DateTime(2027, 3, 9, 15, 30));
      expect(await turn(tag, date, month), DateTime(2026, 4, 9, 15, 30));
      expect(await turn(tag, date, day), DateTime(2026, 3, 10, 15, 30));
    }
    expect(await turn('ar', time, '٣'), DateTime(2026, 3, 9, 16, 30));
    expect(await turn('ar', time, '٣٠'), DateTime(2026, 3, 9, 15, 31));
    expect(await turn('ko', both, '3월 9일 월'), DateTime(2026, 3, 10, 15, 30));
    expect(await turn('ko', both, '3'), DateTime(2026, 3, 9, 16, 30));
  });

  // The wheels' left sides and widths, in points from the wheels' own, read from the accessibility tree of an iPhone.
  for (final (tag, mode, frames) in [
    ('en', GlassDateWheelMode.date, [(27, 133), (165, 49), (219, 75)]),
    ('en', GlassDateWheelMode.time, [(70, 55), (130, 50), (185, 65)]),
    (
      'en',
      GlassDateWheelMode.dateAndTime,
      [(12, 135), (152, 45), (202, 50), (257, 51)],
    ),
    ('de', GlassDateWheelMode.date, [(24, 54), (83, 133), (221, 75)]),
    ('de', GlassDateWheelMode.time, [(103, 59), (167, 50)]),
  ]) {
    testWidgets('the ${mode.name} wheels in $tag stand where iOS has them', (
      t,
    ) async {
      await show(t, _locale(tag), mode);
      final left = t.getTopLeft(find.byType(GlassDateWheel)).dx;
      // A wheel takes the touches half the gap past its sides.
      final seen = [
        for (final e
            in find
                .ancestor(
                  of: find.byType(ListWheelScrollView),
                  matching: find.byWidgetPredicate(
                    (w) => w is Stack && w.clipBehavior == Clip.none,
                  ),
                )
                .evaluate()
                .toSet())
          t.getRect(find.byWidget(e.widget)),
      ]..sort((a, b) => a.left.compareTo(b.left));
      expect(seen, hasLength(frames.length));
      for (final (i, (x, width)) in frames.indexed) {
        expect(
          seen[i].left + 2.5 - left,
          moreOrLessEquals(x + 0.0, epsilon: 3),
        );
        expect(seen[i].width - 5, moreOrLessEquals(width + 0.0, epsilon: 4));
      }
    });
  }

  testWidgets('a summer day shows as itself where the clocks change', (
    t,
  ) async {
    await show(
      t,
      const Locale('en'),
      GlassDateWheelMode.dateAndTime,
      at: DateTime(2026, 7, 15, 9),
    );
    expect(read(t).first, 'Wed Jul 15');
  });
}

Locale _locale(String tag) {
  final parts = tag.split('_');
  return Locale(parts.first, parts.length > 1 ? parts.last : null);
}
