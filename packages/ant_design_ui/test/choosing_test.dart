// What a reader chooses with a finger, a mouse or the keys: what is chosen, what
// closes, where the focus goes.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// A part whose value a test follows.
class _Held<T> extends StatefulWidget {
  const _Held(this.first, this.builder);

  final T first;
  final Widget Function(T value, ValueChanged<T> onChanged) builder;

  @override
  State<_Held<T>> createState() => _HeldState<T>();
}

class _HeldState<T> extends State<_Held<T>> {
  late T value = widget.first;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (to) => setState(() => value = to));
}

T _value<T>(WidgetTester tester) =>
    tester.state<_HeldState<T>>(find.byType(_Held<T>)).value;

bool _ringed(WidgetTester tester, Finder within) => tester
    .widgetList<AntSurface>(
      find.descendant(of: within, matching: find.byType(AntSurface)),
    )
    .any((surface) => surface.face.focus);

void _none(double value) {}

Widget _stages(AntFormFactor form) => _Held<String?>(
  null,
  (value, onChanged) => AntSelect<String>(
    labelText: 'Stage',
    hintText: 'Choose a stage',
    value: value,
    onChanged: onChanged,
    options: const [
      AntSelectOption(value: 'Research', label: 'Research'),
      AntSelectOption(value: 'Design', label: 'Design'),
    ],
  ),
);

