// Round 2 of the state audit (A3): a finger held on a tag's cross.
import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter/gestures.dart';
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
      BrutalApp(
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

/// What a finger held on [on] for 300 ms paints in [of], against before.
Future<PaintChange> _held(WidgetTester tester, Finder of, Finder on) async {
  final rest = await paintOf(tester, of);
  final finger = await tester.startGesture(
    tester.getCenter(on),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  final down = await paintOf(tester, of);
  await finger.up();
  await tester.pumpAndSettle();
  return down.since(rest);
}

void main() {
  for (final brightness in Brightness.values) {
    final by = brightness.name;
    for (final direction in TextDirection.values) {
      final way = direction.name;

      testWidgets("a finger held on a tag's cross turns its cell over "
          '($by, $way)', (tester) async {
        await _show(
          tester,
          BrutalTagInput<String>(
            options: const ['Bug', 'Docs'],
            values: const ['Bug'],
            displayStringForOption: (v) => v,
            onChanged: (_) {},
          ),
          brightness: brightness,
          direction: direction,
        );
        final cross = find.descendant(
          of: find.byType(BrutalTagInput<String>),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is RawButton &&
                (widget.semanticLabel ?? '').endsWith(' Bug'),
          ),
        );
        expect(cross, findsOneWidget);
        final change = await _held(tester, cross, cross);
        expect(change.drawn, isTrue, reason: '$change');
      });
    }
  }
}
