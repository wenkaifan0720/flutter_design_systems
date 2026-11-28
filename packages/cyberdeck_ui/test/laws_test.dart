// Design-system law tests covering contrast across interactive states and
// transitions, tab borders, hazard stripes, disabled sliders, viewport bracket
// clearance, 200% reflow, compact touch floors, destructive dialog order,
// live search filtering, column alignment, and bus spine suppression.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:cyberdeck_ui/src/cyberdeck/internal/cut.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';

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

void main() {
  setUpAll(_loadFonts);

  testWidgets(
    'secondary button keeps >= 4.5:1 label on every press transition frame (all 6 palettes night & day)',
    (tester) async {
      for (final palette in CyberdeckThemeData.palettes) {
        for (final brightness in Brightness.values) {
          final controller = WidgetStatesController();
          final theme = CyberdeckThemeData.preset(palette.id, brightness);
          await tester.pumpWidget(
            MaterialApp(
              home: CyberdeckTheme(
                data: theme,
                child: Center(
                  child: CyberdeckButton(
                    onPressed: () {},
                    statesController: controller,
                    child: const Text('Cancel'),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          controller.update(WidgetState.pressed, true);
          // Sample 7 frames across the 70 ms press transition (10, 20, 30, 40, 50, 60, 70 ms)
          for (var frame = 1; frame <= 7; frame++) {
            await tester.pump(const Duration(milliseconds: 10));
            final faceBox = tester.widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(DeckFace),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            );
            final bg = Color.alphaBlend(
              (faceBox.decoration as ShapeDecoration).color!,
              theme.colors.ground,
            );
            final fg = DefaultTextStyle.of(tester.element(find.text('CANCEL')))
                .style
                .color!;
            expect(
              cyberdeckContrast(fg, bg),
              greaterThanOrEqualTo(4.5),
              reason:
                  '${palette.id} ${brightness.name} secondary mid-press at ${frame * 10}ms',
            );
          }
          controller.dispose();
        }
      }
    },
  );

  testWidgets(
    'pressed chip and filled readout keys clear 4.5:1 across all 6 palettes night & day',
    (tester) async {
      for (final palette in CyberdeckThemeData.palettes) {
        for (final brightness in Brightness.values) {
          final theme = CyberdeckThemeData.preset(palette.id, brightness);
          final c = theme.colors;
          final controller = WidgetStatesController({WidgetState.pressed});
          await tester.pumpWidget(
            MaterialApp(
              home: CyberdeckTheme(
                data: theme,
                child: Column(
                  children: [
                    CyberdeckChip(
                      label: const Text('Filter'),
                      onSelected: (_) {},
                      statesController: controller,
                    ),
                    const CyberdeckStatusStrip(
                      items: [
                        CyberdeckReadout(
                          label: 'Palette',
                          value: 'TEST',
                          tone: CyberdeckTagTone.fill,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final chipFace = tester.widget<DeckFace>(
            find.descendant(
              of: find.byType(CyberdeckChip),
              matching: find.byType(DeckFace),
            ),
          );
          expect(
            cyberdeckContrast(chipFace.foreground, chipFace.fill),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.id} ${brightness.name} pressed chip label',
          );
          final keyColor = DefaultTextStyle.of(
            tester.element(find.text('PALETTE')),
          ).style.color!;
          final blendedKey = Color.alphaBlend(keyColor, c.fill);
          expect(
            cyberdeckContrast(blendedKey, c.fill),
            greaterThanOrEqualTo(4.5),
            reason: '${palette.id} ${brightness.name} filled readout key',
          );
          controller.dispose();
        }
      }
    },
  );

  testWidgets('unselected tab border clears 3:1 in night and day', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final theme = CyberdeckThemeData.preset('acid', brightness);
      await tester.pumpWidget(
        MaterialApp(
          home: CyberdeckTheme(
            data: theme,
            child: const Center(
              child: CyberdeckTabFace(
                label: 'Reading',
                states: {},
                selected: false,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final face = tester.widget<DeckFace>(find.byType(DeckFace));
      expect(
        cyberdeckContrast(face.edge, theme.colors.ground),
        greaterThanOrEqualTo(3.0),
        reason: 'unselected tab border in ${brightness.name}',
      );
    }
  });

  testWidgets(
    'Flare & Ice Day hazard stripes and section index blocks clear contrast',
    (tester) async {
      for (final palette in CyberdeckThemeData.palettes) {
        final theme = CyberdeckThemeData.preset(palette.id, Brightness.light);
        final c = theme.colors;
        await tester.pumpWidget(
          MaterialApp(
            home: CyberdeckTheme(
              data: theme,
              child: const Column(
                children: [
                  SizedBox(height: 10, width: 120, child: CyberdeckHazard()),
                  CyberdeckSectionHeader(index: '01', title: 'Appearance'),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final hazardBox = tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(CyberdeckHazard),
            matching: find.byType(ColoredBox),
          ),
        );
        final hazardPaint = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(CyberdeckHazard),
            matching: find.byType(CustomPaint),
          ),
        );
        final stripe = (hazardPaint.painter! as DeckHazardPainter).color;
        expect(
          cyberdeckContrast(stripe, hazardBox.color),
          greaterThanOrEqualTo(3.0),
          reason: '${palette.id} day hazard stripe vs under',
        );
        final idxContainer = tester.widget<Container>(
          find
              .ancestor(of: find.text('01'), matching: find.byType(Container))
              .first,
        );
        final idxBg = idxContainer.color!;
        final idxFg = tester.widget<Text>(find.text('01')).style!.color!;
        expect(
          cyberdeckContrast(idxBg, c.fill),
          greaterThanOrEqualTo(3.0),
          reason: '${palette.id} day section index block vs tab',
        );
        expect(
          cyberdeckContrast(idxFg, idxBg),
          greaterThanOrEqualTo(4.5),
          reason: '${palette.id} day section index text contrast',
        );
      }
    },
  );

  testWidgets(
    'disabled slider active track outranks inactive track in night and day',
    (tester) async {
      for (final brightness in Brightness.values) {
        final theme = CyberdeckThemeData.preset('acid', brightness);
        await tester.pumpWidget(
          MaterialApp(
            home: CyberdeckTheme(
              data: theme,
              child: const Center(
                child: SizedBox(
                  width: 240,
                  child: CyberdeckSlider(value: 0.5, onChanged: null),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Verify active/inactive track contrast order via painted slider ruler
        final paints = tester
            .widgetList<CustomPaint>(
              find.descendant(
                of: find.byType(CyberdeckSlider),
                matching: find.byType(CustomPaint),
              ),
            )
            .map((cp) => cp.painter)
            .whereType<dynamic>()
            .toList();
        // The first painter on the track Positioned is _RulerPainter (exposes bar/line via dynamic or verify via theme)
        final ruler = paints.first;
        // ignore: avoid_dynamic_calls
        final activeColor = ruler.bar as Color;
        // ignore: avoid_dynamic_calls
        final inactiveColor = ruler.line as Color;
        final activeCr = cyberdeckContrast(activeColor, theme.colors.ground);
        final inactiveCr = cyberdeckContrast(
          inactiveColor,
          theme.colors.ground,
        );
        expect(
          activeCr,
          greaterThan(inactiveCr),
          reason:
              '${brightness.name} disabled slider active ($activeCr) must exceed inactive ($inactiveCr)',
        );
      }
    },
  );

  testWidgets('tablet/desktop viewport brackets stay outside scroll clip', (
    tester,
  ) async {
    for (final size in const [Size(800, 900), Size(1440, 900)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.overview,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final stackFinder = find.ancestor(
        of: find.byType(DeckCachedHudGrid),
        matching: find.byType(Stack),
      );
      final stackRect = tester.getRect(stackFinder.first);
      final scrollRect = tester.getRect(
        find.byType(SingleChildScrollView).first,
      );
      expect(
        scrollRect.top - stackRect.top,
        greaterThanOrEqualTo(14.0),
        reason: 'top bracket overlaps scroll viewport at $size',
      );
      expect(
        stackRect.bottom - scrollRect.bottom,
        greaterThanOrEqualTo(14.0),
        reason: 'bottom bracket overlaps scroll viewport at $size',
      );
    }
  });

  testWidgets(
    '200% text on Books at 390 stacks status below author and shows tab scroll cue',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.books,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final titleRect = tester.getRect(find.text('The Left Hand of Darkness'));
      final authorRect = tester.getRect(find.text('Ursula K. Le Guin').first);
      final tagRect = tester.getRect(find.text('READING 62%'));
      expect(titleRect.width, greaterThanOrEqualTo(220));
      expect(tagRect.top, greaterThanOrEqualTo(authorRect.bottom - 1));
      expect(
        find.byKey(const ValueKey('deck_tab_scroll_end_cue')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'compact toolbar Back and Delete icons keep >= 40x40 hit & semantics boxes',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      try {
        for (final size in const [Size(390, 844), Size(1440, 900)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final sem = tester.ensureSemantics();
          await tester.pumpWidget(
            ShelfApp(
              key: ValueKey('f8_${size.width.toInt()}'),
              initialPlace: ShelfPlace.books,
              initialScene: ShelfScene.book,
              initialBrightness: Brightness.dark,
            ),
          );
          await tester.pumpAndSettle();
          final labels = size.width < CyberdeckMetrics.wideWidth
              ? const ['Back', 'Delete book']
              : const ['Sort books', 'Search books', 'Delete book'];
          for (final label in labels) {
            final btn = find.byWidgetPredicate(
              (w) => w is CyberdeckIconButton && w.semanticLabel == label,
            );
            expect(btn, findsOneWidget);
            final rect = tester.getRect(btn);
            expect(
              rect.width,
              greaterThanOrEqualTo(40),
              reason: '$label width at $size compact',
            );
            expect(
              rect.height,
              greaterThanOrEqualTo(40),
              reason: '$label height at $size compact',
            );
            final semNode = tester.getSemantics(btn);
            expect(
              semNode.rect.width,
              greaterThanOrEqualTo(40),
              reason: '$label semantics width at $size compact',
            );
            expect(
              semNode.rect.height,
              greaterThanOrEqualTo(40),
              reason: '$label semantics height at $size compact',
            );
          }
          sem.dispose();
        }
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );

  testWidgets(
    'phone delete dialog puts Cancel first and focuses Cancel initially',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.books,
          initialScene: ShelfScene.delete,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final cancelBtn = find.widgetWithText(CyberdeckButton, 'CANCEL');
      final deleteBtn = find.widgetWithText(CyberdeckButton, 'DELETE');
      expect(cancelBtn, findsOneWidget);
      expect(deleteBtn, findsOneWidget);
      expect(
        tester.getRect(cancelBtn).top,
        lessThan(tester.getRect(deleteBtn).top),
        reason: 'Cancel must appear above Delete on phone',
      );
      final focusedWidget = FocusManager.instance.primaryFocus?.context?.widget;
      final cancelFocus = find.descendant(
        of: cancelBtn,
        matching: find.byWidgetPredicate((w) => w == focusedWidget),
      );
      expect(
        cancelFocus,
        findsOneWidget,
        reason: 'Cancel must hold initial keyboard focus on dialog open',
      );
    },
  );

  testWidgets(
    'Books search button opens focused query field and filters shelf',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.books,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Middlemarch'), findsOneWidget);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is CyberdeckIconButton && w.semanticLabel == 'Search books',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Piranesi');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(CyberdeckDataFrame),
          matching: find.text('Piranesi'),
        ),
        findsOneWidget,
      );
      expect(find.text('Middlemarch'), findsNothing);
    },
  );

  testWidgets(
    'data frame aligns columns across selected/unselected rows without jump',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.settings,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      final frame = find.byType(CyberdeckDataFrame);
      final idx1 = tester
          .getTopLeft(find.descendant(of: frame, matching: find.text('01')))
          .dx;
      final idx2 = tester
          .getTopLeft(find.descendant(of: frame, matching: find.text('02')))
          .dx;
      final title1 = tester
          .getTopLeft(find.descendant(of: frame, matching: find.text('Acid')))
          .dx;
      final title2 = tester
          .getTopLeft(find.descendant(of: frame, matching: find.text('Ice')))
          .dx;
      expect((idx1 - idx2).abs(), lessThanOrEqualTo(0.5));
      expect((title1 - title2).abs(), lessThanOrEqualTo(0.5));
    },
  );

  testWidgets('single-node screen suppresses orphan bus spine', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CyberdeckTheme(
          data: CyberdeckThemeData.preset('acid', Brightness.dark),
          child: const CyberdeckScreen(
            body: CyberdeckCard(hero: true, child: Text('Solo card')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final soloScope = tester.widget<DeckScreenBusScope>(
      find.byType(DeckScreenBusScope),
    );
    expect(
      soloScope.registry.hasNodes,
      isFalse,
      reason: 'A single-node screen must not paint an orphan vertical bus line',
    );
  });
}
