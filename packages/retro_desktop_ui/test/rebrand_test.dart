// An app's own edition of Retro Desktop, built only from the public API and Flutter's own types: round outlines (a
// stadium for buttons, rounded rectangles for frames), no bevel, its own colours, lines, focus ring, title bar, desk,
// faces and text styles, and a glyph of its own drawn by a painter where the look's icons stood. Each holds: the parts
// draw what the app gave, none snapped back to the look's own. Its goldens are the rebrand sheet.
// `flutter test --update-goldens --tags goldens test/rebrand_test.dart` records them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support.dart';
import 'support/plain_page.dart';

/// The goldens are kept beside the catalog and laid here by the package build; a published copy compares nothing.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _brand = Color(0xFF5B3FD6);

/// The edition: everything below is the app's, given in Flutter's types.
RetroDesktopThemeData pebble(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = RetroDesktopThemeData.from(
    primary: _brand,
    brightness: brightness,
    surface: dark ? const Color(0xFF1E1B2E) : const Color(0xFFF3F0FF),
  );
  return base.copyWith(
    shapes: const RetroDesktopShapes(
      small: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      medium: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
      ),
      large: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      full: StadiumBorder(),
      button: StadiumBorder(),
    ),
    bevel: const RetroDesktopBevel(depth: 0),
    strokes: const RetroDesktopStrokes(hairline: 1, regular: 2, heavy: 3),
    focus: const RetroDesktopFocusRing(color: _brand, width: 3, gap: 3),
    titleBar: const RetroDesktopTitleBar(
      finish: RetroDesktopTitleFinish.plain,
      centerTitle: false,
      controls: RetroDesktopTitleControls.buttons,
    ),
    desktop: RetroDesktopPattern.solid(
      color: dark ? const Color(0xFF120F1F) : const Color(0xFFD9D0FF),
    ),
    typeface: const RetroDesktopTypeface(
      chrome: RetroDesktopTypeface.atkinsonNext,
    ),
    textStyles: const RetroDesktopTextStyles(
      chrome: TextStyle(fontWeight: FontWeight.w700, letterSpacing: .2),
      title: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.2),
    ),
    density: RetroDesktopDensity.comfortable,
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
  var _on = false;

  @override
  Widget build(BuildContext context) => RetroDesktopDesk(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: RetroDesktopWindow(
        title: const Text('Garden'),
        icon: const Leaf(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RetroDesktopTabBar(
              tabs: const [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Leaf(), SizedBox(width: 6), Text('Plants')],
                ),
                Text('Beds'),
                Text('Harvest'),
              ],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                RetroDesktopButton(
                  const Text('Plant'),
                  icon: const Leaf(),
                  isDefaultAction: true,
                  onPressed: () {},
                ),
                RetroDesktopButton(const Text('Water'), onPressed: () {}),
              ],
            ),
            const SizedBox(height: 12),
            const RetroDesktopTextField(
              labelText: 'Name',
              hintText: 'Fern',
              helper: Text.rich(
                TextSpan(
                  text: 'Shown on the ',
                  children: [
                    TextSpan(
                      text: 'label',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            RetroDesktopCard(
              title: const Text('Today'),
              children: [
                const RetroDesktopListTile(
                  leading: Leaf(),
                  title: Text('Basil'),
                  subtitle: Text('Bed 2, sunny'),
                ),
                RetroDesktopCheckRow(
                  label: const Text('Watered'),
                  value: _checked,
                  onChanged: (v) => setState(() => _checked = v),
                ),
                RetroDesktopSwitchRow(
                  label: const Text('Frost alerts'),
                  value: _on,
                  onChanged: (v) => setState(() => _on = v),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

Widget _app(RetroDesktopThemeData theme) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: retroDesktopPages,
  debugShowCheckedModeBanner: false,
  builder: (context, child) => RetroDesktopTheme(
    data: theme.atWidth(MediaQuery.sizeOf(context).width),
    child: child!,
  ),
  // The page stands on the look's desktop colour, as a window on the desk.
  home: Builder(
    builder: (context) => ColoredBox(
      color: RetroDesktopTheme.of(context).page.desktop,
      // Across the screen and as tall as it needs, as a Scaffold's body.
      child: const Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: double.infinity, child: _Scene()),
      ),
    ),
  ),
);

Future<void> _pump(WidgetTester tester, Brightness b, double width) async {
  // At 2x, as an app on a high-density screen shows it.
  tester.view.physicalSize = Size(width, 760) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(pebble(b)));
  await tester.pump(const Duration(milliseconds: 300));
}

/// The outlines a part clips its face to.
List<ShapeBorder> _clips(WidgetTester tester, Finder part) => [
  for (final w in tester.widgetList<ClipPath>(
    find.descendant(of: part, matching: find.byType(ClipPath)),
  ))
    if (w.clipper case final ShapeBorderClipper c) c.shape,
];

void main() {
  setUpAll(() async {
    await loadRetroDesktopFonts();
  });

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
          find.byType(WidgetsApp),
          matchesGoldenFile(
            'goldens/rebrand/pebble_${width.toInt()}_$mode.png',
          ),
        );
      }, tags: const ['goldens']);
    }
  }

  testWidgets('a button is the stadium the app gave', (tester) async {
    await _pump(tester, Brightness.light, 390);
    final plant = find.widgetWithText(RetroDesktopButton, 'Plant');
    expect(_clips(tester, plant).whereType<StadiumBorder>(), isNotEmpty);
  });

  testWidgets("the app's glyph stands where the look's icons stood", (
    tester,
  ) async {
    await _pump(tester, Brightness.light, 390);
    for (final part in [
      RetroDesktopButton,
      RetroDesktopListTile,
      RetroDesktopWindow,
      RetroDesktopTabBar,
    ]) {
      expect(
        find.descendant(of: find.byType(part), matching: find.byType(Leaf)),
        findsWidgets,
        reason: '$part',
      );
    }
  });

  testWidgets("words are drawn in the app's face and style", (tester) async {
    await _pump(tester, Brightness.light, 390);
    final plant = tester.widget<RichText>(
      find.descendant(
        of: find.widgetWithText(RetroDesktopButton, 'Plant'),
        matching: find.byType(RichText),
      ),
    );
    expect(plant.text.style?.fontFamily, contains('AtkinsonNext'));
    expect(plant.text.style?.fontWeight, FontWeight.w700);
    // A rich helper keeps its own spans.
    expect(find.text('Shown on the label', findRichText: true), findsOneWidget);
  });

  test('the theme holds what the app gave', () {
    final t = pebble(Brightness.light);
    expect(t.shapes.button, const StadiumBorder());
    expect(t.bevel.depth, 0);
    expect(t.strokes.regular, 2);
    expect(t.focus.width, 3);
    expect(t.focus.color, _brand);
    expect(t.titleBar.finish, RetroDesktopTitleFinish.plain);
    expect(t.typeface.chrome, RetroDesktopTypeface.atkinsonNext);
  });
}
