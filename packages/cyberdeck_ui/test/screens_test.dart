// Shelf's everyday screens at a phone's, a tablet's and a desktop's width,
// by day and by night: each lays out with nothing overflowing and nothing
// thrown. And to a screen reader: every node is named once, and on a desk
// the side column's places are there beside whatever the body holds. At
// 200% text, nothing overflows and no words are cut short.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/everyday_screens.dart';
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

/// Every run of words laid out shorter than its lines need.
List<String> _cut(WidgetTester tester) => [
  for (final p in tester.allRenderObjects.whereType<RenderParagraph>())
    if (p.attached && p.hasSize && p.firstChild == null)
      if (p.getDryLayout(BoxConstraints(maxWidth: p.size.width))
          case final natural when p.size.height + 0.5 < natural.height)
        '"${p.text.toPlainText()}": ${p.size.height} of ${natural.height}',
];

void main() {
  setUpAll(_loadFonts);
  for (final screen in everydayScreens) {
    for (final width in const [390.0, 1440.0]) {
      testWidgets('${screen.id} at ${width.toInt()} with 200% text', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(
          screen.app(Brightness.light, TextDirection.ltr),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_cut(tester), isEmpty);
      });
    }
  }
  for (final screen in everydayScreens) {
    for (final width in const [390.0, 768.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        testWidgets('${screen.id} at ${width.toInt()} by ${brightness.name}', (
          tester,
        ) async {
          tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(screen.app(brightness, TextDirection.ltr));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
  for (final screen in everydayScreens) {
    for (final width in const [390.0, 1440.0]) {
      testWidgets('${screen.id} at ${width.toInt()} names each control once', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(
          screen.app(Brightness.light, TextDirection.ltr),
        );
        await tester.pumpAndSettle();
        final twice = <String>[];
        final buttons = <String>{};
        void visit(SemanticsNode node) {
          final data = node.getSemanticsData();
          final lines = data.label
              .split('\n')
              .map((l) => l.trim().toLowerCase())
              .where((l) => l.isNotEmpty)
              .toList();
          if (lines.toSet().length < lines.length) twice.add(data.label);
          if (data.flagsCollection.isButton || data.role == SemanticsRole.tab) {
            buttons.add(data.label.split('\n').first);
          }
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(
          tester
              .binding
              .renderViews
              .first
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        expect(twice, isEmpty, reason: 'a name, then the same words again');
        // Under a sheet or a dialog the page, its places with it, is rightly
        // hidden from a screen reader.
        if (width >= 1024 && !const {'delete', 'sort'}.contains(screen.id)) {
          expect(
            buttons,
            containsAll(const ['Deck', 'Books', 'Add', 'Settings']),
            reason: "the side column's places, beside the body's navigator",
          );
        }
        semantics.dispose();
      });
    }
  }

  testWidgets('Books at 390 fits the longest title on one line at 100% text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final books = everydayScreens.firstWhere((s) => s.id == 'books');
    await tester.pumpWidget(books.app(Brightness.dark, TextDirection.ltr));
    await tester.pumpAndSettle();
    final titleFinder = find.text('The Left Hand of Darkness');
    expect(titleFinder, findsOneWidget);
    final rp = tester.renderObject<RenderParagraph>(titleFinder);
    final lines = rp.text.toPlainText().isEmpty
        ? 0
        : rp
              .getBoxesForSelection(
                TextSelection(
                  baseOffset: 0,
                  extentOffset: rp.text.toPlainText().length,
                ),
              )
              .map((b) => b.top.round())
              .toSet()
              .length;
    expect(
      lines,
      1,
      reason: '"The Left Hand of Darkness" must stay single-line at 390 100%',
    );
    // Not to the hair: glyph advances differ by a few hundredths of a pixel
    // between platforms' font scalers (Linux lays this title out 0.02 px
    // wider than macOS), so the title keeps a grid step to spare.
    final spare =
        rp.constraints.maxWidth - rp.getMaxIntrinsicWidth(double.infinity);
    expect(
      spare,
      greaterThanOrEqualTo(CyberdeckSpacing.grid),
      reason: 'the longest title keeps a 4 px grid step to spare at 390 100%',
    );
  });

  testWidgets(
    'Selected palette row keylines all three swatches in night and day',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final settings = everydayScreens.firstWhere((s) => s.id == 'settings');
      for (final brightness in Brightness.values) {
        await tester.pumpWidget(settings.app(brightness, TextDirection.ltr));
        await tester.pumpAndSettle();
        final acidTile = find.ancestor(
          of: find.text('Acid'),
          matching: find.byType(CyberdeckListTile),
        );
        final expectedKeyline = cyberdeckPaletteColors(
          'acid',
          brightness,
        ).onFill;
        final keylinedSwatches = tester
            .widgetList<Container>(
              find.descendant(of: acidTile, matching: find.byType(Container)),
            )
            .where((c) {
              final d = c.decoration;
              if (d is! BoxDecoration) return false;
              final b = d.border;
              return b is Border && b.top.color == expectedKeyline;
            })
            .toList();
        expect(keylinedSwatches.length, 3);
      }
    },
  );

  testWidgets(
    'Cached HUD ground grid records once and repaints zero times on scroll',
    (tester) async {
      addTearDown(tester.view.reset);
      for (final size in const [Size(390, 844), Size(1440, 900)]) {
        CyberdeckCachedHudGrid.resetPaintMetrics();
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        final settings = everydayScreens.firstWhere((s) => s.id == 'settings');
        await tester.pumpWidget(
          settings.app(Brightness.dark, TextDirection.ltr),
        );
        await tester.pumpAndSettle();
        expect(CyberdeckCachedHudGrid.recordCount, 1);
        final paintsBeforeScroll = CyberdeckCachedHudGrid.paintCount;
        // The page's, not that of the places beside it.
        final scroller = find
            .descendant(
              of: find
                  .ancestor(
                    of: find.byType(CyberdeckCachedHudGrid),
                    matching: find.byType(Stack),
                  )
                  .first,
              matching: find.byType(SingleChildScrollView),
            )
            .first;
        await tester.drag(scroller, const Offset(0, -280));
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pumpAndSettle();
        expect(
          CyberdeckCachedHudGrid.recordCount,
          1,
          reason: 'HUD grid Picture must not re-record during scroll ($size)',
        );
        expect(
          CyberdeckCachedHudGrid.paintCount,
          paintsBeforeScroll,
          reason:
              'RepaintBoundary must prevent grid repaint during scroll ($size)',
        );
      }
    },
  );
}
