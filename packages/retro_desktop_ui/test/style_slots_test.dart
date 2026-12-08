// ui_core 2.0's style slots on the look's faces: each slot a style sets is drawn, and a style that sets none leaves
// the face as it was.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawCorner, RawCornerBorder, RawCornerStyle, RawCorners;
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

Widget host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      home: RetroDesktopTheme(
        data: RetroDesktopThemeData.classic(),
        child: Directionality(
          textDirection: direction,
          child: Center(child: child),
        ),
      ),
    );

Widget button(
  RetroDesktopStyle? style, {
  Widget? icon,
  String words = 'Save',
}) =>
    RetroDesktopButton(Text(words), onPressed: () {}, icon: icon, style: style);

void main() {
  testWidgets('a fixed size is the face\'s size, the reach round it', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        button(
          const RetroDesktopStyle(
            fixedSize: WidgetStatePropertyAll(Size(200, 56)),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RetroDesktopButton)),
      const Size(200, 56),
    );
  });

  testWidgets('a most size holds a long label in', (tester) async {
    await tester.pumpWidget(
      host(
        button(
          const RetroDesktopStyle(
            maximumSize: WidgetStatePropertyAll(Size(120, double.infinity)),
          ),
          words: 'Save the whole document to the shared folder',
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(RetroDesktopButton)).width,
      lessThanOrEqualTo(120),
    );
  });

  testWidgets(
    'alignment sets the words at the face\'s start, in either direction',
    (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          host(
            button(
              const RetroDesktopStyle(
                fixedSize: WidgetStatePropertyAll(Size(240, 40)),
                alignment: AlignmentDirectional.centerStart,
              ),
            ),
            direction: direction,
          ),
        );
        final face = tester.getRect(find.byType(RetroDesktopButton));
        final words = tester.getRect(find.text('Save'));
        if (direction == TextDirection.ltr) {
          expect(words.left - face.left, lessThan(40), reason: '$direction');
        } else {
          expect(face.right - words.right, lessThan(40), reason: '$direction');
        }
      }
    },
  );

  testWidgets(
    'a tap target size raises the look\'s reach, never under its floor',
    (tester) async {
      await tester.pumpWidget(host(button(null)));
      final own = tester.getSize(find.byType(RetroDesktopButton));
      await tester.pumpWidget(
        host(button(const RetroDesktopStyle(tapTargetSize: Size(160, 64)))),
      );
      final big = tester.getSize(find.byType(RetroDesktopButton));
      expect(big.height, 64);
      expect(big.width, greaterThanOrEqualTo(160));
      // Zero asks for less than the floor: the reach stays the look's.
      await tester.pumpWidget(
        host(button(const RetroDesktopStyle(tapTargetSize: Size.zero))),
      );
      expect(tester.getSize(find.byType(RetroDesktopButton)), own);
    },
    // A pointer's floor stands over the face's 38: 2.0 let zero shrink the reach to it.
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a style\'s cursor shows over the face', (tester) async {
    await tester.pumpWidget(
      host(
        button(
          const RetroDesktopStyle(
            mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: tester.getCenter(find.text('Save')));
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  testWidgets('an icon colour inks the glyph, not the words', (tester) async {
    const red = Color(0xFFAA0000);
    await tester.pumpWidget(
      host(
        button(
          const RetroDesktopStyle(iconColor: WidgetStatePropertyAll(red)),
          icon: const RetroDesktopGlyph(RawGlyph.close),
        ),
      ),
    );
    final glyph = find.descendant(
      of: find.byType(RetroDesktopGlyph),
      matching: find.byType(Icon),
    );
    expect(IconTheme.of(tester.element(glyph)).color, red);
    final words = tester.renderObject<RenderParagraph>(find.text('Save'));
    expect((words.text as TextSpan).style?.color, isNot(red));
  });

  testWidgets('a style\'s shadows draw as given', (tester) async {
    const shadow = BoxShadow(
      color: Color(0x66000000),
      blurRadius: 6,
      offset: Offset(0, 3),
    );
    await tester.pumpWidget(
      host(
        button(
          const RetroDesktopStyle(shadows: WidgetStatePropertyAll([shadow])),
        ),
      ),
    );
    final drawn = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(RetroDesktopButton),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((b) => b.decoration)
        .whereType<ShapeDecoration>()
        .expand((d) => d.shadows ?? const <BoxShadow>[]);
    expect(drawn, contains(shadow));
  });

  testWidgets(
    'the builders stand behind and round the content, with the states',
    (tester) async {
      final seen = <Set<WidgetState>>[];
      await tester.pumpWidget(
        host(
          button(
            RetroDesktopStyle(
              backgroundBuilder: (context, states, child) => Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(
                      key: ValueKey('behind'),
                      color: Color(0x2200AA00),
                    ),
                  ),
                  ?child,
                ],
              ),
              foregroundBuilder: (context, states, child) {
                seen.add(states);
                return KeyedSubtree(
                  key: const ValueKey('round'),
                  child: child!,
                );
              },
            ),
          ),
        ),
      );
      expect(find.byKey(const ValueKey('behind')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('round')),
          matching: find.text('Save'),
        ),
        findsOneWidget,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(find.text('Save')));
      await tester.pumpAndSettle();
      expect(seen.last, contains(WidgetState.hovered));
    },
  );

  test(
    'a radius cuts the look\'s outline and keeps an app\'s corner styles',
    () {
      final shapes = RetroDesktopThemeData.classic().shapes;
      const radius = BorderRadius.all(Radius.circular(6));
      expect(
        shapes.styled(
          null,
          const RetroDesktopBorder(cuts: BorderRadius.all(Radius.circular(2))),
          radius: radius,
        ),
        const RetroDesktopBorder(cuts: radius),
      );
      const bevel = RawCornerBorder(
        style: RawCornerStyle.bevel,
        borderRadius: BorderRadius.all(Radius.circular(3)),
      );
      final cut = RetroDesktopShapes.withCorners(
        bevel,
        const RawCorners(topStart: RawCorner.none),
      );
      expect(cut, isA<RawCornerBorder>());
      expect((cut as RawCornerBorder).style, RawCornerStyle.bevel);
      expect(cut.borderRadius.resolve(TextDirection.ltr).topLeft, Radius.zero);
      expect(
        RetroDesktopShapes.withCorners(
          const RawCornerBorder(full: true),
          const RawCorners(topStart: RawCorner.none),
        ),
        const RawCornerBorder(full: true),
        reason: 'a stadium stays round',
      );
    },
  );

  testWidgets(
    "a reorderable list draws its style: the rows' ground and words",
    (tester) async {
      const ground = Color(0xFFE8F0FF);
      const ink = Color(0xFF203A70);
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 300,
            child: RetroDesktopReorderableListView<String>(
              items: const ['One', 'Two'],
              labelOf: (s) => s,
              itemBuilder: (context, s) => Text(s),
              onReorder: (from, to) {},
              style: const RetroDesktopStyle(
                backgroundColor: WidgetStatePropertyAll(ground),
                foregroundColor: WidgetStatePropertyAll(ink),
                textStyle: WidgetStatePropertyAll(
                  TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
            ),
          ),
        ),
      );
      final row = tester.widget<DecoratedBox>(
        find
            .ancestor(of: find.text('One'), matching: find.byType(DecoratedBox))
            .first,
      );
      expect((row.decoration as BoxDecoration).color, ground);
      final words = DefaultTextStyle.of(tester.element(find.text('One'))).style;
      expect(words.color, ink);
      expect(words.fontStyle, FontStyle.italic);
    },
  );

  testWidgets("an app's drawn glyph keeps its size in a fixed cell", (
    tester,
  ) async {
    const drawn = Key('drawn');
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        home: RetroDesktopTheme(
          data: RetroDesktopThemeData.classic().copyWith(
            glyphs: RawGlyphs({
              RawGlyph.close: (context) => CustomPaint(
                key: drawn,
                size: Size.square(IconTheme.of(context).size!),
              ),
            }),
          ),
          child: const Center(
            child: SizedBox(
              key: Key('cell'),
              width: 40,
              height: 32,
              child: RetroDesktopGlyph(RawGlyph.close, size: 14),
            ),
          ),
        ),
      ),
    );
    // As an Icon stands in a cell larger than it: at its own size, centred.
    expect(tester.getSize(find.byKey(drawn)), const Size.square(14));
    expect(
      tester.getCenter(find.byKey(drawn)),
      tester.getCenter(find.byKey(const Key('cell'))),
    );
  });
}
