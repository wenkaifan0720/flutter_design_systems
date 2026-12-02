// ui_core_test 1.0.0 (core_r7 entries 12, 13, 15): the cursor check names
// the region that shows the wrong cursor, the field-words check gives words
// under a RawInputDecorator to that field, and the radio group check says
// when its before node is not attached.
import 'package:material_ui/material_ui.dart'
    show Material, MaterialApp, Radio, RadioGroup;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, _) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(width: 400, child: child),
  ),
);

Widget _entry(FocusNode node, TextEditingController controller) => EditableText(
  controller: controller,
  focusNode: node,
  style: const TextStyle(fontSize: 14),
  cursorColor: const Color(0xFF000000),
  backgroundCursorColor: const Color(0xFF888888),
);

Widget _segment(BuildContext context, RawDateSegmentDetails details) =>
    Padding(padding: const EdgeInsets.all(8), child: Text(details.text));

void main() {
  testWidgets("the cursor check names a field's label region, not the field", (
    tester,
  ) async {
    final node = FocusNode();
    final controller = TextEditingController();
    addTearDown(node.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        RawInputDecorator(
          labelText: 'Title',
          focusNode: node,
          // A look's own label, which focuses the field on a tap and
          // shows no cursor of its own.
          builder: (context, parts) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: node.requestFocus,
                child: const ExcludeSemantics(child: Text('Title')),
              ),
              parts.control,
            ],
          ),
          child: _entry(node, controller),
        ),
      ),
    );
    final report = const DesignCursorCheck(look: 'Test')
        .check(tester.element(find.byType(RawInputDecorator)));
    expect(report.problems, [
      startsWith(
        'the label of the field "Title" (a tap on it focuses the field) '
        'shows the arrow cursor',
      ),
    ]);
  });

  group('the field words check', () {
    Future<void> pumpForm(
      WidgetTester tester, {
      required bool drawnByLook,
    }) async {
      final node = FocusNode();
      final controller = TextEditingController();
      addTearDown(node.dispose);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RawInputDecorator(
                labelText: 'Author',
                focusNode: node,
                builder: (context, parts) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [?parts.label, parts.control],
                ),
                child: _entry(node, controller),
              ),
              RawInputDecorator(
                labelText: 'Due',
                helperText: drawnByLook ? null : 'Type it, or pick it',
                builder: (context, parts) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ?parts.label,
                    parts.control,
                    // A look that draws the help itself, on a node of its own.
                    if (drawnByLook) const Text('Type it, or pick it'),
                    ?parts.helper,
                  ],
                ),
                child: RawDateField(
                  value: DateTime(2026, 11, 20),
                  onChanged: (_) {},
                  segmentBuilder: _segment,
                ),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets("passes a date field's help, read on the date field", (
      tester,
    ) async {
      await pumpForm(tester, drawnByLook: false);
      final report = const DesignFieldWordsCheck(
        look: 'Test',
        words: ['Type it, or pick it'],
      ).check(tester.element(find.byType(Column).first));
      expect(report.problems, isEmpty);
    });

    testWidgets(
      'names the decorated field help apart from it is drawn in, not the '
      'nearest text field',
      (tester) async {
        await pumpForm(tester, drawnByLook: true);
        final report = const DesignFieldWordsCheck(
          look: 'Test',
          words: ['Type it, or pick it'],
        ).check(tester.element(find.byType(Column).first));
        expect(report.problems, [
          allOf(
            contains('apart from the field "Due" it is drawn in'),
            isNot(contains('Author')),
          ),
        ]);
      },
    );
  });

  testWidgets(
    'the radio group check says a before node no Focus holds is not attached',
    (tester) async {
      final detached = FocusNode();
      addTearDown(detached.dispose);
      String? chosen = 'B';
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: StatefulBuilder(
              builder: (context, setState) => RadioGroup<String>(
                key: const ValueKey('group'),
                groupValue: chosen,
                onChanged: (c) => setState(() => chosen = c),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final c in ['A', 'B', 'C'])
                      Row(
                        children: [
                          Radio<String>(value: c),
                          Text(c),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final report = await const DesignRadioGroupCheck(look: 'Test').check(
        tester.element(find.byKey(const ValueKey('group'))),
        before: detached,
        sendKeyEvent: tester.sendKeyEvent,
        pump: tester.pump,
      );
      expect(report.problems, [contains('not attached')]);
    },
  );
}
