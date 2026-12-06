// An app's own edition of Studio, built only from the public API and Flutter's own types: pill keys and rounder
// corners, a shallower relief and no brush, rubber-pad keys, its own light and finish, its own words' style, a spring
// of its own, a larger tap area, and a glyph of its own drawn by a painter where the look's glyphs stood. Each holds:
// the parts draw what the app gave, none snapped back to the look's own. Its goldens are the rebrand sheet.
// `flutter test --update-goldens --tags goldens test/rebrand_test.dart` records them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _brand = Color(0xFF2E9E6A);

const _pill = StudioStyle(shape: WidgetStatePropertyAll(StadiumBorder()));

/// The edition: everything below is the app's, given in Flutter's and ui_core's types.
StudioThemeData orchard(Brightness brightness) {
  final base = StudioThemeData.from(
    indicator: _brand,
    finish: const Color(0xFFE8DFC8),
    brightness: brightness,
  );
  return base.copyWith(
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 6,
        small: 10,
        medium: 14,
        large: 18,
        extraLarge: 24,
      ),
      depth: 0.5,
    ),
    textureStrength: 0,
    key: StudioKeyForm.rubberPad,
    buttonStyle: _pill,
    litButtonStyle: _pill,
    iconButtonStyle: const StudioStyle(
      shape: WidgetStatePropertyAll(CircleBorder()),
    ),
    textTheme: base.textTheme.copyWith(
      title: base.textTheme.title.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    glyphs: RawGlyphs({
      RawGlyph.close: (context) => const Leaf(),
      RawGlyph.search: (context) => const Leaf(),
      RawGlyph.chevronEnd: (context) => const Leaf(),
    }),
    motion: const StudioMotion(
      press: RawSpringMotion(dampingRatio: 0.7, stiffness: 900),
    ),
    tapTargets: const RawTapTargets(touch: Size.square(48)),
  );
}

/// The app's own glyph: a leaf drawn by a painter, in the ambient icon colour and size.
class Leaf extends StatelessWidget {
  const Leaf({super.key});

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size ?? 16;
    return CustomPaint(
      size: Size.square(size),
      painter: _LeafPainter(icon.color ?? _brand),
    );
  }
}

class _LeafPainter extends CustomPainter {
  _LeafPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final leaf = Path()
      ..moveTo(w * .15, h * .85)
      ..quadraticBezierTo(w * .1, h * .15, w * .85, h * .15)
      ..quadraticBezierTo(w * .9, h * .85, w * .15, h * .85)
      ..close();
    canvas.drawPath(leaf, Paint()..color = color);
    canvas.drawLine(
      Offset(w * .15, h * .85),
      Offset(w * .6, h * .4),
      Paint()
        ..color = const Color(0xFFFFFFFF)
        ..strokeWidth = size.width / 12,
    );
  }

  @override
  bool shouldRepaint(_LeafPainter old) => old.color != color;
}

class _Scene extends StatefulWidget {
  const _Scene();
  @override
  State<_Scene> createState() => _SceneState();
}

