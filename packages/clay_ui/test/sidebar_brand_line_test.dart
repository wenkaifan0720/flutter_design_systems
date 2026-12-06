// A sidebar's brand stands on the top bar's line, level with the page's
// title, at every density. The sidebar sets its first place on that line, and
// it had set a brand at the top of where that place would stand, so a roomier
// density, with its taller places, lifted the brand: at standard density it
// stood 4 px above where it stood at compact, and off the title's line.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(ClayDensity density) => MaterialApp(
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  builder: (context, child) => ClayHost(density: density, child: child!),
  home: ClayScaffold.branches(
    destinations: const [
      ClayDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')),
      ClayDestination(
        icon: Icon(LucideIcons.settings),
        label: Text('Settings'),
      ),
    ],
    selectedIndex: 1,
    onDestinationSelected: (_) {},
    brand: const Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        ClayIconTile(child: Icon(LucideIcons.bookOpen)),
        Text('Shelf'),
      ],
    ),
    branches: [
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Books')),
        body: Text('Your reading list'),
      ),
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Settings')),
        body: Text('Appearance'),
      ),
    ],
  ),
);

void main() {
  for (final (name, density) in [
    ('compact', ClayDensity.compact),
    ('standard', ClayDensity.standard),
    ('comfortable', ClayDensity.comfortable),
  ]) {
    testWidgets(
      "$name density: a sidebar's brand stands on the top bar's line",
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_app(density));
        await tester.pumpAndSettle();
        final mark = tester.getRect(find.byType(ClayIconTile)).center.dy;
        final title = tester.getRect(find.text('Settings').last).center.dy;
        expect(mark, moreOrLessEquals(ClayTopBar.height / 2, epsilon: 0.5));
        expect((mark - title).abs(), lessThanOrEqualTo(1.5));
      },
    );
  }
}
