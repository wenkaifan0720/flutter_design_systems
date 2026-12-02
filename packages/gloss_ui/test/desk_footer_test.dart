// On a desk a page's footer keys end where its column of fields does, not in
// the window's far corner: at 1440, beside the app shell's sidebar, the Save
// key's end lines up with the fields' end, both ways round.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('at 1440, ${direction.name}: the footer key ends with the '
        'column', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const field = ValueKey('field');
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => Directionality(
            textDirection: direction,
            child: GlossHost(child: child!),
          ),
          home: GlossAppShell(
            header: const GlossBrand('Shelf'),
            destinations: const [
              GlossDestination(
                label: Text('Books'),
                icon: Icon(LucideIcons.book),
              ),
              GlossDestination(
                label: Text('Settings'),
                icon: Icon(LucideIcons.settings),
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            branches: [
              (context) => GlossScreen(
                topBar: const GlossTopBar(title: Text('New book')),
                body: GlossTextFormField(key: field, labelText: 'Title'),
                footer: GlossButton.filled(
                  child: const Text('Save'),
                  onPressed: () {},
                ),
              ),
              (context) => const SizedBox(),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final column = tester.getRect(find.byKey(field));
      final save = tester.getRect(
        find
            .ancestor(of: find.text('Save'), matching: find.byType(GlossButton))
            .first,
      );
      final rtl = direction == TextDirection.rtl;
      expect(
        rtl ? save.left : save.right,
        moreOrLessEquals(rtl ? column.left : column.right, epsilon: 1),
        reason: 'save $save, column $column',
      );
      expect(save.width, lessThan(column.width / 2), reason: 'not stretched');
    });
  }
}
