// ui_core 1.0.0 (core_r7 entry 9): a field's label, which focuses its
// control on a tap, shows the cursor its control shows, as Material's text
// field shows the text cursor over its whole decoration; a typed date or
// time field shows the text cursor over its segments.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The cursor a mouse at [at] shows: the first region under it that does not
// defer, as the mouse tracker picks it.
MouseCursor cursorAt(WidgetTester tester, Offset at) {
  final result = HitTestResult();
  RendererBinding.instance.hitTestInView(result, at, tester.view.viewId);
  for (final entry in result.path) {
    final target = entry.target;
    if (target is MouseTrackerAnnotation) {
      final cursor = (target as MouseTrackerAnnotation).cursor;
      if (cursor != MouseCursor.defer) return cursor;
    }
  }
  return SystemMouseCursors.basic;
}

String shown(MouseCursor cursor) => cursor.debugDescription;

Widget field({
  required FocusNode node,
  required Widget control,
  bool enabled = true,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  builder: (context, _) => Align(
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      child: RawInputDecorator(
        labelText: 'Title',
        focusNode: node,
        enabled: enabled,
        builder: (context, parts) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [?parts.label, parts.control],
        ),
        child: control,
      ),
    ),
  ),
);

void main() {
  testWidgets("a text field's label shows the text cursor", (tester) async {
    final node = FocusNode();
    final controller = TextEditingController();
    addTearDown(node.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      field(
        node: node,
        control: EditableText(
          controller: controller,
          focusNode: node,
          style: const TextStyle(fontSize: 14),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF888888),
        ),
      ),
    );
    final label = tester.getCenter(find.text('Title'));
    expect(
      shown(cursorAt(tester, label)),
      shown(SystemMouseCursors.text),
      reason:
          "the label takes a tap that focuses the entry: Material's "
          'text field shows the text cursor over its label too',
    );
    await tester.tapAt(label);
    await tester.pump();
    expect(node.hasFocus, isTrue);
  });

  testWidgets("another control's label shows the click cursor", (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      field(
        node: node,
        control: RawButton(
          focusNode: node,
          onPressed: () {},
          semanticLabel: 'Choose',
          builder: (context, states, _) =>
              const SizedBox(height: 40, child: Text('Choose')),
        ),
      ),
    );
    expect(
      shown(cursorAt(tester, tester.getCenter(find.text('Title')))),
      shown(SystemMouseCursors.click),
    );
  });

  testWidgets("an off field's label defers", (tester) async {
    final node = FocusNode();
    final controller = TextEditingController();
    addTearDown(node.dispose);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      field(
        node: node,
        enabled: false,
        control: EditableText(
          controller: controller,
          focusNode: node,
          readOnly: true,
          style: const TextStyle(fontSize: 14),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF888888),
        ),
      ),
    );
    expect(
      shown(cursorAt(tester, tester.getCenter(find.text('Title')))),
      shown(SystemMouseCursors.basic),
    );
  });

  for (final enabled in [true, false]) {
    testWidgets(
      "a date field's segments show the ${enabled ? 'text cursor' : 'arrow'}",
      (tester) async {
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            builder: (context, _) => Align(
              alignment: Alignment.topLeft,
              child: RawDateField(
                value: DateTime(2026, 11, 20),
                onChanged: enabled ? (_) {} : null,
                segmentBuilder: (context, details) => Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(details.text),
                ),
              ),
            ),
          ),
        );
        for (final text in ['11', '20', '2026']) {
          expect(
            shown(cursorAt(tester, tester.getCenter(find.text(text)))),
            shown(enabled ? SystemMouseCursors.text : SystemMouseCursors.basic),
            reason: text,
          );
        }
      },
    );
  }

  testWidgets("a time field's segments show the text cursor", (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, _) => Align(
          alignment: Alignment.topLeft,
          child: RawTimeField(
            value: const RawTimeOfDay(hour: 9, minute: 30),
            onChanged: (_) {},
            segmentBuilder: (context, details) => Padding(
              padding: const EdgeInsets.all(8),
              child: Text(details.text),
            ),
          ),
        ),
      ),
    );
    expect(
      shown(cursorAt(tester, tester.getCenter(find.text('30')))),
      shown(SystemMouseCursors.text),
    );
  });
}
