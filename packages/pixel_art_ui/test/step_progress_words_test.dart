import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

const _steps = ['Planning', 'Fieldwork', 'Review', 'Delivered'];

// Whether each step's name stands whole: no line of it is narrower than its
// widest word.
void _wordsWhole(WidgetTester tester) {
  for (final name in _steps) {
    final words = tester.renderObject<RenderParagraph>(find.text(name));
    expect(
      words.size.width + 0.5,
      greaterThanOrEqualTo(words.getMinIntrinsicWidth(double.infinity)),
      reason: '"$name" breaks inside the word',
    );
  }
}

Future<void> _show(WidgetTester tester, double width, double scale) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    host(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: width,
              child: const PixelStepProgress(steps: _steps, currentStep: 1),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(pixelLoadFonts);

  // A phone's page: an even share of 358 can't hold "Fieldwork" at the one
  // size Pixel's names take there; each step takes its name's width.
  testWidgets('a step name never breaks inside a word on a phone', (
    tester,
  ) async {
    await _show(tester, 358, 1);
    _wordsWhole(tester);
    final tops = {
      for (final name in _steps) tester.getRect(find.text(name)).top,
    };
    expect(tops, hasLength(1), reason: 'the steps stand in a row');
  });

  // Narrower than the names side by side at their smallest size (a phone at
  // large text, a narrow pane): the steps stand in a column, each name whole
  // beside its box.
  testWidgets(
    'where a row can\'t hold the names, the steps stand in a column',
    (tester) async {
      await _show(tester, 240, 1);
      _wordsWhole(tester);
      final tops = [
        for (final name in _steps) tester.getRect(find.text(name)).top,
      ];
      for (var i = 1; i < tops.length; i++) {
        expect(tops[i], greaterThan(tops[i - 1]));
      }
    },
  );
}
