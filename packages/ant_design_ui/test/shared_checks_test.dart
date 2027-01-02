// What ui_core_test's checks ask of every part: names and roles, targets that can
// be reached, groups of choices with the keyboard, fields as they are typed in.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';
import 'support.dart';

typedef _Choice = Widget Function(int? value, ValueChanged<int> choose);

final _choices = <String, _Choice>{
  'radio group': (value, choose) => AntRadioGroup<int>(
    options: const [1, 2, 3],
    groupValue: value,
    labelOf: (i) => 'Choice $i',
    onChanged: choose,
  ),
  'radio buttons': (value, choose) => AntRadioGroup<int>.buttons(
    options: const [1, 2, 3],
    groupValue: value,
    labelOf: (i) => 'Choice $i',
    onChanged: choose,
  ),
  'segmented': (value, choose) => AntSegmented<int>(
    segments: [
      for (final i in [1, 2, 3]) AntSegment(value: i, label: 'Choice $i'),
    ],
    value: value!,
    onChanged: choose,
  ),
};

final _fields = <String, Widget Function()>{
  'input': () => const AntInput(labelText: 'Name'),
  'search': () => const AntSearch(hintText: 'Search tasks'),
  'password': () => const AntPassword(labelText: 'Password'),
  'phone': () => AntPhoneField(
    labelText: 'Phone',
    value: null,
    initialCountry: 'GB',
    onChanged: (_) {},
  ),
  'money': () => AntMoneyField(
    labelText: 'Rate',
    value: null,
    currencies: const ['EUR', 'USD'],
    onChanged: (_) {},
  ),
  'auto complete': () => AntAutoComplete<String>(
    labelText: 'City',
    options: const ['Lisbon', 'Porto'],
    onSelected: (_) {},
  ),
  'multi select': () => AntMultiSelect<String>(
    labelText: 'Labels',
    values: const [],
    options: const ['Design', 'Print'],
    onChanged: (_) {},
  ),
};

const _figures = {
  'date picker',
  'date range picker',
  'time picker',
  'time range picker',
};

void main() {
  setUpAll(loadFonts);

  for (final form in AntDevice.values) {
    for (final MapEntry(key: name, value: build) in everyPart.entries) {
      testWidgets('the $name has names, roles and reach, ${form.name}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await show(
          tester,
          build(),
          theme: AntThemeData.light(device: form),
          settle: false,
        );
        await tester.pump(const Duration(seconds: 1));
        await expectLater(tester, meetsGuideline(checkableRoleGuideline));
        await expectLater(tester, meetsGuideline(textFieldNameGuideline));
        await expectLater(tester, meetsGuideline(fieldSemanticsGuideline));
        // In a line of words a control is as high as the line, and the figures of
        // a date or a time are as wide as they are written. Joined controls share
        // the line between them.
        DesignTapTargetCheck(
          floor: Size(_figures.contains(name) ? 7 : 20, 20),
          tolerance: 1.5,
        ).check(tester.element(find.byType(AntApp))).verify();
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      });
    }
  }

  for (final MapEntry(key: name, value: choice) in _choices.entries) {
    for (final direction in TextDirection.values) {
      for (final start in [2, if (name != 'segmented') null]) {
        testWidgets(
          'the $name answers the keyboard, ${start ?? 'none'} chosen, '
          '${direction.name}',
          (tester) async {
            final semantics = tester.ensureSemantics();
            final before = FocusNode();
            addTearDown(before.dispose);
            int? value = start;
            await show(
              tester,
              Column(
                children: [
                  AntButton(
                    focusNode: before,
                    onPressed: () {},
                    child: const Text('Before'),
                  ),
                  StatefulBuilder(
                    builder: (context, set) => KeyedSubtree(
                      key: const ValueKey('choices'),
                      child: choice(value, (next) => set(() => value = next)),
                    ),
                  ),
                  AntButton(onPressed: () {}, child: const Text('After')),
                ],
              ),
              direction: direction,
            );
            final report = await DesignRadioGroupCheck(label: name).check(
              tester.element(find.byKey(const ValueKey('choices'))),
              before: before,
              sendKeyEvent: tester.sendKeyEvent,
              pump: tester.pump,
            );
            expect(report, hasNoDesignProblems);
            semantics.dispose();
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          },
        );
      }
    }
  }

  for (final MapEntry(key: name, value: field) in _fields.entries) {
    testWidgets('the $name keeps its node as it is typed in', (tester) async {
      final semantics = tester.ensureSemantics();
      await show(tester, field());
      final check = DesignFieldNodesCheck(label: name);
      final page = find.byType(AntApp);
      final empty = check.read(tester.element(page));
      await tester.enterText(find.byType(EditableText), 'p');
      await tester.pumpAndSettle();
      expect(check.check(empty, tester.element(page)), hasNoDesignProblems);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
