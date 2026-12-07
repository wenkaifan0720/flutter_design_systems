// 2.0.0 (12-01 "every part honours its style"): an app sets a control's
// size and shape through its style or the theme, as with Material's
// ButtonStyle. The choices (checkbox, radio, switch) draw at the app's
// fixedSize in its shape and side; a control's height follows its style; a
// face the app draws small keeps the touch floor of 40 round it; and an
// outline given start and end lands mirrored right to left. Untouched,
// every part draws as before (the pixel guard holds that).
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

WidgetStateProperty<T> _all<T>(T v) => WidgetStatePropertyAll<T>(v);

// A colour no lacquer palette holds.
const _ink = Color(0xFFE010E0);

final _night = LacquerThemeData.dark();

Future<Shot> _show(
  WidgetTester tester,
  Widget part, {
  LacquerThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) async {
  window(tester, 520, 420);
  await tester.pumpWidget(
    host(theme ?? _night, Center(child: part), direction: direction),
  );
  await tester.pumpAndSettle();
  return shoot(tester);
}

// The drawn face under [type] and the target round it.
(Rect, Size) _faceAndTarget(WidgetTester tester, Type type) {
  final control = find.byType(type);
  final target = tester.getSize(
    find
        .descendant(of: control, matching: find.byType(RawTapTargetPadding))
        .first,
  );
  return (faceOf(tester, control)!, target);
}

// Whether [face]'s top-left pixel (top-right, [end]) shows the ground:
// outside the face's outline. A square corner draws its rim there.
bool _bare(Shot shot, Rect face, LacquerThemeData theme, {bool end = false}) {
  final x = end ? face.right.ceil() - 1 : face.left.floor();
  return deltaE(shot.at(x, face.top.floor()), theme.colors.background) < 2;
}

class _Choice {
  const _Choice(this.name, this.type, this.build, this.slot);

  final String name;
  final Type type;
  final Widget Function(LacquerStyle? style) build;

  // The theme with [style] in this choice's own slot.
  final LacquerThemeData Function(LacquerThemeData theme, LacquerStyle style)
  slot;
}

final _choices = <_Choice>[
  _Choice(
    'checkbox',
    LacquerCheckbox,
    (s) => LacquerCheckbox(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Kept',
      style: s,
    ),
    (t, s) => t.copyWith(checkboxStyle: s),
  ),
  _Choice(
    'radio',
    LacquerRadio<int>,
    (s) => LacquerRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      semanticLabel: 'One',
      style: s,
    ),
    (t, s) => t.copyWith(radioStyle: s),
  ),
  _Choice(
    'switch',
    LacquerSwitch,
    (s) => LacquerSwitch(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Lit',
      style: s,
    ),
    (t, s) => t.copyWith(switchStyle: s),
  ),
];

