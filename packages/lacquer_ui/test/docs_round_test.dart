// The docs round's findings in lacquer_ui 0.1.0, one test to each: a key's
// tooltip over the menu or popover it opened, the command palette's lit and
// hovered rows read alike, and a skeleton louder than the rows it stands
// for.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'law_support.dart';
import 'palettes.dart';
import 'support/host.dart';

const _tip = 'More actions';

Widget _keyWithTip(VoidCallback toggle) => LacquerTooltip(
  message: _tip,
  child: LacquerIconButton(
    icon: const Icon(LucideIcons.ellipsis),
    semanticLabel: 'More',
    onPressed: toggle,
  ),
);

/// The polish under [label]'s row.
Color _wash(WidgetTester tester, String label) =>
    (tester
                .widget<DecoratedBox>(
                  find
                      .descendant(
                        of: find.ancestor(
                          of: find.text(label),
                          matching: find.byType(LacquerMenuRow),
                        ),
                        matching: find.byType(DecoratedBox),
                      )
                      .first,
                )
                .decoration
            as BoxDecoration)
        .color ??
    const Color(0x00000000);

void main() {
  setUpAll(loadLacquerFonts);

  for (final surface in ['menu', 'popover']) {
    testWidgets('a key\'s tooltip never stands over the $surface it opened', (
      tester,
    ) async {
      await pumpLacquer(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: surface == 'menu'
              ? LacquerMenu(
                  items: [
                    LacquerMenuItem(
                      label: const Text('Rename'),
                      onPressed: () {},
                    ),
                    LacquerMenuItem(
                      label: const Text('Delete'),
                      onPressed: () {},
                      isDestructiveAction: true,
                    ),
                  ],
                  builder: (context, toggle, open) => _keyWithTip(toggle),
                )
              : LacquerPopover(
                  builder: (context, toggle, open) => _keyWithTip(toggle),
                  content: (context, close) => const Text('Delete'),
                ),
        ),
        width: 1440,
        height: 900,
      );
      final key = tester.getCenter(find.byType(LacquerIconButton));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(key);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text(_tip), findsOneWidget, reason: 'a resting pointer');
      await mouse.down(key);
      await tester.pump();
      await tester.pump();
      expect(find.text(_tip), findsNothing, reason: 'a press hides it');
      await mouse.up();
      await tester.pumpAndSettle();
      expect(
        find.text('Delete'),
        findsOneWidget,
        reason: 'the $surface is open',
      );
      // The pointer rests on the key, then leaves it and comes back.
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(_tip), findsNothing);
      await mouse.moveTo(key + const Offset(0, 300));
      await tester.pumpAndSettle();
      await mouse.moveTo(key);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(
        find.text(_tip),
        findsNothing,
        reason: 'the open $surface keeps it hidden',
      );
      // Closed, the tip answers a resting pointer again.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      await mouse.moveTo(key + const Offset(0, 300));
      await tester.pumpAndSettle();
      await mouse.moveTo(key);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text(_tip), findsOneWidget, reason: 'closed, it comes back');
    });

    testWidgets('Escape at once closes the $surface a key just opened', (
      tester,
    ) async {
      await pumpLacquer(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: surface == 'menu'
              ? LacquerMenu(
                  items: [
                    LacquerMenuItem(
                      label: const Text('Delete'),
                      onPressed: () {},
                    ),
                  ],
                  builder: (context, toggle, open) => _keyWithTip(toggle),
                )
              : LacquerPopover(
                  builder: (context, toggle, open) => _keyWithTip(toggle),
                  content: (context, close) => const Text('Delete'),
                ),
        ),
        width: 1440,
        height: 900,
      );
      // The key reached from the keyboard: its tip shows.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(find.text(_tip), findsOneWidget);
      // Enter opens the surface, and Escape follows before the tip has had
      // time to fade.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Delete'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
    });
  }

  testWidgets('the palette lights one row, the keys\'; the pointer\'s row '
      'takes the polish alone', (tester) async {
    await pumpLacquer(
      tester,
      SizedBox(
        height: 420,
        child: LacquerCommandPalette(
          autofocus: true,
          commands: [
            LacquerCommand(label: const Text('New book'), onPressed: () {}),
            LacquerCommand(label: const Text('Open shelf'), onPressed: () {}),
            LacquerCommand(label: const Text('Settings'), onPressed: () {}),
          ],
        ),
      ),
      width: 1440,
      height: 900,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    List<String> lit() => [
      for (final row in tester.widgetList<LacquerMenuRow>(
        find.byType(LacquerMenuRow),
      ))
        if (row.highlighted) (row.label as Text).data!,
    ];
    // The pointer comes to rest on Settings, which takes the highlight; then
    // the keys move it up while the pointer stays where it is.
    await mouse.moveTo(tester.getCenter(find.text('Settings')));
    await tester.pumpAndSettle();
    expect(lit(), ['Settings'], reason: 'the highlight follows the pointer');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(lit(), ['Open shelf'], reason: 'one lit row, the keys\'');
    expect(
      _wash(tester, 'Settings').a,
      greaterThan(0),
      reason: 'the pointer\'s row answers it with the polish',
    );
    expect(
      _wash(tester, 'New book').a,
      0,
      reason: 'a row neither lit nor hovered',
    );
    // The keys walk back onto the pointer's row: still one lit row.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(lit(), ['Settings']);
  });

  for (final (name, brightness) in everyLacquer) {
    testWidgets('a skeleton is never louder than a row\'s hairline: $name by '
        '${brightness.name}', (tester) async {
      final theme = lacquerPreset(name, brightness);
      final c = theme.colors;
      window(tester, 390);
      await tester.pumpWidget(
        host(
          theme,
          const Center(child: SizedBox(width: 200, child: LacquerSkeleton())),
        ),
      );
      final grounds = {
        'ground': c.background,
        'surface': c.surface,
        'raised': c.raised,
      };
      final loudest = {for (final k in grounds.keys) k: 0.0};
      final quietest = {for (final k in grounds.keys) k: double.infinity};
      // A whole breath, in and out.
      for (var i = 0; i <= 28; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        final tone =
            (tester
                        .widget<DecoratedBox>(
                          find
                              .descendant(
                                of: find.byType(LacquerSkeleton),
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as ShapeDecoration)
                .color!;
        for (final MapEntry(key: k, value: g) in grounds.entries) {
          final r = contrast(Color.alphaBlend(tone, g), g);
          if (r > loudest[k]!) loudest[k] = r;
          if (r < quietest[k]!) quietest[k] = r;
        }
      }
      for (final MapEntry(key: k, value: g) in grounds.entries) {
        final hairline = contrast(Color.alphaBlend(c.line, g), g);
        expect(
          loudest[k],
          lessThanOrEqualTo(hairline + 0.01),
          reason: 'on the $k, at its loudest, against the hairline $hairline',
        );
        expect(
          loudest[k]! - quietest[k]!,
          greaterThan(0.02),
          reason: 'it breathes on the $k',
        );
      }
      expect(
        quietest['ground'],
        greaterThan(1.05),
        reason: 'at its quietest it is still seen on the ground',
      );
    });
  }
}