void main() {
  setUpAll(loadFonts);

  testWidgets('a select takes the row that is pressed and closes', (
    tester,
  ) async {
    await show(tester, _stages(AntFormFactor.desktop));
    await tester.tap(find.byType(AntSelect<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design').last);
    await tester.pumpAndSettle();
    expect(_value<String?>(tester), 'Design');
    expect(find.text('Research'), findsNothing);
  });

  testWidgets('a select is used by the keys alone', (tester) async {
    await show(tester, _stages(AntFormFactor.desktop));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.text('Research'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_value<String?>(tester), 'Design');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Research'), findsNothing);
    expect(_value<String?>(tester), 'Design');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on a phone a select turns a wheel, and Cancel keeps what was', (
    tester,
  ) async {
    await show(
      tester,
      _stages(AntFormFactor.mobile),
      theme: AntThemeData.light(formFactor: AntFormFactor.mobile),
    );
    for (final (button, value) in [('Cancel', null), ('OK', 'Design')]) {
      await tester.tap(find.text('Choose a stage'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(AntPicker), const Offset(0, -60));
      await tester.pumpAndSettle();
      await tester.tap(find.text(button));
      await tester.pumpAndSettle();
      expect(_value<String?>(tester), value);
      expect(find.byType(AntPicker), findsNothing);
    }
  });

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('wheels opened with a ${kind.name} show no ring until a key', (
      tester,
    ) async {
      await show(
        tester,
        _stages(AntFormFactor.mobile),
        theme: AntThemeData.light(formFactor: AntFormFactor.mobile),
      );
      await tester.tap(find.text('Choose a stage'), kind: kind);
      await tester.pumpAndSettle();
      final wheels = find.byType(AntPicker);
      expect(wheels, findsOneWidget);
      expect(_ringed(tester, wheels), isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_ringed(tester, wheels), isTrue);
    });
  }

  testWidgets('wheels an app opens itself show no ring until a key', (
    tester,
  ) async {
    await show(
      tester,
      Builder(
        builder: (context) => GestureDetector(
          onTap: () => showAntPicker(
            context: context,
            selection: const [1],
            columns: [
              AntPickerColumn(itemCount: 4, itemLabel: (row) => 'Row $row'),
            ],
          ),
          child: const Text('Open'),
        ),
      ),
      theme: AntThemeData.light(formFactor: AntFormFactor.mobile),
    );
    await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(_ringed(tester, find.byType(AntPicker)), isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_ringed(tester, find.byType(AntPicker)), isTrue);
  });

  testWidgets(
    'on a phone OK takes the date or the time, and closes the wheels',
    (tester) async {
      final phone = AntThemeData.light(formFactor: AntFormFactor.mobile);
      await show(
        tester,
        _Held<DateTime?>(
          DateTime(2026, 3, 4),
          (value, onChanged) => AntDatePicker(
            value: value,
            firstDate: DateTime(2020),
            lastDate: DateTime(2030),
            onChanged: onChanged,
          ),
        ),
        theme: phone,
      );
      await tester.tap(find.text('Mar 4, 2026'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(_value<DateTime?>(tester), DateTime(2027, 3, 4));
      expect(find.byType(AntPicker), findsNothing);

      await show(
        tester,
        _Held<AntTimeOfDay?>(
          const AntTimeOfDay(hour: 9, minute: 30),
          (value, onChanged) => AntTimePicker(
            value: value,
            alwaysUse24HourFormat: true,
            onChanged: onChanged,
          ),
        ),
        theme: phone,
      );
      await tester.tap(find.text('09:30'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.byType(AntPicker), findsNothing);
    },
  );

  testWidgets('a date is typed, or taken from the calendar', (tester) async {
    await show(
      tester,
      _Held<DateTime?>(
        DateTime(2026, 12, 15),
        (value, onChanged) => AntDatePicker(
          labelText: 'Due',
          value: value,
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: onChanged,
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(_value<DateTime?>(tester), DateTime(2026, 1, 15));
    await tester.tap(find.byType(AntDatePicker));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(_value<DateTime?>(tester), DateTime(2026, 1, 20));
    expect(find.byType(AntCalendar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets(
    "a press on a field's button opens the calendar once, and the key "
    'on it takes the focus in',
    (tester) async {
      await show(
        tester,
        AntDatePicker(
          labelText: 'Due',
          value: DateTime(2026, 12, 15),
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
          onChanged: (_) {},
        ),
      );
      final button = find.descendant(
        of: find.byType(AntDatePicker),
        matching: find.byType(AntIcon),
      );
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        await tester.tap(button, kind: kind, warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.byType(AntCalendar), findsOneWidget, reason: kind.name);
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
        expect(find.byType(AntCalendar), findsNothing);
      }
      final semantics = tester.ensureSemantics();
      tester.semantics.tap(find.semantics.byLabel('Select date'));
      await tester.pumpAndSettle();
      expect(find.byType(AntCalendar), findsOneWidget);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a tree checks a folder with all that is in it', (tester) async {
    final folders = AntTreeController<String>(
      roots: const ['Films'],
      childrenOf: (node) =>
          node == 'Films' ? const ['Harbour', 'Studio'] : const [],
    )..expandAll();
    addTearDown(folders.dispose);
    await show(
      tester,
      _Held<Set<String>>(
        const {'Harbour'},
        (value, onChanged) => AntTree<String>(
          controller: folders,
          labelOf: (node) => node,
          checked: value,
          onCheckedChanged: onChanged,
        ),
      ),
    );
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Films, Selected: 1 of 2'), findsOneWidget);
    // A press on the name of one checks it too.
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    expect(_value<Set<String>>(tester), {'Harbour', 'Studio'});
    expect(find.bySemanticsLabel('Studio, Selected'), findsOneWidget);
    await tester.tap(find.text('Studio'));
    await tester.pumpAndSettle();
    expect(_value<Set<String>>(tester), {'Harbour'});
    await tester.tapAt(
      tester.getRect(find.byType(AntCheckbox).first).centerLeft +
          const Offset(8, 0),
    );
    await tester.pumpAndSettle();
    expect(_value<Set<String>>(tester), {'Harbour', 'Studio'});
    semantics.dispose();
  });

  testWidgets('the cross of a tag is reached beyond what it draws', (
    tester,
  ) async {
    var closed = 0;
    for (final form in AntFormFactor.values) {
      for (final direction in TextDirection.values) {
        closed = 0;
        await show(
          tester,
          AntTag(onClose: () => closed++, child: const Text('Draft')),
          theme: AntThemeData.light(formFactor: form),
          direction: direction,
        );
        final tag = tester.getRect(find.byType(AntTag));
        final ltr = direction == TextDirection.ltr;
        await tester.tapAt(
          ltr
              ? tag.topRight + const Offset(-2, 2)
              : tag.topLeft + const Offset(2, 2),
        );
        await tester.tapAt(tag.center + Offset(ltr ? -18 : 18, 0));
        expect(closed, 1, reason: '${form.name}, ${direction.name}');
      }
    }
  });

  testWidgets('stars show what a press would give under a pointer', (
    tester,
  ) async {
    await show(tester, const AntRate(value: 4, onChanged: _none));
    final box = tester.getRect(find.byType(AntRate));
    Offset star(int i) =>
        Offset(box.left + box.width * (i + 0.5) / 5, box.center.dy + 2);
    Future<int> gold() async {
      var count = 0;
      for (var i = 0; i < 5; i++) {
        final colour = await pixel(tester, star(i));
        if (colour.r - colour.b > 0.3) count++;
      }
      return count;
    }

    expect(await gold(), 4);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(star(1));
    await tester.pumpAndSettle();
    expect(await gold(), 2);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(await gold(), 4);
    await mouse.removePointer();
  });

  testWidgets('a number is stepped within its bounds', (tester) async {
    await show(
      tester,
      _Held<double?>(
        9,
        (value, onChanged) => AntInputNumber(
          labelText: 'Hours',
          value: value,
          max: 10,
          controls: AntNumberControls.sides,
          onChanged: onChanged,
        ),
      ),
    );
    final more = find.byWidgetPredicate(
      (widget) => widget is AntIcon && widget.icon == AntIcons.plusOutlined,
    );
    await tester.tap(more);
    await tester.pumpAndSettle();
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(_value<double?>(tester), 10);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(_value<double?>(tester), 9);
  });
}
