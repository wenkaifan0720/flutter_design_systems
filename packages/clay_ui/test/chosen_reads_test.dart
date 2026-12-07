// What Clay draws on a chosen part, in Clay's palette and a brand's, by day
// and by night: a chosen row's second words and value wear the chosen
// secondary ink (ClayColors.chosenInkSecondary: by night Clay's palette
// gives a lighter lilac for the warm plate), and the chosen place's glyph in
// a sidebar the accent's ink.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _briefs = {
  'navy': Color(0xFF1F3A68),
  'green': Color(0xFF2E7D32),
  'gold': Color(0xFFC9A227),
  'purple': Color(0xFF6D28D9),
  'blush': Color(0xFFF4A7B9),
};

Map<String, ClayThemeData> _themes(Brightness b) => {
  'clay': ClayThemeData.clay(b),
  for (final MapEntry(key: name, value: accent) in _briefs.entries)
    name: ClayThemeData.from(accent: accent, brightness: b),
};

Future<void> _show(
  WidgetTester tester,
  ClayThemeData theme,
  Widget part,
) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => ClayTheme(data: theme, child: app!),
      home: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: 400, height: 600, child: part),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Color _textColour(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

void main() {
  setUpAll(clayLoadFonts);

  for (final b in Brightness.values) {
    for (final MapEntry(key: name, value: theme) in _themes(b).entries) {
      testWidgets('${b.name}, $name: a chosen row\'s second words and value '
          'wear the chosen secondary ink', (tester) async {
        await _show(
          tester,
          theme,
          ClayListTile(
            title: const Text('Proof the studio map'),
            subtitle: const Text('Open studio · Nov 20'),
            trailingText: '3 days',
            selected: true,
            onTap: () {},
          ),
        );
        for (final words in ['Open studio · Nov 20', '3 days']) {
          expect(
            _textColour(tester, words),
            theme.colors.chosenTextSecondary,
            reason: words,
          );
        }
      });

      testWidgets("${b.name}, $name: the chosen place's glyph is in the "
          "accent's ink", (tester) async {
        await _show(
          tester,
          theme,
          ClaySidebar(
            destinations: const [
              ClayDestination(
                icon: Icon(LucideIcons.sun),
                label: Text('Today'),
              ),
              ClayDestination(
                icon: Icon(LucideIcons.listChecks),
                label: Text('Habits'),
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        );
        final glyph = IconTheme.of(
          tester.element(find.byIcon(LucideIcons.sun)),
        );
        expect(glyph.color, theme.colors.accentText);
      });
    }
  }

  test(
    "by night Clay's chosen secondary ink is lighter than its secondary",
    () {
      const c = ClayColors.dark();
      expect(
        c.chosenTextSecondary.computeLuminance(),
        greaterThan(c.textSecondary.computeLuminance()),
      );
    },
  );

  testWidgets("a row that is not chosen keeps Clay's secondary ink", (
    tester,
  ) async {
    final theme = ClayThemeData.clay(Brightness.dark);
    await _show(
      tester,
      theme,
      const ClayListTile(
        title: Text('Proof the studio map'),
        subtitle: Text('Open studio'),
      ),
    );
    expect(_textColour(tester, 'Open studio'), theme.colors.textSecondary);
  });
}
