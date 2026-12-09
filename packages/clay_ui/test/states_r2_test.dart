// Round 2 of the state audit (A3): focus on an erroring field; by night a
// field's dent under the pointer and a row's press read as by day.
import 'package:clay_ui/clay_parts.dart';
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

/// What a pointer resting on [part] paints, against its rest.
Future<PaintChange> _pointed(WidgetTester tester, Finder part) async {
  final rest = await paintOf(tester, part);
  final pointer = await mouse(tester);
  await pointer.moveTo(tester.getCenter(part));
  await tester.pumpAndSettle();
  final under = await paintOf(tester, part);
  await pointer.removePointer();
  return under.since(rest);
}

/// What a finger held on [part] paints, against its rest.
Future<PaintChange> _pressed(WidgetTester tester, Finder part) async {
  final rest = await paintOf(tester, part);
  final finger = await tester.startGesture(
    tester.getCenter(part),
    kind: PointerDeviceKind.touch,
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final held = await paintOf(tester, part);
  await finger.up();
  await tester.pumpAndSettle();
  return held.since(rest);
}

/// [state] on [part] by day and by night.
Future<(PaintChange, PaintChange)> _dayAndNight(
  WidgetTester tester,
  Widget part,
  Finder at,
  Future<PaintChange> Function(WidgetTester, Finder) state, {
  required TextDirection direction,
}) async {
  final change = <PaintChange>[];
  for (final brightness in [Brightness.light, Brightness.dark]) {
    await _show(tester, part, brightness: brightness, direction: direction);
    change.add(await state(tester, at));
    await tester.pumpWidget(const SizedBox());
  }
  return (change[0], change[1]);
}

void main() {
  for (final direction in TextDirection.values) {
    final way = direction.name;
    testWidgets('by night a pointer dents a field as deep as by day ($way)', (
      tester,
    ) async {
      final (day, night) = await _dayAndNight(
        tester,
        const ClayTextField(labelText: 'Title'),
        find.byType(ClayTextField),
        _pointed,
        direction: direction,
      );
      expect(day.most, greaterThan(24), reason: 'day: $day');
      expect(
        night.most,
        greaterThanOrEqualTo(0.75 * day.most),
        reason: 'day: $day, night: $night',
      );
    });

    testWidgets('by night a pressed row sinks as deep as by day ($way)', (
      tester,
    ) async {
      final (day, night) = await _dayAndNight(
        tester,
        ClayListTile(
          title: const Text('Route change'),
          subtitle: const Text('Unread'),
          onTap: () {},
        ),
        find.byType(ClayListTile).first,
        _pressed,
        direction: direction,
      );
      expect(day.most, greaterThan(24), reason: 'day: $day');
      expect(
        night.most,
        greaterThanOrEqualTo(0.75 * day.most),
        reason: 'day: $day, night: $night',
      );
    });
  }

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
