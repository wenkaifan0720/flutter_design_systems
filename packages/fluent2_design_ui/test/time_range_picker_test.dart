// A range of times: two lists, the end's with the length of each choice, over midnight, and never the same time twice.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2OptionRow;
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

RawTimeOfDay _at(int hour, [int minute = 0]) =>
    RawTimeOfDay(hour: hour, minute: minute);

final _day = RawTimeRange(_at(9), _at(17, 30));
final _night = RawTimeRange(_at(22), _at(6));

void main() {
  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  final chosen = <RawTimeRange>[];
  setUp(chosen.clear);

  Future<void> show(
    WidgetTester t, {
    RawTimeRange? value,
    bool enabled = true,
    bool takes = true,
    bool? use24Hour = true,
    bool invalid = false,
    int minuteStep = 30,
    Fluent2Device? device,
    Brightness brightness = Brightness.light,
    Locale locale = const Locale('en'),
    TextDirection? direction,
    Size window = const Size(1000, 900),
    double? width = 440,
    double textScale = 1,
    Widget Function(Widget picker)? around,
  }) async {
    t.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    var now = value;
    final picker = StatefulBuilder(
      builder: (context, update) => Fluent2TimeRangePicker(
        semanticLabel: 'Working hours',
        value: now,
        minuteStep: minuteStep,
        use24Hour: use24Hour,
        invalid: invalid,
        onChanged: enabled
            ? (range) => update(() {
                if (takes) now = range;
                chosen.add(range);
              })
            : null,
      ),
    );
    await t.pumpWidget(
      Fluent2App(
        key: UniqueKey(),
        device: device,
        brightness: brightness,
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: width,
              child: around?.call(picker) ?? picker,
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  final start = find.byType(Fluent2Select<RawTimeOfDay>).first;
  final end = find.byType(Fluent2Select<RawTimeOfDay>).last;
  List<Fluent2Option<RawTimeOfDay>> options(WidgetTester t, Finder field) =>
      t.widget<Fluent2Select<RawTimeOfDay>>(field).options;

  Future<void> choose(WidgetTester t, Finder field, String text) async {
    await t.tap(field);
    await t.pumpAndSettle();
    final option = find
        .descendant(
          of: find.byType(Fluent2OptionRow),
          matching: find.text(text),
        )
        .last;
    await t.ensureVisible(option);
    await t.pumpAndSettle();
    await t.tap(option);
    await t.pumpAndSettle();
  }

  testWidgets('shows both times and the length', (t) async {
    await show(t, value: _day);
    expect(
      find.descendant(of: start, matching: find.text('09:00')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: end, matching: find.text('17:30')),
      findsOneWidget,
    );
    expect(find.text('8 hr 30 min'), findsOneWidget);
    await show(t, value: _night);
    expect(find.text('8 hr · next day'), findsOneWidget);
    await show(t, value: _day, use24Hour: false);
    expect(find.text('9:00 AM'), findsOneWidget);
    expect(find.text('5:30 PM'), findsOneWidget);
  });

  testWidgets('the end begins after the start and says how long it is', (
    t,
  ) async {
    await show(t, value: RawTimeRange(_at(9), _at(10)));
    final ends = options(t, end);
    expect(ends, hasLength(47));
    expect((ends.first.label, ends.first.secondary), ('09:30', '30 min'));
    expect((ends[28].label, ends[28].secondary), ('23:30', '14 hr 30 min'));
    expect((ends[29].label, ends[29].secondary), ('00:00', '15 hr · next day'));
    expect(
      (ends.last.label, ends.last.secondary),
      ('08:30', '23 hr 30 min · next day'),
    );
    expect(options(t, start).first.label, '00:00');
    expect(options(t, start).every((o) => o.secondary == null), isTrue);

    await choose(t, end, '12:30');
    expect(chosen.single, RawTimeRange(_at(9), _at(12, 30)));
    expect(find.text('3 hr 30 min'), findsOneWidget);
    await choose(t, end, '02:00');
    expect(chosen.last, RawTimeRange(_at(9), _at(2)));
    expect(find.text('17 hr · next day'), findsOneWidget);
  });

  testWidgets('a start that passes the end takes it along', (t) async {
    await show(t, value: RawTimeRange(_at(9), _at(10)));
    await choose(t, start, '08:00');
    expect(chosen.last, RawTimeRange(_at(8), _at(10)));
    await choose(t, start, '11:30');
    expect(chosen.last, RawTimeRange(_at(11, 30), _at(13, 30)));
  });

  testWidgets('from empty, the app hears of it with both times', (t) async {
    for (final (first, second) in [(start, end), (end, start)]) {
      chosen.clear();
      await show(t);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('End'), findsOneWidget);
      await choose(t, first, first == start ? '08:00' : '12:00');
      expect(chosen, isEmpty);
      expect(
        find.descendant(
          of: first,
          matching: find.text(first == start ? '08:00' : '12:00'),
        ),
        findsOneWidget,
      );
      await choose(t, second, second == start ? '08:00' : '12:00');
      expect(chosen, [RawTimeRange(_at(8), _at(12))]);
      expect(find.text('4 hr'), findsOneWidget);
    }
  });

  testWidgets('a start at the end that was chosen first leaves it empty', (
    t,
  ) async {
    await show(t);
    await choose(t, end, '12:00');
    await choose(t, start, '12:00');
    expect(chosen, isEmpty);
    expect(find.text('End'), findsOneWidget);
    await choose(t, end, '13:00');
    expect(chosen, [RawTimeRange(_at(12), _at(13))]);
  });

  testWidgets('shows what the app has, not what it refused', (t) async {
    await show(t, takes: false);
    await choose(t, start, '08:00');
    await choose(t, end, '12:00');
    expect(chosen, hasLength(1));
    expect(find.text('End'), findsOneWidget);
    await show(t, value: _day, takes: false);
    await choose(t, end, '12:00');
    expect(find.text('17:30'), findsOneWidget);
  });

  testWidgets('cleared by the app it is empty again', (t) async {
    final value = ValueNotifier<RawTimeRange?>(null);
    addTearDown(value.dispose);
    await show(
      t,
      around: (_) => ValueListenableBuilder(
        valueListenable: value,
        builder: (context, now, _) => Fluent2TimeRangePicker(
          value: now,
          use24Hour: true,
          onChanged: (range) => value.value = range,
        ),
      ),
    );
    await choose(t, start, '08:00');
    await choose(t, end, '12:00');
    expect(value.value, RawTimeRange(_at(8), _at(12)));
    value.value = null;
    await t.pumpAndSettle();
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('End'), findsOneWidget);
  });

  testWidgets('the same time twice from the app is an error', (t) async {
    await show(t, value: RawTimeRange(_at(9), _at(9)));
    expect(find.text('The start and the end are the same'), findsOneWidget);
    expect(find.text('09:00'), findsNWidgets(2));
    expect(options(t, end).first.enabled, isFalse);
    for (final field in [start, end]) {
      expect(t.widget<Fluent2Select<RawTimeOfDay>>(field).invalid, isTrue);
    }
    await choose(t, end, '10:00');
    expect(chosen, [RawTimeRange(_at(9), _at(10))]);
    expect(find.text('1 hr'), findsOneWidget);
  });

  testWidgets('a time between the steps is in both lists', (t) async {
    await show(t, value: RawTimeRange(_at(9, 10), _at(17, 50)), minuteStep: 60);
    expect(options(t, start).map((o) => o.label), contains('09:10'));
    final ends = options(t, end).map((o) => o.label).toList();
    expect(ends.first, '10:00');
    expect(ends, contains('17:50'));
    expect(ends, isNot(contains('09:10')));
  });

  testWidgets('keys alone choose both times', (t) async {
    await show(t, value: RawTimeRange(_at(9), _at(10)));
    Future<void> key(LogicalKeyboardKey key) async {
      await t.sendKeyEvent(key);
      await t.pumpAndSettle();
    }

    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.arrowDown);
    await key(LogicalKeyboardKey.enter);
    expect(chosen.last, RawTimeRange(_at(9, 30), _at(10)));
    await key(LogicalKeyboardKey.tab);
    await key(LogicalKeyboardKey.enter);
    await key(LogicalKeyboardKey.end);
    await key(LogicalKeyboardKey.enter);
    expect(chosen.last, RawTimeRange(_at(9, 30), _at(9)));
  });

  testWidgets('a screen reader hears its name, each time and the length', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await show(t, value: _night);
    expect(find.bySemanticsLabel('Working hours'), findsOneWidget);
    for (final (field, name, time) in [
      (start, 'Start', '22:00'),
      (end, 'End', '06:00'),
    ]) {
      expect(
        t.getSemantics(
          find.descendant(of: field, matching: find.bySemanticsLabel(name)),
        ),
        isSemantics(label: name, value: time, isButton: true),
      );
    }
    expect(
      t.getSemantics(find.text('8 hr · next day')),
      isSemantics(label: '8 hr · next day', isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('turned off, no list opens', (t) async {
    await show(t, value: _day, enabled: false);
    for (final field in [start, end]) {
      await t.tap(field, warnIfMissed: false);
      await t.pumpAndSettle();
      expect(find.byType(Fluent2OptionRow), findsNothing);
    }
  });

  testWidgets('a length in the list is never cut', (t) async {
    for (final device in Fluent2Device.values) {
      for (final width in [440.0, 320.0]) {
        await show(t, value: _night, width: width, device: device);
        await t.tap(end);
        await t.pumpAndSettle();
        for (final paragraph in t.renderObjectList<RenderParagraph>(
          find.descendant(
            of: find.byType(Fluent2OptionRow),
            matching: find.byType(RichText),
          ),
        )) {
          expect(
            paragraph.didExceedMaxLines,
            isFalse,
            reason: '${paragraph.text.toPlainText()} $device $width',
          );
        }
      }
    }
  });

  testWidgets('the scroll bar is clear of the lengths', (t) async {
    await show(t, value: _day, device: Fluent2Device.web);
    await t.tap(end);
    await t.pumpAndSettle();
    final list = t.getRect(
      find
          .ancestor(
            of: find.byType(Fluent2OptionRow).first,
            matching: find.byType(SingleChildScrollView),
          )
          .first,
    );
    // A bar of 6, 3 from the edge.
    final length = find.descendant(
      of: find.byType(Fluent2OptionRow),
      matching: find.text('8 hr 30 min'),
    );
    expect(t.getRect(length).right, lessThan(list.right - 9));
  });

  testWidgets('on a phone its label stands as over other fields', (t) async {
    double gap(Type part) {
      final field = find.ancestor(
        of: find.byType(part),
        matching: find.byType(Fluent2FormField),
      );
      return t.getTopLeft(find.byType(part)).dy - t.getTopLeft(field).dy;
    }

    await show(
      t,
      value: _day,
      device: Fluent2Device.mobile,
      window: const Size(390, 800),
      width: 358,
      around: (picker) => Column(
        children: [
          Fluent2FormField(
            labelText: 'Hours',
            child: Fluent2TimeRangePicker(value: _day, onChanged: (_) {}),
          ),
          Fluent2FormField(
            labelText: 'Starts',
            child: Fluent2TimePicker(onChanged: (_) {}),
          ),
          const Fluent2FormField(labelText: 'Name', child: Fluent2TextField()),
        ],
      ),
    );
    expect(gap(Fluent2TimeRangePicker), gap(Fluent2TextField));
    expect(gap(Fluent2TimePicker), gap(Fluent2TextField));
  });

  testWidgets('both fields show an error', (t) async {
    await show(t, value: _day, invalid: true);
    for (final field in [start, end]) {
      expect(t.widget<Fluent2Select<RawTimeOfDay>>(field).invalid, isTrue);
    }
  });

  testWidgets('side by side where there is room, else one below the other', (
    t,
  ) async {
    await show(t, value: _day);
    expect(t.getTopLeft(start).dy, t.getTopLeft(end).dy);
    expect(t.getSize(start), t.getSize(end));
    expect(t.getTopRight(end).dx - t.getTopLeft(start).dx, 320);
    // A phone.
    await show(t, value: _day, window: const Size(390, 800), width: 358);
    expect(t.getTopLeft(start).dy, t.getTopLeft(end).dy);
    expect(t.getTopLeft(start).dx, 16);
    expect(t.getTopRight(end).dx, 374);
    // Large text.
    await show(
      t,
      value: _day,
      use24Hour: false,
      window: const Size(390, 800),
      width: 358,
      textScale: 2,
    );
    expect(t.getTopLeft(end).dy, greaterThan(t.getBottomLeft(start).dy));
    expect(t.getSize(start).width, 358);
  });

  testWidgets('in a form it is as wide as the other fields', (t) async {
    await show(
      t,
      value: _day,
      width: null,
      around: (picker) => Fluent2FormSection(
        children: [
          Fluent2FormField(labelText: 'Working hours', child: picker),
          const Fluent2FormField(labelText: 'Name', child: Fluent2TextField()),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    final own = t.getRect(find.byType(Fluent2TimeRangePicker));
    final other = t.getRect(find.byType(Fluent2TextField));
    expect((own.left, own.right), (other.left, other.right));
  });

  testWidgets('right to left the start is at the right', (t) async {
    await show(t, value: _day, locale: const Locale('ar'));
    expect(t.getTopLeft(start).dx, greaterThan(t.getTopRight(end).dx));
    expect(t.takeException(), isNull);
  });

  testWidgets('on a phone each list is in a sheet', (t) async {
    for (final device in [null, Fluent2Device.mobile]) {
      chosen.clear();
      await show(
        t,
        value: _day,
        device: device,
        window: const Size(390, 800),
        width: 358,
      );
      await t.tap(end);
      await t.pumpAndSettle();
      expect(find.byType(Fluent2SheetShell), findsOneWidget);
      await t.tap(find.text('18:00').last);
      await t.pumpAndSettle();
      expect(chosen, [RawTimeRange(_at(9), _at(18))]);
      expect(find.byType(Fluent2SheetShell), findsNothing);
    }
  });

  testWidgets('has room with large text, in every language and design', (
    t,
  ) async {
    for (final device in Fluent2Device.values) {
      for (final locale in RawWidgetsLocalizations.supportedLocales) {
        for (final width in [358.0, 288.0]) {
          await show(
            t,
            value: _night,
            locale: locale,
            device: device,
            window: Size(width + 32, 800),
            width: width,
            textScale: 2,
            use24Hour: false,
          );
          expect(t.takeException(), isNull, reason: '$locale $device $width');
        }
      }
    }
  });
}
