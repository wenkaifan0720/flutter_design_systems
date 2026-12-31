// Minimal's parts in a second language: with the app's own words for
// Minimal (a MinimalLocalizations of its own) beside ui_core's, a shortcut's
// keys and a property pill with no value say no English. With no words of
// the app's, the keys take ui_core's names, and a file's size is written in
// the language's units, digits and decimal sign; where a size gets longer,
// the file row fits at 390 px and at 200 % text in German, Arabic and
// Hindi.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends MinimalLocalizationsEn {
  const _German();

  @override
  String keyName(String key) => switch (key) {
    '⌘' => 'Befehlstaste',
    '⇧' => 'Umschalttaste',
    _ => key,
  };
  @override
  String shortcut(String keys) => 'Kurzbefehl $keys';
  @override
  String notSet(String label) => '$label, nicht gesetzt';
}

class _GermanDelegate extends LocalizationsDelegate<MinimalLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MinimalLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Command|Shift|Option|Control|not set|Shortcut)\b',
  caseSensitive: false,
);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

Widget _file() => MinimalFileUpload(
  title: 'Datei hier ablegen',
  files: const [MinimalUploadFile(name: 'Liste.csv', bytes: 1572864)],
  onRemove: (_) {},
);

Widget _parts() => ListView(
  children: [
    MinimalKbd.chord('⌘ ⇧ P'),
    const MinimalKbd('⌥'),
    MinimalPropertyPill(
      icon: const SizedBox.square(dimension: 16),
      label: 'Fällig',
      onPressed: () {},
    ),
    _file(),
  ],
);

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('de'),
  bool appWords = false,
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MinimalApp(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: [if (appWords) const _GermanDelegate()],
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// Every word the screen shows, and every label, value, hint and tooltip a
// screen reader hears.
List<String> _words(WidgetTester tester) {
  final words = [
    for (final text in tester.widgetList<RichText>(find.byType(RichText)))
      text.text.toPlainText(),
  ];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    words.addAll([data.label, data.value, data.hint, data.tooltip]);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(tester.getSemantics(find.byType(ListView).first));
  return words.where((word) => word.isNotEmpty).toList();
}

void main() {
  testWidgets('in German with the app\'s words for Minimal, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(
      find.bySemanticsLabel('Kurzbefehl Befehlstaste Umschalttaste P'),
      findsOne,
    );
    expect(find.bySemanticsLabel(RegExp('^Fällig, nicht gesetzt')), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      final keys = [
        _german.keyboardKeyMetaMacOs,
        _german.keyboardKeyShift,
        'P',
      ].join(' ');
      expect(find.bySemanticsLabel(RegExp(RegExp.escape(keys))), findsOne);
      expect(find.bySemanticsLabel(_german.keyboardKeyOption), findsOne);
      expect(
        find.text(_german.formatFileSize(1572864, binary: true)),
        findsOne,
      );
      expect(find.textContaining('MB'), findsOne);
      expect(find.text('1.5 MB'), findsNothing);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: a file\'s size fits at 390 px and at 200 % text', (
      tester,
    ) async {
      await _show(
        tester,
        ListView(children: [_file()]),
        locale: Locale(language),
        textScale: 2,
      );
      expect(
        find.text(
          RawWidgetsLocalizations.forLocale(Locale(language))
              .formatFileSize(1572864, binary: true),
        ),
        findsOne,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a count is no place in a row', (tester) async {
    for (final (code, count, days) in const [
      ('de', '71 von 81', 'Geschaffte Tage: 71 von 81'),
      ('ja', '81 中 71', '達成した日数: 81 中 71'),
      ('ko', '81 중 71', '달성한 날: 81 중 71'),
      ('zh', '71/81', '达成天数：71/81'),
    ]) {
      late MinimalLocalizations words;
      await _show(
        tester,
        Builder(
          builder: (context) {
            words = MinimalLocalizations.of(context);
            return const SizedBox();
          },
        ),
        locale: Locale(code),
      );
      expect(words.countOf(71, 81), count);
      expect(words.daysKeptOf(71, 81), days);
    }
  });
}
