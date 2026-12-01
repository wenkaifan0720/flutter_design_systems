// An app makes Comic its own through the theme and the styles alone: its palette, its faces with their cap heights, a
// brush pen and a line screen, rounder corners, oval speech, its own glyphs by role, its tap floors, motion off and a
// token of its own; one button takes a style's 2.0 slots (a cursor, a radius, shadows, a fixed size, an alignment).
// Each is read back where it draws, and the rebranded page is shot at a phone's width and a desk's, by day and by
// night, for the rebrand sheet (test/goldens/rebrand).
import 'dart:io';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/presets/preset_page.dart';
import 'gallery_support.dart' show loadBundledFonts;
import 'support.dart';

// A token of the app's own, carried on the theme.
@immutable
class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.stamp);

  final Color stamp;

  @override
  _Brand copyWith({Color? stamp}) => _Brand(stamp ?? this.stamp);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(stamp, other.stamp, t)!);
}

const _cross = Key('brand cross');

// The app's own close glyph: a thin saltire in the icon theme's size and colour.
Widget _brandClose(BuildContext context) {
  final icon = IconTheme.of(context);
  return SizedBox.square(
    key: _cross,
    dimension: icon.size ?? 24,
    child: CustomPaint(
      painter: _Saltire(icon.color ?? const Color(0xFF000000)),
    ),
  );
}

class _Saltire extends CustomPainter {
  const _Saltire(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final inset = size.shortestSide * .25;
    canvas
      ..drawLine(
        Offset(inset, inset),
        Offset(size.width - inset, size.height - inset),
        paint,
      )
      ..drawLine(
        Offset(size.width - inset, inset),
        Offset(inset, size.height - inset),
        paint,
      );
  }

  @override
  bool shouldRepaint(_Saltire old) => old.color != color;
}

// Harbour: the app's teal and gold on a cool page, Shantell Sans for titles too, a brush and a line screen.
ComicThemeData harbour(Brightness brightness) {
  final night = brightness == Brightness.dark;
  return ComicThemeData.from(
    primary: night ? const Color(0xFF4FB3BF) : const Color(0xFF00696F),
    caption: const Color(0xFFF2C14E),
    shade: night ? const Color(0xFF9AA7B0) : const Color(0xFF29404F),
    background: const Color(0xFFE9EEF0),
    brightness: brightness,
  ).copyWith(
    shapeScheme: comicShapeScheme.copyWith(
      corners: comicShapeScheme.corners.copyWith(
        extraSmall: 6,
        small: 8,
        medium: 12,
        large: 16,
      ),
      stroke: 2,
    ),
    typeface: const ComicTypeface(display: ComicTypeface.shantellSans),
    pen: ComicPen.brush,
    screen: const ComicLines(pitch: 5),
    glyphs: const RawGlyphs({RawGlyph.close: _brandClose}),
    tapTargets: const RawTapTargets(
      touch: Size.square(48),
      pointer: Size.square(32),
    ),
    motion: ComicMotion.none,
    extensions: RawThemeExtensions([const _Brand(Color(0xFFF2C14E))]),
    components: const ComicComponentThemes(
      balloonStyle: ComicStyle(
        shape: WidgetStatePropertyAll(
          ComicBalloonBorder(form: ComicBalloonForm.oval),
        ),
      ),
    ),
  );
}

Widget _app(Widget home, {Brightness brightness = Brightness.light}) =>
    ComicApp(
      debugShowCheckedModeBanner: false,
      theme: harbour(Brightness.light),
      darkTheme: harbour(Brightness.dark),
      brightness: brightness,
      home: home,
    );

// One button wearing a style's 2.0 slots.
final _slotted = ComicStyle(
  mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.help),
  borderRadius: WidgetStatePropertyAll(BorderRadius.circular(20)),
  fixedSize: const WidgetStatePropertyAll(Size(220, 56)),
  alignment: AlignmentDirectional.centerStart,
  shadows: const WidgetStatePropertyAll([
    BoxShadow(color: Color(0x5500363A), offset: Offset(0, 4), blurRadius: 8),
  ]),
);

