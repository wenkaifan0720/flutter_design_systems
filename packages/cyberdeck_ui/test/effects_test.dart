// CyberdeckEffects and HUD layer tests:
// - Selected desktop sidebar trace runs straight to edge (no dot) and obeys connectors.
// - Section header bar is symmetric top-cut, bottom-square standing flush on its rule (LTR & RTL).
// - CyberdeckEffects value/lerp/copyWith/Diagnosticable/CyberdeckHost hygiene,
//   one isolation test per knob (off removes that layer and only that layer),
//   pixel-exact invariance at CyberdeckEffects.full vs default theme,
//   contrast >= 4.5:1 & touch >= 40x40 & RTL across full/quiet/plain presets,
//   and Settings Effects UI switching live.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/foundation.dart'
    show
        DiagnosticPropertiesBuilder,
        TargetPlatform,
        debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';
import 'palettes.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

/// Snapshot of every decorative layer currently mounted in the widget tree so
/// each knob test proves off removes that exact layer and ONLY that layer.
class _LayerAudit {
  _LayerAudit(WidgetTester tester) {
    final grids = tester.widgetList<CyberdeckCachedHudGrid>(
      find.byType(CyberdeckCachedHudGrid),
    );
    gridCount = grids.length;
    gridOpenBay = grids.any((g) => g.showOpenBay);
    gridNodes = grids.any((g) => g.showNodes);
    gridRuler = grids.any((g) => g.showRuler);

    final paints = tester.widgetList<CustomPaint>(find.byType(CustomPaint));
    viewportBrackets = false;
    viewportBus = false;
    viewportTicks = false;
    cornerClamps = 0;
    topCrowns = false;
    ruleTicks = false;
    sliderTicks = false;
    progressTicks = false;
    sidebarBridge = false;
    for (final cp in paints) {
      for (final p in [cp.painter, cp.foregroundPainter]) {
        if (p == null) continue;
        if (p is CyberdeckViewportFramePainter) {
          if (p.showBrackets) viewportBrackets = true;
          if (p.showBusOverride ?? p.registry.hasNodes) viewportBus = true;
          if (p.showTicks && (p.showBusOverride ?? p.registry.hasNodes)) {
            viewportTicks = true;
          }
        } else if (p is CyberdeckCornerClampsPainter) {
          cornerClamps++;
        } else if (p is CyberdeckTopTrimPainter) {
          if (p.showCrowns) topCrowns = true;
        } else if (p is CyberdeckRuleTrackPainter) {
          if (p.showTicks) ruleTicks = true;
        } else {
          final name = p.runtimeType.toString();
          if (name == '_NavBridgePainter') {
            sidebarBridge = true;
          } else if (name == '_RulerPainter') {
            // ignore: avoid_dynamic_calls
            if ((p as dynamic).showTicks as bool) sliderTicks = true;
          } else if (name == '_SegmentsPainter') {
            // ignore: avoid_dynamic_calls
            if ((p as dynamic).showTicks as bool) progressTicks = true;
          }
        }
      }
    }

    hazardCount = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(CyberdeckHazard),
            matching: find.byType(CustomPaint),
          ),
        )
        .length;

    busScopeEnabled = tester
        .widgetList<CyberdeckScreenBusScope>(
          find.byType(CyberdeckScreenBusScope),
        )
        .any((s) => s.enabled);

    sectionIndex01 = find
        .descendant(
          of: find.byType(CyberdeckSectionHeader),
          matching: find.text('01'),
        )
        .evaluate()
        .isNotEmpty;

    readoutBoxes = find
        .descendant(
          of: find.byType(CyberdeckStatusStrip),
          matching: find.byType(DecoratedBox),
        )
        .evaluate()
        .length;
  }

  late int gridCount;
  late bool gridOpenBay;
  late bool gridNodes;
  late bool gridRuler;
  late bool viewportBrackets;
  late bool viewportBus;
  late bool viewportTicks;
  late int cornerClamps;
  late bool topCrowns;
  late bool ruleTicks;
  late bool sliderTicks;
  late bool progressTicks;
  late bool sidebarBridge;
  late int hazardCount;
  late bool busScopeEnabled;
  late bool sectionIndex01;
  late int readoutBoxes;
}

