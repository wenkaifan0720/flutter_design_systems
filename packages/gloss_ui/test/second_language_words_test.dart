// Gloss's file drop in a second language: with the app's own words for
// Gloss (a GlossLocalizations of its own) beside ui_core's, its key and its
// files' sizes show no English; with none of the app's, a file's size is in
// the language's units. A file's size, longer in another language, fits at
// 390 px and at 200 % text in German, Arabic and Hindi.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends GlossLocalizations {
  const _German();

  @override
  String get chooseFilesLabel => 'Dateien wählen';
}

class _GermanDelegate extends LocalizationsDelegate<GlossLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<GlossLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(r'\b(Choose files|KB)\b', caseSensitive: false);

Widget _drop() => ListView(
  children: [
    GlossFileDrop(
      labelText: 'Fotos',
      onChoose: () {},
      onRemove: (_) {},
      files: const [GlossFile(name: 'risotto.jpg', bytes: 1572864)],
    ),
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
    GlossApp(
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
  testWidgets('in German with the app\'s words for Gloss, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _drop(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.text('Dateien wählen'), findsOne);
    expect(find.text('1,5 MB'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, a file\'s size is in the language\'s units',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _drop());
      expect(find.text('1,5 MB'), findsOne);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: a file\'s size fits at 390 px and at 200 % text', (
      tester,
    ) async {
      await _show(tester, _drop(), locale: Locale(language), textScale: 2);
      final size = RawWidgetsLocalizations.forLocale(Locale(language))
          .formatFileSize(1572864, binary: true);
      expect(find.text(size), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