void main() {
  setUpAll(loadLacquerFonts);

  for (final choice in _choices) {
    group(choice.name, () {
      testWidgets('draws at the fixedSize the theme gives', (tester) async {
        final theme = choice.slot(
          _night,
          LacquerStyle(fixedSize: _all(const Size(36, 28))),
        );
        await _show(tester, choice.build(null), theme: theme);
        final (face, target) = _faceAndTarget(tester, choice.type);
        expect(face.size, const Size(36, 28));
        expect(target.width, greaterThanOrEqualTo(40));
        expect(target.height, greaterThanOrEqualTo(40));
      });

      testWidgets('its own style wins over the theme', (tester) async {
        final theme = choice.slot(
          _night,
          LacquerStyle(fixedSize: _all(const Size(36, 28))),
        );
        await _show(
          tester,
          choice.build(LacquerStyle(fixedSize: _all(const Size(30, 24)))),
          theme: theme,
        );
        expect(_faceAndTarget(tester, choice.type).$1.size, const Size(30, 24));
      });

      testWidgets('a small face keeps a 40 target', (tester) async {
        await _show(
          tester,
          choice.build(LacquerStyle(fixedSize: _all(const Size(16, 16)))),
        );
        final (face, target) = _faceAndTarget(tester, choice.type);
        expect(face.size, const Size(16, 16));
        expect(target.width, greaterThanOrEqualTo(40));
        expect(target.height, greaterThanOrEqualTo(40));
      });

      testWidgets('takes the shape the app gives', (tester) async {
        const size = Size(44, 28);
        // A square outline fills the corner; a round one leaves it bare.
        final square = await _show(
          tester,
          choice.build(
            LacquerStyle(
              fixedSize: _all(size),
              shape: _all(const RoundedRectangleBorder()),
            ),
          ),
        );
        final face = _faceAndTarget(tester, choice.type).$1;
        final round = await _show(
          tester,
          choice.build(
            LacquerStyle(
              fixedSize: _all(size),
              shape: _all(
                const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
          ),
        );
        expect(_bare(square, face, _night), isFalse);
        expect(_bare(round, face, _night), isTrue);
      });

      testWidgets('draws its rim in the side the app gives', (tester) async {
        const size = Size(44, 28);
        final shot = await _show(
          tester,
          choice.build(
            LacquerStyle(
              fixedSize: _all(size),
              side: _all(const BorderSide(color: _ink, width: 2)),
            ),
          ),
        );
        final face = _faceAndTarget(tester, choice.type).$1;
        expect(countNear(shot, face.inflate(1), _ink), greaterThan(40));
      });

      testWidgets('an outline given by start and end mirrors right to left', (
        tester,
      ) async {
        final style = LacquerStyle(
          fixedSize: _all(const Size(44, 28)),
          shape: _all(
            const RoundedRectangleBorder(
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(12),
              ),
            ),
          ),
        );
        final ltr = await _show(tester, choice.build(style));
        final a = _faceAndTarget(tester, choice.type);
        expect(_bare(ltr, a.$1, _night), isTrue);
        expect(_bare(ltr, a.$1, _night, end: true), isFalse);
        final rtl = await _show(
          tester,
          choice.build(style),
          direction: TextDirection.rtl,
        );
        final b = _faceAndTarget(tester, choice.type);
        expect(_bare(rtl, b.$1, _night), isFalse);
        expect(_bare(rtl, b.$1, _night, end: true), isTrue);
        expect(b.$2.height, greaterThanOrEqualTo(40));
      });
    });
  }

  testWidgets("a row's side is a rim round it, never a fill", (tester) async {
    final shot = await _show(
      tester,
      SizedBox(
        width: 320,
        child: LacquerListTile(
          title: const Text('Letters'),
          onTap: () {},
          style: LacquerStyle(
            side: _all(const BorderSide(color: _ink, width: 2)),
            shape: _all(
              const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
        ),
      ),
    );
    final row = tester.getRect(find.byType(LacquerListTile));
    expect(countNear(shot, row, _ink), greaterThan(400));
    expect(deltaE(shot.atOffset(row.center), _ink), greaterThan(20));
  });

  // A lone row draws the outline its theme's borderRadius or corners give,
  // its side a rim round it (read through lacquerOutlineStyle, the outline a
  // group hands its rows).
  for (final (name, slot) in [
    (
      'borderRadius',
      LacquerStyle(borderRadius: _all(BorderRadius.circular(12))),
    ),
    (
      'corners',
      LacquerStyle(corners: _all(const RawCorners.all(RawCorner.large))),
    ),
  ]) {
    testWidgets("a row draws its theme's $name round its rim", (tester) async {
      final shot = await _show(
        tester,
        SizedBox(
          width: 320,
          child: LacquerListTile(title: const Text('Letters'), onTap: () {}),
        ),
        theme: _night.copyWith(
          listTileStyle: slot.merge(
            LacquerStyle(side: _all(const BorderSide(color: _ink, width: 2))),
          ),
        ),
      );
      final row = tester.getRect(find.byType(LacquerListTile));
      expect(countNear(shot, row, _ink), greaterThan(400));
      expect(_bare(shot, row, _night), isTrue);
      expect(_bare(shot, row, _night, end: true), isTrue);
    });
  }

  group('control height', () {
    testWidgets('a button is as tall as its style says', (tester) async {
      Future<double> height(LacquerThemeData theme) async {
        await _show(
          tester,
          LacquerButton(onPressed: () {}, child: const Text('Save')),
          theme: theme,
        );
        return faceOf(tester, find.byType(LacquerButton))!.height;
      }

      expect(await height(_night), _night.metrics.controlHeight);
      expect(
        await height(
          _night.copyWith(
            buttonStyle: LacquerStyle(
              fixedSize: _all(const Size.fromHeight(40)),
            ),
          ),
        ),
        40,
      );
      // The theme's own height moves every control with it.
      expect(
        await height(
          _night.copyWith(metrics: _night.metrics.copyWith(controlHeight: 52)),
        ),
        52,
      );
    });

    testWidgets('a maximumSize under its own height caps a button', (
      tester,
    ) async {
      await _show(
        tester,
        LacquerButton(
          onPressed: () {},
          style: LacquerStyle(
            maximumSize: _all(const Size(double.infinity, 32)),
          ),
          child: const Text('Save'),
        ),
      );
      final (face, target) = _faceAndTarget(tester, LacquerButton);
      expect(face.height, 32);
      expect(target.height, greaterThanOrEqualTo(40));
    });

    testWidgets('a text field is as tall as its style says', (tester) async {
      Future<double> height(LacquerThemeData theme) async {
        await _show(
          tester,
          const SizedBox(
            width: 280,
            child: LacquerTextField(labelText: 'Title'),
          ),
          theme: theme,
        );
        return tester.getSize(find.byType(LacquerEntryWell)).height;
      }

      final own = await height(_night);
      expect(
        await height(
          _night.copyWith(
            textFieldStyle: LacquerStyle(
              fixedSize: _all(const Size.fromHeight(40)),
            ),
          ),
        ),
        40,
      );
      expect(own, greaterThan(40));
    });

    testWidgets('a segment the app draws small keeps a 40 target', (
      tester,
    ) async {
      await _show(
        tester,
        LacquerSegmentedButton<int>(
          segments: const [
            LacquerSegment(value: 0, label: Text('Day')),
            LacquerSegment(value: 1, label: Text('Week')),
          ],
          value: 0,
          onChanged: (_) {},
          style: LacquerStyle(fixedSize: _all(const Size(64, 28))),
        ),
      );
      final (face, target) = _faceAndTarget(
        tester,
        LacquerSegmentedButton<int>,
      );
      expect(face.height, 28);
      expect(target.height, greaterThanOrEqualTo(40));
    });

    testWidgets('an icon button the app draws small keeps a 40 target', (
      tester,
    ) async {
      await _show(
        tester,
        LacquerIconButton(
          icon: const SizedBox.square(dimension: 12),
          semanticLabel: 'Close',
          onPressed: () {},
          style: LacquerStyle(fixedSize: _all(const Size.square(24))),
        ),
      );
      final (face, target) = _faceAndTarget(tester, LacquerIconButton);
      expect(face.size, const Size.square(24));
      expect(target.width, greaterThanOrEqualTo(40));
      expect(target.height, greaterThanOrEqualTo(40));
    });
  });

  group('nested fills under an app radius', () {
    const round = WidgetStatePropertyAll<OutlinedBorder?>(
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    );
    final rim = _all(const BorderSide(color: _ink, width: 2));

    testWidgets("a toggle group's chosen fill stays inside its rim", (
      tester,
    ) async {
      final shot = await _show(
        tester,
        LacquerToggleGroup<int>(
          toggles: const [
            LacquerToggle(value: 0, label: Text('Bold')),
            LacquerToggle(value: 1, label: Text('Italic')),
          ],
          selected: const {0},
          onSelectionChanged: (_) {},
        ),
        theme: _night.copyWith(
          toggleStyle: LacquerStyle(shape: round, side: rim),
        ),
      );
      final frame = tester.getRect(
        find
            .descendant(
              of: find.byType(LacquerToggleGroup<int>),
              matching: find.byType(ClipPath),
            )
            .first,
      );
      // At the chosen toggle's start, half way down, the frame's rim shows.
      expect(
        deltaE(shot.at(frame.left.floor() + 1, frame.center.dy.floor()), _ink),
        lessThan(8),
      );
      // Round the corner it runs on: the chosen fill takes the radius
      // inside it, never the frame's own.
      expect(
        countNear(shot, Rect.fromLTWH(frame.left, frame.top, 12, 12), _ink),
        greaterThan(12),
      );
    });

    testWidgets('rows in a group draw one outline round the group', (
      tester,
    ) async {
      final shot = await _show(
        tester,
        SizedBox(
          width: 320,
          child: LacquerListGroup(
            children: [
              LacquerListTile(
                title: const Text('Fiction'),
                selected: true,
                onTap: () {},
              ),
              LacquerListTile(title: const Text('Letters'), onTap: () {}),
            ],
          ),
        ),
        theme: _night.copyWith(
          listTileStyle: LacquerStyle(shape: round, side: rim),
        ),
      );
      final first = tester.getRect(find.byType(LacquerListTile).first);
      final group = tester.getRect(find.byType(LacquerListGroup));
      // Where the rows meet, away from the ends, no rim of their own.
      expect(
        countNear(
          shot,
          Rect.fromLTRB(
            group.left + 40,
            first.bottom - 3,
            group.right - 40,
            first.bottom + 3,
          ),
          _ink,
        ),
        0,
      );
      // The group takes the rows' outline: round, its rim the rows' side.
      expect(_bare(shot, group, _night), isTrue);
      expect(countNear(shot, group, _ink), greaterThan(400));
    });

    testWidgets("a row's own outline still stands apart in a group", (
      tester,
    ) async {
      final shot = await _show(
        tester,
        SizedBox(
          width: 320,
          child: LacquerListGroup(
            children: [
              LacquerListTile(
                title: const Text('Fiction'),
                onTap: () {},
                style: LacquerStyle(shape: round, side: rim),
              ),
              LacquerListTile(title: const Text('Letters'), onTap: () {}),
            ],
          ),
        ),
      );
      final first = tester.getRect(find.byType(LacquerListTile).first);
      expect(countNear(shot, first, _ink), greaterThan(400));
    });
  });
}
