import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
// The rule is ui_core's own, with a seam for a test.
// ignore: implementation_imports
import 'package:ui_core/src/internal/web_semantics.dart';

// The state audit: over Ledger's slider the browser showed its arrow until
// the slider (or another part) had been focused once. On the web the engine
// lays a range input over a slider, and ui_core has the page show the part's
// cursor there once a part that shows focus through it is built. The slider
// is one from the moment it mounts.
void main() {
  testWidgets('a slider alone on a page asks for its cursor over the '
      "browser's range input as it mounts", (tester) async {
    var asked = 0;
    final add = RawWebSemantics.add;
    RawWebSemantics.onWeb = true;
    RawWebSemantics.add = () => asked++;
    RawWebSemantics.reset();
    addTearDown(() {
      RawWebSemantics.onWeb = false;
      RawWebSemantics.add = add;
      RawWebSemantics.reset();
    });
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        debugShowCheckedModeBanner: false,
        home: Center(
          child: SizedBox(
            width: 240,
            child: LedgerSlider(
              label: const Text('Share'),
              value: 0.4,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(asked, 1);
  });
}
