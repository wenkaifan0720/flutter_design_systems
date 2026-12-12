// A tab bar takes another number of tabs, in either direction.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(cyberdeckLoadFonts);

  testWidgets('tabs come and go', (tester) async {
    for (final names in const [
      ['One', 'Two'],
      ['One', 'Two', 'Three'],
      ['One'],
    ]) {
      await tester.pumpWidget(
        CyberdeckApp(
          home: Center(
            child: CyberdeckTabBar(
              tabs: [for (final name in names) Text(name)],
              selectedIndex: names.length - 1,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      // Cyberdeck sets its tabs in capitals.
      expect(find.text(names.last.toUpperCase()), findsOneWidget);
    }
  });
}
