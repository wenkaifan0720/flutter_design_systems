// Rows with room. A focused row's end lines stand
// clear of its monogram and of its words at 1x; the Reading group's titles
// share one weight; a row that is a button says its title once.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';
import 'palettes.dart';

Widget _folio({
  FolioPlace place = FolioPlace.library,
  FolioScene? scene,
  Brightness b = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  String palette = 'noire',
}) => FolioApp(
  initialPlace: place,
  initialScene: scene,
  initialAppearance: b == Brightness.dark
      ? FolioAppearance.dark
      : FolioAppearance.light,
  initialDirection: direction,
  initialPalette: palette,
);

void main() {
  setUpAll(loadLacquerFonts);
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  for (final direction in TextDirection.values) {
    for (final b in Brightness.values) {
      testWidgets(
        'a focused row\'s end lines stand clear, ${direction.name} by ${b.name}',
        (tester) async {
          window(tester, 390, 200);
          final theme = lacquerPreset('noire', b);
          await tester.pumpWidget(
            host(
              theme,
              Center(
                child: LacquerListTile(
                  leading: const LacquerMonogram(Text('G')),
                  title: const Text('The Great Gatsby'),
                  value: const Text('Reading'),
                  onTap: () {},
                ),
              ),
              direction: direction,
            ),
          );
          await settle(tester);
          final rest = await shoot(tester);
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          await tab(tester);
          await settle(tester);
          final focused = await shoot(tester);
          final row = rectOf(tester, find.byType(LacquerListTile));
          final mono = rectOf(tester, find.byType(LacquerMonogram));
          final value = rectOf(tester, find.text('Reading'));
          final moved = changed(rest, focused, row);
          expect(moved, isNotEmpty, reason: 'focus shows');
          final ltr = direction == TextDirection.ltr;
          // Lines at the start, before the monogram; at the end, after the value.
          final atStart = moved
              .where((m) => ltr ? m.$1 < mono.left : m.$1 >= mono.right)
              .toList();
          final atEnd = moved
              .where((m) => ltr ? m.$1 >= value.right : m.$1 < value.left)
              .toList();
          expect(atStart.length, greaterThan(6), reason: 'a line at the start');
          expect(atEnd.length, greaterThan(6), reason: 'a line at the end');
          final startGap = ltr
              ? mono.left -
                    atStart.map((m) => m.$1 + 1).reduce((a, z) => a > z ? a : z)
              : atStart.map((m) => m.$1).reduce((a, z) => a < z ? a : z) -
                    mono.right;
          final endGap = ltr
              ? atEnd.map((m) => m.$1).reduce((a, z) => a < z ? a : z) -
                    value.right
              : value.left -
                    atEnd.map((m) => m.$1 + 1).reduce((a, z) => a > z ? a : z);
          expect(
            startGap,
            greaterThanOrEqualTo(3),
            reason: 'the start line clears the monogram\'s frame',
          );
          expect(
            endGap,
            greaterThanOrEqualTo(3),
            reason: 'the end line clears the words',
          );
        },
      );
    }
  }

  testWidgets('the Reading group\'s titles share one weight', (tester) async {
    window(tester, 390);
    await tester.pumpWidget(_folio(place: FolioPlace.settings));
    await settle(tester);
    FontWeight? weight(String words) {
      final p = paragraphOf(tester, find.text(words));
      return p.text.style?.fontWeight;
    }

    final weights = {
      for (final w in [
        'Evening reminder',
        'Progress on the shelves',
        'Count audiobooks as read',
      ])
        w: weight(w),
    };
    expect(weights.values.toSet().length, 1, reason: '$weights');
  });

  testWidgets('a row that is a button says its title once, then its tags', (
    tester,
  ) async {
    window(tester, 390, 200);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        lacquerPreset('noire', Brightness.dark),
        Center(
          child: LacquerListTile(
            leading: const LacquerMonogram(Text('G')),
            title: const Text('The Great Gatsby'),
            subtitle: const Text('F. Scott Fitzgerald'),
            below: const LacquerTag(Text('Novel')),
            trailing: const Icon(LucideIcons.chevronRight),
            onTap: () {},
          ),
        ),
      ),
    );
    await settle(tester);
    final label = tester
        .getSemantics(find.byType(LacquerListTile))
        .getSemanticsData()
        .label;
    expect(
      'The Great Gatsby'.allMatches(label).length,
      1,
      reason: 'the title once in "$label"',
    );
    expect(
      'F. Scott Fitzgerald'.allMatches(label).length,
      1,
      reason: 'the author once in "$label"',
    );
    expect(label, contains('Novel'), reason: 'and its tag');
    semantics.dispose();
  });
}
