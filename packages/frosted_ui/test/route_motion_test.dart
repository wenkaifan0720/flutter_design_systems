// Frosted's routes move a page out under the next as Material's rule does, with
// Frosted's routes where Material's named its own: out under a Frosted push or
// under a route that hands its motion down (a MaterialPageRoute does), not
// under a full-screen dialog. A Material page under a Frosted push stays still:
// 4.x's routes were Material routes, so it moved; the CHANGELOG says so.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;

void main() {
  testWidgets('a Frosted page moves out under a Frosted push and a Material '
      'one; a Material page under a Frosted push stays still', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      FrostedApp(navigatorKey: navigator, home: const Text('Home')),
    );
    final first = FrostedPageRoute<void>(builder: (_) => const Text('First'));
    navigator.currentState!.push(first).ignore();
    await tester.pumpAndSettle();
    final material = MaterialPageRoute<void>(
      builder: (_) => const Text('Material'),
    );
    navigator.currentState!.push(material).ignore();
    await tester.pumpAndSettle();
    final last = FrostedPageRoute<void>(builder: (_) => const Text('Last'));
    navigator.currentState!.push(last).ignore();
    await tester.pumpAndSettle();

    expect(first.canTransitionTo(last), isTrue);
    expect(material.delegatedTransition, isNotNull);
    expect(first.canTransitionTo(material), isTrue);
    expect(last.delegatedTransition, isNull);
    expect(material.canTransitionTo(last), isFalse);
  });

  testWidgets('a Frosted page stays under a full-screen dialog', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      FrostedApp(navigatorKey: navigator, home: const Text('Home')),
    );
    final page = FrostedPageRoute<void>(builder: (_) => const Text('Page'));
    navigator.currentState!.push(page).ignore();
    await tester.pumpAndSettle();
    final dialog = FrostedPageRoute<void>(
      builder: (_) => const Text('Dialog'),
      fullscreenDialog: true,
    );
    navigator.currentState!.push(dialog).ignore();
    await tester.pumpAndSettle();
    expect(page.canTransitionTo(dialog), isFalse);
  });
}
