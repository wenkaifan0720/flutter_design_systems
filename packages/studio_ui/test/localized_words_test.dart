// The words a part says when its app passes none: ui_core's words where
// they are the same ("Search", "Clear", "Close", "Remove"), Studio's own
// (StudioLocalizations) for the rest, in English by default and in the app's
// language from its delegate. A word the app passes always wins.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import 'support/plain_page.dart';

class _Words extends DefaultStudioLocalizations {
  const _Words();

  @override
  String get stepperDecreaseLabel => 'Moins';

  @override
  String get stepperIncreaseLabel => 'Plus';

  @override
  String get datePickerHintText => 'Choisir un jour';

  @override
  String get dateRangePickerHintText => 'Choisir les jours';

  @override
  String get fileDropChooseLabel => 'Choisir un fichier';

  @override
  String get splitViewGripLabel => 'Redimensionner';

  @override
  String get paginationLabel => 'Page n°';
}

class _Delegate extends LocalizationsDelegate<StudioLocalizations> {
  const _Delegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<StudioLocalizations> load(Locale locale) =>
      SynchronousFuture<StudioLocalizations>(const _Words());

  @override
  bool shouldReload(_Delegate old) => false;
}

Future<void> _pump(
  WidgetTester tester,
  List<Widget> parts, {
  bool french = false,
}) async {
  tester.view
    ..physicalSize = const Size(900, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: studioPages,
      localizationsDelegates: [if (french) const _Delegate()],
      builder: (context, app) =>
          StudioHost(brightness: Brightness.light, child: app!),
      home: StudioScreen(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: parts,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Whether a reader hears [words], they are printed, or a key wears them as
/// its tooltip (a stepper's keys, which a reader works through the stepper's
/// own increase and decrease).
bool _says(String words) =>
    find.text(words).evaluate().isNotEmpty ||
    find
        .byWidgetPredicate((w) => w is StudioIconButton && w.tooltip == words)
        .evaluate()
        .isNotEmpty ||
    find
        .bySemanticsLabel(RegExp('(^|\\n)${RegExp.escape(words)}'))
        .evaluate()
        .isNotEmpty;

List<Widget> _parts({String? own}) => [
  StudioSearchField(hintText: own, clearLabel: own),
  StudioStepper(
    value: 2,
    min: 1,
    max: 9,
    semanticLabel: 'Copies',
    decreaseLabel: own,
    increaseLabel: own,
    onChanged: (_) {},
  ),
  StudioBanner(message: const Text('Saved.'), closeLabel: own, onClose: () {}),
  StudioChip(
    label: const Text('Interviews'),
    deleteLabel: own,
    onDeleted: () {},
  ),
  StudioDatePicker(
    labelText: 'Release date',
    value: null,
    hintText: own,
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  StudioDateRangePicker(
    labelText: 'Recording days',
    value: null,
    hintText: own,
    firstDate: DateTime(2026),
    lastDate: DateTime(2027),
    onChanged: (_) {},
  ),
  StudioFileDrop(chooseLabel: own, removeLabel: own, onChoose: () {}),
  SizedBox(
    height: 120,
    child: StudioSplitView(
      first: const SizedBox.expand(),
      second: const SizedBox.expand(),
      semanticLabel: own,
    ),
  ),
  StudioPagination(
    page: 2,
    pageCount: 5,
    semanticLabel: own,
    onChanged: (_) {},
  ),
];

void main() {
  setUpAll(studioLoadFonts);

  testWidgets('with no words passed, the parts say them in English', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _parts());
    for (final words in const [
      'Search',
      'Fewer',
      'More',
      'Close',
      'Remove Interviews',
      'Choose a day',
      'Choose the days',
      'Choose a file',
      'Resize the panes',
      'Page',
    ]) {
      expect(_says(words), isTrue, reason: words);
    }
    semantics.dispose();
  });

  testWidgets("Studio's own words come from the app's delegate", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _parts(), french: true);
    for (final words in const [
      'Moins',
      'Plus',
      'Choisir un jour',
      'Choisir les jours',
      'Choisir un fichier',
      'Redimensionner',
      'Page n°',
    ]) {
      expect(_says(words), isTrue, reason: words);
    }
    expect(_says('Fewer'), isFalse);
    expect(_says('Choose a day'), isFalse);
    semantics.dispose();
  });

  testWidgets('a word the app passes wins', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _parts(own: 'Ours'), french: true);
    expect(_says('Ours'), isTrue);
    for (final words in const [
      'Search',
      'Moins',
      'Close',
      'Choisir un jour',
      'Choisir un fichier',
      'Redimensionner',
    ]) {
      expect(_says(words), isFalse, reason: words);
    }
    semantics.dispose();
  });

  test('the English words are the ones the parts said before 1.0', () {
    const words = DefaultStudioLocalizations();
    expect(words.stepperDecreaseLabel, 'Fewer');
    expect(words.stepperIncreaseLabel, 'More');
    expect(words.comboboxEmptyLabel, 'Nothing matches');
    expect(words.dataTableEmptyLabel, 'Nothing to show');
    expect(words.dataTableSelectPageLabel, 'Choose the page');
    expect(words.splitViewGripLabel, 'Resize the panes');
    expect(words.datePickerHintText, 'Choose a day');
    expect(words.dateRangePickerHintText, 'Choose the days');
    expect(words.fileDropChooseLabel, 'Choose a file');
    expect(words.commandPaletteHintText, 'Type a command or search');
    expect(words.commandPaletteEmptyLabel, 'No commands match');
    expect(words.paginationLabel, 'Page');
  });
}
