// The settings under Adjust: what a slider says is what the theme has, both its
// ends change the picture and hold Stint's words on a phone and on a computer,
// and a change reaches the running app as it reaches one that opens with it.
import 'dart:typed_data';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/look_settings.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

const _phone = Size(402, 874), _computer = Size(1440, 900);
const _places = [Place.today, Place.tasks, Place.projects, Place.settings];

/// Those that show only while something moves, and those of a shader that a
/// test doesn't load.
const _unseen = {'northern_lights: drift', 'hologram: lines'};

/// Those that may arrange a page anew: with rounded corners Brutalism's fields
/// can't share their lines any more, and larger words need more lines on a phone.
const _rearranging = {
  'brutal: corner',
  'phone, ant: text',
  'phone, spectrum: scale',
  'phone, terminal: text',
};

/// The values whose pictures are looked at: a slider's ends, each of the others.
Iterable<String> _shown(LookSetting<Object?> setting) => setting is LookSlider
    ? {setting.values.first, setting.values.last}
    : setting.values;

void main() {
  for (final MapEntry(key: id, value: look) in lookSettings.entries) {
    test('$id: every style lies between the ends, in light and in dark', () {
      final alone = {
        for (final setting in look.settings.all)
          if (setting case LookChoice(:final styleOnly)) ...styleOnly,
      };
      for (final style in look.styles) {
        for (final brightness in Brightness.values) {
          final values = look.values(style, brightness: brightness);
          for (final setting in look.settings.all) {
            final value = values[setting.id]!;
            final reason = '$style, ${brightness.name}: ${setting.name}';
            switch (setting) {
              case LookSlider(:final from, :final to):
                expect(
                  double.parse(value),
                  inInclusiveRange(from, to),
                  reason: reason,
                );
              case LookSwitch():
                expect(setting.values, contains(value), reason: reason);
              case LookChoice(:final options):
                expect(options.keys, contains(value), reason: reason);
                alone.remove(value);
            }
          }
        }
      }
      expect(alone, isEmpty, reason: 'no style has these');
    });

    test('$id: a style takes every value it is given', () {
      for (final style in look.styles) {
        for (final setting in look.settings.all) {
          for (final value in setting.values) {
            expect(
              look.values(style, changed: {setting.id: value})[setting.id],
              value,
              reason: '$style: ${setting.name}',
            );
          }
        }
      }
    });

    test('$id: what goes away with another setting is there without it', () {
      for (final setting in look.settings.all) {
        if (setting.goneWith case (final id, final value)) {
          final other = look.settings.all.firstWhere((other) => other.id == id);
          expect(other.values, contains(value), reason: setting.name);
          expect(other.values.length, greaterThan(1));
        }
      }
    });

    testWidgets('$id: every setting changes the picture', (tester) async {
      final own = look.values('default');
      var left = [
        for (final setting in look.settings.all)
          if (!_unseen.contains('$id: ${setting.id}'))
            for (final value in _shown(setting))
              if (value != own[setting.id]) (setting, value),
      ];
      // First where a reader mostly sees it. What shows in dark mode alone, or
      // under a finger, says so in its note.
      for (final (size, appearance) in [
        (_computer, Appearance.light),
        (_computer, Appearance.dark),
        (_phone, Appearance.light),
      ]) {
        if (left.isEmpty) break;
        final app = await _open(tester, id, size, appearance: appearance);
        final first = await _pictures(tester);
        final again = await _pictures(tester);
        // An agent at work shows its seconds: such a page changes by itself.
        final steady = [
          for (final (i, picture) in first.indexed)
            if (listEquals(again[i], picture)) i,
        ];
        expect(steady.length, greaterThan(1));
        final same = <(LookSetting<Object?>, String)>[];
        for (final (setting, value) in left) {
          await _adjust(tester, app, {setting.id: value});
          final now = await _pictures(tester);
          if (steady.every((i) => listEquals(now[i], first[i]))) {
            same.add((setting, value));
          }
        }
        for (final (setting, _) in same) {
          expect(setting.note, isNotNull, reason: '${setting.name} is hidden');
        }
        left = same;
        await _close(tester);
      }
      expect([
        for (final (setting, value) in left) '${setting.name} at $value',
      ], isEmpty);
    });

    for (final (device, size) in [('phone', _phone), ('computer', _computer)]) {
      testWidgets('$id, $device: the words fit at both ends', (tester) async {
        final app = await _open(tester, id, size);
        final own = await _cut(tester);
        final all = look.settings.all;
        for (final (name, values) in [
          for (final setting in all)
            for (final value in _shown(setting))
              ('${setting.name} at $value', {setting.id: value}),
          ('all at their first', {for (final s in all) s.id: s.values.first}),
          ('all at their last', {for (final s in all) s.id: s.values.last}),
        ]) {
          await _adjust(tester, app, values);
          expect(tester.takeException(), isNull, reason: name);
          expect((await _cut(tester)).difference(own), isEmpty, reason: name);
        }
        await _close(tester);
      });

      testWidgets('$id, $device: a setting never changes how a page is '
          'arranged', (tester) async {
        final app = await _open(tester, id, size);
        var own = await _arranged(tester);
        for (final setting in look.settings.all) {
          final said = '$id: ${setting.id}';
          if (_rearranging.contains(said) ||
              _rearranging.contains('$device, $said')) {
            continue;
          }
          for (final value in _shown(setting)) {
            await _adjust(tester, app, {setting.id: value});
            final now = await _arranged(tester);
            var other = _otherwise(own, now);
            if (other.isNotEmpty) {
              // Its people and agents work on, so the lists may have moved.
              await _adjust(tester, app, const {});
              own = await _arranged(tester);
              other = _otherwise(own, now);
            }
            expect(other, isEmpty, reason: '${setting.name} at $value');
          }
        }
        await _close(tester);
      });
    }

    testWidgets('$id: a change reaches the running app, which keeps its place '
        'and what was typed, as it reaches one that opens with it', (
      tester,
    ) async {
      final values = {for (final s in look.settings.all) s.id: s.values.last};
      // The same steps for both, so that the app is as old.
      Future<List<Uint8List>> through(Map<String, String> first) async {
        final app = await _open(tester, id, _computer, values: first);
        final host = _host(tester);
        await host.go(Place.tasks);
        await _rest(tester);
        await tester.enterText(find.byType(EditableText).first, 'pots');
        await _rest(tester);
        await _adjust(tester, app, values);
        expect(_host(tester), same(host), reason: 'the app starts anew');
        expect(find.text('pots'), findsWidgets);
        final pictures = await _pictures(tester);
        await _close(tester);
        return pictures;
      }

      final changed = await through(const {}), opened = await through(values);
      for (final (i, place) in _places.indexed) {
        expect(listEquals(changed[i], opened[i]), isTrue, reason: '$place');
      }
    });
  }

  test('no design system offers more than three settings', () {
    expect([
      for (final MapEntry(key: id, value: look) in lookSettings.entries)
        if (look.settings.all.length > 3) id,
    ], isEmpty);
  });

  test('an address keeps what is changed', () {
    expect(LookAdjustments.parse('corner-12_surface-grain'), {
      'corner': '12',
      'surface': 'grain',
    });
    expect(LookAdjustments.parse('corner-0.5_x_-3'), {'corner': '0.5'});
    expect(LookAdjustments.parse(null), isEmpty);
  });
}

