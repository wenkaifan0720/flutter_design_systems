// Hologram's carousel in a second language: with the app's own words for
// Hologram (a HologramLocalizations of its own), its play key says no
// English; a name the app gives the key stays as given.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart';

class _German extends HologramLocalizations {
  const _German();

  @override
  String get playLabel => 'Abspielen';
  @override
  String get pauseLabel => 'Anhalten';
}

class _GermanDelegate extends LocalizationsDelegate<HologramLocalizations> {
  const _GermanDelegate();

  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<HologramLocalizations> load(Locale locale) =>
      SynchronousFuture(const _German());
  @override
  bool shouldReload(_GermanDelegate old) => false;
}

final _english = RegExp(r'\b(Play|Pause)\b', caseSensitive: false);

Widget _parts() => ListView(
  children: [
    HologramCarousel(
      itemCount: 3,
      autoplayInterval: const Duration(seconds: 5),
      itemBuilder: (context, index) => Center(child: Text('Bild ${index + 1}')),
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
    HologramApp(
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
  testWidgets('in German with the app\'s words for Hologram, nothing shows or '
      'says English', (tester) async {
    final semantics = tester.ensureSemantics();
    await _show(tester, _parts(), appWords: true);
    final words = _words(tester);
    expect(words.where(_english.hasMatch), isEmpty, reason: '$words');
    // Turning on its own, its key pauses it.
    expect(find.bySemanticsLabel('Anhalten'), findsOne);
    semantics.dispose();
  });

  testWidgets(
    'in German with no words of the app\'s, a name the app gives stays as given',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _show(
        tester,
        ListView(
          children: [
            HologramCarousel(
              itemCount: 3,
              autoplayInterval: const Duration(seconds: 5),
              pauseLabel: 'Halt',
              itemBuilder: (context, index) => const SizedBox(height: 40),
            ),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Halt'), findsOne);
      semantics.dispose();
    },
  );
}
