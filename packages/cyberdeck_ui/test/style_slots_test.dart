// 2.1.0 (12-01 "every part honours its style"): an app sets a part's size and
// shape through its style or the theme, as with Material's ButtonStyle. Each
// control family draws at the fixedSize the theme gives; a face the app draws
// small keeps the touch floor of 40 round it; a maximumSize caps a panel; and
// under an app's radius a fill nested in a frame runs concentric to it, its
// radius the frame's less the inset, a shape on the nested part's own style
// the only override. Untouched, every part draws as before (the pixel guard
// holds that).
library;

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';

WidgetStateProperty<T> _all<T>(T v) => WidgetStatePropertyAll<T>(v);

final _night = CyberdeckThemeData.night();

const _round = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
);

const _shotKey = Key('shot');

Future<void> _show(
  WidgetTester tester,
  CyberdeckThemeData theme,
  Widget part,
) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: CyberdeckApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        brightness: theme.colors.brightness,
        home: Center(child: part),
      ),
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

// The shape a [color] fill under [part] is drawn in, on its box.
(OutlinedBorder, Rect) _fill(WidgetTester tester, Finder part, Color color) {
  final box = find.descendant(
    of: part,
    matching: find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is ShapeDecoration &&
          (w.decoration as ShapeDecoration).color == color,
    ),
  );
  final decoration =
      tester.widget<DecoratedBox>(box.first).decoration as ShapeDecoration;
  return (decoration.shape as OutlinedBorder, tester.getRect(box.first));
}

// Whether [shape] on [rect] holds the point [d] in from its top left
// corner on both axes. A 12 radius leaves 2.9 outside; 9 or less holds it.
bool _holds(OutlinedBorder shape, Rect rect, double d) => shape
    .getOuterPath(rect, textDirection: TextDirection.ltr)
    .contains(rect.topLeft + Offset(d, d));

Future<Color> _pixel(WidgetTester tester, Offset at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shotKey),
  );
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final data = (await tester.runAsync(() => image.toByteData()))!;
  final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
  final color = Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
  image.dispose();
  return color;
}

bool _near(Color a, Color b) =>
    (a.r - b.r).abs() < 0.01 &&
    (a.g - b.g).abs() < 0.01 &&
    (a.b - b.b).abs() < 0.01;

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
  final CyberdeckThemeData Function(CyberdeckStyle style) theme;
  final Widget part;

  // The fixedSize given; a side of NaN is left to the part.
  final Size size;

  // Whether it is pressed or moved: a control keeps a 40 target.
  final bool control;
}

