// Pixel's parts in a second language: with the app's own words for Pixel (a
// PixelLocalizations of its own) beside ui_core's, a carousel's play key and
// a data table's select-all box say no English. With no words of the app's,
// the select-all box says ui_core's word.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends PixelLocalizations {
  const _German();

  @override
  String get playLabel => 'Abspielen';
  @override
  String get pauseLabel => 'Anhalten';
  @override
  String get selectAllLabel => 'Alle wählen';
}

class _GermanDelegate extends LocalizationsDelegate<PixelLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<PixelLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(r'\b(Play|Pause|Select all)\b', caseSensitive: false);

class _Task {
  const _Task(this.name);

  final String name;
}

class _Table extends StatefulWidget {
  const _Table();

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _rows = PixelDataTableController<_Task>(
    rows: const [_Task('Planen'), _Task('Bauen')],
    columns: const [PixelDataColumn<_Task>(id: 'name', label: 'Aufgabe')],
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PixelDataTable<_Task>(
    controller: _rows,
    cellBuilder: (context, task, column) => Text(task.name),
  );
}

Widget _parts() => ListView(
  children: [
    PixelCarousel(
      itemCount: 3,
      autoplayInterval: const Duration(seconds: 5),
      itemBuilder: (context, index) => Center(child: Text('Bild ${index + 1}')),
    ),
    const _Table(),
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
    PixelApp(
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
  // A part that turns while busy never settles.
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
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
  testWidgets('in German with the app\'s words for Pixel, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    // Turning on its own, its key pauses it.
    expect(find.bySemanticsLabel('Anhalten'), findsOne);
    expect(find.bySemanticsLabel('Alle wählen'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, ui_core\'s stand in where it has them',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts());
      expect(find.bySemanticsLabel('Alle auswählen'), findsOne);
      semantics.dispose();
    },
  );
}
