// Polariscope's parts in a second language: a data table's select-all box,
// left at its default name, says ui_core's word for it, and a name the app
// gives still wins.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core/ui_core.dart';

final _english = RegExp(r'\bSelect all\b', caseSensitive: false);

final _german = RawWidgetsLocalizations.forLocale(const Locale('de'));

class _Table extends StatefulWidget {
  const _Table({this.label});

  final String? label;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final _rows = RawDataTableController<String>(
    rows: const ['Basilikum', 'Minze'],
    columns: const [PolariscopeDataColumn<String>(id: 'name', label: 'Kraut')],
  );

  @override
  void dispose() {
    _rows.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.label == null
      ? PolariscopeDataTable<String>(
          controller: _rows,
          cellBuilder: (context, row, column) => Text(row),
        )
      : PolariscopeDataTable<String>(
          controller: _rows,
          cellBuilder: (context, row, column) => Text(row),
          selectAllLabel: widget.label!,
        );
}

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('de'),
  double textScale = 1,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 2400);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    PolariscopeApp(
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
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
  testWidgets(
    'in German with no words of the app\'s, the select-all box says ui_core\'s word',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(tester, ListView(children: const [_Table()]));
      expect(find.bySemanticsLabel(_german.selectAllButtonLabel), findsOne);
      expect(_words(tester).where(_english.hasMatch), isEmpty);
      await _show(tester, ListView(children: const [_Table(label: 'Alle')]));
      expect(find.bySemanticsLabel('Alle'), findsOne);
      semantics.dispose();
    },
  );
}
