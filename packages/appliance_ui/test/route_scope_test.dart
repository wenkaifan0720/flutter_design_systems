// A page Appliance's route raises is a route scope for screen readers, as a
// MaterialPageRoute's is: the page's nodes stand under a node that scopes the
// route.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';

bool _scoped(WidgetTester tester, String text) {
  for (
    SemanticsNode? node = tester.getSemantics(find.text(text));
    node != null;
    node = node.parent
  ) {
    if (node.getSemanticsData().flagsCollection.scopesRoute) {
      return true;
    }
  }
  return false;
}

void main() {
  testWidgets('a AppliancePageRoute scopes its route', (tester) async {
    final handle = tester.ensureSemantics();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      ApplianceApp(navigatorKey: navigator, home: const Text('Home')),
    );
    expect(_scoped(tester, 'Home'), isTrue);
    navigator.currentState!
        .push(AppliancePageRoute<void>(builder: (_) => const Text('Pushed')))
        .ignore();
    await tester.pumpAndSettle();
    expect(_scoped(tester, 'Pushed'), isTrue);
    handle.dispose();
  });
}
