// Dune: an app's own edition of Frosted, built only from the look's public
// API and Flutter's types. A terracotta accent over a backdrop of its own (a
// warm dusk in sand and clay), bevelled corners a quarter larger (past
// Frosted's laws, which keep glass moulded: an app may go there, a preset
// never does; full-radius parts stay round), stadium buttons and chips
// through component themes, warm soft shadows of its own, the chosen row in
// its accent's tint, and its own icons: widgets it paints itself, standing in
// the slots where Lucide's glyphs stood and taking each part's icon size and
// ink. Drawn on the presets' home screen at a phone's and a desk's width and
// on a sheet of parts, by day and by night (goldens/rebrand).
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core/ui_core.dart';

// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/presets/frosted_showcase.dart';
import 'gallery_support.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

/// Dune's theme by day or by night.
FrostedThemeData duneTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final base = FrostedThemeData.from(
    accent: dark ? const Color(0xFFE08A5E) : const Color(0xFFB4532A),
    brightness: brightness,
    id: 'dune',
  );
  final c = base.colorScheme;
  final warm = dark ? const Color(0x66000000) : const Color(0x33B4532A);
  List<BoxShadow> soft(double blur, double y) => [
    BoxShadow(color: warm, blurRadius: blur, offset: Offset(0, y)),
  ];
  const round = WidgetStatePropertyAll<OutlinedBorder?>(StadiumBorder());
  return base.copyWith(
    backdrop: FrostedBackdrop.decoration(
      BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: dark
              ? const [Color(0xFF1E1A2E), Color(0xFF4A2C2A), Color(0xFF7A4A32)]
              : const [Color(0xFFF6E7D2), Color(0xFFEFC9A4), Color(0xFFD99A76)],
        ),
      ),
    ),
    shapeScheme: FrostedThemeData.defaultShapeScheme.copyWith(
      corners: FrostedThemeData.defaultShapeScheme.corners
          .scaled(1.25)
          .copyWith(style: RawCornerStyle.bevel),
    ),
    shadows: base.shadows.copyWith(
      tile: soft(18, 6),
      button: soft(10, 3),
      raised: soft(24, 8),
    ),
    grain: FrostedGrain.fine,
    components: base.components.copyWith(
      button: const FrostedStyle(shape: round),
      chip: const FrostedStyle(shape: round),
      listTile: FrostedStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accentSubtle : null,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? c.accentText : null,
        ),
      ),
    ),
  );
}

/// One of Dune's own icons: a mark it paints, at its slot's icon size, in
/// its slot's ink.
class DuneMark extends StatelessWidget {
  /// A mark of [sides] sides (0: a ring).
  const DuneMark(this.sides, {super.key});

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
      final a = -math.pi / 2 + i * 2 * math.pi / sides;
      final p = centre + Offset.fromDirection(a, r);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.sides != sides || old.color != color;
}

/// Dune's parts with its own marks in every icon slot.
class _Parts extends StatelessWidget {
  const _Parts();

  @override
  Widget build(BuildContext context) => FrostedScaffold(
    topBar: const FrostedAppBar(title: Text('Dune')),
    footer: FrostedNavigationBar(
      items: const [
        FrostedNavItem(DuneMark(0), Text('Camp')),
        FrostedNavItem(DuneMark(3), Text('Routes')),
        FrostedNavItem(DuneMark(6), Text('Kit')),
      ],
      selectedIndex: 1,
      onDestinationSelected: (_) {},
    ),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            FrostedButton(
              icon: const DuneMark(3),
              onPressed: () {},
              child: const Text('Set out'),
            ),
            FrostedButton.glass(onPressed: () {}, child: const Text('Plan')),
            const Spacer(),
            FrostedSwitch(
              value: true,
              semanticLabel: 'Night mode',
              onChanged: (_) {},
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (i, (word, sides)) in const [
              ('Dunes', 3),
              ('Oasis', 0),
              ('Canyon', 4),
            ].indexed)
              FrostedChip(
                Text(word),
                icon: DuneMark(sides),
                selected: i == 1,
                onPressed: () {},
              ),
          ],
        ),
        FrostedSegmentedButton<int>(
          label: 'Pace',
          segments: const [
            FrostedButtonSegment(0, Text('Easy')),
            FrostedButtonSegment(1, Text('Steady')),
            FrostedButtonSegment(2, Text('Fast')),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        FrostedListSection(
          title: const Text('Routes'),
          rows: [
            for (final (i, (word, meta, sides)) in const [
              ('Red ridge', '12 km, 4 h', 3),
              ('Salt flats', '18 km, 5 h', 4),
              ('Palm spring', '6 km, 2 h', 0),
            ].indexed)
              FrostedListTile(
                leading: DuneMark(sides),
                title: Text(word),
                meta: Text(meta),
                selected: i == 1,
                onPressed: () {},
              ),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(() async {
    await frostedLoadFonts();
    await loadBundledFonts();
  });

  test("Dune is its own theme and keeps Frosted's parts", () {
    for (final b in Brightness.values) {
      final dune = duneTheme(b);
      expect(dune.brightness, b);
      expect(dune, isNot(FrostedThemeData.opal(b)));
      expect(dune.copyWith(), dune);
      expect(dune.shapeScheme.corners.style, RawCornerStyle.bevel);
    }
  });

  final untracked = LeakTesting.settings.withIgnoredAll();

  Future<void> drawn(
    WidgetTester tester,
    Size size,
    TargetPlatform platform,
    Brightness brightness,
    Widget home,
    String name,
  ) async {
    debugDefaultTargetPlatformOverride = platform;
    debugDisableShadows = false;
    try {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final theme = duneTheme(brightness);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: theme,
          brightness: brightness,
          home: home,
        ),
      );
      await settle(tester);
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/rebrand/$name.png'),
      );
    } finally {
      debugDisableShadows = true;
      debugDefaultTargetPlatformOverride = null;
    }
  }

  for (final brightness in Brightness.values) {
    for (final width in const [390.0, 1440.0]) {
      final name = 'home_${width.toInt()}_${brightness.name}';
      testWidgets(
        'Dune home at ${width.toInt()} by ${brightness.name} matches its golden',
        skip: !_recorded,
        tags: const ['goldens'],
        experimentalLeakTesting: untracked,
        (tester) => drawn(
          tester,
          Size(width, width < 600 ? 844 : 900),
          width < 600 ? TargetPlatform.iOS : TargetPlatform.macOS,
          brightness,
          const FrostedShowcase(),
          name,
        ),
      );
    }
    testWidgets(
      'Dune parts by ${brightness.name} match their golden',
      skip: !_recorded,
      tags: const ['goldens'],
      experimentalLeakTesting: untracked,
      (tester) => drawn(
        tester,
        const Size(390, 640),
        TargetPlatform.iOS,
        brightness,
        const _Parts(),
        'parts_${brightness.name}',
      ),
    );
  }
}
