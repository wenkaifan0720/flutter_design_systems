import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tooltip.dart' show TipPlate;

// The numbers are Apple's, measured on the tooltips of a small Mac app on macOS 27.2: a
// plate 21 high, light grey (226) on a light window and dark grey (70) on a dark one, its leading edge at the pointer and its top 26 under it;
// none on a disabled button.
void main() {
  Future<void> show(
    WidgetTester t, {
    Size screen = const Size(1440, 900),
    Offset at = const Offset(100, 100),
    TextDirection way = TextDirection.ltr,
    Brightness brightness = Brightness.light,
    bool enabled = true,
    String message = 'Edit this photograph',
  }) async {
    t.view
      ..physicalSize = screen
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: way,
          child: GlassScope(child: child!),
        ),
        home: Stack(
          children: [
            Positioned(
              left: at.dx,
              top: at.dy,
              width: 80,
              height: 28,
              child: GlassTooltip(
                message: message,
                enabled: enabled,
                brightness: brightness,
                child: const Focus(
                  child: ColoredBox(
                    key: Key('button'),
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Finder plate() => find.byType(TipPlate);
  Color? fill(WidgetTester t) =>
      (t
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: plate(),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as ShapeDecoration)
          .color;

  Future<TestGesture> rest(WidgetTester t, Offset at) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(at);
    await t.pump();
    return mouse;
  }

  testWidgets(
    'a pointer resting a second shows it: 21 high, words of 11 points, its leading edge at the pointer, its top 26 under it',
    (t) async {
      await show(t);
      final mouse = await rest(t, const Offset(130, 110));
      await t.pump(const Duration(milliseconds: 900));
      expect(plate(), findsNothing, reason: 'not before a second');
      await t.pump(const Duration(milliseconds: 150));
      await t.pumpAndSettle();
      final r = t.getRect(plate());
      expect(r.height, 21);
      expect(r.topLeft, const Offset(130, 110 + 26));
      expect(t.getRect(find.text('Edit this photograph')).left, 130 + 6);
      expect(
        t
            .renderObject<RenderParagraph>(find.text('Edit this photograph'))
            .text
            .style
            ?.fontSize,
        11,
      );
      expect(fill(t), const Color(0xFFE2E2E2));
      await mouse.moveTo(const Offset(600, 600));
      await t.pumpAndSettle();
      expect(plate(), findsNothing, reason: 'it goes with the pointer');
      await mouse.removePointer();
    },
  );

  testWidgets('dark: dark grey, not glass', (t) async {
    await show(t, brightness: Brightness.dark);
    final mouse = await rest(t, const Offset(130, 110));
    await t.pump(GlassTooltip.wait);
    await t.pumpAndSettle();
    expect(fill(t), const Color(0xFF464646));
    expect(
      find.descendant(of: plate(), matching: find.byType(Glass)),
      findsNothing,
    );
    await mouse.removePointer();
  });

  testWidgets(
    'a disabled control shows none, and a screen reader still hears it',
    (t) async {
      final reader = t.ensureSemantics();
      await show(t, enabled: false);
      final mouse = await rest(t, const Offset(130, 110));
      await t.pump(const Duration(seconds: 3));
      expect(plate(), findsNothing);
      expect(
        t.getSemantics(find.byKey(const Key('button'))),
        isSemantics(tooltip: 'Edit this photograph'),
      );
      await mouse.removePointer();
      reader.dispose();
    },
  );

  testWidgets('a finger never shows it, held or tapped', (t) async {
    await show(t);
    final g = await t.startGesture(const Offset(130, 110));
    await t.pump(const Duration(seconds: 2));
    await g.up();
    await t.pump();
    expect(plate(), findsNothing);
    await t.tapAt(const Offset(130, 110));
    await t.pump(const Duration(seconds: 2));
    expect(plate(), findsNothing);
  });

  testWidgets(
    'the keyboard focus shows it under the control at once, Escape hides it',
    (t) async {
      await show(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(t.getRect(plate()).topLeft, const Offset(100, 128 + 6));
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(plate(), findsNothing);
    },
  );

  testWidgets('right to left: its trailing edge at the pointer', (t) async {
    await show(t, way: TextDirection.rtl, at: const Offset(600, 100));
    final mouse = await rest(t, const Offset(650, 110));
    await t.pump(GlassTooltip.wait);
    await t.pumpAndSettle();
    final r = t.getRect(plate());
    expect(r.right, 650);
    expect(r.top, 136);
    expect(t.getRect(find.text('Edit this photograph')).right, 650 - 6);
    await mouse.removePointer();
  });

  for (final screen in [const Size(390, 844), const Size(1440, 900)]) {
    testWidgets(
      'at ${screen.width.toInt()} wide it keeps to the screen by its edge and its foot',
      (t) async {
        await show(
          t,
          screen: screen,
          at: Offset(screen.width - 80, screen.height - 28),
        );
        final mouse = await rest(
          t,
          Offset(screen.width - 10, screen.height - 10),
        );
        await t.pump(GlassTooltip.wait);
        await t.pumpAndSettle();
        final r = t.getRect(plate());
        expect(r.right, screen.width - 4);
        expect(
          r.bottom,
          screen.height - 10 - 6,
          reason: 'over the pointer where there is no room under it',
        );
        await mouse.removePointer();
      },
    );
  }

  testWidgets('long words wrap past 300', (t) async {
    await show(
      t,
      message: 'Add this photograph to an album you choose, or make a new album for it and for the photographs taken near it on the same day',
    );
    final mouse = await rest(t, const Offset(130, 110));
    await t.pump(GlassTooltip.wait);
    await t.pumpAndSettle();
    final r = t.getRect(plate());
    expect(r.width, lessThanOrEqualTo(300));
    expect(r.height, greaterThan(21 * 2));
    await mouse.removePointer();
  });
}
