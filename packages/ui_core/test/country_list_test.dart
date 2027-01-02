import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/names.dart';
import 'package:ui_core/phone.dart';
import 'package:ui_core/src/internal/country_codes.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  late List<RawPhoneCountry> countries;
  late RawPhoneCountry? chosen;

  Future<void> show(
    WidgetTester t, {
    Locale locale = const Locale('en'),
    String country = 'GB',
    List<String>? only,
    List<String> top = const [],
  }) async {
    chosen = null;
    await t.pumpWidget(
      WidgetsApp(
        key: UniqueKey(),
        color: const Color(0xFF000000),
        locale: locale,
        supportedLocales: [locale],
        localizationsDelegates: const [
          ...RawWidgetsLocalizations.delegates,
          RawCountryNamesDelegate(),
        ],
        builder: (_, _) => Overlay.wrap(
          child: RawPhoneField(
            value: null,
            initialCountry: country,
            topCountries: top,
            onChanged: (_) {},
            fieldBuilder: (_, field) {
              countries = only == null
                  ? field.countries
                  : [
                      for (final code in only)
                        field.countries.firstWhere((c) => c.code == code),
                    ];
              return RawCountryList(
                countries: countries,
                topCount: field.topCount,
                value: field.country,
                onSelected: (country) => chosen = country,
                fieldBuilder: (_, search) => EditableText(
                  controller: search.controller,
                  focusNode: search.focusNode,
                  onEditingComplete: search.submit,
                  style: const TextStyle(),
                  cursorColor: const Color(0xFF000000),
                  backgroundCursorColor: const Color(0xFF808080),
                ),
                dividerBuilder: (_) => const Text('--'),
                rowBuilder: (_, country, states) => Text(
                  '${country.code}'
                  '${states.contains(WidgetState.selected) ? ' chosen' : ''}'
                  '${states.contains(WidgetState.focused) ? ' next' : ''}',
                ),
              );
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  List<String> rows(WidgetTester t) => [
    for (final row in t.widgetList<Text>(find.byType(Text))) row.data!,
  ];

  testWidgets('a country is found by its name, its code and its calling code', (
    t,
  ) async {
    await show(t);
    expect(rows(t).first, 'GB chosen next');
    for (final (query, first) in [
      ('germ', 'DE next'),
      ('de', 'DE next'),
      ('+81', 'JP next'),
      ('81', 'JP next'),
      ('united k', 'GB chosen next'),
    ]) {
      t.testTextInput.enterText(query);
      await t.pumpAndSettle();
      expect(rows(t).first, first, reason: query);
    }
    // Letters apart from each other and digits inside a code find nothing.
    for (final query in ['gmny', '9999']) {
      t.testTextInput.enterText(query);
      await t.pumpAndSettle();
      expect(rows(t), isEmpty, reason: query);
    }
  });

  testWidgets('in another language the English name finds it too', (t) async {
    await show(t, locale: const Locale('de'));
    for (final query in ['deutschl', 'germany']) {
      t.testTextInput.enterText(query);
      await t.pumpAndSettle();
      expect(rows(t), ['DE next'], reason: query);
    }
  });

  testWidgets('Enter takes the chosen one, and the arrows go on from it', (
    t,
  ) async {
    await show(t);
    await t.testTextInput.receiveAction(TextInputAction.done);
    expect(chosen?.code, 'GB');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    await t.testTextInput.receiveAction(TextInputAction.done);
    expect(chosen, countries[1]);
  });

  testWidgets('it lists the countries it is given, in their order', (t) async {
    await show(t, only: ['FR', 'GB', 'BE']);
    expect(rows(t), ['FR next', 'GB chosen', 'BE']);
  });

  testWidgets('a line stands below the top countries until one searches', (
    t,
  ) async {
    await show(t, top: ['FR']);
    expect(rows(t).take(4), ['GB chosen next', 'FR', '--', 'AF']);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(rows(t).take(4), ['GB chosen', 'FR', '--', 'AF next']);
    t.testTextInput.enterText('ghan');
    await t.pumpAndSettle();
    expect(rows(t), ['GH next', 'AF']);
    await show(t);
    expect(rows(t), isNot(contains('--')));
  });

  testWidgets('a screen reader hears the name, the calling code and which one '
      'is chosen', (t) async {
    final semantics = t.ensureSemantics();
    await show(t, locale: const Locale('de'), only: ['DE', 'GB', 'FR']);
    final all = <(String, bool)>[];
    void walk(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.label.contains('+')) {
        all.add((
          data.label,
          data.flagsCollection.isSelected == Tristate.isTrue,
        ));
      }
      // A row is one thing.
      if (node.mergeAllDescendantsIntoThisNode) return;
      node.visitChildren((child) {
        walk(child);
        return true;
      });
    }

    walk(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    expect(all, [
      // Where Enter goes.
      ('Deutschland, +49', true),
      ('Vereinigtes Königreich, +44', true),
      ('Frankreich, +33', false),
    ]);
    semantics.dispose();
  });

  testWidgets(
    'it is as high as its rows need, and stays so while one searches',
    (t) async {
      Future<double> height(
        List<String> codes, {
        String? query,
        bool keeps = true,
      }) async {
        await t.pumpWidget(
          WidgetsApp(
            key: UniqueKey(),
            color: const Color(0xFF000000),
            localizationsDelegates: RawWidgetsLocalizations.delegates,
            builder: (_, _) => Overlay.wrap(
              child: Align(
                alignment: Alignment.topCenter,
                child: RawCountryList(
                  countries: [for (final code in codes) _country(code)],
                  value: _country(codes.first),
                  onSelected: (_) {},
                  maxHeight: 200,
                  keepsHeight: keeps,
                  fieldBuilder: (_, search) => SizedBox(
                    height: 30,
                    child: EditableText(
                      controller: search.controller,
                      focusNode: search.focusNode,
                      style: const TextStyle(),
                      cursorColor: const Color(0xFF000000),
                      backgroundCursorColor: const Color(0xFF808080),
                    ),
                  ),
                  rowBuilder: (_, country, _) =>
                      SizedBox(height: 40, child: Text(country.code)),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        if (query != null) {
          t.testTextInput.enterText(query);
          await t.pumpAndSettle();
        }
        return t.getSize(find.byType(RawCountryList)).height;
      }

      expect(await height(['AT', 'DE']), 30 + 2 * 40);
      const many = ['AT', 'BE', 'CH', 'DE', 'ES', 'FR', 'GB'];
      expect(await height(many), 30 + 200);
      expect(await height(many, query: 'DE'), 30 + 200);
      expect(await height(many, query: 'nothing'), 30 + 200);
      expect(await height(many, query: 'DE', keeps: false), 30 + 40);
    },
  );

  testWidgets('the codes stand in a column as wide as the widest', (t) async {
    final bold = FontWeight.values.last;
    Future<Set<double>> ends(double scale, {bool isBold = false}) async {
      await t.pumpWidget(
        MediaQuery(
          key: UniqueKey(),
          data: MediaQueryData(
            textScaler: TextScaler.linear(scale),
            boldText: isBold,
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: CountryCodes(
              codes: 'I\nWWW\nGB',
              child: Column(
                children: [
                  for (final code in ['I', 'WWW', 'GB'])
                    RawCountryCode(
                      _country(code),
                      style: TextStyle(fontSize: 10, fontWeight: bold),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      return {
        for (final code in find.byType(RawCountryCode).evaluate())
          code.size!.width,
      };
    }

    // A letter of the test font is as wide as it is high.
    expect(await ends(1), {30});
    expect(await ends(2), {60});
    expect(await ends(1, isBold: true), {30});
    // Alone, a code is as wide as itself.
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: Column(
            children: [
              RawCountryCode(
                _country('GB'),
                style: const TextStyle(fontSize: 10),
              ),
              RawCallingCode(_country('GB')),
            ],
          ),
        ),
      ),
    );
    expect(t.getSize(find.byType(RawCountryCode)).width, 20);
    expect(t.widget<Text>(find.text('+44')).textDirection, TextDirection.ltr);
  });
}

RawPhoneCountry _country(String code) =>
    RawPhoneCountry(code: code, callingCode: '+44', name: code);