final _families = <_Family>[
  _Family(
    'checkbox',
    CyberdeckCheckbox,
    (s) => _night.copyWith(checkboxStyle: s),
    CyberdeckCheckbox(value: true, onChanged: (_) {}, semanticLabel: 'Kept'),
    const Size(37, 29),
  ),
  _Family(
    'radio',
    CyberdeckRadio<int>,
    (s) => _night.copyWith(radioStyle: s),
    CyberdeckRadio<int>(
      value: 1,
      groupValue: 1,
      onChanged: (_) {},
      semanticLabel: 'One',
    ),
    const Size(37, 29),
  ),
  _Family(
    'switch',
    CyberdeckSwitch,
    (s) => _night.copyWith(switchStyle: s),
    CyberdeckSwitch(value: true, onChanged: (_) {}, semanticLabel: 'Lit'),
    const Size(61, 33),
  ),
  _Family(
    'text field',
    CyberdeckTextField,
    (s) => _night.copyWith(textFieldStyle: s),
    const SizedBox(width: 300, child: CyberdeckTextField(hintText: 'Title')),
    const Size(double.nan, 61),
  ),
  _Family(
    'list tile',
    CyberdeckListTile,
    (s) => _night.copyWith(listTileStyle: s),
    SizedBox(
      width: 300,
      child: CyberdeckListTile(title: const Text('Fiction'), onTap: () {}),
    ),
    const Size(double.nan, 67),
  ),
  _Family(
    'tag',
    CyberdeckTag,
    (s) => _night.copyWith(tagStyle: s),
    const CyberdeckTag(label: Text('Lent')),
    const Size(double.nan, 29),
    control: false,
  ),
  _Family(
    'slider',
    CyberdeckSlider,
    (s) => _night.copyWith(sliderStyle: s),
    SizedBox(width: 300, child: CyberdeckSlider(value: 0.4, onChanged: (_) {})),
    const Size(double.nan, 63),
  ),
  _Family(
    'tab bar',
    CyberdeckTabBar,
    (s) => _night.copyWith(tabBarStyle: s),
    SizedBox(
      width: 400,
      child: CyberdeckTabBar(
        tabs: const [Text('Shelves'), Text('Notes')],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    ),
    const Size(double.nan, 53),
  ),
  _Family(
    'wheel picker',
    CyberdeckWheelPicker,
    (s) => _night.copyWith(wheelPickerStyle: s),
    SizedBox(
      width: 200,
      child: CyberdeckWheelPicker(
        items: const [Text('One'), Text('Two'), Text('Three')],
        selectedIndex: 0,
        onChanged: (_) {},
      ),
    ),
    const Size(double.nan, 133),
  ),
  _Family(
    'spinner',
    CyberdeckSpinner,
    (s) => _night.copyWith(spinnerStyle: s),
    const CyberdeckSpinner(),
    const Size(41, 41),
    control: false,
  ),
  _Family(
    'chart',
    CyberdeckSparkline,
    (s) => _night.copyWith(chartStyle: s),
    const CyberdeckSparkline(values: [1, 3, 2, 5], semanticLabel: 'Pages'),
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
            CyberdeckStyle(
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

  testWidgets('a segment the app draws small keeps a 40 target', (
    tester,
  ) async {
    await _show(
      tester,
      _night.copyWith(
        segmentedButtonStyle: CyberdeckStyle(
          fixedSize: _all(const Size.fromHeight(30)),
        ),
      ),
      CyberdeckSegmentedButton<int>(
        segments: const [
          CyberdeckSegment(value: 0, label: Text('Day')),
          CyberdeckSegment(value: 1, label: Text('Week')),
        ],
        value: 0,
        onChanged: (_) {},
      ),
    );
    final part = find.byType(CyberdeckSegmentedButton<int>);
    expect(_drawn(tester, part, height: 30), isTrue);
    expect(tester.getSize(part).height, greaterThanOrEqualTo(40));
  });

  testWidgets("a dialog's maximumSize caps its width", (tester) async {
    await _show(
      tester,
      _night.copyWith(
        dialogStyle: CyberdeckStyle(
          maximumSize: _all(const Size(330, double.infinity)),
        ),
      ),
      CyberdeckDialog(
        title: const Text('Return the book?'),
        content: Text('The shelf keeps its place. ' * 8),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(CyberdeckDialog)).width,
      lessThanOrEqualTo(330),
    );
  });

  group('nested fills under an app radius', () {
    testWidgets(
      "a segmented button's frame takes the radius and its chosen fill "
      'runs concentric inside it',
      (tester) async {
        await _show(
          tester,
          _night.copyWith(
            segmentedButtonStyle: CyberdeckStyle(shape: _all(_round)),
          ),
          CyberdeckSegmentedButton<int>(
            segments: const [
              CyberdeckSegment(value: 0, label: Text('Shelves')),
              CyberdeckSegment(value: 1, label: Text('Notes')),
            ],
            value: 0,
            onChanged: (_) {},
          ),
        );
        final part = find.byType(CyberdeckSegmentedButton<int>);
        final (frame, frameBox) = _fill(tester, part, _night.colors.well);
        expect(_holds(frame, frameBox, 2.9), isFalse, reason: 'frame at 12');
        expect(_holds(frame, frameBox, 4.5), isTrue, reason: 'frame round');
        final (chosen, chosenBox) = _fill(tester, part, _night.colors.fill);
        expect(_holds(chosen, chosenBox, 2.9), isTrue, reason: 'fill inside');
      },
    );

    testWidgets('a chosen row in a frame runs concentric inside it', (
      tester,
    ) async {
      await _show(
        tester,
        _night.copyWith(
          dataFrameStyle: CyberdeckStyle(shape: _all(_round)),
          listTileStyle: CyberdeckStyle(shape: _all(_round)),
        ),
        SizedBox(
          width: 360,
          child: CyberdeckDataFrame(
            children: [
              CyberdeckListTile(
                title: const Text('Fiction'),
                selected: true,
                onTap: () {},
              ),
              CyberdeckListTile(title: const Text('Letters'), onTap: () {}),
            ],
          ),
        ),
      );
      final (shape, box) = _fill(
        tester,
        find.byType(CyberdeckListTile).first,
        _night.colors.fill,
      );
      expect(_holds(shape, box, 2.9), isTrue);
    });

    testWidgets("a row's own outline still wins in a frame", (tester) async {
      await _show(
        tester,
        _night.copyWith(dataFrameStyle: CyberdeckStyle(shape: _all(_round))),
        SizedBox(
          width: 360,
          child: CyberdeckDataFrame(
            children: [
              CyberdeckListTile(
                title: const Text('Fiction'),
                selected: true,
                onTap: () {},
                style: CyberdeckStyle(shape: _all(_round)),
              ),
            ],
          ),
        ),
      );
      final (shape, box) = _fill(
        tester,
        find.byType(CyberdeckListTile),
        _night.colors.fill,
      );
      expect(_holds(shape, box, 2.9), isFalse);
    });

    testWidgets("an input group's well stays inside its rim", (tester) async {
      await _show(
        tester,
        _night.copyWith(inputGroupStyle: CyberdeckStyle(shape: _all(_round))),
        const SizedBox(
          width: 360,
          child: CyberdeckInputGroup(hintText: 'Price', prefix: Text('USD')),
        ),
      );
      final well = find.descendant(
        of: find.byType(CyberdeckInputGroup),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              (w.decoration as BoxDecoration).color == _night.colors.surface,
        ),
      );
      final corner = tester.getRect(well.first).topLeft;
      final px = await _pixel(tester, corner + const Offset(1, 1));
      expect(_near(px, _night.colors.surface), isFalse);
    });
  });
}