void main() {
  setUpAll(() async {
    await loadComicFonts();
    await loadBundledFonts();
  });

  test('the theme holds every knob the app set, and lerps them', () {
    final day = harbour(Brightness.light), night = harbour(Brightness.dark);
    expect(day.typeface.display, ComicTypeface.shantellSans);
    expect(day.glyphs.has(RawGlyph.close), isTrue);
    expect(
      day.glyphs.has(RawGlyph.chevronEnd),
      isTrue,
      reason: "the app's roles go over Comic's, the rest stay",
    );
    expect(day.tapTargets?.touch, const Size.square(48));
    expect(day.motion, ComicMotion.none);
    expect(day.extensions.get<_Brand>()?.stamp, const Color(0xFFF2C14E));
    expect(day.copyWith(), day);
    final half = ComicThemeData.lerp(day, night, .5);
    expect(half.extensions.get<_Brand>(), isNotNull);
    expect(half.tapTargets?.touch, const Size.square(48));
    expect(ComicThemeData().glyphs, ComicGlyphs.roles);
    expect(ComicThemeData().tapTargets, isNull);
  });

  testWidgets("the app's close glyph stands in Comic's parts", (tester) async {
    await tester.pumpWidget(
      _app(
        ComicScaffold(
          body: ComicBanner(const Text('Ferry delayed'), onDismiss: () {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_cross), findsOneWidget);
    expect(tester.getSize(find.byKey(_cross)).shortestSide, greaterThan(0));
  });

  testWidgets("the theme's tap floors stand round a small key", (tester) async {
    await tester.pumpWidget(
      _app(
        ComicScaffold(
          body: Center(
            child: ComicIconButton(
              const Icon(ComicGlyphs.bell),
              size: 32,
              semanticLabel: 'Alerts',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rect = tester.getSemantics(find.byType(ComicIconButton)).rect;
    expect(rect.width, greaterThanOrEqualTo(48));
    expect(rect.height, greaterThanOrEqualTo(48));
  });

  testWidgets('with motion off a press leaves nothing running', (tester) async {
    await tester.pumpWidget(
      _app(
        ComicScaffold(
          body: Center(
            child: ComicButton.filled(
              onPressed: () {},
              child: const Text('Board'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ComicButton));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets("a button draws a style's 2.0 slots", (tester) async {
    await tester.pumpWidget(
      _app(
        ComicScaffold(
          body: Center(
            child: ComicButton.filled(
              style: _slotted,
              onPressed: () {},
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final face = find.descendant(
      of: find.byType(ComicButton),
      matching: find.byType(AnimatedComicShape),
    );
    expect(tester.getSize(face.first), const Size(220, 56));
    // Its words stand at the start of the fixed face, not in its middle.
    final words = tester.getRect(find.text('GO'));
    final box = tester.getRect(face.first);
    expect(words.left - box.left, lessThan(box.width / 4));
    // Shadows stand in place of the print.
    expect(
      find.descendant(
        of: find.byType(ComicButton),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is ShapeDecoration &&
              (w.decoration as ShapeDecoration).shadows ==
                  _slotted.shadows!.resolve(const {}),
        ),
      ),
      findsOneWidget,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(face.first));
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  for (final b in Brightness.values) {
    for (final (width, height) in const [(390.0, 1400.0), (1440.0, 900.0)]) {
      testWidgets(
        'Harbour by ${b.name} at ${width.toInt()}: the rebrand sheet',
        (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(width * 2, height * 2);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(const PresetPage(), brightness: b));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byType(WidgetsApp).first,
            matchesGoldenFile(
              'goldens/rebrand/harbour_${b.name}_${width.toInt()}.png',
            ),
          );
        },
        tags: const ['goldens'],
        skip:
            !autoUpdateGoldenFiles &&
            !Directory('test/goldens/rebrand').existsSync(),
      );
    }
    testWidgets(
      'Harbour by ${b.name}: the slotted button, the banner and a balloon',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(780, 840);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            ComicScaffold(
              scroll: false,
              body: ComicColumn(
                children: [
                  ComicBanner(
                    const Text('Ferry delayed by ten minutes'),
                    tone: ComicTone.warning,
                    onDismiss: () {},
                  ),
                  ComicButton.filled(
                    style: _slotted,
                    onPressed: () {},
                    child: const Text('Board now'),
                  ),
                  const ComicBalloon(Text('See you at the quay.')),
                ],
              ),
            ),
            brightness: b,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byType(WidgetsApp).first,
          matchesGoldenFile('goldens/rebrand/parts_${b.name}.png'),
        );
      },
      tags: const ['goldens'],
      skip:
          !autoUpdateGoldenFiles &&
          !Directory('test/goldens/rebrand').existsSync(),
    );
  }
}
