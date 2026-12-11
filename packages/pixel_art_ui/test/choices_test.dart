// The radio group: one Tab stop, arrows that choose, wrap and pass over
// options that are off, right to left too; its semantics and its error. And
// a field's error reaching the checkboxes and radios inside it.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    PixelApp(
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(width: 320, child: child),
        ),
      ),
    );

// The option whose radio has the keyboard's focus.
String? _focused(WidgetTester tester, List<String> options) {
  final focus = FocusManager.instance.primaryFocus?.context;
  if (focus == null) return null;
  for (final option in options) {
    final under = find.descendant(
      of: find.byElementPredicate((element) => element == focus),
      matching: find.text(option),
    );
    if (under.evaluate().isNotEmpty) return option;
  }
  return null;
}

void main() {
  group('radio group', () {
    const delivery = ['Pickup', 'Courier', 'Post', 'Drone'];

    Widget group({
      required String? Function() value,
      required ValueChanged<String> onChanged,
      TextDirection direction = TextDirection.ltr,
      Axis axis = Axis.vertical,
      String? errorText,
    }) => StatefulBuilder(
      builder: (context, setState) => _host(
        direction: direction,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelButton(onPressed: () {}, child: const Text('Before')),
            PixelRadioGroup<String>(
              semanticLabel: 'Delivery method',
              options: delivery,
              groupValue: value(),
              labelOf: (option) => option,
              isEnabled: (option) => option != 'Post',
              direction: axis,
              errorText: errorText,
              onChanged: (option) => setState(() => onChanged(option)),
            ),
            PixelButton(onPressed: () {}, child: const Text('After')),
          ],
        ),
      ),
    );

    testWidgets('Tab reaches it once, at its choice', (tester) async {
      String? chosen = 'Courier';
      await tester.pumpWidget(
        group(value: () => chosen, onChanged: (v) => chosen = v),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focused(tester, delivery), 'Courier');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focused(tester, delivery), isNull);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(_focused(tester, delivery), 'Courier');
    });

    testWidgets('with no choice, Tab reaches its first option', (tester) async {
      String? chosen;
      await tester.pumpWidget(
        group(value: () => chosen, onChanged: (v) => chosen = v),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focused(tester, delivery), 'Pickup');
      expect(chosen, isNull);
    });

    testWidgets('the arrows choose as they move, pass over an option that is '
        'off and wrap round', (tester) async {
      String? chosen = 'Pickup';
      await tester.pumpWidget(
        group(value: () => chosen, onChanged: (v) => chosen = v),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final seen = <String?>[];
      for (var i = 0; i < 3; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        seen.add(chosen);
      }
      expect(seen, ['Courier', 'Drone', 'Pickup']);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(chosen, 'Drone');
      expect(_focused(tester, delivery), 'Drone');
    });

    testWidgets('right to left, Left chooses the next and Right the one '
        'before', (tester) async {
      String? chosen = 'Pickup';
      await tester.pumpWidget(
        group(
          value: () => chosen,
          onChanged: (v) => chosen = v,
          direction: TextDirection.rtl,
          axis: Axis.horizontal,
        ),
      );
      expect(
        tester.getCenter(find.text('Courier')).dx,
        lessThan(tester.getCenter(find.text('Pickup')).dx),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(chosen, 'Courier');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(chosen, 'Pickup');
    });

    testWidgets('a press on the words of a row chooses it; an option that is '
        'off takes no press', (tester) async {
      String? chosen = 'Pickup';
      await tester.pumpWidget(
        group(value: () => chosen, onChanged: (v) => chosen = v),
      );
      await tester.tap(find.text('Drone'));
      await tester.pump();
      expect(chosen, 'Drone');
      await tester.tap(find.text('Post'), warnIfMissed: false);
      await tester.pump();
      expect(chosen, 'Drone');
    });

    testWidgets('a screen reader hears each row as a radio named by its '
        'words, in a named group', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(group(value: () => 'Courier', onChanged: (_) {}));
      expect(
        tester.getSemantics(find.text('Courier')),
        isSemantics(
          label: 'Courier',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Post')),
        isSemantics(
          label: 'Post',
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          hasEnabledState: true,
        ),
      );
      final named = find.bySemanticsLabel('Delivery method');
      expect(named, findsOneWidget);
      expect(
        tester.getSemantics(named).getSemanticsData().role,
        SemanticsRole.radioGroup,
      );
      semantics.dispose();
    });

    testWidgets('its error is written under it, and every radio is in error', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        group(
          value: () => null,
          onChanged: (_) {},
          errorText: 'Choose a way to send it',
        ),
      );
      expect(find.text('Choose a way to send it'), findsOneWidget);
      for (final option in delivery) {
        expect(
          tester
              .getSemantics(find.text(option))
              .getSemanticsData()
              .validationResult,
          SemanticsValidationResult.invalid,
          reason: option,
        );
      }
      semantics.dispose();
    });
  });

  testWidgets("a checkbox group's error reaches every box in it", (
    tester,
  ) async {
    final boxes = [WidgetStatesController(), WidgetStatesController()];
    for (final box in boxes) {
      addTearDown(box.dispose);
    }
    Widget alerts(String? error) => _host(
      PixelCheckboxGroup(
        legendText: 'Send me alerts about',
        errorText: error,
        children: [
          for (final (i, label) in const ['Orders', 'Offers'].indexed)
            PixelCheckbox(
              value: false,
              onChanged: (_) {},
              statesController: boxes[i],
              label: Text(label),
            ),
        ],
      ),
    );
    await tester.pumpWidget(alerts(null));
    for (final box in boxes) {
      expect(box.value, isNot(contains(WidgetState.error)));
    }
    await tester.pumpWidget(alerts('Choose at least one alert.'));
    for (final box in boxes) {
      expect(box.value, contains(WidgetState.error));
    }
    await tester.pumpWidget(alerts(null));
    for (final box in boxes) {
      expect(box.value, isNot(contains(WidgetState.error)));
    }
  });

  testWidgets('a radio in a field in error is in error', (tester) async {
    final radio = WidgetStatesController();
    addTearDown(radio.dispose);
    Widget field(String? error) => _host(
      PixelField(
        labelText: 'Repeat',
        errorText: error,
        mergeSemantics: false,
        child: PixelRadio<int>(
          value: 1,
          groupValue: 1,
          onChanged: (_) {},
          statesController: radio,
          label: const Text('Weekly'),
        ),
      ),
    );
    await tester.pumpWidget(field(null));
    expect(radio.value, isNot(contains(WidgetState.error)));
    await tester.pumpWidget(field('Choose how often'));
    expect(radio.value, contains(WidgetState.error));
  });
}
