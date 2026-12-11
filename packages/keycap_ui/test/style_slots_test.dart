// 2.1.0 (12-01 "every part honours its style"): an app sets a part's size and
// shape through its style or the theme, as with Material's ButtonStyle. Each
// family draws at the fixedSize the theme gives; a face the app draws small
// keeps the touch floor of 40 round it; a maximumSize caps a panel; and under
// an app's shape a fill nested in a well runs concentric to it, its radius the
// well's less the inset, a shape on the nested part's own style the only
// override. Untouched, every part draws as before (the pixel guard holds that).
library;

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';

WidgetStateProperty<T> _all<T>(T v) => WidgetStatePropertyAll<T>(v);

final _night = KeycapThemeData.dark();

const _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

Future<void> _show(
  WidgetTester tester,
  KeycapThemeData theme,
  Widget part,
) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeycapApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: theme,
      brightness: theme.colors.brightness,
      home: Center(child: part),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

// Whether a box under [part] (or [part]'s own) is laid out [width] wide and
// [height] high; a side left null is any.
bool _drawn(WidgetTester tester, Finder part, {double? width, double? height}) {
  final boxes = tester.renderObjectList(
    find.descendant(
      of: part,
      matching: find.byWidgetPredicate((_) => true),
      matchRoot: true,
    ),
  );
  for (final box in boxes) {
    if (box is! RenderBox || !box.hasSize) continue;
    if ((width == null || box.size.width == width) &&
        (height == null || box.size.height == height)) {
      return true;
    }
  }
  return false;
}

BorderRadius _radii(ShapeBorder shape) => switch (shape) {
  RawCornerBorder(:final borderRadius) => borderRadius.resolve(
    TextDirection.ltr,
  ),
  RoundedRectangleBorder(:final borderRadius) => borderRadius.resolve(
    TextDirection.ltr,
  ),
  _ => BorderRadius.zero,
};

// The radius a round corner of [shape] draws on [rect], at the top left (or
// the bottom left): how far in along the diagonal the outline first holds a
// point, over 1 − 1/√2. Measured on the path, so an inset the border carries
// counts.
double _corner(ShapeBorder shape, Rect rect, {bool bottom = false}) {
  final path = shape.getOuterPath(rect, textDirection: TextDirection.ltr);
  var lo = 0.0;
  var hi = rect.shortestSide / 2;
  for (var i = 0; i < 40; i++) {
    final d = (lo + hi) / 2;
    final at = bottom
        ? rect.bottomLeft + Offset(d, -d)
        : rect.topLeft + Offset(d, d);
    if (path.contains(at)) {
      hi = d;
    } else {
      lo = d;
    }
  }
  return hi / (1 - 1 / math.sqrt2);
}

// The shaped fills drawn under [part], each with the box it fills.
List<(ShapeBorder, Rect)> _fills(WidgetTester tester, Finder part) => [
  for (final e
      in find
          .descendant(of: part, matching: find.byType(DecoratedBox))
          .evaluate())
    if (switch ((e.widget as DecoratedBox).decoration) {
          ShapeDecoration(:final shape) => shape,
          // A row's or a head's floor, lit from under on focus.
          KeycapLitFloor(:final shape?) => shape,
          _ => null,
        }
        case final ShapeBorder shape)
      (shape, Offset.zero & (e.renderObject! as RenderBox).size),
];

class _Family {
  const _Family(
    this.name,
    this.type,
    this.theme,
    this.part,
    this.size, {
    this.control = true,
  });

  final String name;
  final Type type;
  final KeycapThemeData Function(KeycapStyle style) theme;
  final Widget part;

  // The fixedSize given; a side of NaN is left to the part.
  final Size size;

  // Whether it is pressed or moved: a control keeps a 40 target.
  final bool control;
}

