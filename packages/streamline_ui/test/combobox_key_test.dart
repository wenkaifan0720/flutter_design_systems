// A combobox's list opens from the key a select has, and its line says so.
import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/menus.dart' show DropKey;
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTextField;

import 'support.dart';

void main() {
  const stations = ['Lisbon', 'Porto', 'Seville'];

  Widget combobox({bool enabled = true, String? error}) =>
      StreamlineCombobox<String>(
        label: 'To',
        options: stations,
        value: 'Porto',
        displayStringForOption: (s) => s,
        enabled: enabled,
        errorText: error,
        onSelected: (_) {},
      );

  Widget select({bool enabled = true, String? error}) =>
      StreamlineSelect<String>(
        label: 'To',
        items: [
          for (final s in stations) StreamlineSelectItem(value: s, label: s),
        ],
        value: 'Porto',
        errorText: error,
        onChanged: enabled ? (_) {} : null,
      );

  final key = find.descendant(
    of: find.byType(StreamlineCombobox<String>),
    matching: find.byType(DropKey),
  );
  final line = find.byType(EditableText);
  final list = find.text('Seville');
  bool focused(WidgetTester tester) =>
      tester.widget<EditableText>(line).focusNode.hasFocus;

  for (final brightness in Brightness.values) {
    for (final rtl in [false, true]) {
      testWidgets("its key is a select's, in a select's place "
          "(${brightness.name}${rtl ? ', rtl' : ''})", (tester) async {
        final frame = GlobalKey();
        // The end of a window with [field] in it: its key and its rim.
        Future<(Rect, List<int>)> shot(Widget field) async {
          await tester.pumpWidget(
            RepaintBoundary(
              key: frame,
              child: StreamlineApp(
                brightness: brightness,
                home: Directionality(
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(width: 300, child: field),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final at = tester.getRect(find.byType(DropKey));
          final layer =
              frame.currentContext!.findRenderObject()!.debugLayer!
                  as OffsetLayer;
          final bytes = (await tester.runAsync(() async {
            final image = await layer.toImage(at.inflate(7), pixelRatio: 2);
            final data = (await image.toByteData())!;
            image.dispose();
            return data.buffer.asUint8List().toList();
          }))!;
          return (at, bytes);
        }

        for (final (enabled, error) in [
          (true, null),
          (true, 'Choose a station'),
          (false, null),
        ]) {
          final (place, picture) = await shot(
            select(enabled: enabled, error: error),
          );
          final (at, seen) = await shot(
            combobox(enabled: enabled, error: error),
          );
          expect(at, place, reason: 'enabled $enabled, error $error');
          var most = 0;
          for (var i = 0; i < seen.length; i++) {
            final d = (seen[i] - picture[i]).abs();
            if (d > most) most = d;
          }
          expect(most, lessThan(3), reason: 'enabled $enabled, error $error');
        }
      });
    }
  }

  for (final error in [null, 'Not this one']) {
    testWidgets('keys stand at one distance from the end of their windows'
        "${error == null ? '' : ', clear of the error jewel'}", (tester) async {
      final day = DateTime(2026, 11, 12);
      final windows = {
        'combobox': combobox(error: error),
        'select': select(error: error),
        'date': StreamlineDatePicker(
          label: 'Departs',
          value: day,
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          errorText: error,
          onChanged: (_) {},
        ),
        'time': StreamlineTimePicker(
          label: 'At',
          value: const StreamlineTimeOfDay(hour: 9, minute: 30),
          errorText: error,
          onChanged: (_) {},
        ),
      };
      final ends = <String, double>{};
      for (final MapEntry(key: name, value: window) in windows.entries) {
        await tester.pumpWidget(host(SizedBox(width: 300, child: window)));
        ends[name] =
            tester.getBottomRight(find.byType(SizedBox).first).dx -
            tester.getBottomRight(find.byType(DropKey)).dx;
      }
      expect(ends.values.toSet(), {error == null ? 8 : 28}, reason: '$ends');
    });
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('a ${kind.name} on the key opens the list and shuts it', (
      tester,
    ) async {
      await tester.pumpWidget(host(SizedBox(width: 300, child: combobox())));
      expect(list, findsNothing);
      for (var i = 0; i < 2; i++) {
        await tester.tap(key, kind: kind);
        await tester.pumpAndSettle();
        expect(list, findsOneWidget, reason: 'press ${2 * i + 1}');
        expect(focused(tester), isTrue);
        expect(tester.widget<DropKey>(key).v.press, 1);
        await tester.tap(key, kind: kind);
        await tester.pumpAndSettle();
        expect(list, findsNothing, reason: 'press ${2 * i + 2}');
        expect(focused(tester), isTrue);
        expect(tester.widget<DropKey>(key).v.press, 0);
      }
    });
  }

  testWidgets('the key opens the list again once a choice is made', (
    tester,
  ) async {
    await tester.pumpWidget(host(SizedBox(width: 300, child: combobox())));
    await tester.tap(key);
    await tester.pumpAndSettle();
    await tester.tap(list);
    await tester.pumpAndSettle();
    expect(find.text('Lisbon'), findsNothing);
    await tester.tap(key);
    await tester.pumpAndSettle();
    expect(find.text('Lisbon'), findsOneWidget);
  });

  testWidgets('turned off, the key does nothing', (tester) async {
    await tester.pumpWidget(
      host(SizedBox(width: 300, child: combobox(enabled: false))),
    );
    await tester.tap(key, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(list, findsNothing);
  });

  testWidgets('Tab goes from line to line, past the key', (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              combobox(),
              const StreamlineTextField(label: 'From'),
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(
      tester.widget<EditableText>(line.last).focusNode.hasPrimaryFocus,
      isTrue,
    );
  });

  testWidgets('the line and the key say whether the list shows', (
    tester,
  ) async {
    await tester.pumpWidget(host(SizedBox(width: 300, child: combobox())));
    void says(Tristate open) {
      final node = tester.getSemantics(line);
      expect(node.label, 'To');
      expect(node.flagsCollection.isTextField, isTrue);
      expect(node.flagsCollection.isExpanded, open);
      final button = tester.getSemantics(find.bySemanticsLabel('Show menu'));
      expect(button.flagsCollection.isButton, isTrue);
      expect(button.flagsCollection.isExpanded, open);
    }

    says(Tristate.isFalse);
    await tester.tap(key);
    await tester.pumpAndSettle();
    says(Tristate.isTrue);
  });

  testWidgets("a press on a tag input's line reaches it once", (tester) async {
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 300,
          child: StreamlineTagInput<String>(
            label: 'Extras',
            values: const ['Bike'],
            onCreate: (s) => s,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final hit = [
      for (final e in tester.hitTestOnBinding(tester.getCenter(line)).path)
        if (e.target is RenderObject) e.target,
    ];
    expect(hit.length, hit.toSet().length);
    await tester.tap(line);
    await tester.pumpAndSettle();
    expect(focused(tester), isTrue);
  });

  // In a browser a field told of a submit that still has the focus takes no
  // more typing: Enter is heard as the end of editing instead.
  testWidgets('Enter on a closed list is the end of editing, not a submit', (
    tester,
  ) async {
    for (final field in [
      combobox(),
      StreamlineTagInput<String>(
        label: 'Extras',
        values: const ['Bike'],
        onCreate: (s) => s,
        onChanged: (_) {},
      ),
    ]) {
      await tester.pumpWidget(host(SizedBox(width: 300, child: field)));
      final input = tester.widget<RawTextField>(find.byType(RawTextField));
      expect(input.onEditingComplete, isNotNull);
      expect(input.onSubmitted, isNull);
      await tester.tap(line);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(focused(tester), isTrue);
    }
  });
}
