// The README's "Sizes and shapes" examples, word for word: they compile, they draw what they say, and the README
// still carries them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

// The code alone, whitespace aside.
String _code(String source) => source.replaceAll(RegExp(r'\s+'), '');

void main() {
  setUpAll(studioLoadFonts);

  test('the README carries both examples', () {
    final readme = _code(File('README.md').readAsStringSync());
    expect(
      readme,
      contains(
        _code(r'''
final theme = StudioThemeData.anodised(Brightness.light).copyWith(
  checkboxStyle: StudioStyle.from(fixedSize: const Size.square(28)),
  buttonStyle: StudioStyle.from(
    minimumSize: const Size(0, 40),
    borderRadius: const BorderRadius.all(Radius.circular(12)),
    side: const BorderSide(width: 2),
  ),
);
'''),
      ),
    );
    expect(
      readme,
      contains(
        _code(r'''
StudioKnob(
  value: 0.4,
  onChanged: (value) {},
  semanticLabel: 'Gain',
  style: StudioStyle.from(fixedSize: const Size.square(64)),
);
'''),
      ),
    );
  });

  testWidgets('the theme-level example sizes every checkbox and button', (
    tester,
  ) async {
    final theme = StudioThemeData.anodised(Brightness.light).copyWith(
      checkboxStyle: StudioStyle.from(fixedSize: const Size.square(28)),
      buttonStyle: StudioStyle.from(
        minimumSize: const Size(0, 40),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: const BorderSide(width: 2),
      ),
    );
    await tester.pumpWidget(
      StudioApp(
        theme: theme,
        home: StudioScreen(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StudioCheckbox(
                  key: const Key('box'),
                  value: true,
                  onChanged: (_) {},
                  semanticLabel: 'On',
                ),
                StudioButton(
                  const Text('Save'),
                  key: const Key('key'),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byKey(const Key('box')),
        matching: find.byWidgetPredicate(
          (w) => w is SizedBox && w.width == 28 && w.height == 28,
        ),
      ),
      findsWidgets,
    );
    expect(
      tester.getSize(find.byKey(const Key('key'))).height,
      greaterThanOrEqualTo(40),
    );
  });

  testWidgets('the parameter-level example sizes one knob', (tester) async {
    Widget host(Widget knob) => StudioApp(
      home: StudioScreen(body: Center(child: knob)),
    );
    await tester.pumpWidget(
      host(
        StudioKnob(value: 0.4, onChanged: (value) {}, semanticLabel: 'Gain'),
      ),
    );
    await tester.pumpAndSettle();
    final own = tester.getSize(find.byType(StudioKnob));
    await tester.pumpWidget(
      host(
        StudioKnob(
          value: 0.4,
          onChanged: (value) {},
          semanticLabel: 'Gain',
          style: StudioStyle.from(fixedSize: const Size.square(64)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The knob's body is 64 across; its scale stands round it as round the look's own.
    expect(
      tester.getSize(find.byType(StudioKnob)),
      own +
          const Offset(64, 64) -
          const Offset(StudioKnob.size, StudioKnob.size),
    );
  });
}
