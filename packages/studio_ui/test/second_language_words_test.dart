// Studio's parts in a second language: with the app's own words for Studio
// (a StudioLocalizations of its own) beside ui_core's, a carousel's keys, a
// timeline, a badge, a step progress and an action sheet's cancel say no
// English. With no words of the app's, ui_core's stand in where it has them
// (the carousel's keys, a step's place, the cancel), and a file's size is
// written in the language's units, digits and decimal sign; where a size
// gets longer, the file drop fits at 390 px and at 200 % text in German,
// Arabic and Hindi.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends DefaultStudioLocalizations {
  const _German();

  @override
  String get previousSlideLabel => 'Vorige Folie';
  @override
  String get nextSlideLabel => 'Nächste Folie';
  @override
  String get doneLabel => 'Erledigt';
  @override
  String get newLabel => 'Neu';
  @override
  String get cancelLabel => 'Lieber nicht';
  @override
  String stepOf(int step, int count) => 'Schritt $step/$count';
}

class _GermanDelegate extends LocalizationsDelegate<StudioLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<StudioLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(Previous slide|Next slide|Done|New|Cancel|Step)\b',
  caseSensitive: false,
);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

Widget _drop() => StudioFileDrop(
  labelText: 'Ton',
  files: const [StudioFile(name: 'aufnahme-3.wav', bytes: 48200000)],
  onChoose: () {},
  onRemove: (_) {},
);

Widget _parts() => ListView(
  children: [
    StudioCarousel(itemCount: 3, itemBuilder: (context, i) => Text('Folge $i')),
    const StudioTimeline(
      entries: [
        StudioTimelineEntry(title: Text('Aufgenommen'), done: true),
        StudioTimelineEntry(title: Text('Veröffentlicht')),
      ],
    ),
    const StudioBadge(child: SizedBox.square(dimension: 24)),
    const StudioStepProgress(
      steps: [Text('Aufnehmen'), Text('Schneiden'), Text('Senden')],
      currentStep: 1,
    ),
    _drop(),
    Builder(
      builder: (context) => StudioButton(
        const Text('Optionen'),
        onPressed: () => showStudioActionSheet<String>(
          context: context,
          title: 'Diese Aufnahme',
          actions: const [
            StudioSheetAction(label: Text('Behalten'), value: 'behalten'),
          ],
        ),
      ),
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
    StudioApp(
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
  testWidgets('in German with the app\'s words for Studio, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel(RegExp('Vorige Folie')), findsOne);
    expect(find.bySemanticsLabel(RegExp('Erledigt')), findsOne);
    expect(find.bySemanticsLabel(RegExp('^Schritt 2/3')), findsOne);
    await tester.tap(find.text('Optionen'));
    await tester.pumpAndSettle();
    expect(find.text('Lieber nicht'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      expect(
        find.bySemanticsLabel(
          RegExp(RegExp.escape(_german.previousPageTooltip)),
        ),
        findsOne,
      );
      expect(
        find.bySemanticsLabel(
          RegExp('^${RegExp.escape(_german.tourStepLabel(2, 3))}'),
        ),
        findsOne,
      );
      expect(find.text(_german.formatFileSize(48200000)), findsOne);
      await tester.tap(find.text('Optionen'));
      await tester.pumpAndSettle();
      expect(find.text(_german.cancelButtonLabel), findsOne);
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
      expect(
        find.text(
          RawWidgetsLocalizations.forLocale(Locale(language))
              .formatFileSize(48200000),
        ),
        findsOne,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
