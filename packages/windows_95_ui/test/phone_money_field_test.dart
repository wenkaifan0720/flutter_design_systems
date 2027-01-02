// A phone number and an amount of money, by mouse, finger, keys and screen reader.
import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/ui_core.dart' show RawCommandPalette;

import 'app.dart';

void main() {
  const london = RawPhoneNumber('+442079460018');

  Future<void> show(
    WidgetTester t,
    Widget Function(StateSetter setState) child, {
    Size window = const Size(900, 700),
    Locale locale = const Locale('en'),
    double textScale = 1,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = window;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      Win95App(
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [
          RawCountryNamesDelegate(),
          RawCurrencyNamesDelegate(),
        ],
        home: Padding(
          padding: const EdgeInsets.all(16),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 360,
              child: StatefulBuilder(builder: (_, setState) => child(setState)),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder text(String words) => find.text(words);
  TextEditingValue value(WidgetTester t, [int at = 0]) => t
      .widgetList<EditableText>(find.byType(EditableText))
      .elementAt(at)
      .controller
      .value;

  // Every name a screen reader finds.
  List<String> heard(WidgetTester t) {
    final all = <String>[];
    void walk(SemanticsNode node) {
      if (node.label.isNotEmpty) all.add(node.label);
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return all;
  }

  testWidgets(
    'the country is found by its name, and the focus goes back to the number',
    (t) async {
      RawPhoneNumber? phone = london;
      await show(
        t,
        (setState) => Win95PhoneField(
          labelText: 'Phone:',
          value: phone,
          onChanged: (number) => setState(() => phone = number),
        ),
        window: debugDefaultTargetPlatformOverride == TargetPlatform.android
            ? const Size(390, 800)
            : const Size(900, 700),
      );
      expect(value(t).text, '20 7946 0018');
      await t.tap(text('GB +44'));
      await t.pumpAndSettle();
      // The search field has the keyboard as the list opens.
      expect(find.byType(EditableText), findsNWidgets(2));
      t.testTextInput.enterText('germ');
      await t.pumpAndSettle();
      expect(text('Germany'), findsOneWidget);
      expect(text('France'), findsNothing);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(find.byType(EditableText), findsOneWidget);
      expect(text('DE +49'), findsOneWidget);
      expect(phone?.number, '+492079460018');
      expect(
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isTrue,
      );
      expect(t.takeException(), isNull);
    },
    variant: both,
  );

  testWidgets('in a low window the list of countries gets shorter', (t) async {
    await show(
      t,
      (_) => Win95PhoneField(value: london, onChanged: (_) {}),
      window: const Size(400, 200),
    );
    await t.tap(text('GB +44'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    // Only the list scrolls, and its end is in the window.
    final scrolling = find
        .byWidgetPredicate(
          (widget) => widget is Scrollable && widget.axis == Axis.vertical,
        )
        .evaluate()
        .where(
          (element) =>
              ((element as StatefulElement).state as ScrollableState)
                  .position
                  .maxScrollExtent >
              0,
        );
    expect(scrolling, hasLength(1));
    expect(
      t.getRect(find.byWidget(scrolling.single.widget)).bottom,
      lessThan(200),
    );
    expect(t.takeException(), isNull);
  }, variant: desktop);

  testWidgets('Enter in a list that has just opened changes nothing', (
    t,
  ) async {
    RawPhoneNumber? phone = london;
    RawMoney? rate = const RawMoney(8500, 'USD');
    await show(
      t,
      (setState) => Column(
        children: [
          Win95PhoneField(
            value: phone,
            onChanged: (value) => setState(() => phone = value),
          ),
          Win95MoneyField(
            value: rate,
            currencies: const ['EUR', 'GBP', 'USD'],
            onChanged: (value) => setState(() => rate = value),
          ),
        ],
      ),
    );
    for (final button in ['GB +44', r'$']) {
      Focus.of(t.element(text(button))).requestFocus();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(text(button), findsOneWidget);
      if (button == 'GB +44') {
        // The search takes Enter from the keyboard's own action.
        await t.testTextInput.receiveAction(TextInputAction.done);
      } else {
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      }
      await t.pumpAndSettle();
    }
    expect(phone, london);
    expect(rate, const RawMoney(8500, 'USD'));
  }, variant: desktop);

  testWidgets('one press of the mouse opens the list of currencies and '
      'chooses in it', (t) async {
    RawMoney? rate = const RawMoney(123450, 'EUR');
    await show(
      t,
      (setState) => Win95MoneyField(
        labelText: 'Hourly rate:',
        value: rate,
        currencies: const ['EUR', 'GBP'],
        onChanged: (money) => setState(() => rate = money),
      ),
    );
    expect(value(t).text, '1,234.50');
    final mouse = await t.startGesture(
      t.getCenter(text('€')),
      kind: PointerDeviceKind.mouse,
    );
    await t.pumpAndSettle();
    await mouse.moveTo(t.getCenter(text('British Pound')));
    await t.pumpAndSettle();
    await mouse.up();
    await t.pumpAndSettle();
    expect(rate, const RawMoney(123450, 'GBP'));
    expect(text('£'), findsOneWidget);
    expect(text('British Pound'), findsNothing);
  }, variant: desktop);

  testWidgets('the list of currencies is as wide as its longest name', (
    t,
  ) async {
    await show(
      t,
      (_) => Win95MoneyField(
        value: const RawMoney(8500, 'EUR'),
        currencies: const ['EUR', 'GBP', 'BAM'],
        onChanged: (_) {},
      ),
    );
    await t.tap(text('€'));
    await t.pumpAndSettle();
    final names = t.renderObjectList<RenderParagraph>(
      find.descendant(
        of: find.textContaining(' '),
        matching: find.byType(RichText),
      ),
    );
    expect(names.length, greaterThan(1));
    for (final name in names) {
      expect(name.didExceedMaxLines, isFalse, reason: name.text.toPlainText());
    }
  }, variant: both);

  testWidgets('a country is found by its code and by its calling code', (
    t,
  ) async {
    await show(
      t,
      (_) => Win95PhoneField(
        labelText: 'Phone:',
        value: london,
        onChanged: (_) {},
      ),
    );
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    for (final (query, name) in [
      ('de', 'Germany'),
      ('+81', 'Japan'),
      ('81', 'Japan'),
      ('united k', 'United Kingdom'),
    ]) {
      t.testTextInput.enterText(query);
      await t.pumpAndSettle();
      final codes = find.descendant(
        of: find.byType(RawCommandPalette),
        matching: find.byWidgetPredicate(
          (w) => w is Text && (w.data ?? '').startsWith('+'),
        ),
      );
      expect(
        t.getCenter(text(name)).dy,
        closeTo(t.getCenter(codes.first).dy, 3),
        reason: '$query: $name is the first',
      );
    }
    // The codes end on one line, as the names begin on one.
    t.testTextInput.enterText('un');
    await t.pumpAndSettle();
    expect({
      for (final code in ['+44', '+1']) t.getTopRight(text(code).last).dx,
    }, hasLength(1));
    expect({
      for (final name in ['United Kingdom', 'United States'])
        t.getTopLeft(text(name)).dx,
    }, hasLength(1));
  }, variant: both);

  testWidgets('a screen reader hears names, not codes and signs', (t) async {
    final semantics = t.ensureSemantics();
    await show(
      t,
      (_) => Column(
        children: [
          Win95PhoneField(
            labelText: 'Phone:',
            value: london,
            onChanged: (_) {},
          ),
          Win95MoneyField(
            labelText: 'Hourly rate:',
            value: const RawMoney(8500, 'EUR'),
            onChanged: (_) {},
          ),
          Win95MoneyField(
            labelText: 'Budget:',
            value: const RawMoney(8500, 'EUR'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ],
      ),
    );
    final names = heard(t);
    expect(
      t.getSemantics(find.bySemanticsLabel('Country')),
      isSemantics(value: 'United Kingdom, +44', isButton: true),
    );
    expect(names, contains('Phone:'));
    expect(names, contains('Hourly rate:\nEuro'));
    expect(names.where((name) => name.startsWith('Currency')), hasLength(1));
    expect(names.join(), isNot(contains('GB +44')));
    expect(names.join(), isNot(contains('€')));
    semantics.dispose();
  }, variant: both);

  testWidgets('the sign stands where the language has it', (t) async {
    for (final (language, before) in [
      ('en', true),
      ('de', false),
      ('ar', true),
      ('fa', true),
    ]) {
      for (final currencies in const [
        ['EUR'],
        ['EUR', 'GBP'],
      ]) {
        await show(
          t,
          locale: Locale(language),
          (_) => Win95MoneyField(
            labelText: 'x',
            value: const RawMoney(8500, 'EUR'),
            currencies: currencies,
            onChanged: (_) {},
          ),
        );
        expect(
          t.getCenter(text('€')).dx < t.getCenter(find.byType(EditableText)).dx,
          before,
          reason: '$language $currencies',
        );
        final field = t.getRect(find.byType(Win95MoneyField));
        final sign = t.getRect(text('€'));
        expect(
          before ? sign.left - field.left : field.right - sign.right,
          inInclusiveRange(4, 24),
          reason: '$language $currencies, at the edge',
        );
      }
    }
  }, variant: desktop);

  testWidgets('a number is read from left to right in Arabic too, and the list '
      'is in Arabic', (t) async {
    await show(
      t,
      locale: const Locale('ar'),
      (_) => Win95PhoneField(
        labelText: 'الهاتف',
        value: london,
        onChanged: (_) {},
      ),
    );
    final number = find.byType(EditableText);
    expect(t.getCenter(text('GB +44')).dx, lessThan(t.getCenter(number).dx));
    expect(Directionality.of(t.element(number)), TextDirection.ltr);
    // The label stays at the right.
    expect(t.getTopRight(text('الهاتف')).dx, greaterThan(600));
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    expect(text('ألمانيا'), findsNothing);
    t.testTextInput.enterText('ألم');
    await t.pumpAndSettle();
    expect(text('ألمانيا'), findsOneWidget);
    expect(
      t.getCenter(text('ألمانيا')).dx,
      greaterThan(t.getCenter(text('+49')).dx),
    );
  }, variant: desktop);

  testWidgets('in a narrow column with large text nothing is cut off', (
    t,
  ) async {
    await show(
      t,
      window: const Size(320, 800),
      textScale: 2,
      (_) => Column(
        children: [
          Win95PhoneField(value: london, onChanged: (_) {}),
          Win95MoneyField(
            value: const RawMoney(123450, 'EUR'),
            currencies: const ['EUR', 'GBP'],
            onChanged: (_) {},
          ),
        ],
      ),
    );
    expect(t.takeException(), isNull);
    await t.tap(text('GB +44'));
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }, variant: both);

  testWidgets('a disabled one does nothing', (t) async {
    await show(
      t,
      (_) => const Column(
        children: [
          Win95PhoneField(labelText: 'Phone:', value: london, onChanged: null),
          Win95MoneyField(
            value: RawMoney(100, 'EUR'),
            currencies: ['EUR', 'GBP'],
            onChanged: null,
          ),
        ],
      ),
    );
    await t.tap(text('GB +44'), warnIfMissed: false);
    await t.tap(text('€'), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(find.byType(EditableText), findsNWidgets(2));
    expect(text('British Pound'), findsNothing);
  }, variant: both);

  testWidgets('the field says what is wrong by itself', (t) async {
    RawMoney? rate;
    await show(
      t,
      (setState) => Win95MoneyField(
        labelText: 'Rate:',
        helperText: 'For an hour',
        value: rate,
        currencies: const ['EUR'],
        min: const RawMoney(1000, 'EUR'),
        onChanged: (money) => setState(() => rate = money),
      ),
    );
    expect(text('For an hour'), findsOne);
    await t.enterText(find.byType(EditableText), '5');
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    expect(text('Must be €10.00 or more'), findsOneWidget);
    expect(text('For an hour'), findsNothing);
    expect(value(t).text, '5.00');
  }, variant: desktop);

  testWidgets(
    'beside a button, the field itself has the name, help and error',
    (t) async {
      final semantics = t.ensureSemantics();
      SemanticsData field() =>
          t.getSemantics(find.byType(EditableText)).getSemanticsData();
      await show(
        t,
        (_) => Win95MoneyField(
          labelText: 'Hourly rate:',
          errorText: 'Too low',
          value: const RawMoney(8500, 'EUR'),
          currencies: const ['EUR', 'GBP'],
          onChanged: (_) {},
        ),
      );
      expect(field().label, contains('Hourly rate'));
      expect(field().hint, 'Too low');
      expect(field().validationResult, SemanticsValidationResult.invalid);
      expect(field().flagsCollection.isTextField, isTrue);

      await show(
        t,
        (_) => Win95PhoneField(
          labelText: 'Phone:',
          helperText: 'For a text',
          value: null,
          initialCountry: 'GB',
          onChanged: (_) {},
        ),
      );
      expect(field().label, 'Phone:');
      expect(field().hint, 'For a text');
      semantics.dispose();
    },
    variant: both,
  );
}
