// Round 2 of the state audit (A3): focus on an erroring field.
import 'package:clay_ui/clay_parts.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(700, 600);
  addTearDown(tester.view.reset);
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );
  await tester.pumpWidget(
    stage(
      ClayApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: SizedBox(width: 360, child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// What Tab into [field] (in error) paints, against the error at rest.
Future<PaintChange> _focusOnError(WidgetTester tester, Finder field) async {
  final rest = await paintOf(tester, field);
  await tab(tester);
  return (await paintOf(tester, field)).since(rest);
}

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final direction in TextDirection.values) {
      final way = direction.name;

      testWidgets('Tab into an erroring field shows its focus ($by, $way)', (
        tester,
      ) async {
        await _show(
          tester,
          const ClayTextField(labelText: 'Title', errorText: 'Required'),
          brightness: brightness,
          direction: direction,
        );
        final field = find.byType(ClayTextField);
        final change = await _focusOnError(tester, field);
        expect(change.drawn, isTrue, reason: '$change');
      });
    }
  }
}