/// Stint at ten o'clock, for good: its timer shows the seconds.
class _StillLaunch extends StintLaunch {
  const _StillLaunch({super.appearance});

  @override
  StintRepository createRepository() =>
      StintRepository(clock: () => studyMorning);
}

Future<Widget> _open(
  WidgetTester tester,
  String look,
  Size size, {
  Map<String, String> values = const {},
  Appearance appearance = Appearance.light,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Pictures are taken at rest.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final app = await tester.runAsync(
    () => studies.openStudy(look, _StillLaunch(appearance: appearance)),
  );
  await _adjust(tester, app!, values);
  // What a look paints with may take a moment to load.
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  return app;
}

Future<void> _adjust(
  WidgetTester tester,
  Widget app,
  Map<String, String> values,
) async {
  await tester.pumpWidget(LookAdjustments(values: values, child: app));
  await _rest(tester);
}

StudioHost _host(WidgetTester tester) => tester
    .widget<StudioScope>(find.byType(StudioScope).first)
    .host
    .currentState!;

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Each of [_places] as it is drawn.
Future<List<Uint8List>> _pictures(WidgetTester tester) async {
  final all = <Uint8List>[];
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    final view = tester.binding.renderViews.single;
    all.add(
      (await tester.runAsync(() async {
        final image = await (view.debugLayer! as OffsetLayer).toImage(
          Offset.zero & tester.view.physicalSize,
        );
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!,
    );
  }
  return all;
}

final _letters = RegExp(r'[\p{L}\d]', unicode: true);

/// The words of [now] that stand otherwise than in [own].
List<String> _otherwise(Map<String, String> own, Map<String, String> now) => [
  for (final MapEntry(key: words, value: way) in now.entries)
    if (own[words] case final before? when before != way)
      '$words: $before, now $way',
];

/// How the words on [_places] stand to those before them: under them, or beside
/// them, as in the next column. Signs and initials don't count.
Future<Map<String, String>> _arranged(WidgetTester tester) async {
  final arranged = <String, String>{};
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    (String, Rect)? before;
    for (final words in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      final said = words.text.toPlainText();
      if (_letters.allMatches(said).length < 3 || words.size.isEmpty) continue;
      final at = MatrixUtils.transformRect(
        words.getTransformTo(null),
        Offset.zero & words.size,
      );
      if (before case (final other, final rect)) {
        arranged.putIfAbsent(
          '${place.name}: $other | $said',
          () => at.top >= rect.bottom - 1 ? 'under' : 'beside',
        );
      }
      before = (said, at);
    }
  }
  return arranged;
}

/// The words on [_places] that are cut off.
Future<Set<String>> _cut(WidgetTester tester) async {
  final cut = <String>{};
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    for (final words in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      if (words.didExceedMaxLines) {
        cut.add('${place.name}: ${words.text.toPlainText()}');
      }
    }
  }
  return cut;
}
