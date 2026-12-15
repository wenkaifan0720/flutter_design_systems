// Clay's parts in a second language: with the app's own words for Clay (a
// ClayLocalizations of its own) beside ui_core's, a badge, a pagination, a
// step progress and a file drop show and say no English. With no words of
// the app's, a page's and a step's place are ui_core's, and a file's size is
// in the language's units. A file's size, longer in another language, fits
// at 390 px and at 200 % text in German, Arabic and Hindi.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _German extends ClayLocalizations {
  const _German();

  @override
  String get chooseFilesLabel => 'Dateien wählen';
  @override
  String get newActionLabel => 'Neu';
  @override
  String pageLabel(int page, int count) => 'Seite $page';
  @override
  String stepOf(int step, int count) => 'Schritt $step von $count';
  @override
  String newCount(int count) => '$count neu';
}

class _GermanDelegate extends LocalizationsDelegate<ClayLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<ClayLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Page|Step|of|new|Choose files|KB)\b',
  caseSensitive: false,
);

Widget _drop() => ClayFileDrop(
  labelText: 'Foto',
  files: const [ClayFile(name: 'bild.png', bytes: 1572864)],
  onChoose: () {},
  onRemove: (_) {},
);

Widget _parts() => ListView(
  children: [
    const ClayBadge(count: 3, child: SizedBox.square(dimension: 24)),
    ClayPagination(page: 3, pageCount: 12, onPageChanged: (_) {}),
    const ClayStepProgress(
      steps: ['Gewohnheit', 'Plan', 'Erinnerung'],
      currentStep: 1,
    ),
    _drop(),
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
    ClayApp(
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
  testWidgets('in German with the app\'s words for Clay, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel(RegExp('^Seite 3')), findsOne);
    expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 3')), findsOne);
    expect(find.bySemanticsLabel(RegExp('3 neu')), findsOne);
    expect(find.text('1,5 MB'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      expect(find.bySemanticsLabel(RegExp('^3 von 12')), findsOne);
      expect(find.bySemanticsLabel(RegExp('^Schritt 2 von 3')), findsOne);
      expect(find.text('1,5 MB'), findsOne);
      // A badge's count, still English for want of a ui_core word, keeps the
      // reader's digits.
      await _show(tester, _parts(), locale: const Locale('ar'));
      final arabic = RawWidgetsLocalizations.forLocale(const Locale('ar'));
      expect(find.bySemanticsLabel('${arabic.formatDecimal(3)} new'), findsOne);
      semantics.dispose();
    },
  );

  for (final language in ['de', 'ar', 'hi']) {
    testWidgets('$language: a file\'s size fits at 390 px and at 200 % text', (
      tester,
    ) async {
      await _show(
        tester,
        ListView(children: [_drop()]),
        locale: Locale(language),
        textScale: 2,
      );
      final size = RawWidgetsLocalizations.forLocale(Locale(language))
          .formatFileSize(1572864, binary: true);
      expect(find.text(size), findsOne);
      expect(tester.takeException(), isNull);
    });
  }
}
