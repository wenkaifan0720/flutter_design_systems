// Every page of Terminal's is a new screen to a screen reader: its route
// scopes its semantics (Semantics(scopesRoute: true)), as a MaterialPageRoute,
// a CupertinoPageRoute and ui_core's RawPageRoute do, so TalkBack and
// VoiceOver hear a push or a pop as a move to another screen.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

bool _inRouteScope(SemanticsNode? node) {
  for (var n = node; n != null; n = n.parent) {
    if (n.getSemanticsData().flagsCollection.scopesRoute) return true;
  }
  return false;
}

Widget _app(Widget navigator) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, _) => TermHost(child: navigator),
);

void main() {
  testWidgets("TermPageRoute is a new screen to a screen reader", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (settings) => TermPageRoute<void>(
            settings: settings,
            builder: (_) => const Text('Orders'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inRouteScope(tester.getSemantics(find.text('Orders'))), isTrue);
    semantics.dispose();
  });
}
