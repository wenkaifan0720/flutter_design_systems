// The calendar with Fluent2Device.windows, as WinUI's CalendarView.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:fluent2_design_ui/src/fluent2_design/components/input/field_core.dart'
    show Fluent2PopoverSurface;
import 'package:fluent2_design_ui/src/fluent2_design/parts/calendar.dart';
import 'package:fluent2_design_ui/src/fluent2_design/parts/windows.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart' show loadFontManifest;

final _today = DateTime(2026, 11, 18);

Future<void> _show(
  WidgetTester t,
  Widget child, {
  Fluent2Device device = Fluent2Device.windows,
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  Size size = const Size(1000, 900),
}) async {
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    Fluent2App(
      device: device,
      brightness: brightness,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Directionality(
            textDirection: direction,
            child: Align(alignment: Alignment.topCenter, child: child),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Widget _calendar({
  DateTime? value,
  RawCalendarUnit unit = RawCalendarUnit.day,
  bool Function(DateTime day)? selectable,
  DateTime? lastDate,
  bool canPick = true,
}) => Fluent2Calendar(
  value: value ?? DateTime(2026, 11, 11),
  today: _today,
  unit: unit,
  selectable: selectable,
  lastDate: lastDate,
  firstDayOfWeek: DateTime.sunday,
  onChanged: canPick ? (_) {} : null,
);

/// The circle of the day, month or year with this [label].
Finder _item(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byType(Fluent2WinCalendarItem),
);

/// What is drawn of it, from the outside: the fill, then the rings.
({Color? fill, List<Color> rings, Color? ink}) _drawn(
  WidgetTester t,
  String label,
) {
  final faces = [
    for (final box in t.widgetList<DecoratedBox>(
      find.descendant(of: _item(label), matching: find.byType(DecoratedBox)),
    ))
      box.decoration as BoxDecoration,
  ];
  return (
    fill: faces.first.color,
    rings: [
      for (final face in faces.skip(1))
        if (face.border case final Border border) border.top.color,
    ],
    ink: t.widget<Text>(find.text(label)).style!.color,
  );
}

bool _struck(WidgetTester t, String label) => find
    .descendant(
      of: _item(label),
      matching: find.byWidgetPredicate(
        (w) => w is CustomPaint && w.size == const Size.square(18),
      ),
    )
    .evaluate()
    .isNotEmpty;

Fluent2ThemeData _theme(WidgetTester t) =>
    t.element(find.byType(Fluent2Calendar)).fluent2Theme;

/// The fill of the surface round the calendar; null without one.
Color? _surface(WidgetTester t) {
  final white = Fluent2WinColors.of(_theme(t)).controlFillColorInputActive;
  return t
      .widgetList<Container>(
        find.descendant(
          of: find.byType(Fluent2Calendar),
          matching: find.byType(Container),
        ),
      )
      .map((box) => (box.decoration as BoxDecoration?)?.color)
      .where((color) => color == white)
      .firstOrNull;
}

void main() {
  setUpAll(() => loadFontManifest(package: 'fluent2_design_ui'));

  for (final brightness in Brightness.values) {
    testWidgets(
      '${brightness.name}: today is filled, the selected day a ring',
      (t) async {
        await _show(t, _calendar(), brightness: brightness);
        final w = Fluent2WinColors.of(_theme(t));
        final a = Fluent2WinAccent.of(_theme(t));
        final today = _drawn(t, '18');
        expect(today.fill, a.fill);
        expect(today.ink, w.textOnAccentFillColorPrimary);
        expect(today.rings, isEmpty);
        final chosen = _drawn(t, '11');
        expect(chosen.fill!.a, 0);
        expect(chosen.ink, a.text);
        expect(chosen.rings, [a.fill]);
        final other = _drawn(t, '12');
        expect(other.fill!.a, 0);
        expect(other.ink, w.textFillColorPrimary);
        expect(other.rings, isEmpty);

        await _show(t, _calendar(value: _today), brightness: brightness);
        final both = _drawn(t, '18');
        expect(both.fill, a.fill);
        expect(both.rings, [a.fill, w.textOnAccentFillColorPrimary]);
      },
    );
  }

  testWidgets('a day is a circle of 40 in 42, a month one of 71', (t) async {
    await _show(t, _calendar());
    expect(t.getSize(find.byType(Fluent2Calendar)).width, 294);
    expect(t.getSize(_item('11')), const Size.square(40));
    expect(
      t.getCenter(_item('12')) - t.getCenter(_item('11')),
      const Offset(42, 0),
    );
    expect(
      t.getCenter(_item('18')) - t.getCenter(_item('11')),
      const Offset(0, 42),
    );
    expect(find.text('Su'), findsOneWidget);

    await _show(
      t,
      _calendar(value: DateTime(2026, 3), unit: RawCalendarUnit.month),
    );
    expect(t.getSize(find.byType(Fluent2Calendar)).width, 294);
    expect(t.getSize(_item('Mar')), const Size.square(71));
    expect(_drawn(t, 'Mar').rings, hasLength(1));
    expect(_drawn(t, 'Nov').fill, Fluent2WinAccent.of(_theme(t)).fill);
  });

  testWidgets('only on Windows', (t) async {
    await _show(t, _calendar(), device: Fluent2Device.web);
    expect(find.byType(Fluent2WinCalendarItem), findsNothing);
    expect(t.getSize(find.byType(Fluent2Calendar)).width, 224);
    expect(_surface(t), isNull);
  });

  testWidgets(
    'a day that can\'t be selected among others has a line through it',
    (t) async {
      await _show(
        t,
        _calendar(
          selectable: (day) => day.weekday != DateTime.sunday,
          lastDate: DateTime(2026, 11, 26),
        ),
      );
      final w = Fluent2WinColors.of(_theme(t));
      expect(_struck(t, '15'), isTrue);
      expect(_drawn(t, '15').ink, w.textFillColorPrimary);
      expect(_struck(t, '16'), isFalse);
      // Past the last day.
      expect(_struck(t, '27'), isFalse);
      expect(_drawn(t, '27').ink, w.textFillColorDisabled);

      // A calendar that is only to look at.
      await _show(t, _calendar(canPick: false));
      expect(_struck(t, '16'), isFalse);
      expect(_drawn(t, '16').ink, w.textFillColorPrimary);
    },
  );

  testWidgets('the mouse and a press change the fill, and the ring fades', (
    t,
  ) async {
    await _show(t, _calendar());
    final w = Fluent2WinColors.of(_theme(t));
    final a = Fluent2WinAccent.of(_theme(t));
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: t.getCenter(_item('12')));
    addTearDown(mouse.removePointer);
    await t.pumpAndSettle();
    expect(_drawn(t, '12').fill, w.subtleFillColorSecondary);
    await mouse.moveTo(t.getCenter(_item('18')));
    await t.pumpAndSettle();
    expect(_drawn(t, '18').fill, a.fillSecondary);
    await mouse.moveTo(t.getCenter(_item('11')));
    await mouse.down(t.getCenter(_item('11')));
    await t.pumpAndSettle();
    expect(_drawn(t, '11').rings, [w.subtleFillColorTertiary]);
    expect(_drawn(t, '11').ink, a.fill);
    await mouse.up();
    await t.pumpAndSettle();
  });

  testWidgets('the heading leads to the months, and its arrows to others', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await _show(t, _calendar());
    // Its name begins where the numbers of the first column stand.
    final calendar = t.getRect(find.byType(Fluent2Calendar));
    expect(t.getTopLeft(find.text('November 2026')).dx, calendar.left + 15);
    await t.tap(find.bySemanticsLabel('Next month'));
    await t.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Previous month'));
    await t.pumpAndSettle();
    await t.tap(find.text('November 2026'));
    await t.pumpAndSettle();
    expect(find.text('2026'), findsOneWidget);
    await t.tap(find.text('Mar'));
    await t.pumpAndSettle();
    expect(find.text('March 2026'), findsOneWidget);
    heard.dispose();
  });

  testWidgets(
    'has a surface on the page, and in a popover that of the popover',
    (t) async {
      await _show(t, _calendar());
      expect(_surface(t), isNotNull);

      await _show(
        t,
        SizedBox(
          width: 320,
          child: Fluent2DatePicker(
            semanticLabel: 'Due date',
            value: _today,
            today: _today,
            onChanged: (_) {},
          ),
        ),
      );
      await t.tap(find.byType(Fluent2DatePicker));
      await t.pumpAndSettle();
      expect(find.byType(Fluent2Calendar), findsOneWidget);
      expect(_surface(t), isNull);
      // From edge to edge, so that the line under the heading reaches them.
      expect(t.getSize(find.byType(Fluent2Calendar)).width, 294);
      expect(t.getSize(find.byType(Fluent2PopoverSurface)).width, 294);
      final white = Fluent2WinColors.of(_theme(t)).controlFillColorInputActive;
      expect(
        find.ancestor(
          of: find.byType(Fluent2Calendar),
          matching: find.byWidgetPredicate(
            (w) => w is ColoredBox && w.color == white,
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('a selected week has the ring, and its days none', (t) async {
    await _show(t, _calendar(unit: RawCalendarUnit.week));
    final a = Fluent2WinAccent.of(_theme(t));
    final rings = t
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(Fluent2CalendarWeek),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .where(
          (face) => face.border != null && face.border!.top.color == a.fill,
        );
    expect(rings, hasLength(1));
    expect(_drawn(t, '11').rings, isEmpty);
    expect(_drawn(t, '11').ink, a.text);
    expect(_drawn(t, '18').fill, a.fill);
  });

  testWidgets('the keyboard has its ring on the day', (t) async {
    await _show(t, _calendar());
    for (var i = 0; i < 4; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      if (find.byType(Fluent2FocusRing).evaluate().isNotEmpty &&
          _focused(t, '11')) {
        break;
      }
    }
    expect(_focused(t, '11'), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(_focused(t, '12'), isTrue);
  });

  testWidgets('a range has its ends in the accent', (t) async {
    final range = RawCalendarController(
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      currentDate: _today,
      mode: RawCalendarMode.range,
      initialMonth: _today,
      selectedRange: RawDateRange(
        DateTime(2026, 11, 9),
        DateTime(2026, 11, 12),
      ),
    );
    addTearDown(range.dispose);
    await _show(
      t,
      SizedBox(
        width: 340,
        child: Fluent2DateRangePicker(
          controller: range,
          months: 1,
          onChanged: (_) {},
        ),
      ),
    );
    final theme = t.element(find.byType(Fluent2DateRangePicker)).fluent2Theme;
    BoxDecoration face(String day) =>
        t
                .widget<Container>(
                  find
                      .ancestor(
                        of: find.text(day),
                        matching: find.byType(Container),
                      )
                      .first,
                )
                .decoration!
            as BoxDecoration;
    expect(face('9').color, Fluent2WinAccent.of(theme).fill);
    expect(face('12').color, Fluent2WinAccent.of(theme).fill);
    expect(
      t.widget<Text>(find.text('10')).style!.color,
      Fluent2WinAccent.of(theme).text,
    );
  });

  for (final direction in TextDirection.values) {
    for (final unit in [RawCalendarUnit.day, RawCalendarUnit.month]) {
      testWidgets(
        '${unit.name}, ${direction.name}: fits with text twice as large and in '
        'a narrow window',
        (t) async {
          await _show(t, _calendar(unit: unit), direction: direction, scale: 2);
          expect(t.takeException(), isNull);
          await _show(
            t,
            _calendar(unit: unit),
            direction: direction,
            size: const Size(300, 700),
          );
          expect(t.takeException(), isNull);
          expect(
            t.getSize(find.byType(Fluent2Calendar)).width,
            lessThanOrEqualTo(300),
          );
        },
      );
    }
  }
}

bool _focused(WidgetTester t, String day) => find
    .descendant(of: _item(day), matching: find.byType(Fluent2FocusRing))
    .evaluate()
    .isNotEmpty;
