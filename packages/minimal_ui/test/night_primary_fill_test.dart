// By night the standard preset's solid accent is a crisp fill under light
// words, as it is by day: the filled button and a dialog's main action read
// as the act to take, never as a pastel that looks switched off.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/palettes.dart';
import 'support/plain_page.dart';

final MinimalThemeData _night = minimalPaletteTheme(
  'standard',
  Brightness.dark,
);

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: minimalPages,
  builder: (context, navigator) =>
      MinimalTheme(data: _night, child: navigator!),
  home: plainPage(Center(child: child)),
);

/// The fill of the nearest painted box behind [label]: the face it sits on.
Color? _face(WidgetTester tester, String label) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.background,
      ),
    ),
  );
  for (final box in boxes) {
    final fill = switch (box.decoration) {
      BoxDecoration(:final color) => color,
      ShapeDecoration(:final color) => color,
      _ => null,
    };
    if (fill != null && fill.a > 0) return fill;
  }
  return null;
}

/// The colour [label]'s words print in.
Color? _words(WidgetTester tester, String label) =>
    tester.renderObject<RenderParagraph>(find.text(label)).text.style?.color;

void _expectSolidAccent(WidgetTester tester, String label) {
  final colors = _night.colors;
  final face = _face(tester, label);
  final words = _words(tester, label);
  expect(face, colors.primary, reason: '$label stands on the solid accent');
  expect(words, colors.primaryForeground, reason: "$label's words");
  expect(
    words!.computeLuminance(),
    closeTo(1, 0.001),
    reason: "$label's words are white",
  );
  expect(
    face!.computeLuminance(),
    lessThan(0.3),
    reason: '$label stands in a crisp accent, not a pastel',
  );
}

void main() {
  testWidgets('by night a filled button stands in the accent with white '
      'words', (tester) async {
    await tester.pumpWidget(
      _host(MinimalButton(onPressed: () {}, child: const Text('Stop'))),
    );
    await tester.pumpAndSettle();
    _expectSolidAccent(tester, 'Stop');
  });

  testWidgets("by night a dialog's main action stands in the accent with "
      'white words', (tester) async {
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (context) => MinimalButton(
            variant: MinimalButtonVariant.secondary,
            onPressed: () => showMinimalDialog<bool>(
              context,
              builder: (context) => const MinimalDialog(
                title: Text('Unsaved changes'),
                message: Text('Save your changes before leaving this task?'),
                confirmLabel: Text('Save changes'),
                cancelLabel: Text('Cancel'),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    _expectSolidAccent(tester, 'Save changes');
  });
}
