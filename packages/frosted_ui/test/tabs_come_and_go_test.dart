// A tab bar takes another number of tabs, in either direction.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(frostedLoadFonts);

  testWidgets('tabs come and go', (tester) async {
    for (final names in const [
      ['One', 'Two'],
      ['One', 'Two', 'Three'],
      ['One'],
    ]) {
      await tester.pumpWidget(
        FrostedApp(
          home: Center(
            child: FrostedTabBar(
              tabs: [for (final name in names) Text(name)],
              selectedIndex: names.length - 1,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(names.last), findsOneWidget);
    }
  });
}
