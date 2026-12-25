// A label with no room for its words ends in an ellipsis and keeps the feet of
// its letters: a button and the tab bar. Each is drawn by a
// RawCapCenter or a RawWholeLetters, whose own tests compare the pixels.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RenderCapCenter, RenderWholeLetters;

const _long = 'Paying every gypsy juggler by the end of July';

final _parts = <Widget>[
  LedgerButton(const Text(_long), onPressed: () {}),
  LedgerNavBar(
    items: const [
      LedgerNavItem(SizedBox.square(dimension: 20), '$_long, $_long, $_long'),
      LedgerNavItem(SizedBox.square(dimension: 20), '$_long, $_long, $_long'),
    ],
    selectedIndex: 0,
    onDestinationSelected: (_) {},
  ),
];

/// What draws [words]: the object above them, past what only describes them.
RenderObject? _drawer(RenderParagraph words) {
  var above = words.parent;
  while (above is RenderSemanticsAnnotations ||
      above is RenderExcludeSemantics) {
    above = above!.parent;
  }
  return above;
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('a cut label is drawn whole, text at $scale', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 1200);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(ledgerLoadFonts);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 220,
              child: Column(mainAxisSize: MainAxisSize.min, children: _parts),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));

      final cut = tester
          .renderObjectList<RenderParagraph>(find.byType(RichText))
          .where((words) => words.didExceedMaxLines)
          .toList();
      expect(cut, hasLength(greaterThanOrEqualTo(_parts.length)));
      for (final words in cut) {
        expect(
          _drawer(words),
          anyOf(isA<RenderCapCenter>(), isA<RenderWholeLetters>()),
          reason: words.text.toPlainText(),
        );
      }
    });
  }
}