class _SceneState extends State<_Scene> {
  var _tab = 0;
  var _checked = true;
  var _on = true;
  var _level = 0.6;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Orchard', style: StudioTheme.of(context).textTheme.title),
        const SizedBox(height: 12),
        StudioTabBar(
          tabs: const [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [Leaf(), SizedBox(width: 6), Text('Trees')],
            ),
            Text('Beds'),
            Text('Harvest'),
          ],
          selectedIndex: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 12),
        const StudioSearchField(hintText: 'Find a tree'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StudioButton.lit(
              const Text('Plant'),
              icon: const Leaf(),
              onPressed: () {},
            ),
            StudioButton(const Text('Water'), onPressed: () {}),
            StudioIconButton(
              icon: const StudioGlyph(RawGlyph.close),
              tooltip: 'Close',
              onPressed: () {},
            ),
            StudioChip(
              label: const Text('Apples'),
              onDeleted: () {},
              deleteLabel: 'Remove apples',
            ),
          ],
        ),
        const SizedBox(height: 12),
        StudioPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StudioListTile(
                leading: Leaf(),
                title: Text('Bramley'),
                subtitle: Text('Row 2, sunny'),
              ),
              StudioCheckRow(
                label: const Text('Watered'),
                value: _checked,
                onChanged: (v) => setState(() => _checked = v),
              ),
              Row(
                children: [
                  StudioSwitch(
                    value: _on,
                    semanticLabel: 'Frost alerts',
                    onChanged: (v) => setState(() => _on = v),
                  ),
                  const SizedBox(width: 12),
                  const StudioLamp(on: true),
                  const Spacer(),
                  const StudioReadout('14.2', unit: Text('C')),
                  const SizedBox(width: 12),
                  StudioKnob(
                    value: _level,
                    semanticLabel: 'Water',
                    onChanged: (v) => setState(() => _level = v),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _app(Brightness b) => StudioApp(
  debugShowCheckedModeBanner: false,
  theme: orchard(Brightness.light),
  darkTheme: orchard(Brightness.dark),
  brightness: b,
  home: const StudioScreen(body: _Scene()),
);

Future<void> _pump(WidgetTester tester, Brightness b, double width) async {
  // At 2x, as an app on a high-density screen shows it.
  tester.view.physicalSize = Size(width, 760) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(b));
  await tester.pump(const Duration(milliseconds: 400));
}

/// The face a part's surface moves to.
List<StudioFace> _faces(WidgetTester tester, Finder part) => [
  for (final w in tester.widgetList<AnimatedStudioSurface>(
    find.descendant(of: part, matching: find.byType(AnimatedStudioSurface)),
  ))
    w.face,
];

void main() {
  setUpAll(studioLoadFonts);

  for (final b in Brightness.values) {
    final mode = b == Brightness.light ? 'day' : 'night';
    for (final width in const [390.0, 1024.0]) {
      testWidgets('the edition builds by $mode at $width', (tester) async {
        await _pump(tester, b, width);
        expect(tester.takeException(), isNull);
      });
      testWidgets('the edition by $mode at $width matches its golden', (
        tester,
      ) async {
        if (!_recorded) return;
        await _pump(tester, b, width);
        await expectLater(
          find.byType(StudioApp),
          matchesGoldenFile(
            'goldens/rebrand/orchard_${width.toInt()}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  testWidgets('a key is the pill the app gave', (tester) async {
    await _pump(tester, Brightness.light, 390);
    final water = find.widgetWithText(StudioButton, 'Water');
    final radius = _faces(tester, water).single.borderRadius;
    expect(radius, const BorderRadius.all(Radius.circular(double.infinity)));
  });

  testWidgets("the app's glyph stands where the look's glyphs stood", (
    tester,
  ) async {
    await _pump(tester, Brightness.light, 390);
    for (final part in [
      StudioSearchField,
      StudioIconButton,
      StudioChip,
      StudioButton,
      StudioListTile,
      StudioTabBar,
    ]) {
      expect(
        find.descendant(of: find.byType(part), matching: find.byType(Leaf)),
        findsWidgets,
        reason: '$part',
      );
    }
  });

  testWidgets("words are drawn in the app's style", (tester) async {
    await _pump(tester, Brightness.light, 390);
    final title = tester.widget<Text>(find.text('Orchard'));
    expect(title.style?.fontWeight, FontWeight.w700);
  });

  testWidgets("the app's light, relief, tap area and spring hold", (
    tester,
  ) async {
    await _pump(tester, Brightness.light, 390);
    final theme = orchard(Brightness.light);
    expect(theme.colors.indicator, _brand);
    expect(theme.shapeScheme.depth, 0.5);
    expect(theme.textureStrength, 0);
    expect(theme.motion.press.stiffness, 900);
    expect(
      tester.getSize(find.widgetWithText(StudioButton, 'Water')).height,
      greaterThanOrEqualTo(48),
    );
  });
}
