// Every page of Neumorphism's is a new screen to a screen reader: its route
// scopes its semantics (Semantics(scopesRoute: true)), as a MaterialPageRoute,
// a CupertinoPageRoute and ui_core's RawPageRoute do, so TalkBack and
// VoiceOver hear a push or a pop as a move to another screen.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

bool _inRouteScope(SemanticsNode? node) {
  for (var n = node; n != null; n = n.parent) {
    if (n.getSemanticsData().flagsCollection.scopesRoute) return true;
  }
  return false;
}

Widget _app(Widget navigator) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, _) => NeumorphicHost(child: navigator),
);

void main() {
  testWidgets("NeumorphicPage's route is a new screen to a screen reader", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Navigator(
          pages: const [NeumorphicPage<void>(child: Text('Orders'))],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inRouteScope(tester.getSemantics(find.text('Orders'))), isTrue);
    semantics.dispose();
  });

  testWidgets(
    "a full-screen NeumorphicSheetPage's route is a new screen to a screen reader",
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Navigator(
            pages: const [
              NeumorphicSheetPage<void>(
                fullScreen: true,
                child: Text('Orders'),
              ),
            ],
            onDidRemovePage: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_inRouteScope(tester.getSemantics(find.text('Orders'))), isTrue);
      semantics.dispose();
    },
  );

  testWidgets("NeumorphicPageRoute is a new screen to a screen reader", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Navigator(
          onGenerateRoute: (settings) => NeumorphicPageRoute<void>(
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
