import 'dart:ui' show CheckedState;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A row that stands for several that are not all the same, in every menu: a line in the check's place (UIKit's UIMenuElement.State.mixed on
// iOS 27.2, 9.7 points wide where the check is 10.3, their middles one under the other).
void main() {
  late List<String> chosen;
  setUp(() => chosen = []);

  List<GlassMenuItem> items({bool on = true}) => [
    if (on) GlassMenuItem(label: 'Is on', checked: true, onPressed: () {}),
    GlassMenuItem(
      label: 'Is mixed',
      mixed: true,
      onPressed: () => chosen.add('mixed'),
    ),
    GlassMenuItem(label: 'Plain', onPressed: () {}),
  ];
  const square = SizedBox.square(
    key: Key('button'),
    dimension: 48,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  // The marks drawn before the rows, by the row's name: their place on the screen.
  Map<String, Rect> marks(WidgetTester t) => {
    for (final name in ['Is on', 'Is mixed', 'Plain'])
      if (find.text(name).evaluate().isNotEmpty)
        name:
            [
                  for (final e in find.byType(CustomPaint).evaluate())
                    if ('${(e.widget as CustomPaint).painter.runtimeType}'
                        case 'CheckMarkPainter' || '_Check')
                      switch (e.renderObject! as RenderBox) {
                        final box => box.localToGlobal(Offset.zero) & box.size,
                      },
                ]
                .where(
                  (r) =>
                      (r.center.dy - t.getCenter(find.text(name)).dy).abs() <
                      12,
                )
                .firstOrNull ??
            Rect.zero,
  };

  for (final (name, size, device, held) in [
    ('an iPhone', const Size(390, 844), GlassDevice.mobile, false),
    ('an iPad', const Size(1100, 800), GlassDevice.mobile, false),
    ('a held card', const Size(390, 844), GlassDevice.mobile, true),
    ('a Mac', const Size(1100, 800), GlassDevice.desktop, false),
  ]) {
    testWidgets('a mixed row has a line in the place of the check: $name', (
      t,
    ) async {
      final heard = t.ensureSemantics();
      debugDefaultTargetPlatformOverride = device == GlassDevice.desktop
          ? TargetPlatform.macOS
          : TargetPlatform.iOS;
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      Future<void> show({required bool on}) async {
        await t.pumpWidget(
          GlassApp(
            key: UniqueKey(),
            device: device,
            home: GlassScope(
              child: Center(
                child: held
                    ? GlassContextMenu(
                        semanticLabel: 'More',
                        items: items(on: on),
                        child: square,
                      )
                    : GlassMenu(
                        semanticLabel: 'More',
                        items: items(on: on),
                        child: square,
                      ),
              ),
            ),
          ),
        );
        final at = t.getCenter(find.byKey(const Key('button')));
        final press = await t.startGesture(
          at,
          kind: device == GlassDevice.desktop
              ? PointerDeviceKind.mouse
              : PointerDeviceKind.touch,
        );
        await t.pump(Duration(milliseconds: held ? 800 : 20));
        await press.up();
        await t.pumpAndSettle();
      }

      await show(on: true);
      final there = marks(t), start = t.getTopLeft(find.text('Is mixed')).dx;
      expect(there['Is mixed'], isNot(Rect.zero));
      expect(there['Plain'], Rect.zero);
      expect(
        there['Is mixed']!.center.dx,
        moreOrLessEquals(there['Is on']!.center.dx, epsilon: .01),
      );
      expect(
        there['Is mixed']!.center.dy - t.getCenter(find.text('Is mixed')).dy,
        moreOrLessEquals(
          there['Is on']!.center.dy - t.getCenter(find.text('Is on')).dy,
          epsilon: .01,
        ),
      );
      final said = t.getSemantics(find.text('Is mixed')).getSemanticsData();
      expect(said.flagsCollection.isChecked, CheckedState.mixed);
      expect(said.role, SemanticsRole.menuItemCheckbox);
      // Alone it keeps the column too.
      await show(on: false);
      expect(
        t.getTopLeft(find.text('Is mixed')).dx -
            t.getTopLeft(find.text('Plain')).dx,
        0,
      );
      expect(
        t.getTopLeft(find.text('Is mixed')).dx,
        moreOrLessEquals(start, epsilon: 6),
      );
      expect(marks(t)['Is mixed'], isNot(Rect.zero));
      await t.tap(find.text('Is mixed'));
      await t.pumpAndSettle();
      expect(chosen, ['mixed']);
      debugDefaultTargetPlatformOverride = null;
      heard.dispose();
    });
  }

  testWidgets('of icons side by side a mixed one is heard so', (t) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(
      GlassApp(
        home: GlassScope(
          child: Center(
            child: GlassMenu(
              semanticLabel: 'More',
              items: [
                GlassMenuItem.icons([
                  GlassMenuItem(
                    label: 'Bold',
                    icon: const SizedBox.square(dimension: 20),
                    mixed: true,
                    onPressed: () {},
                  ),
                  GlassMenuItem(
                    label: 'Italic',
                    icon: const SizedBox.square(dimension: 20),
                    checked: false,
                    onPressed: () {},
                  ),
                ]),
              ],
              child: square,
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('button')));
    await t.pumpAndSettle();
    expect(
      t
          .getSemantics(find.text('Bold'))
          .getSemanticsData()
          .flagsCollection
          .isChecked,
      CheckedState.mixed,
    );
    expect(
      t
          .getSemantics(find.text('Italic'))
          .getSemanticsData()
          .flagsCollection
          .isChecked,
      CheckedState.isFalse,
    );
    heard.dispose();
  });

  test('a row that is on is not mixed', () {
    expect(
      () => GlassMenuItem(
        label: 'Bold',
        checked: true,
        mixed: true,
        onPressed: () {},
      ),
      throwsAssertionError,
    );
    GlassMenuItem(label: 'Bold', checked: false, mixed: true, onPressed: () {});
  });
}
