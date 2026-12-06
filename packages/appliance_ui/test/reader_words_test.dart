// The words a part says on its own (a key's name, an empty list's line, a
// field's name) are the reader's, from ui_core's RawWidgetsLocalizations,
// whenever the app gives none; a word the app gives is shown as given.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Words extends DefaultRawWidgetsLocalizations {
  const _Words();

  @override
  String get searchFieldLabel => 'Chercher';
  @override
  String get clearButtonTooltip => 'Effacer';
  @override
  String get oneTimeCodeLabel => 'Code reçu';
  @override
  String get ratingLabel => 'Note';
  @override
  String get closeButtonLabel => 'Fermer';
  @override
  String get cancelButtonLabel => 'Annuler';
  @override
  String get datePickerHelpText => 'Choisir la date';
  @override
  String get previousPageTooltip => 'Page précédente';
  @override
  String get nextPageTooltip => 'Page suivante';
  @override
  String positionLabel(int position, int count) => '$position sur $count';
}

class _WordsDelegate extends LocalizationsDelegate<RawWidgetsLocalizations> {
  const _WordsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<RawWidgetsLocalizations> load(Locale locale) =>
      SynchronousFuture(const _Words());

  @override
  bool shouldReload(_WordsDelegate old) => false;
}

TextEditingController _typed(String text) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

Future<void> _show(WidgetTester tester, Widget child) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = const Size(390 * 2, 1800 * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [_WordsDelegate()],
      builder: (context, app) => ApplianceHost(child: app!),
      home: SingleChildScrollView(
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a part with no words given says the reader\'s', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          ApplianceSearchField(controller: _typed('tea')),
          const ApplianceOtpField(),
          const ApplianceRating(value: 3),
          ApplianceBanner(title: const Text('Saved'), onClose: () {}),
          ApplianceActionSheet(actions: const [], onCancel: () {}),
          ApplianceDatePicker(
            value: null,
            onChanged: (_) {},
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
          ),
          AppliancePagination(page: 3, pageCount: 9, onChanged: (_) {}),
          ApplianceStepper(
            value: 2,
            semanticLabel: 'Servings',
            onChanged: (_) {},
          ),
        ],
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Chercher')), findsWidgets);
    expect(find.bySemanticsLabel('Effacer'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Code reçu')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('^Note')), findsWidgets);
    expect(find.bySemanticsLabel('Fermer'), findsOneWidget);
    expect(find.text('Annuler'), findsOneWidget);
    expect(find.text('Choisir la date'), findsOneWidget);
    expect(find.bySemanticsLabel('Page précédente'), findsOneWidget);
    expect(find.bySemanticsLabel('Page suivante'), findsOneWidget);
    expect(find.bySemanticsLabel('3 sur 9'), findsOneWidget);
    expect(find.bySemanticsLabel('Servings −1'), findsOneWidget);
    expect(find.bySemanticsLabel('Servings +1'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a word given is shown as given', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(
      tester,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          ApplianceSearchField(
            semanticLabel: 'Find a recipe',
            clearLabel: 'Start again',
            controller: _typed('tea'),
          ),
          ApplianceBanner(
            title: const Text('Saved'),
            onClose: () {},
            closeLabel: 'Hide',
          ),
          ApplianceActionSheet(
            actions: const [],
            onCancel: () {},
            cancelLabel: 'Keep it',
          ),
          ApplianceDatePicker(
            value: null,
            onChanged: (_) {},
            firstDate: DateTime(2026),
            lastDate: DateTime(2027),
            hintText: 'Pick a day',
          ),
          ApplianceStepper(
            value: 2,
            semanticLabel: 'Servings',
            decreaseLabel: 'Fewer',
            increaseLabel: 'More',
            onChanged: (_) {},
          ),
        ],
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Find a recipe')), findsWidgets);
    expect(find.bySemanticsLabel('Start again'), findsOneWidget);
    expect(find.bySemanticsLabel('Hide'), findsOneWidget);
    expect(find.text('Keep it'), findsOneWidget);
    expect(find.text('Pick a day'), findsOneWidget);
    expect(find.bySemanticsLabel('Fewer Servings'), findsOneWidget);
    expect(find.bySemanticsLabel('More Servings'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Chercher|Effacer|Fermer')),
      findsNothing,
    );
    semantics.dispose();
  });
}
