// A page Frosted's routes raise is a route scope for screen readers, as a
// MaterialPageRoute's is: the page's nodes stand under a node that scopes the
// route. 4.x had it from Material's route mixin; 5.0's routes give it
// themselves.
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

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
  testWidgets('a FrostedPageRoute scopes its route', (tester) async {
    final handle = tester.ensureSemantics();
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      FrostedApp(navigatorKey: navigator, home: const Text('Home')),
    );
    expect(_scoped(tester, 'Home'), isTrue);
    navigator.currentState!
        .push(FrostedPageRoute<void>(builder: (_) => const Text('Pushed')))
        .ignore();
    await tester.pumpAndSettle();
    expect(_scoped(tester, 'Pushed'), isTrue);
    handle.dispose();
  });

  testWidgets("a FrostedPage's route scopes it", (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      FrostedApp(
        home: Navigator(
          pages: const [FrostedPage(child: Text('Paged'))],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    expect(_scoped(tester, 'Paged'), isTrue);
    handle.dispose();
  });
}
