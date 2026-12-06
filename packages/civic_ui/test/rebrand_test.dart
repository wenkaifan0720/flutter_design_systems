// An app makes Civic its own through the theme and the styles alone, past Civic's own laws where it chooses: its
// palette, Fraunces for every heading, round corners on every part Civic rounds (fields too), a thin field edge, a
// flat button with no seat, boxed tabs and solid tags, a lighter underline shown under a pointer alone, compact
// density, smaller tap floors, its own close glyph, motion off and a token of its own; one button takes a style's 2.0
// slots (a cursor, a fixed size, an alignment, a glyph colour) and a card and a field cast shadows. Each is read back
// where it draws, and the rebranded page is shot at a phone's width and a desk's, by day and by night, for the rebrand
// sheet (test/goldens/rebrand).
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/presets/preset_page.dart';
import 'screens_matrix.dart' show loadScreenFonts;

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

const _lift = [
  BoxShadow(color: Color(0x33002A26), offset: Offset(0, 4), blurRadius: 12),
];

// Lakeside: the app's teal and amber, Fraunces headings, round corners on
// every part Civic rounds, a flat button, boxed tabs and solid tags, compact and quiet.
CivicThemeData lakeside(Brightness brightness) {
  final night = brightness == Brightness.dark;
  final base = CivicThemeData.from(
    brightness: brightness,
    action: night ? const Color(0xFF7FD1C7) : const Color(0xFF00695C),
    focus: const Color(0xFFFFB300),
    shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(
      corners: const RawCornerScale(
        extraSmall: 6,
        small: 12,
        medium: 20,
        large: 28,
        extraLarge: 36,
      ),
    ),
  );
  return base
      .mapText(
        (text) =>
            text.withHeadings(CivicTextTheme.fraunces, weight: FontWeight.w600),
      )
      .copyWith(
        edge: CivicEdge.flat,
        fieldSide: const BorderSide(width: 1),
        noticeRule: 2,
        underline: const CivicUnderline(
          thickness: 1,
          show: CivicUnderlineShow.hover,
        ),
        density: RawDensity.compact,
        tabForm: CivicTabForm.boxed,
        tagForm: CivicTagForm.solid,
        tapTargets: const RawTapTargets(
          touch: Size.square(32),
          pointer: Size.square(20),
        ),
        glyphs: const RawGlyphs({RawGlyph.close: _brandClose}),
        motion: CivicMotion.none,
        extensions: RawThemeExtensions([const _Brand(Color(0xFFFFB300))]),
        textFieldStyle: CivicStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          shadows: const WidgetStatePropertyAll(_lift),
        ),
        cardStyle: const CivicStyle(shadows: WidgetStatePropertyAll(_lift)),
      );
}

Widget _app(Widget home, {Brightness brightness = Brightness.light}) =>
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: lakeside(Brightness.light),
      darkTheme: lakeside(Brightness.dark),
      brightness: brightness,
      home: home,
    );

// One button wearing a style's 2.0 slots.
final _slotted = CivicButton.styleFrom(
  fixedSize: const Size(220, 56),
  alignment: AlignmentDirectional.centerStart,
  iconColor: const Color(0xFFFFB300),
).copyWith(mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.help));

