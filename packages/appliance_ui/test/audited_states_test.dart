// What the audit of 5.0.0 found missing, each as a person meets it: the
// keyboard's focus on a tab or a segment that isn't the chosen one and on a
// fader's cap, the pointer on a menu's command, and a press held on a page
// lamp or on one of a knob's legends.
import 'package:appliance_ui/appliance_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'state_paint.dart';

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(600, 500);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    stage(
      ApplianceApp(
        brightness: brightness,
        builder: (context, page) =>
            Directionality(textDirection: direction, child: page!),
        home: Align(
          alignment: Alignment.topCenter,
          child: Padding(padding: const EdgeInsets.all(40), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(applianceLoadFonts);

  for (final brightness in Brightness.values) {
    final by = brightness.name;

    for (final direction in TextDirection.values) {
      testWidgets('a focused tab that is not the chosen one lights its bezel '
          '($by, ${direction.name})', (tester) async {
        final semantics = tester.ensureSemantics();
        await _show(
          tester,
          ApplianceTabBar<int>(
            tabs: const [
              ApplianceSegment(value: 0, label: Text('Overview')),
              ApplianceSegment(value: 1, label: Text('Activity')),
            ],
            value: 0,
            onChanged: (_) {},
          ),
          brightness: brightness,
          direction: direction,
        );
        // The keys are in use: Tab lands on the chosen tab.
        await tab(tester);
        final activity = find.text('Activity');
        final rest = await paintOf(tester, activity, around: 24);
        await readerFocus(tester, activity);
        final focused = await paintOf(tester, activity, around: 24);
        final change = focused.since(rest);
        expect(change.drawn, isTrue, reason: '$change');
        semantics.dispose();
      });
    }

    testWidgets('a focused segment that is not the chosen one lights its '
        'bezel ($by)', (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        SizedBox(
          width: 320,
          child: ApplianceSegmentedButton<String>(
            segments: const [
              ApplianceSegment(value: 'Week', label: Text('Week')),
              ApplianceSegment(value: 'Month', label: Text('Month')),
            ],
            semanticLabel: 'Reporting period',
            value: 'Week',
            onChanged: (_) {},
          ),
        ),
        brightness: brightness,
      );
      await tab(tester);
      final rest = await paintOf(tester, find.text('Month'), around: 24);
      await readerFocus(tester, find.text('Month'));
      final focused = await paintOf(tester, find.text('Month'), around: 24);
      final change = focused.since(rest);
      expect(change.drawn, isTrue, reason: '$change');
      semantics.dispose();
    });

    testWidgets("a fader's focused cap lights its rim ($by)", (tester) async {
      await _show(
        tester,
        SizedBox(
          width: 240,
          child: ApplianceSlider(
            value: 0.5,
            onChanged: (_) {},
            semanticLabel: 'Volume',
          ),
        ),
        brightness: brightness,
      );
      final cap = find.byType(RawValueHandle);
      final rest = await paintOf(tester, cap, around: 4);
      await tab(tester);
      final focused = await paintOf(tester, cap, around: 4);
      final change = focused.since(rest);
      // The rim round the 20 by 30 cap, not only its index line.
      expect(change.over24, greaterThan(60), reason: '$change');
    });

    testWidgets("each of a range's focused caps lights its rim ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        SizedBox(
          width: 240,
          child: ApplianceRangeSlider(
            values: const RawRangeValues(20, 60),
            max: 100,
            onChanged: (_) {},
            startLabel: 'Least',
            endLabel: 'Most',
          ),
        ),
        brightness: brightness,
      );
      final range = find.byType(ApplianceRangeSlider);
      final rest = await paintOf(tester, range, around: 4);
      await tab(tester);
      final first = await paintOf(tester, range, around: 4);
      await tab(tester);
      final second = await paintOf(tester, range, around: 4);
      expect(first.since(rest).over24, greaterThan(60));
      expect(second.since(first).over24, greaterThan(120));
    });

    testWidgets("a menu's command is lit under the pointer as under the keys "
        '($by)', (tester) async {
      await _show(
        tester,
        ApplianceMenu(
          semanticLabel: 'Sort files',
          entries: [
            RawMenuEntry(label: 'Name', onPressed: () {}),
            RawMenuEntry(label: 'Date', onPressed: () {}),
          ],
          builder: (_, anchor) => ApplianceButton(
            onPressed: anchor.toggle,
            child: const Text('Sort files'),
          ),
        ),
        brightness: brightness,
      );
      await tester.tap(find.text('Sort files'));
      await tester.pumpAndSettle();
      final pointer = await mouse(tester);
      final row = find.widgetWithText(ApplianceMenuRow, 'Date');
      final first = find.widgetWithText(ApplianceMenuRow, 'Name');
      final rest = await paintOf(tester, row);
      final firstAtRest = await paintOf(tester, first);
      await pointer.moveTo(tester.getCenter(row));
      await tester.pumpAndSettle();
      final hovered = await paintOf(tester, row);
      final change = hovered.since(rest);
      expect(change.drawn, isTrue, reason: '$change');
      // The same light the keys bring.
      await pointer.moveTo(const Offset(1, 1));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, first)).since(firstAtRest);
      expect(keyed.drawn, isTrue, reason: '$keyed');
      expect(keyed.over24, closeTo(change.over24, change.over24 * 0.25));
    });

    testWidgets('a held page lamp sinks its seat ($by)', (tester) async {
      await _show(
        tester,
        AppliancePageDots(count: 3, index: 0, onChanged: (_) {}),
        brightness: brightness,
      );
      final dot = find.bySemanticsLabel('2 of 3');
      final rest = await paintOf(tester, dot);
      final press = await tester.startGesture(tester.getCenter(dot));
      await tester.pumpAndSettle();
      final held = await paintOf(tester, dot);
      await press.cancel();
      await tester.pumpAndSettle();
      final after = await paintOf(tester, dot);
      final change = held.since(rest);
      // The lamp, 8 across, warms, and the seat round it sinks.
      expect(change.over24, greaterThan(24), reason: '$change');
      expect(change.over8, greaterThan(80), reason: '$change');
      expect(after.since(rest).missing, isTrue);
    });

    testWidgets("a knob's held legend prints as the chosen one ($by)", (
      tester,
    ) async {
      await _show(
        tester,
        ApplianceKnob<int>(
          semanticLabel: 'Day',
          options: const [
            ApplianceKnobOption(value: 10, label: Text('10')),
            ApplianceKnobOption(value: 11, label: Text('11')),
            ApplianceKnobOption(value: 12, label: Text('12')),
          ],
          value: 11,
          onChanged: (_) {},
        ),
        brightness: brightness,
      );
      TextStyle print(String legend) =>
          tester.widget<Text>(find.text(legend)).style!;
      final chosen = print('11');
      expect(print('12').color, isNot(chosen.color));
      final press = await tester.startGesture(
        tester.getCenter(find.text('12')),
      );
      await tester.pump();
      expect(print('12').color, chosen.color);
      expect(print('12').fontWeight, chosen.fontWeight);
      await press.cancel();
      await tester.pump();
      expect(print('12').color, isNot(chosen.color));
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      "a reorderable row's grip shows the keys (${brightness.name})",
      (tester) async {
        await _show(
          tester,
          ApplianceReorderableList<String>(
            items: const ['Park', 'Market'],
            labelOf: (stop) => stop,
            onReorder: (from, to) {},
            title: (stop) => stop,
          ),
          brightness: brightness,
        );
        // A row of words has one Tab stop: its grip.
        final list = find.byType(ApplianceReorderableList<String>);
        final rest = await paintOf(tester, list);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final keyed = (await paintOf(tester, list)).since(rest);
        // The grip is a small part of the list: its mark, not a share of it.
        expect(keyed.over24, greaterThan(40), reason: '$keyed');
      },
    );
  }
  testWidgets(
    "a rating the keys reach first lights, after a pointer's press on a page since left",
    (tester) async {
      await _show(
        tester,
        ApplianceRating(value: 3, onChanged: (_) {}, semanticLabel: 'Stars'),
      );
      // As a browser decides: the last input says whether the focus shows.
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
      // A part of a page since left heard a pointer's press as the last input.
      final other = RawFocusShown((_) {});
      await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
      await tester.pump();
      other.dispose();
      final part = find.byType(ApplianceRating);
      final rest = await paintOf(tester, part);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final keyed = (await paintOf(tester, part)).since(rest);
      expect(keyed.missing, isFalse, reason: '$keyed');
    },
  );
}
