// Ledger made another brand's with the public API alone: a plum accent on a
// cool grey paper, the sans for heads as for words, dash leaders, a single
// rule over a total, quadrille paper, a box stamp set square, straight tear
// lines, soft 8 corners where Ledger is round, acts 44 tall with a plum rule
// round the ringed ones, choices 22 across. Its everyday pages build with
// nothing thrown, and match their goldens (goldens/rebrand), the rebrand
// sheet.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

import '../example/lib/kit_gallery/quill/quill.dart';

final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : ledgerFontFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const _plum = Color(0xFF6B2D5C);
const _nightPlum = Color(0xFFD7A3C8);

/// Fernhill: the brand.
LedgerThemeData fernhill(Brightness brightness) {
  final base = LedgerThemeData.from(
    paper: const Color(0xFFF2F2F6),
    ink: const Color(0xFF221F2A),
    accent: _plum,
    nightPaper: const Color(0xFF1B1A21),
    nightInk: const Color(0xFFECE8F2),
    nightAccent: _nightPlum,
    brightness: brightness,
    typeface: const LedgerTypeface(serif: LedgerTypeface.interTight),
    shapeScheme: const RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 4,
        small: 6,
        medium: 8,
        large: 12,
        extraLarge: 16,
        fullMaxRadius: 8,
      ),
    ),
    marks: const LedgerMarks(
      leader: LedgerLeader.dashes,
      rules: LedgerRules(totals: LedgerTotalRule.single),
      paper: LedgerPaper(grain: LedgerPaperGrain.quadrille),
      stamp: LedgerStamp(shape: LedgerStampShape.box, tilt: 0),
      slipEdge: LedgerSlipEdge.straight,
    ),
  );
  const choice = LedgerStyle(
    fixedSize: WidgetStatePropertyAll(Size.square(22)),
    iconSize: WidgetStatePropertyAll(15),
  );
  return base.copyWith(
    components: base.components.copyWith(
      button: LedgerStyle(
        fixedSize: const WidgetStatePropertyAll(Size.fromHeight(44)),
        side: WidgetStatePropertyAll(
          BorderSide(color: base.accent, width: 1.5),
        ),
      ),
      checkbox: choice,
      radio: choice,
    ),
  );
}

const _pages = QuillPage.values;

void main() {
  setUpAll(_loadFonts);

  test('the brand keeps what it was given', () {
    for (final b in Brightness.values) {
      final theme = fernhill(b);
      expect(theme.accent, b == Brightness.dark ? _nightPlum : _plum);
      expect(theme.typeface.serif, LedgerTypeface.interTight);
      expect(theme.marks.leader, LedgerLeader.dashes);
      expect(theme.marks.stamp.shape, LedgerStampShape.box);
      expect(theme.shapeScheme.corners.fullMaxRadius, 8);
      expect(theme.copyWith(), theme);
    }
  });

  for (final page in _pages) {
    for (final width in const [390.0, 1440.0]) {
      for (final brightness in Brightness.values) {
        final name = '${page.name}_${width.toInt()}_${brightness.name}';
        Future<void> pump(WidgetTester t) async {
          t.view.physicalSize = Size(width, width < 600 ? 844 : 900) * 2;
          t.view.devicePixelRatio = 2;
          addTearDown(t.view.reset);
          await t.pumpWidget(
            QuillApp(
              initialPage: page,
              initialAppearance: brightness == Brightness.dark
                  ? QuillAppearance.dark
                  : QuillAppearance.light,
              theme: fernhill,
            ),
          );
          await t.pump();
          await t.pump(const Duration(seconds: 1));
        }

        testWidgets('${page.name} at ${width.toInt()} by ${brightness.name} '
            'builds', (t) async {
          await pump(t);
          expect(t.takeException(), isNull);
        });

        testWidgets(
          '${page.name} at ${width.toInt()} by ${brightness.name} matches its '
          'golden',
          (t) async {
            await pump(t);
            await expectLater(
              find.byType(QuillApp),
              matchesGoldenFile('goldens/rebrand/$name.png'),
            );
          },
          skip: !_recorded,
          tags: 'goldens',
        );
      }
    }
  }
}
