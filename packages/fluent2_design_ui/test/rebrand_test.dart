// Kiln: an app's own edition of Fluent 2, built only from the look's public
// API and Flutter's types. A terracotta brand, round controls (stadium
// buttons and tags through component themes, corners three times Fluent's),
// warm soft shadows of its own (BoxShadow lists), roomier spacing and type,
// the chosen row in its tint, and its own icons: widgets it paints itself,
// standing in the slots where Fluent's glyphs stood and taking each part's
// icon size and ink. Drawn on two everyday screens at a phone's and a desk's
// width and on a sheet of parts, by day and by night (goldens/rebrand).
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/kit_gallery/kit.dart';
import 'gallery_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Kiln's theme by day or by night.
Fluent2ThemeData kilnTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = Fluent2ThemeData.from(
    brand: const Color(0xFFC2410C),
    brightness: brightness,
    id: 'kiln',
    shapeScheme: Fluent2ThemeData.defaultShapeScheme.copyWith(
      corners: Fluent2ThemeData.defaultShapeScheme.corners.scaled(3),
    ),
  );
  final warm = dark ? const Color(0x73000000) : const Color(0x2EC2410C);
  List<BoxShadow> soft(double blur, double y) => [
    BoxShadow(color: warm, blurRadius: blur, offset: Offset(0, y)),
  ];
  const round = WidgetStatePropertyAll<OutlinedBorder?>(StadiumBorder());
  final c = base.colors;
  return base.copyWith(
    spacing: Fluent2SpacingRamp.standard.scaled(1.25),
    typeRamp: Fluent2TypeRamp.from(Fluent2Typeface.look, scale: 17 / 16),
    shadows: Fluent2Shadows(
      shadow2: soft(6, 2),
      shadow4: soft(12, 4),
      shadow8: soft(20, 8),
      shadow16: soft(32, 12),
      shadow28: soft(48, 18),
      shadow64: soft(80, 32),
    ),
    components: Fluent2ComponentThemes(
      primaryButton: const Fluent2Style(shape: round),
      secondaryButton: const Fluent2Style(shape: round),
      outlineButton: const Fluent2Style(shape: round),
      tag: const Fluent2Style(shape: round),
      listItem: Fluent2Style(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.brandBackground2 : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.brandForeground1 : null,
        ),
      ),
    ),
  );
}

/// One of Kiln's own icons: a mark it paints, at its slot's icon size, in
/// its slot's ink.
class KilnMark extends StatelessWidget {
  /// A mark of [sides] sides (0: a ring).
  const KilnMark(this.sides, {super.key});

  /// 0 draws a ring; 3 or more, a polygon.
  final int sides;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = icon.size ?? 20;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _MarkPainter(sides, icon.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.sides, this.color);

  final int sides;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width / 10
      ..strokeJoin = StrokeJoin.round;
    final centre = size.center(Offset.zero);
    final r = size.width * 0.36;
    if (sides == 0) {
      canvas.drawCircle(centre, r, paint);
      return;
    }
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final a = -1.5708 + i * 6.28318 / sides;
      final p = centre + Offset.fromDirection(a, r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.sides != sides || old.color != color;
}

class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) {
    final theme = Fluent2Theme.of(context);
    return ColoredBox(
      color: theme.background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kiln', style: theme.title2),
            const SizedBox(height: 12),
            Row(
              children: [
                Fluent2Button(
                  appearance: Fluent2ButtonAppearance.primary,
                  icon: const KilnMark(3),
                  onPressed: () {},
                  child: const Text('Fire'),
                ),
                const SizedBox(width: 8),
                Fluent2Button(
                  icon: const KilnMark(0),
                  onPressed: () {},
                  child: const Text('Glaze'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Fluent2TabList.items(
              items: const [
                Fluent2Tab('Wheel', icon: KilnMark(0)),
                Fluent2Tab('Shelf', icon: KilnMark(4)),
                Fluent2Tab('Orders', icon: KilnMark(3)),
              ],
              selectedIndex: 1,
              onChanged: (_) {},
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, word) in const [
                  'Stoneware',
                  'Porcelain',
                  'Raku',
                ].indexed)
                  Fluent2InteractionTag(
                    Text(word),
                    selected: i == 0,
                    onPressed: () {},
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Fluent2Card(
              children: [
                Fluent2ListItem(
                  title: const Text('Moon jar'),
                  subtitle: const Text('Bisque, cone 06'),
                  icon: const KilnMark(0),
                  onTap: () {},
                ),
                Fluent2ListItem(
                  title: const Text('Tea bowls, six'),
                  subtitle: const Text('Glazed, cone 10'),
                  icon: const KilnMark(5),
                  selected: true,
                  onTap: () {},
                ),
                Fluent2ListItem(
                  title: const Text('Planter'),
                  subtitle: const Text('Drying'),
                  icon: const KilnMark(4),
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _drawn(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  setUpAll(loadFluent2TestFonts);

  test("Kiln is its own theme and lerps from Fluent 2's", () {
    for (final b in Brightness.values) {
      final kiln = kilnTheme(b);
      expect(kiln, isNot(Fluent2ThemeData.lapis(b)));
      expect(kiln.copyWith(), kiln);
      expect(Fluent2ThemeData.lapis(b).lerp(kiln, 1), kiln);
    }
  });

  testWidgets("an app's own icon takes its slot's size and ink", (t) async {
    final theme = kilnTheme(Brightness.light);
    await t.pumpWidget(
      Fluent2App(
        light: theme,
        home: Center(
          child: Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            icon: const KilnMark(3),
            onPressed: () {},
            child: const Text('Fire'),
          ),
        ),
      ),
    );
    final icon = IconTheme.of(t.element(find.byType(KilnMark)));
    expect(t.getSize(find.byType(KilnMark)).width, icon.size);
    expect(icon.color, theme.colors.neutralForegroundOnBrand);
  });

  for (final brightness in Brightness.values) {
    testWidgets(
      'Kiln parts by ${brightness.name} match their golden',
      skip: !_recorded,
      tags: const ['goldens'],
      (tester) => _drawn(TargetPlatform.macOS, () async {
        tester.view.physicalSize = const Size(420, 520);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final theme = kilnTheme(brightness);
        await tester.pumpWidget(
          Fluent2App(
            debugShowCheckedModeBanner: false,
            light: theme,
            dark: theme,
            brightness: brightness,
            home: const _Parts(),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(WidgetsApp).first,
          matchesGoldenFile('goldens/rebrand/parts_${brightness.name}.png'),
        );
      }),
    );
  }

  final untracked = LeakTesting.settings.withIgnoredAll();
  for (final id in const ['app-overview', 'app-settings']) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${id}_${width.toInt()}_${brightness.name}';
        testWidgets(
          'Kiln $name matches its golden',
          skip: !_recorded,
          tags: const ['goldens'],
          experimentalLeakTesting: untracked,
          (tester) => _drawn(
            width < 600 ? TargetPlatform.iOS : TargetPlatform.macOS,
            () async {
              kitShownTheme = kilnTheme;
              addTearDown(() => kitShownTheme = null);
              tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              final page = galleryPages.firstWhere((p) => p.id == id);
              await tester.pumpWidget(page.build(brightness));
              await settle(tester);
              await expectLater(
                find.byType(WidgetsApp).first,
                matchesGoldenFile('goldens/rebrand/$name.png'),
              );
              await tester.pumpWidget(const SizedBox());
              await tester.pump(const Duration(seconds: 1));
              releaseImages();
            },
          ),
        );
      }
    }
  }
}
