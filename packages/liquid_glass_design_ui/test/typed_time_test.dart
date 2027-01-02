import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/typed_time.dart';

final _start = DateTime(2026, 3, 9, 15, 30);

void main() {
  group('digits come in from the right', () {
    for (final (typed, hour, minute, left) in const [
      ('', null, null, ''),
      ('8', 12, 8, '8'),
      ('84', 12, null, '84'),
      ('845', 8, 45, '845'),
      ('8451', 4, 51, '451'),
      ('1297', 12, 7, '7'),
      ('163', 1, null, '163'),
      ('1630', 6, 30, '630'),
      ('0030', 12, 30, '30'),
    ]) {
      test('$typed is $hour and $minute', () {
        final time = TypedTime(typed, h24: false);
        expect((time.hour, time.minute, time.digits), (hour, minute, left));
      });
    }

    test('with hours to 23', () {
      for (final (typed, hour, minute) in const [
        ('8', 0, 8),
        ('1630', 16, 30),
        ('0030', 0, 30),
        ('2430', 4, 30),
      ]) {
        final time = TypedTime(typed, h24: true);
        expect((time.hour, time.minute), (hour, minute), reason: typed);
      }
    });

    test('of one number alone, two of them', () {
      final minute = TypedTime('75', h24: false, only: .minute);
      expect((minute.hour, minute.minute, minute.digits), (null, 5, '5'));
      final hour = TypedTime('11', h24: false, only: .hour);
      expect((hour.hour, hour.minute), (11, null));
    });
  });

  late DateTime now;
  final told = <DateTime>[];
  setUp(() {
    now = _start;
    told.clear();
  });

  Future<void> show(
    WidgetTester t, {
    GlassDatePickerMode mode = .time,
    bool h24 = false,
    bool on = true,
    TextDirection way = .ltr,
    Locale? locale,
  }) async {
    await t.pumpWidget(
      GlassApp(
        locale: locale,
        supportedLocales: [locale ?? const Locale('en', 'US')],
        home: Directionality(
          textDirection: way,
          child: Center(
            child: StatefulBuilder(
              builder: (context, set) => GlassDateWheel(
                mode: mode,
                value: now,
                alwaysUse24HourFormat: h24,
                onChanged: on
                    ? (next) {
                        told.add(next);
                        set(() => now = next);
                      }
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Offset middle(WidgetTester t, double x) =>
      t.getCenter(find.byType(GlassDateWheel)) + Offset(x, 0);
  // The two numbers of a wheel with AM and PM, from the middle.
  const hour = -48.0, minute = 10.0;
  Future<void> tap(
    WidgetTester t,
    double x, {
    PointerDeviceKind kind = .touch,
  }) async {
    await t.tapAt(middle(t, x), kind: kind);
    await t.pumpAndSettle();
  }

  Future<void> type(WidgetTester t, String text) async {
    t.testTextInput.updateEditingValue(
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    await t.pumpAndSettle();
  }

  bool keys(WidgetTester t) => t.testTextInput.isVisible;
  // What is drawn over the chosen row, from left to right.
  List<(String, Color?)> drawn(WidgetTester t) => [
    for (final text in t.widgetList<Text>(
      find.descendant(
        of: find.byType(GlassDateWheel),
        matching: find.byWidgetPredicate(
          (w) => w is Text && w.textSpan != null,
        ),
      ),
    ))
      for (final span in [text.textSpan! as TextSpan])
        span.children == null
            ? (span.text!, span.style?.color)
            : (
                (span.children!.last as TextSpan).text!,
                span.children!.last.style?.color,
              ),
  ];

  final phone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
    'a tap on the middle row brings the number keyboard, both numbers in the accent',
    (t) async {
      for (final at in [hour, minute]) {
        await show(t);
        expect(keys(t), isFalse);
        expect(drawn(t), isEmpty);
        await tap(t, at);
        expect(keys(t), isTrue);
        expect(
          (t.testTextInput.setClientArgs!['inputType'] as Map)['name'],
          'TextInputType.number',
        );
        final [(a, blue), (colon, its), (b, also)] = drawn(t);
        expect((a, colon, b), ('3', ':', '30'));
        expect({blue, its, also}, hasLength(1));
        expect(blue, isNot(const Color(0xFF000000)));
        await tap(t, 0);
        t.testTextInput.hide();
        await t.pumpWidget(const SizedBox());
      }
    },
    variant: phone,
  );

  testWidgets('the wheels go to what is typed', (t) async {
    await show(t);
    await tap(t, minute);
    for (final (typed, text, hour, minute) in const [
      ('8', ['', ':', '8'], 12, 8),
      ('84', ['', ':', '84'], 12, 8),
      ('845', ['8', ':', '45'], 20, 45),
      ('8451', ['4', ':', '51'], 16, 51),
    ]) {
      await type(t, typed);
      expect([for (final (s, _) in drawn(t)) s], text, reason: typed);
      expect((now.hour, now.minute), (hour, minute), reason: typed);
      expect((now.year, now.month, now.day), (2026, 3, 9));
    }
    // The app is told of a new time alone.
    expect(told, [
      for (final (hour, minute) in const [(12, 8), (20, 45), (16, 51)])
        DateTime(2026, 3, 9, hour, minute),
    ]);
  }, variant: phone);

  testWidgets('a second tap takes the number under it alone', (t) async {
    await show(t);
    await tap(t, hour);
    await tap(t, minute);
    expect(keys(t), isTrue);
    final [(_, h), (_, colon), (_, m)] = drawn(t);
    expect(h, colon);
    expect(m, isNot(h));
    await type(t, '5');
    expect((now.hour, now.minute), (15, 5));
    await type(t, '59');
    expect((now.hour, now.minute), (15, 59));
  }, variant: phone);

  testWidgets('a tap beside them ends it, and so does a turn of a wheel', (
    t,
  ) async {
    await show(t);
    await tap(t, minute);
    await type(t, '84');
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(keys(t), isFalse);
    expect(drawn(t), isEmpty);
    expect((now.hour, now.minute), (12, 30));

    await tap(t, hour);
    expect(drawn(t).first.$1, '12');
    await t.dragFrom(middle(t, hour), const Offset(0, -60));
    await t.pumpAndSettle();
    expect(keys(t), isFalse);
    expect(now.hour, 13);
  }, variant: phone);

  testWidgets('with a date beside it, and hours to 23', (t) async {
    await show(t, mode: .dateAndTime, h24: true);
    await t.tapAt(t.getCenter(find.byType(EditableText)) + const Offset(30, 0));
    await t.pumpAndSettle();
    await type(t, '0905');
    expect(now, DateTime(2026, 3, 9, 9, 5));
  }, variant: phone);

  testWidgets('in the small glass of a date picker, which stays', (t) async {
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassDatePicker(
              mode: .time,
              value: now,
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              alwaysUse24HourFormat: false,
              onChanged: (next) => set(() => now = next),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.textContaining('3:30'));
    await t.pumpAndSettle();
    await tap(t, minute);
    expect(keys(t), isTrue);
    await type(t, '1105');
    expect((now.hour, now.minute), (23, 5));
    expect(find.byType(GlassDateWheel), findsOneWidget);
    await t.tapAt(const Offset(20, 20));
    await t.pumpAndSettle();
    expect(keys(t), isFalse);
  }, variant: phone);

  testWidgets('a date has no digits to type, nor what can’t be used', (
    t,
  ) async {
    await show(t, mode: .date);
    await tap(t, 0);
    expect(keys(t), isFalse);
    await show(t, on: false);
    await tap(t, minute);
    expect(keys(t), isFalse);
  }, variant: phone);

  testWidgets('a mouse leaves it to the keyboard', (t) async {
    await show(t);
    await t.tap(find.text('30'), kind: .mouse);
    await t.pumpAndSettle();
    expect(keys(t), isFalse);
    expect(drawn(t), isEmpty);
    await t.sendKeyEvent(LogicalKeyboardKey.digit4);
    await t.sendKeyEvent(LogicalKeyboardKey.digit5);
    await t.pumpAndSettle();
    expect(now.minute, 45);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a screen reader hears the wheels as before', (t) async {
    final semantics = t.ensureSemantics();
    await show(t);
    final before = t.getSemantics(find.byType(GlassDateWheel)).toStringDeep();
    expect(
      find.semantics.byPredicate((node) => node.flagsCollection.isTextField),
      findsNothing,
    );
    await tap(t, minute);
    expect(
      t.getSemantics(find.byType(GlassDateWheel)).toStringDeep().length,
      before.length,
    );
    semantics.dispose();
  }, variant: phone);
}
