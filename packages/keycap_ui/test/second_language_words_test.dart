// Keycap's parts in a second language: with the app's own words for Keycap
// (a KeycapLocalizations of its own) beside ui_core's, a timeline, a drop
// zone and a data table's row boxes show and say no English, and a row's box
// has a name with no row label. With no words of the app's, a row's box is
// named by its row, as before.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends KeycapLocalizations {
  const _German();

  @override
  String get doneLabel => 'erledigt';
  @override
  String get underWayLabel => 'läuft';
  @override
  String get toComeLabel => 'folgt';
  @override
  String get chooseFileLabel => 'Datei wählen';
  @override
  String? selectRowLabel(String? row) =>
      row == null ? 'Zeile auswählen' : '$row auswählen';
}

class _GermanDelegate extends LocalizationsDelegate<KeycapLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<KeycapLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(
  r'\b(done|under way|to come|Choose a file|Select row|Select)\b',
  caseSensitive: false,
);

class _Table extends StatefulWidget {
  const _Table({this.named = false});

  final bool named;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _rows = RawDataTableController<String>(
    rows: const ['Basilikum', 'Minze'],
    columns: const [RawDataColumn<String>(id: 'name', label: 'Kraut')],
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => KeycapDataTable<String>(
    controller: _rows,
    cellText: (row, column) => row,
    rowLabel: widget.named ? (row) => row : null,
  );
}

Widget _parts({bool named = false}) => ListView(
  children: [
    const KeycapTimeline(
      entries: [
        KeycapTimelineEntry(
          title: Text('Angelegt'),
          state: KeycapTimelineState.done,
        ),
        KeycapTimelineEntry(
          title: Text('Abgeglichen'),
          state: KeycapTimelineState.current,
        ),
        KeycapTimelineEntry(title: Text('Geteilt')),
      ],
    ),
    KeycapDropZone(label: const Text('Bild ablegen'), onPressed: () {}),
    _Table(named: named),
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
    KeycapApp(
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
  testWidgets('in German with the app\'s words for Keycap, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    expect(find.bySemanticsLabel(RegExp('^Angelegt, erledigt')), findsOne);
    expect(find.text('Datei wählen'), findsOne);
    expect(find.bySemanticsLabel('Zeile auswählen'), findsNWidgets(2));
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, a row\'s box is named by its row',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, _parts(named: true));
      expect(find.bySemanticsLabel('Basilikum'), findsWidgets);
      expect(find.bySemanticsLabel(RegExp('Select')), findsNothing);
      semantics.dispose();
    },
  );
}