void main() {
  setUpAll(loadScreenFonts);

  test('the theme holds every knob the app set, and lerps them', () {
    final day = lakeside(Brightness.light), night = lakeside(Brightness.dark);
    expect(day.text.headingL.fontFamily, CivicTextTheme.fraunces.fontFamily);
    expect(day.text.body.fontFamily, CivicTextTheme.atkinson.fontFamily);
    expect(day.shapeScheme.corners.medium, 20);
    expect(day.edge, CivicEdge.flat);
    expect(day.fieldSide?.width, 1);
    expect(day.density, RawDensity.compact);
    expect(day.controlHeight, lessThan(CivicThemeData.light().controlHeight));
    expect(day.tabForm, CivicTabForm.boxed);
    expect(day.tagForm, CivicTagForm.solid);
    expect(day.glyphs.has(RawGlyph.close), isTrue);
    expect(
      day.glyphs.has(RawGlyph.chevronEnd),
      isTrue,
      reason: "the app's roles go over Civic's, the rest stay",
    );
    expect(day.tapTargets.touch, const Size.square(32));
    expect(day.motion, CivicMotion.none);
    expect(day.extensions.get<_Brand>()?.stamp, const Color(0xFFFFB300));
    expect(day.copyWith(), day);
    final half = CivicThemeData.lerp(day, night, .5);
    expect(half.extensions.get<_Brand>(), isNotNull);
    expect(half.tapTargets.touch, const Size.square(32));
  });

  testWidgets("the app's close glyph stands in Civic's parts", (tester) async {
    await tester.pumpWidget(
      _app(
        CivicScreen(
          body: CivicChip.removable(
            label: const Text('Zone B'),
            onDeleted: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(_cross), findsOneWidget);
    expect(tester.getSize(find.byKey(_cross)).shortestSide, greaterThan(0));
  });

  testWidgets('with motion off a press leaves nothing running', (tester) async {
    await tester.pumpWidget(
      _app(
        CivicScreen(
          body: CivicButton(
            expand: false,
            onPressed: () {},
            child: const Text('Continue'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CivicButton));
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets("a button draws a style's 2.0 slots", (tester) async {
    await tester.pumpWidget(
      _app(
        CivicScreen(
          body: Center(
            child: CivicButton.start(
              expand: false,
              style: _slotted,
              onPressed: () {},
              child: const Text('Go'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final box = tester.getRect(find.byType(CivicButton));
    expect(box.size, const Size(220, 56));
    // Its words stand at the start of the fixed face, not in its middle.
    final words = tester.getRect(find.text('Go'));
    expect(words.left - box.left, lessThan(box.width / 4));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: box.center);
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  testWidgets('a card and a field cast their styles\' shadows', (tester) async {
    await tester.pumpWidget(
      _app(
        CivicScreen(
          body: Column(
            children: [
              const CivicCard(
                title: Text('Mooring permit'),
                child: Text('Berth 14. Runs out on 3 November 2027.'),
              ),
              CivicTextField(label: const Text('Boat name'), onChanged: (_) {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool casts(Widget w) =>
        w is DecoratedBox &&
        w.decoration is ShapeDecoration &&
        (w.decoration as ShapeDecoration).shadows == _lift;
    for (final part in [CivicCard, CivicTextField]) {
      expect(
        find.descendant(
          of: find.byType(part),
          matching: find.byWidgetPredicate(casts),
        ),
        findsOneWidget,
        reason: '$part',
      );
    }
    // A field's label given as a widget is its spoken name.
    expect(find.bySemanticsLabel('Boat name'), findsOneWidget);
  });

  for (final b in Brightness.values) {
    for (final (width, height) in const [(390.0, 1700.0), (1440.0, 1100.0)]) {
      testWidgets(
        'Lakeside by ${b.name} at ${width.toInt()}: the rebrand sheet',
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
              'goldens/rebrand/lakeside_${b.name}_${width.toInt()}.png',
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
      'Lakeside by ${b.name}: the slotted button, a card, a field and a notice',
      (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = const Size(780, 1000);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _app(
            CivicScreen(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [
                  CivicButton.start(
                    expand: false,
                    style: _slotted,
                    onPressed: () {},
                    child: const Text('Book a berth'),
                  ),
                  const CivicCard(
                    title: Text('Mooring permit'),
                    child: Text('Berth 14. Runs out on 3 November 2027.'),
                  ),
                  CivicTextField(
                    label: const Text('Boat name'),
                    hint: const Text('As on the hull'),
                    onChanged: (_) {},
                  ),
                  const CivicNotificationBanner(
                    title: Text('Important'),
                    child: Text('The slipway closes at 6pm on Sundays.'),
                  ),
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
