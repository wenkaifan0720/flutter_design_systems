// A dialog's Text title is set in capitals by default; capitals: false
// shows it as written, for a name such as a file's.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, {required bool capitals}) =>
    tester.pumpWidget(
      CyberdeckApp(
        home: CyberdeckDialog(
          title: const Text('step-free-route.jpg'),
          capitals: capitals,
          content: const Text('2.2 MB'),
        ),
      ),
    );

void main() {
  testWidgets('in capitals by default', (tester) async {
    await _pump(tester, capitals: true);
    expect(find.text('STEP-FREE-ROUTE.JPG'), findsOneWidget);
  });

  testWidgets('as written, heard as written', (tester) async {
    await _pump(tester, capitals: false);
    expect(find.text('step-free-route.jpg'), findsOneWidget);
    expect(find.text('STEP-FREE-ROUTE.JPG'), findsNothing);
    // The dialog is named by its title, and its heading says it.
    expect(find.bySemanticsLabel('step-free-route.jpg'), findsWidgets);
  });
}
