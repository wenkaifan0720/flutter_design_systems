// A word an app gives a part is the word it shows, in any language: a
// German app that passes Terminal's English word gets that word, not the
// German one. Left null, the part takes the reader's words
// (localized_words_test).
import 'dart:async';

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  locale: const Locale('de'),
  supportedLocales: const [Locale('en'), Locale('de')],
  localizationsDelegates: [...RawWidgetsLocalizations.delegates],
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: SizedBox(width: 600, child: child),
    ),
  ),
);

List<String> _heard(WidgetTester tester) {
  final said = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty) said.add(data.label);
    if (data.hint.isNotEmpty) said.add(data.hint);
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return said;
}

List<String> _painted(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(find.byType(RichText)))
    text.text.toPlainText(),
];

void _shows(WidgetTester tester, String words) => expect(
  _painted(tester).any((s) => s.contains(words)),
  isTrue,
  reason: '"$words" painted, in ${_painted(tester)}',
);

void _says(WidgetTester tester, String words) => expect(
  _heard(tester).any((s) => s.contains(words)),
  isTrue,
  reason: '"$words" heard, in ${_heard(tester)}',
);

void main() {
  testWidgets('a skeleton and a code field say the label given', (t) async {
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        const Column(
          children: [
            TermSkeleton(semanticLabel: 'loading'),
            TermOtpField(semanticLabel: 'one-time code'),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    _says(t, 'loading');
    _says(t, 'one-time code');
    semantics.dispose();
  });

  testWidgets('a file field shows the hint given', (t) async {
    await t.pumpWidget(
      _host(
        TermFileField(
          files: const [],
          onBrowse: () {},
          hintText: 'no file chosen',
        ),
      ),
    );
    _shows(t, 'no file chosen');
  });

  testWidgets('a confirmation and an action sheet show the no given', (
    t,
  ) async {
    await t.pumpWidget(
      _host(
        Column(
          children: [
            TermConfirmDialog(
              title: const Text('deploy'),
              message: const Text('to production'),
              confirmLabel: 'deploy',
              cancelLabel: 'no',
              onConfirm: () {},
              onCancel: () {},
            ),
            const TermActionSheet<String>(
              actions: [TermSheetAction(label: Text('rerun'), value: 'rerun')],
              cancelLabel: 'cancel',
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining(RegExp(r'\bno\b')), findsWidgets);
    _shows(t, 'cancel');
    expect(find.textContaining('Abbrechen'), findsNothing);
  });

  testWidgets('a command palette shows the words given', (t) async {
    await t.pumpWidget(
      _host(
        TermCommandPalette(
          commands: [RawCommand(label: 'rerun', onPressed: () {})],
          title: 'commands',
          hintText: 'type a command',
          emptyText: 'no command matches',
        ),
      ),
    );
    _shows(t, 'commands');
    _shows(t, 'type a command');
    await t.enterText(find.byType(EditableText), 'zzz');
    await t.pumpAndSettle();
    _shows(t, 'no command matches: "zzz"');
  });

  testWidgets('a combobox and a tag input show the search words given', (
    t,
  ) async {
    final never = Completer<Iterable<String>>();
    await t.pumpWidget(
      _host(
        Column(
          children: [
            const TermCombobox<String>(
              options: ['staging', 'production'],
              emptyText: 'no match',
            ),
            TermCombobox<String>(
              options: const [],
              search: (_) => never.future,
              debounceDuration: Duration.zero,
              loadingText: 'searching',
            ),
            TermTagInput<String>(
              values: const [],
              onChanged: (_) {},
              search: (_) async => throw StateError('offline'),
              debounceDuration: Duration.zero,
              searchFailedText: 'search failed',
              retryText: 'try again',
            ),
          ],
        ),
      ),
    );
    final fields = find.byType(EditableText);
    await t.enterText(fields.at(0), 'zzz');
    await t.pumpAndSettle();
    _shows(t, 'no match');
    await t.enterText(fields.at(1), 'st');
    await t.pump(const Duration(milliseconds: 100));
    _shows(t, 'searching');
    await t.enterText(fields.at(2), 'st');
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 100));
    _shows(t, 'search failed');
    _shows(t, 'try again');
  });

  testWidgets('a date and a range show the hints given', (t) async {
    await t.pumpWidget(
      _host(
        Column(
          children: [
            TermDatePicker(
              value: null,
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              hintText: 'yyyy-mm-dd',
            ),
            TermDateRangePicker(
              value: null,
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
              hintText: 'from → to',
            ),
          ],
        ),
      ),
    );
    _shows(t, 'yyyy-mm-dd');
    _shows(t, 'from → to');
  });

  testWidgets('left null, each takes the reader\'s words', (t) async {
    await t.pumpWidget(_host(TermFileField(files: const [], onBrowse: () {})));
    final de = TermLocalizations.forLocale(const Locale('de'));
    _shows(t, de.noFileLabel);
    expect(find.textContaining('no file chosen'), findsNothing);
  });
}
