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

import 'looks.dart';

const _phone = Size(402, 874), _computer = Size(1440, 900);
const _places = [Place.today, Place.tasks, Place.projects, Place.settings];

/// Those that show only while something moves, and those of a shader that a
/// test doesn't load.
const _unseen = {'northern_lights: drift', 'hologram: lines'};

/// Those that may arrange a page anew: with rounded corners Brutalism's fields
/// can't share their lines any more, and larger words need more lines on a phone.
/// The words of Mac OS 9 and Windows 95 grow with their pixels.
const _rearranging = {
  'brutal: corner',
  'mac_os_9: pixelSize',
  'windows_95: pixelSize',
  'phone, ant: text',
  'phone, terminal: text',
};

/// The values whose pictures are looked at: a slider's ends, each of the others.
Iterable<String> _shown(LookSetting<Object?> setting) => setting is LookSlider
    ? {setting.values.first, setting.values.last}
    : setting.values;

void main() {
  for (final MapEntry(key: id, value: look) in lookSettings.entries) {
    if (!looks.contains(id)) continue;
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

    if (look.settings.computers case final computers?) {
      test('$id: every style can be shown in each design for a computer', () {
        expect(computers.options.length, greaterThan(1));
        for (final style in look.styles) {
          for (final value in computers.values) {
            expect(look.computer(style, changed: value), value, reason: style);
          }
        }
        // What the pages are told.
        final told = look.toJson()['computers']! as Map<String, Object>;
        final own = told['own']! as Map<String, String>;
        expect(told['names'], computers.options);
        for (final style in look.styles) {
          expect(own[style] ?? computers.values.first, look.computer(style));
        }
      });
    }

    test('$id: what goes away with another setting is there without it', () {
      for (final setting in look.settings.all) {
        if (setting.goneWith case (final id, final value)) {
          final other = look.settings.all.firstWhere((other) => other.id == id);
          expect(other.values, contains(value), reason: setting.name);
          expect(other.values.length, greaterThan(1));
        }
      }
    });

    // Each value is looked at once on each device, and all is asked there.
    testWidgets('$id: every setting changes the picture, the words fit at both '
        'ends, and no page is arranged anew', (tester) async {
      final own = look.values('default'), all = look.settings.all;
      var left = {
        for (final setting in all)
          if (!_unseen.contains('$id: ${setting.id}'))
            for (final value in _shown(setting))
              if (value != own[setting.id]) (setting, value),
      };
      // First where a reader mostly sees it. What shows on a phone alone, in dark
      // mode or under a finger, says so in its note.
      for (final (device, size, appearance) in [
        ('computer', _computer, Appearance.light),
        ('phone', _phone, Appearance.light),
        ('computer in the dark', _computer, Appearance.dark),
      ]) {
        final light = appearance == Appearance.light;
        if (!light && left.isEmpty) break;
        final app = await _open(tester, id, size, appearance: appearance);
        final drawn = left.isNotEmpty;
        var before = await _visit(tester, drawn: drawn);
        final first = before.pictures;
        // An agent at work shows its seconds: such a page changes by itself.
        final again = (await _visit(tester, drawn: drawn)).pictures;
        final steady = [
          for (final (i, picture) in first.indexed)
            if (listEquals(again[i], picture)) i,
        ];
        if (drawn) expect(steady.length, greaterThan(1));
        for (final setting in all) {
          final said = '$id: ${setting.id}';
          final moves =
              _rearranging.contains(said) ||
              _rearranging.contains('$device, $said');
          for (final value in _shown(setting)) {
            final asked = left.contains((setting, value));
            if (!light && !asked) continue;
            final reason = '$device, ${setting.name} at $value';
            await _adjust(tester, app, {setting.id: value});
            expect(tester.takeException(), isNull, reason: reason);
            final now = await _visit(tester, drawn: asked);
            if (asked &&
                steady.any((i) => !listEquals(now.pictures[i], first[i]))) {
              left.remove((setting, value));
            }
            if (!light) continue;
            expect(now.cut.difference(before.cut), isEmpty, reason: reason);
            if (moves) continue;
            var other = _otherwise(before.arranged, now.arranged);
            if (other.isNotEmpty) {
              // Its people and agents work on, so the lists may have moved.
              await _adjust(tester, app, const {});
              before = await _visit(tester);
              other = _otherwise(before.arranged, now.arranged);
            }
            expect(other, isEmpty, reason: reason);
          }
        }
        if (light) {
          for (final (name, values) in [
            ('all at their first', {for (final s in all) s.id: s.values.first}),
            ('all at their last', {for (final s in all) s.id: s.values.last}),
          ]) {
            await _adjust(tester, app, values);
            expect(tester.takeException(), isNull, reason: '$device, $name');
            expect(
              (await _visit(tester)).cut.difference(before.cut),
              isEmpty,
              reason: '$device, $name',
            );
          }
        }
        for (final (setting, _) in left) {
          expect(setting.note, isNotNull, reason: '${setting.name} is hidden');
        }
        await _close(tester);
      }
      expect([
        for (final (setting, value) in left) '${setting.name} at $value',
      ], isEmpty);
    });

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
        final (:pictures, cut: _, arranged: _) = await _visit(
          tester,
          drawn: true,
        );
        await _close(tester);
        return pictures;
      }

      final changed = await through(const {}), opened = await through(values);
      for (final (i, place) in _places.indexed) {
        expect(listEquals(changed[i], opened[i]), isTrue, reason: '$place');
      }
    });
  }

  if (!withShared) return;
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

/// What a visit to all of [_places] shows.
typedef _Seen = ({
  /// Each as it is drawn.
  List<Uint8List> pictures,

  /// The words that are cut off.
  Set<String> cut,

  /// How the words stand to those before them: under them, or beside them, as in the
  /// next column. Signs and initials don't count.
  Map<String, String> arranged,
});

Future<_Seen> _visit(WidgetTester tester, {bool drawn = false}) async {
  final pictures = <Uint8List>[],
      cut = <String>{},
      arranged = <String, String>{};
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    (String, Rect)? before;
    for (final words in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      final said = words.text.toPlainText();
      if (words.didExceedMaxLines) cut.add('${place.name}: $said');
      if (_letters.allMatches(said).length < 3) continue;
      final at = _inSight(words);
      if (at == null) continue;
      if (before case (final other, final rect)) {
        arranged.putIfAbsent(
          '${place.name}: $other | $said',
          () => at.top >= rect.bottom - 1 ? 'under' : 'beside',
        );
      }
      before = (said, at);
    }
    if (!drawn) continue;
    final view = tester.binding.renderViews.single;
    pictures.add(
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
  return (pictures: pictures, cut: cut, arranged: arranged);
}

/// Where the words are in the window, or null for those that are partly under the edge
/// of their list: what stands at the window's foot isn't beside a row further down.
Rect? _inSight(RenderBox words) {
  Rect of(RenderBox box) => MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
  final rect = of(words);
  for (var at = words.parent; at != null; at = at.parent) {
    if (at is! RenderAbstractViewport || at is! RenderBox) continue;
    if (rect.intersect(of(at as RenderBox)) != rect) return null;
  }
  return rect.isEmpty ? null : rect;
}

final _letters = RegExp(r'[\p{L}\d]', unicode: true);

/// The words of [now] that stand otherwise than in [own].
List<String> _otherwise(Map<String, String> own, Map<String, String> now) => [
  for (final MapEntry(key: words, value: way) in now.entries)
    if (own[words] case final before? when before != way)
      '$words: $before, now $way',
];