final _families = <_Family>[
  _Family(
    'checkbox',
    KeycapCheckbox,
    (s) => _night.copyWith(toggleStyle: s),
    KeycapCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Kept'),
    const Size(30, 30),
  ),
  _Family(
    'radio',
    KeycapRadio<int>,
    (s) => _night.copyWith(toggleStyle: s),
    KeycapRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      semanticLabel: 'One',
    ),
    const Size(30, 30),
  ),
  _Family(
    'switch',
    KeycapSwitch,
    (s) => _night.copyWith(toggleStyle: s),
    KeycapSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Lit'),
    const Size(64, 32),
  ),
  _Family(
    'list tile',
    KeycapListTile,
    (s) => _night.copyWith(listTileStyle: s),
    SizedBox(
      width: 300,
      child: KeycapListTile(title: const Text('Fiction'), onTap: () {}),
    ),
    const Size(double.nan, 60),
  ),
  _Family(
    'tag',
    KeycapTag,
    (s) => _night.copyWith(tagStyle: s),
    const KeycapTag(Text('Lent')),
    const Size(double.nan, 30),
    control: false,
  ),
  _Family(
    'slider',
    KeycapSlider,
    (s) => _night.copyWith(sliderStyle: s),
    SizedBox(width: 300, child: KeycapSlider(value: 0.4, onChanged: (_) {})),
    const Size(30, 34),
    control: false,
  ),
  _Family(
    'progress bar',
    KeycapProgressBar,
    (s) => _night.copyWith(progressStyle: s),
    const SizedBox(width: 300, child: KeycapProgressBar(value: 0.4)),
    const Size(double.nan, 14),
    control: false,
  ),
  _Family(
    'spinner',
    KeycapSpinner,
    (s) => _night.copyWith(spinnerStyle: s),
    const KeycapSpinner(value: 0.5),
    const Size(41, 41),
    control: false,
  ),
  _Family(
    'sparkline',
    KeycapSparkline,
    (s) => _night.copyWith(chartStyle: s),
    const KeycapSparkline(values: [1, 3, 2, 5], semanticLabel: 'Pages'),
    const Size(211, 47),
    control: false,
  ),
];