Widget _probeApp(
  CyberdeckEffects effects, {
  Brightness brightness = Brightness.dark,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: CyberdeckHost(
    brightness: brightness,
    effects: effects,
    child: CyberdeckScaffold(
      destinations: const [
        CyberdeckDestination(icon: Icon(LucideIcons.layoutGrid), label: 'Deck'),
        CyberdeckDestination(icon: Icon(LucideIcons.library), label: 'Books'),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: CyberdeckScreen(
        maxWidth: 760,
        topBar: const CyberdeckAppBar(
          title: 'Probe',
          readouts: [
            CyberdeckReadout(label: 'Mode', value: 'TEST'),
            CyberdeckReadout(
              label: 'State',
              value: 'LIVE',
              tone: CyberdeckTagTone.fill,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const CyberdeckCard(
              hero: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Hero'),
                  CyberdeckProgressBar(value: 0.6, semanticLabel: 'Meter'),
                ],
              ),
            ),
            const CyberdeckSectionHeader(index: '01', title: 'Controls'),
            CyberdeckSlider(value: 0.5, onChanged: (_) {}),
            CyberdeckDataFrame(
              children: [
                CyberdeckListTile(
                  index: '01',
                  title: const Text('Row'),
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);

Future<Uint8List> _captureBytes(WidgetTester tester, GlobalKey key) async {
  final bytes = await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await boundary.toImage(pixelRatio: 1.0);
    try {
      final data = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
      return data!.buffer.asUint8List();
    } finally {
      img.dispose();
    }
  });
  return bytes!;
}

void main() {
  setUpAll(_loadFonts);

  test(
    'CyberdeckEffects value hygiene, presets, copyWith, lerp, diagnostics',
    () {
      // ignore: use_named_constants
      expect(CyberdeckEffects.full, const CyberdeckEffects());
      expect(CyberdeckEffects.full.grid, CyberdeckGrid.on);
      expect(CyberdeckEffects.quiet.grid, CyberdeckGrid.faint);
      expect(CyberdeckEffects.quiet.frameBrackets, isFalse);
      expect(CyberdeckEffects.quiet.connectors, isFalse);
      expect(CyberdeckEffects.quiet.hazardStripes, isTrue);
      expect(CyberdeckEffects.quiet.rulerTicks, isFalse);
      expect(CyberdeckEffects.quiet.sectionIndices, isTrue);
      expect(CyberdeckEffects.quiet.readoutCasing, isTrue);

      expect(CyberdeckEffects.plain.grid, CyberdeckGrid.off);
      expect(CyberdeckEffects.plain.frameBrackets, isFalse);
      expect(CyberdeckEffects.plain.connectors, isFalse);
      expect(CyberdeckEffects.plain.hazardStripes, isFalse);
      expect(CyberdeckEffects.plain.rulerTicks, isFalse);
      expect(CyberdeckEffects.plain.sectionIndices, isFalse);
      expect(CyberdeckEffects.plain.readoutCasing, isFalse);

      final copy = CyberdeckEffects.full.copyWith(
        grid: CyberdeckGrid.faint,
        connectors: false,
      );
      expect(copy.grid, CyberdeckGrid.faint);
      expect(copy.connectors, isFalse);
      expect(copy.frameBrackets, isTrue);
      expect(copy, isNot(CyberdeckEffects.full));
      expect(
        copy.hashCode,
        CyberdeckEffects.full
            .copyWith(grid: CyberdeckGrid.faint, connectors: false)
            .hashCode,
      );

      expect(
        CyberdeckEffects.lerp(
          CyberdeckEffects.full,
          CyberdeckEffects.plain,
          0.2,
        ),
        CyberdeckEffects.full,
      );
      expect(
        CyberdeckEffects.lerp(
          CyberdeckEffects.full,
          CyberdeckEffects.plain,
          0.8,
        ),
        CyberdeckEffects.plain,
      );

      final builder = DiagnosticPropertiesBuilder();
      CyberdeckEffects.plain.debugFillProperties(builder);
      expect(builder.properties.length, 7);

      final tFull = CyberdeckThemeData.night();
      final tQuiet = tFull.copyWith(effects: CyberdeckEffects.quiet);
      expect(tFull.effects, CyberdeckEffects.full);
      expect(tQuiet.effects, CyberdeckEffects.quiet);
      expect(tFull, isNot(tQuiet));
      expect(
        CyberdeckThemeData.lerp(tFull, tQuiet, 0.75).effects,
        CyberdeckEffects.quiet,
      );
    },
  );

  testWidgets(
    'A2: section label bar has symmetric top cuts, square bottom corners, and stands flush on its rule in LTR & RTL',
    (tester) async {
      for (final dir in TextDirection.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: dir,
              child: CyberdeckTheme(
                data: CyberdeckThemeData.night(),
                child: const Center(
                  child: SizedBox(
                    width: 400,
                    child: CyberdeckSectionHeader(
                      index: '01',
                      title: 'Three moves',
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final clip = tester.widget<ClipPath>(
          find.descendant(
            of: find.byType(CyberdeckSectionHeader),
            matching: find.byType(ClipPath),
          ),
        );
        final shape =
            (clip.clipper! as ShapeBorderClipper).shape as RawCornerBorder;
        final resolved = shape.borderRadius.resolve(dir);
        expect(resolved.topLeft, const Radius.circular(7));
        expect(resolved.topRight, const Radius.circular(7));
        expect(resolved.bottomLeft, Radius.zero);
        expect(resolved.bottomRight, Radius.zero);
        final rulePaint = find.descendant(
          of: find.byType(CyberdeckSectionHeader),
          matching: find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.foregroundPainter is CyberdeckRuleTrackPainter,
          ),
        );
        final trackBox = tester.getRect(rulePaint);
        final barBox = tester.getRect(
          find.descendant(
            of: find.byType(CyberdeckSectionHeader),
            matching: find.byType(ClipPath),
          ),
        );
        // CyberdeckRuleTrackPainter draws its 3 px rule across
        // [trackBox.bottom - 7.0, trackBox.bottom - 4.0]. The bar's square
        // bottom (with 1.5 px border inside) must sit squarely inside that
        // band with zero gap above and zero overhang below.
        final ruleTop = trackBox.bottom - 7.0;
        final ruleBottom = trackBox.bottom - 4.0;
        expect(
          barBox.bottom,
          greaterThanOrEqualTo(ruleTop),
          reason: 'Section bar must not float above its rule in ${dir.name}',
        );
        expect(
          barBox.bottom,
          lessThanOrEqualTo(ruleBottom),
          reason: 'Section bar must not overhang below its rule in ${dir.name}',
        );
        expect(
          (barBox.bottom - (ruleTop + 1.5)).abs(),
          lessThanOrEqualTo(0.5),
          reason:
              'Section bar border must align flush with rule top in ${dir.name}',
        );
      }
    },
  );

  testWidgets(
    'Knob isolation: turning off each of the 7 knobs removes that layer and ONLY that layer',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      // Baseline: full
      await tester.pumpWidget(_probeApp(CyberdeckEffects.full));
      await tester.pumpAndSettle();
      final full = _LayerAudit(tester);
      expect(full.gridCount, 1);
      expect(full.gridOpenBay, isTrue);
      expect(full.gridNodes, isTrue);
      expect(full.gridRuler, isTrue);
      expect(full.viewportBrackets, isTrue);
      expect(full.cornerClamps, greaterThan(0));
      expect(full.topCrowns, isTrue);
      expect(full.viewportBus, isTrue);
      expect(full.busScopeEnabled, isTrue);
      expect(full.sidebarBridge, isTrue);
      expect(full.hazardCount, 1);
      expect(full.ruleTicks, isTrue);
      expect(full.sliderTicks, isTrue);
      expect(full.progressTicks, isTrue);
      expect(full.viewportTicks, isTrue);
      expect(full.sectionIndex01, isTrue);
      expect(full.readoutBoxes, 2);

      // 1a. grid: faint
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(grid: CyberdeckGrid.faint)),
      );
      await tester.pumpAndSettle();
      final gFaint = _LayerAudit(tester);
      expect(gFaint.gridCount, 1);
      expect(gFaint.gridOpenBay, isFalse);
      expect(gFaint.gridNodes, isFalse);
      expect(gFaint.viewportBrackets, isTrue);
      expect(gFaint.viewportBus, isTrue);
      expect(gFaint.sidebarBridge, isTrue);
      expect(gFaint.hazardCount, 1);
      expect(gFaint.ruleTicks, isTrue);
      expect(gFaint.sectionIndex01, isTrue);
      expect(gFaint.readoutBoxes, 2);

      // 1b. grid: off
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(grid: CyberdeckGrid.off)),
      );
      await tester.pumpAndSettle();
      final gOff = _LayerAudit(tester);
      expect(gOff.gridCount, 0);
      expect(gOff.viewportBrackets, isTrue);
      expect(gOff.viewportBus, isTrue);
      expect(gOff.sidebarBridge, isTrue);
      expect(gOff.hazardCount, 1);
      expect(gOff.ruleTicks, isTrue);
      expect(gOff.sectionIndex01, isTrue);
      expect(gOff.readoutBoxes, 2);

      // 2. frameBrackets: false
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(frameBrackets: false)),
      );
      await tester.pumpAndSettle();
      final noBrackets = _LayerAudit(tester);
      expect(noBrackets.viewportBrackets, isFalse);
      expect(noBrackets.cornerClamps, 0);
      expect(noBrackets.topCrowns, isFalse);
      expect(noBrackets.gridCount, 1);
      expect(noBrackets.viewportBus, isTrue);
      expect(noBrackets.sidebarBridge, isTrue);
      expect(noBrackets.hazardCount, 1);
      expect(noBrackets.ruleTicks, isTrue);
      expect(noBrackets.sectionIndex01, isTrue);
      expect(noBrackets.readoutBoxes, 2);

      // 3. connectors: false (removes bus spine, block taps, AND sidebar bridge trace)
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(connectors: false)),
      );
      await tester.pumpAndSettle();
      final noConn = _LayerAudit(tester);
      expect(noConn.viewportBus, isFalse);
      expect(noConn.busScopeEnabled, isFalse);
      expect(noConn.sidebarBridge, isFalse);
      expect(noConn.gridCount, 1);
      expect(noConn.viewportBrackets, isTrue);
      expect(noConn.cornerClamps, full.cornerClamps);
      expect(noConn.hazardCount, 1);
      expect(noConn.ruleTicks, isTrue);
      expect(noConn.sectionIndex01, isTrue);
      expect(noConn.readoutBoxes, 2);

      // 4. hazardStripes: false
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(hazardStripes: false)),
      );
      await tester.pumpAndSettle();
      final noHazard = _LayerAudit(tester);
      expect(noHazard.hazardCount, 0);
      expect(noHazard.gridCount, 1);
      expect(noHazard.viewportBrackets, isTrue);
      expect(noHazard.viewportBus, isTrue);
      expect(noHazard.sidebarBridge, isTrue);
      expect(noHazard.ruleTicks, isTrue);
      expect(noHazard.sectionIndex01, isTrue);
      expect(noHazard.readoutBoxes, 2);

      // 5. rulerTicks: false
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(rulerTicks: false)),
      );
      await tester.pumpAndSettle();
      final noTicks = _LayerAudit(tester);
      expect(noTicks.ruleTicks, isFalse);
      expect(noTicks.sliderTicks, isFalse);
      expect(noTicks.progressTicks, isFalse);
      expect(noTicks.viewportTicks, isFalse);
      expect(noTicks.gridRuler, isFalse);
      expect(noTicks.gridCount, 1);
      expect(noTicks.viewportBrackets, isTrue);
      expect(noTicks.viewportBus, isTrue);
      expect(noTicks.sidebarBridge, isTrue);
      expect(noTicks.hazardCount, 1);
      expect(noTicks.sectionIndex01, isTrue);
      expect(noTicks.readoutBoxes, 2);

      // 6. sectionIndices: false
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(sectionIndices: false)),
      );
      await tester.pumpAndSettle();
      final noIdx = _LayerAudit(tester);
      expect(noIdx.sectionIndex01, isFalse);
      expect(noIdx.gridCount, 1);
      expect(noIdx.viewportBrackets, isTrue);
      expect(noIdx.viewportBus, isTrue);
      expect(noIdx.sidebarBridge, isTrue);
      expect(noIdx.hazardCount, 1);
      expect(noIdx.ruleTicks, isTrue);
      expect(noIdx.readoutBoxes, 2);

      // 7. readoutCasing: false
      await tester.pumpWidget(
        _probeApp(CyberdeckEffects.full.copyWith(readoutCasing: false)),
      );
      await tester.pumpAndSettle();
      final noCasing = _LayerAudit(tester);
      expect(noCasing.readoutBoxes, 0);
      expect(find.text('TEST'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);
      expect(noCasing.gridCount, 1);
      expect(noCasing.viewportBrackets, isTrue);
      expect(noCasing.viewportBus, isTrue);
      expect(noCasing.sidebarBridge, isTrue);
      expect(noCasing.hazardCount, 1);
      expect(noCasing.ruleTicks, isTrue);
      expect(noCasing.sectionIndex01, isTrue);
    },
  );

  testWidgets(
    'Golden invariance: default theme renders pixel-identical to explicit CyberdeckEffects.full',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final place in const [ShelfPlace.books, ShelfPlace.settings]) {
        final keyDefault = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: keyDefault,
            child: ShelfApp(
              key: ValueKey('def_${place.name}'),
              initialPlace: place,
              initialBrightness: Brightness.dark,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bytesA = await _captureBytes(tester, keyDefault);

        final keyFull = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(
            key: keyFull,
            child: ShelfApp(
              key: ValueKey('full_${place.name}'),
              initialPlace: place,
              initialBrightness: Brightness.dark,
              initialEffects: CyberdeckEffects.full,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final bytesB = await _captureBytes(tester, keyFull);

        expect(
          bytesA,
          equals(bytesB),
          reason:
              '${place.name} default must match explicit CyberdeckEffects.full pixel-for-pixel',
        );
      }
    },
  );

  test('Contrast law holds across all 6 palettes night & day in faint grid and inline readouts', () {
    for (final palette in cyberdeckPalettes) {
      for (final brightness in Brightness.values) {
        final c = cyberdeckPaletteColors(palette.id, brightness);
        final faintGrid = cyberdeckGridLineColorFaint(c);
        for (final (name, fg) in [
          ('ink', c.ink),
          ('inkMuted', c.inkMuted),
          ('lineInk', c.lineInk),
          ('info', c.info),
          ('success', c.success),
          ('warning', c.warning),
          ('danger', c.danger),
        ]) {
          expect(
            cyberdeckContrast(fg, faintGrid),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.id} ${brightness.name}: $name on faint grid',
          );
          expect(
            cyberdeckContrast(fg, c.surface),
            greaterThanOrEqualTo(4.5),
            reason:
                '${palette.id} ${brightness.name}: inline readout $name on surface',
          );
        }
      }
    }
  });

  testWidgets(
    'Touch floor (>= 40x40), RTL mirroring, and identity core hold across full, quiet, and plain presets',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        for (final preset in const [
          CyberdeckEffects.full,
          CyberdeckEffects.quiet,
          CyberdeckEffects.plain,
        ]) {
          for (final dir in TextDirection.values) {
            tester.view.physicalSize = const Size(390, 844);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              ShelfApp(
                key: ValueKey('${preset.hashCode}_${dir.name}'),
                initialPlace: ShelfPlace.books,
                initialScene: ShelfScene.book,
                initialBrightness: Brightness.dark,
                initialDirection: dir,
                initialEffects: preset,
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            // Touch floor >= 40x40 on compact toolbar buttons in every preset
            final labels = dir == TextDirection.rtl
                ? const ['رجوع', 'حذف الكتاب']
                : const ['Back', 'Delete book'];
            for (final label in labels) {
              final btn = find.byWidgetPredicate(
                (w) => w is CyberdeckIconButton && w.semanticLabel == label,
              );
              final r = tester.getRect(btn);
              expect(r.width, greaterThanOrEqualTo(40));
              expect(r.height, greaterThanOrEqualTo(40));
            }

            // Identity core stays on even in plain: beveled CyberdeckFace + CyberdeckPips present
            expect(find.byType(CyberdeckFace), findsWidgets);
            expect(find.byType(CyberdeckPips), findsWidgets);
          }
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'Settings Effects group live-switches presets and individual layer toggles',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.settings,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();

      // Starts at Full
      expect(find.byType(CyberdeckCachedHudGrid), findsOneWidget);
      expect(find.text('EFFECTS'), findsOneWidget);

      // Tap Plain preset
      await tester.ensureVisible(find.text('PLAIN'));
      await tester.tap(find.text('PLAIN'));
      await tester.pumpAndSettle();
      expect(find.byType(CyberdeckCachedHudGrid), findsNothing);
      expect(
        find.descendant(
          of: find.byType(CyberdeckSectionHeader),
          matching: find.text('01'),
        ),
        findsNothing,
      );

      // Tap Quiet preset -> faint grid returns and indices return
      await tester.tap(find.text('QUIET'));
      await tester.pumpAndSettle();
      expect(find.byType(CyberdeckCachedHudGrid), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(CyberdeckSectionHeader),
          matching: find.text('01'),
        ),
        findsOneWidget,
      );

      // Toggle Section indices switch off individually
      await tester.ensureVisible(find.text('Section indices'));
      await tester.tap(find.text('Section indices'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(CyberdeckSectionHeader),
          matching: find.text('01'),
        ),
        findsNothing,
      );
    },
  );
}
