// What a part without a role shows reaches a screen reader on every device: as
// its value, and on a Mac, where Flutter leaves that out, in its name.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final _mac = TargetPlatformVariant.only(TargetPlatform.macOS);
const _others = TargetPlatformVariant({
  TargetPlatform.windows,
  TargetPlatform.linux,
  TargetPlatform.iOS,
  TargetPlatform.android,
});

void main() {
  const bar = SizedBox(width: 80, height: 4);

  Widget storage({String? value = '70%'}) => harness(
    RawValueSemantics(
      container: true,
      label: 'Storage',
      value: value,
      increasedValue: '80%',
      decreasedValue: '60%',
      onIncrease: () {},
      onDecrease: () {},
      hint: 'Of 200 GB',
      child: bar,
    ),
  );

  SemanticsNode part(WidgetTester tester) =>
      tester.getSemantics(find.byType(RawValueSemantics));

  testWidgets('the value is a value', (tester) async {
    await tester.pumpWidget(storage());
    expect(
      part(tester),
      isSemantics(
        label: 'Storage',
        value: '70%',
        increasedValue: '80%',
        decreasedValue: '60%',
        hint: 'Of 200 GB',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
  }, variant: _others);

  testWidgets('on a Mac it is in the name, and only there', (tester) async {
    await tester.pumpWidget(storage());
    expect(
      part(tester),
      isSemantics(
        label: 'Storage, 70%',
        value: '',
        increasedValue: '',
        decreasedValue: '',
        hint: 'Of 200 GB',
        hasIncreaseAction: true,
        hasDecreaseAction: true,
      ),
    );
  }, variant: _mac);

  testWidgets('without a value the name stays as it is', (tester) async {
    for (final value in [null, '']) {
      await tester.pumpWidget(
        harness(
          RawValueSemantics(
            container: true,
            label: 'Storage',
            value: value,
            child: bar,
          ),
        ),
      );
      expect(part(tester), isSemantics(label: 'Storage', value: ''));
    }
  }, variant: _mac);

  testWidgets('without a name it comes after what the child says', (
    tester,
  ) async {
    Widget step(String state, {bool isLeftOut = false}) => harness(
      MergeSemantics(
        child: RawValueSemantics(
          value: state,
          excludeSemantics: isLeftOut,
          child: const Column(children: [Text('Payment'), Text('Card')]),
        ),
      ),
    );
    await tester.pumpWidget(step('in progress'));
    SemanticsNode node() => tester.getSemantics(find.byType(MergeSemantics));
    expect(node(), isSemantics(label: 'Payment\nCard\nin progress', value: ''));
    await tester.pumpWidget(step('done'));
    expect(node(), isSemantics(label: 'Payment\nCard\ndone', value: ''));
    await tester.pumpWidget(step('done', isLeftOut: true));
    expect(node(), isSemantics(label: 'done', value: ''));
  }, variant: _mac);

  group('a field that is read only', () {
    SemanticsNode field(WidgetTester tester) =>
        tester.getSemantics(find.byType(EditableText));

    final text = TextEditingController(text: 'Berlin');
    tearDownAll(text.dispose);

    Widget city({VoidCallback? onTap, bool enabled = true}) => harness(
      Semantics(
        label: 'City',
        child: RawTextField(
          controller: text,
          readOnly: enabled,
          enabled: enabled,
          onTap: onTap,
        ),
      ),
    );

    testWidgets('has what it holds in the name on a Mac', (tester) async {
      await tester.pumpWidget(city());
      expect(field(tester), isSemantics(label: 'City\nBerlin'));
      await tester.pumpWidget(city(enabled: false));
      expect(field(tester), isSemantics(label: 'City\nBerlin'));
    }, variant: _mac);

    testWidgets('has it as its value elsewhere', (tester) async {
      await tester.pumpWidget(city());
      expect(field(tester), isSemantics(label: 'City', value: 'Berlin'));
    }, variant: _others);

    testWidgets('is a button on a computer if it opens something', (
      tester,
    ) async {
      await tester.pumpWidget(city(onTap: () {}));
      expect(
        field(tester),
        isSemantics(
          label: 'City',
          value: 'Berlin',
          isButton: switch (defaultTargetPlatform) {
            TargetPlatform.iOS || TargetPlatform.android => false,
            _ => true,
          },
        ),
      );
    }, variant: TargetPlatformVariant.all(excluding: {TargetPlatform.fuchsia}));
  });

  testWidgets('a button without a role has it after its words', (tester) async {
    Widget card({bool isLeftOut = false}) => harness(
      RawButton(
        role: RawButtonRole.none,
        semanticLabel: isLeftOut ? 'Order the paper' : null,
        semanticValue: '1 of 2',
        excludeSemantics: isLeftOut,
        builder: (context, states, _) => const Text('Order the paper'),
      ),
    );
    SemanticsNode node() => tester.getSemantics(find.byType(RawButton));
    await tester.pumpWidget(card());
    expect(node(), isSemantics(label: 'Order the paper\n1 of 2', value: ''));
    await tester.pumpWidget(card(isLeftOut: true));
    expect(node(), isSemantics(label: 'Order the paper\n1 of 2', value: ''));
  }, variant: _mac);

  testWidgets('a box that is mixed says so after its name', (tester) async {
    Widget all({required bool? value, String? name}) => harness(
      RawButton(
        role: RawButtonRole.checkbox,
        checked: value ?? false,
        mixed: value == null,
        semanticLabel: name,
        excludeSemantics: name != null,
        onPressed: () {},
        builder: (context, states, _) => const Text('All photos'),
      ),
    );
    SemanticsNode node() => tester.getSemantics(find.byType(RawButton));
    for (final name in [null, 'All photos']) {
      await tester.pumpWidget(all(value: null, name: name));
      expect(
        node(),
        isSemantics(label: 'All photos\nmixed', isCheckStateMixed: true),
      );
      await tester.pumpWidget(all(value: true, name: name));
      expect(node(), isSemantics(label: 'All photos', isChecked: true));
    }
  }, variant: _mac);

  testWidgets('elsewhere a box that is mixed is one by its state', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        RawButton(
          role: RawButtonRole.checkbox,
          mixed: true,
          onPressed: () {},
          builder: (context, states, _) => const Text('All photos'),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(RawButton)),
      isSemantics(label: 'All photos', isCheckStateMixed: true),
    );
  }, variant: _others);

  // A bar, a meter, a figure, a wheel and a rating that only shows.
  final shown = harness(
    Column(
      children: [
        RawProgress(
          value: .4,
          semanticLabel: 'Copying',
          builder: (_, _) => bar,
        ),
        RawMeter(value: .7, semanticLabel: 'Charge', builder: (_, _) => bar),
        RawStat(
          label: 'Sales',
          value: '42',
          builder: (_, details) => Text(details.value),
        ),
        SizedBox(
          width: 80,
          height: 90,
          child: RawPicker(
            columns: (_) => [
              RawPickerColumn(
                itemCount: 3,
                itemLabel: (i) => 'Hour $i',
                semanticLabel: 'Starts',
              ),
            ],
            selection: const [1],
            onChanged: (_) {},
            itemExtent: 30,
            itemBuilder: (_, details) => Text(details.label),
          ),
        ),
        RawRating(
          value: 3,
          readOnly: true,
          onChanged: null,
          semanticLabel: 'Food',
          semanticFormatterCallback: (value) => '${value.round()} of 5',
          itemBuilder: (_, _) => const SizedBox(width: 20, height: 20),
        ),
      ],
    ),
  );

  testWidgets("ui_core's widgets have theirs in the name on a Mac", (
    tester,
  ) async {
    await tester.pumpWidget(shown);
    for (final name in [
      'Copying, 40%',
      'Charge, 70%',
      'Sales, 42',
      'Starts, Hour 1',
      'Food, 3 of 5',
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(label: name, value: ''),
      );
    }
  }, variant: _mac);

  testWidgets("ui_core's widgets have a value on Windows", (tester) async {
    await tester.pumpWidget(shown);
    for (final (name, value) in [
      // A bar that Flutter knows by its role has a number.
      ('Copying', '40'),
      ('Charge', '70%'),
      ('Sales', '42'),
      ('Starts', 'Hour 1'),
      ('Food', '3 of 5'),
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(name)),
        isSemantics(label: name, value: value),
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a field that hides its text has no letter of it in the name', (
    tester,
  ) async {
    final text = TextEditingController(text: 'hunter2');
    addTearDown(text.dispose);
    for (final enabled in [true, false]) {
      await tester.pumpWidget(
        harness(
          Semantics(
            label: 'Password',
            child: RawTextField(
              controller: text,
              obscureText: true,
              readOnly: enabled,
              enabled: enabled,
            ),
          ),
        ),
      );
      final said = tester.getSemantics(find.byType(EditableText));
      expect(said.label, 'Password');
      expect(said.value, isNot(contains('hunter2')));
    }
  }, variant: _mac);
}