void main() {
  group('each family draws at the fixedSize the theme gives', () {
    for (final family in _families) {
      testWidgets(family.name, (tester) async {
        final size = family.size;
        await _show(
          tester,
          family.theme(
            KeycapStyle(
              fixedSize: _all(
                Size(
                  size.width.isNaN ? double.infinity : size.width,
                  size.height.isNaN ? double.infinity : size.height,
                ),
              ),
            ),
          ),
          family.part,
        );
        expect(tester.takeException(), isNull);
        final part = find.byType(family.type);
        expect(
          _drawn(
            tester,
            part,
            width: size.width.isNaN ? null : size.width,
            height: size.height.isNaN ? null : size.height,
          ),
          isTrue,
          reason: '${family.name} at $size',
        );
        if (!family.control) return;
        final target = tester.getSize(part.first);
        expect(target.width, greaterThanOrEqualTo(40));
        expect(target.height, greaterThanOrEqualTo(40));
      });
    }
  });

  testWidgets('a checkbox the app draws small keeps a 40 target', (
    tester,
  ) async {
    await _show(
      tester,
      _night.copyWith(
        toggleStyle: KeycapStyle(fixedSize: _all(const Size.square(20))),
      ),
      KeycapCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Kept'),
    );
    final part = find.byType(KeycapCheckbox);
    expect(_drawn(tester, part, width: 20, height: 20), isTrue);
    expect(tester.getSize(part).width, greaterThanOrEqualTo(40));
    expect(tester.getSize(part).height, greaterThanOrEqualTo(40));
  });

  testWidgets("a dialog's maximumSize caps its width", (tester) async {
    await _show(
      tester,
      _night.copyWith(
        dialogStyle: KeycapStyle(
          maximumSize: _all(const Size(330, double.infinity)),
        ),
      ),
      KeycapDialog(
        title: const Text('Delete the note?'),
        content: Text('The note goes from every folder. ' * 8),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(KeycapDialog)).width,
      lessThanOrEqualTo(330),
    );
  });

  group('nested fills under an app shape', () {
    testWidgets("a switch's slot runs concentric round its key", (
      tester,
    ) async {
      await _show(
        tester,
        _night.copyWith(toggleStyle: KeycapStyle(shape: _all(_round))),
        KeycapSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Lit'),
      );
      final well = tester.widget<KeycapWell>(
        find
            .descendant(
              of: find.byType(KeycapSwitch),
              matching: find.byType(KeycapWell),
            )
            .first,
      );
      final slot = well.style?.shape?.resolve(const {});
      expect(slot, isNotNull, reason: 'the slot takes the key outline');
      // The key's 12 and the 2 it sits in from the slot's edge.
      expect(_radii(slot!).topLeft.x, 14);
    });

    testWidgets("a chosen row's floor runs concentric inside its group", (
      tester,
    ) async {
      await _show(
        tester,
        _night,
        SizedBox(
          width: 360,
          child: KeycapListGroup(
            style: KeycapStyle(
              shape: _all(_round),
              padding: _all(const EdgeInsets.all(4)),
            ),
            children: [
              KeycapListTile(
                title: const Text('Fiction'),
                selected: true,
                onTap: () {},
              ),
              KeycapListTile(title: const Text('Letters'), onTap: () {}),
            ],
          ),
        ),
      );
      final fills = _fills(tester, find.byType(KeycapListTile).first);
      expect(fills, isNotEmpty, reason: 'the floor is shaped');
      final (shape, box) = fills.first;
      // The group's 12 less its 4 inset at the top; square where the next
      // row meets it.
      expect(_corner(shape, box), closeTo(8, 0.05));
      expect(_corner(shape, box, bottom: true), closeTo(0, 0.05));
    });

    testWidgets("a row's own outline still wins in its group", (tester) async {
      await _show(
        tester,
        _night,
        SizedBox(
          width: 360,
          child: KeycapListGroup(
            style: KeycapStyle(
              shape: _all(_round),
              padding: _all(const EdgeInsets.all(4)),
            ),
            children: [
              KeycapListTile(
                title: const Text('Fiction'),
                selected: true,
                onTap: () {},
                style: KeycapStyle(shape: _all(_round)),
              ),
              KeycapListTile(title: const Text('Letters'), onTap: () {}),
            ],
          ),
        ),
      );
      final (shape, box) = _fills(
        tester,
        find.byType(KeycapListTile).first,
      ).first;
      expect(_corner(shape, box), closeTo(12, 0.05));
      expect(_corner(shape, box, bottom: true), closeTo(12, 0.05));
    });

    testWidgets("a row's side runs round its floor", (tester) async {
      await _show(
        tester,
        _night.copyWith(
          listTileStyle: const KeycapStyle(
            side: WidgetStatePropertyAll(
              BorderSide(color: Color(0xFFFF0000), width: 2),
            ),
          ),
        ),
        SizedBox(
          width: 300,
          child: KeycapListTile(title: const Text('Fiction'), onTap: () {}),
        ),
      );
      final sides = [
        for (final (shape, _) in _fills(tester, find.byType(KeycapListTile)))
          if (shape is OutlinedBorder) shape.side,
      ];
      expect(
        sides,
        contains(const BorderSide(color: Color(0xFFFF0000), width: 2)),
      );
    });

    testWidgets("a picture's clip runs concentric inside its well", (
      tester,
    ) async {
      await _show(
        tester,
        _night,
        SizedBox(
          width: 300,
          child: KeycapMedia(
            semanticLabel: 'Cover',
            style: KeycapStyle(
              shape: _all(_round),
              padding: _all(const EdgeInsets.all(4)),
            ),
          ),
        ),
      );
      final clips = [
        for (final e
            in find
                .descendant(
                  of: find.byType(KeycapMedia),
                  matching: find.byType(ClipPath),
                )
                .evaluate())
          if ((e.widget as ClipPath).clipper
              case final ShapeBorderClipper clipper)
            _corner(
              clipper.shape,
              Offset.zero & (e.renderObject! as RenderBox).size,
            ),
      ];
      // The well's 12 less its 4 inset.
      expect(clips, contains(closeTo(8, 0.05)));
    });

    testWidgets("a disclosure's head runs concentric inside its well", (
      tester,
    ) async {
      await _show(
        tester,
        _night,
        SizedBox(
          width: 360,
          child: KeycapDisclosure(
            title: const Text('Shelf'),
            style: KeycapStyle(shape: _all(_round)),
            child: const Text('Kept'),
          ),
        ),
      );
      final radii = [
        for (final (shape, box) in _fills(
          tester,
          find.byType(KeycapDisclosure),
        ))
          _corner(shape, box),
      ];
      expect(radii, contains(closeTo(12 - KeycapSpacing.hairline, 0.05)));
    });
  });

  // 2.1.1: the shared audit's size rule counts a field's entry height and
  // a tooltip's box; each takes its style's size.
  group('fields and the tooltip take their size (2.1.1)', () {
    Size well(WidgetTester tester) =>
        tester.getSize(find.byType(KeycapWell).first);
    final fields = <String, Widget>{
      'text field': const KeycapTextField(labelText: 'Title'),
      'password field': const KeycapPasswordField(labelText: 'Password'),
      'search field': const KeycapSearchField(),
    };
    for (final MapEntry(key: name, value: field) in fields.entries) {
      testWidgets('a $name draws at the theme fixedSize', (tester) async {
        await _show(
          tester,
          _night.copyWith(
            textFieldStyle: KeycapStyle(fixedSize: _all(const Size(240, 56))),
          ),
          field,
        );
        expect(well(tester), const Size(240, 56));
      });

      testWidgets('a $name keeps under its maximumSize, its target 40', (
        tester,
      ) async {
        await _show(
          tester,
          _night.copyWith(
            textFieldStyle: KeycapStyle(maximumSize: _all(const Size(200, 32))),
          ),
          field,
        );
        expect(well(tester), const Size(200, 32));
        final target = tester.getSize(
          find.ancestor(
            of: find.byType(KeycapWell).first,
            matching: find.byType(RawTapTargetPadding),
          ),
        );
        expect(target.height, greaterThanOrEqualTo(40));
      });
    }

    Future<Size> tip(
      WidgetTester tester,
      String words,
      KeycapStyle style,
    ) async {
      await _show(
        tester,
        _night,
        KeycapTooltip(
          message: words,
          style: style,
          child: Builder(
            builder: (context) => KeycapIconButton(
              icon: keycapGlyph(context, RawGlyph.more),
              semanticLabel: 'More',
              onPressed: () {},
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.byType(KeycapIconButton)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      return tester.getSize(
        find
            .ancestor(of: find.text(words), matching: find.byType(Container))
            .first,
      );
    }

    testWidgets('a tooltip draws at its fixedSize', (tester) async {
      final box = await tip(
        tester,
        'Tip',
        KeycapStyle(fixedSize: _all(const Size(120, 40))),
      );
      expect(box, const Size(120, 40));
    });

    testWidgets('a tooltip grows to its minimumSize', (tester) async {
      final box = await tip(
        tester,
        'Tip',
        KeycapStyle(minimumSize: _all(const Size(150, 44))),
      );
      expect(box, const Size(150, 44));
    });

    testWidgets('a tooltip keeps under its maximumSize', (tester) async {
      final box = await tip(
        tester,
        'A tip longer than eighty pixels across',
        KeycapStyle(maximumSize: _all(const Size(80, 200))),
      );
      expect(box.width, lessThanOrEqualTo(80));
    });
  });
}
