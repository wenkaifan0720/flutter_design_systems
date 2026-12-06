// A word an app gives a part is the word it shows, in any language. Left
// null, the part takes the reader's words from RawWidgetsLocalizations (here
// German), or shows nothing where ui_core has no word for it (a select's,
// a tag input's and a date range's placeholder). Before 1.0 each was an
// English default, heard in English in every language.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: const Locale('de'),
  supportedLocales: const [Locale('en'), Locale('de')],
  localizationsDelegates: [
    RawWidgetsLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: CyberdeckHost(
    child: SingleChildScrollView(
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(width: 600, child: child),
      ),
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

void _says(WidgetTester tester, String words) => expect(
  _heard(tester).any((s) => s.contains(words)),
  isTrue,
  reason: '"$words" heard, in ${_heard(tester)}',
);

// Painted words, matched without case: Cyberdeck sets labels in capitals.
bool _paints(WidgetTester tester, String words) =>
    _painted(tester).any((s) => s.toLowerCase().contains(words.toLowerCase()));

void _shows(WidgetTester tester, String words) => expect(
  _paints(tester, words),
  isTrue,
  reason: '"$words" painted, in ${_painted(tester)}',
);

void _tall(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

final _first = DateTime(2020);
final _last = DateTime(2030);

void main() {
  late RawWidgetsLocalizations de;
  setUpAll(() async {
    de = await RawWidgetsLocalizations.delegate.load(const Locale('de'));
    expect(de.backButtonTooltip, isNot('Back'), reason: 'German words load');
  });

  testWidgets("left null, each part takes the reader's words", (t) async {
    _tall(t);
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        Column(
          children: [
            CyberdeckAppBar(title: const Text('Regal'), onBack: () {}),
            const CyberdeckOtpField(),
            const CyberdeckCombobox<String>(options: ['Piranesi']),
            CyberdeckCommandPalette(
              commands: [RawCommand(label: 'Neu', onPressed: () {})],
            ),
            CyberdeckDatePicker(
              value: null,
              onChanged: (_) {},
              firstDate: _first,
              lastDate: _last,
            ),
            CyberdeckCarousel(
              itemCount: 3,
              itemBuilder: (context, i) => Text('Folie $i'),
            ),
            CyberdeckRating(value: 3, onChanged: (_) {}),
            CyberdeckPagination(page: 1, pageCount: 3, onPageChanged: (_) {}),
            CyberdeckTimePicker(value: null, onChanged: (_) {}),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    _says(t, de.backButtonTooltip);
    _says(t, de.oneTimeCodeLabel);
    _shows(t, de.searchFieldLabel);
    _shows(t, de.datePickerHelpText);
    _says(t, de.carouselLabel);
    _says(t, de.previousPageTooltip);
    _says(t, de.nextPageTooltip);
    _says(t, de.positionLabel(1, 3));
    _says(t, de.ratingLabel);
    _says(t, de.timePickerDialHelpText);
    for (final english in [
      'Back',
      'One-time code',
      'Filter…',
      'Type a command…',
      'Select date',
      'Previous slide',
      'Next slide',
      'Page 1 of 3',
    ]) {
      expect(
        _heard(t).any((s) => s.contains(english)),
        isFalse,
        reason: english,
      );
      expect(_paints(t, english), isFalse, reason: english);
    }
    semantics.dispose();
  });

  testWidgets('a word given in English stays English in a German app', (
    t,
  ) async {
    _tall(t);
    final semantics = t.ensureSemantics();
    await t.pumpWidget(
      _host(
        Column(
          children: [
            CyberdeckAppBar(
              title: const Text('Shelf'),
              onBack: () {},
              backLabel: 'Back',
            ),
            const CyberdeckOtpField(semanticLabel: 'One-time code'),
            const CyberdeckCombobox<String>(
              options: ['Piranesi'],
              hintText: 'Filter…',
            ),
            CyberdeckCommandPalette(
              commands: [RawCommand(label: 'New', onPressed: () {})],
              hintText: 'Type a command…',
            ),
            CyberdeckDatePicker(
              value: null,
              onChanged: (_) {},
              firstDate: _first,
              lastDate: _last,
              hintText: 'Select date',
            ),
            CyberdeckDateRangePicker(
              value: null,
              onChanged: (_) {},
              firstDate: _first,
              lastDate: _last,
              hintText: 'Select date range',
            ),
            CyberdeckSelect<String>(
              items: const [CyberdeckSelectItem(value: 'a', label: Text('A'))],
              value: null,
              onChanged: (_) {},
              hintText: 'Choose…',
            ),
            CyberdeckTagInput<String>(
              values: const [],
              onChanged: (_) {},
              hintText: 'Add tag…',
            ),
            CyberdeckCarousel(
              itemCount: 2,
              itemBuilder: (context, i) => Text('Slide $i'),
              semanticLabel: 'Carousel',
            ),
            CyberdeckRating(
              value: 3,
              onChanged: (_) {},
              semanticLabel: 'Rating',
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    _says(t, 'Back');
    _says(t, 'One-time code');
    _shows(t, 'Filter…');
    _shows(t, 'Type a command…');
    _shows(t, 'Select date');
    _shows(t, 'Select date range');
    _shows(t, 'Choose…');
    _shows(t, 'Add tag…');
    _says(t, 'Carousel');
    _says(t, 'Rating');
    semantics.dispose();
  });

  testWidgets('where ui_core has no word, null shows none', (t) async {
    _tall(t);
    await t.pumpWidget(
      _host(
        Column(
          children: [
            CyberdeckSelect<String>(
              items: const [CyberdeckSelectItem(value: 'a', label: Text('A'))],
              value: null,
              onChanged: (_) {},
            ),
            CyberdeckTagInput<String>(values: const [], onChanged: (_) {}),
            CyberdeckDateRangePicker(
              value: null,
              onChanged: (_) {},
              firstDate: _first,
              lastDate: _last,
            ),
            CyberdeckFileUpload(
              title: const Text('CSV importieren'),
              buttonLabel: const Text('Datei wählen'),
              onPick: () {},
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    for (final english in [
      'Choose…',
      'Add tag…',
      'Select date range',
      'CSV, JSON, or EPUB up to 10 MB',
      'Choose file',
    ]) {
      expect(_paints(t, english), isFalse, reason: english);
    }
    _shows(t, 'Datei wählen');
  });
}
