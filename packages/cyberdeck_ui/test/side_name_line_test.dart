// A side column's name stands in a band as tall as an app bar's row, as far
// down, so it reads on one line with the title of the page beside it.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets("a side column's name reads on one line with the page's title "
        '(${direction.name})', (tester) async {
      tester.view
        ..physicalSize = const Size(1440, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CyberdeckApp(
          builder: (context, page) =>
              Directionality(textDirection: direction, child: page!),
          home: CyberdeckScaffold(
            header: const Text('Stint'),
            destinations: const [
              CyberdeckDestination(
                icon: Icon(LucideIcons.house),
                label: Text('Today'),
              ),
              CyberdeckDestination(
                icon: Icon(LucideIcons.clock),
                label: Text('Time'),
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CyberdeckAppBar(
                  title: const Text('Inbox'),
                  actions: [
                    CyberdeckIconButton(
                      icon: const Icon(LucideIcons.refreshCw),
                      semanticLabel: 'Refresh',
                      onPressed: () {},
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Cyberdeck sets both in capitals.
      final name = tester.getCenter(find.text('STINT'));
      final title = tester.getCenter(find.text('INBOX'));
      expect(
        direction == TextDirection.ltr
            ? name.dx < title.dx
            : name.dx > title.dx,
        isTrue,
      );
      expect(name.dy, moreOrLessEquals(title.dy, epsilon: 0.5));
    });
  }
}
