// The words Fluent 2's parts say with nothing given (a task status's, a
// presence's, a week day's events, a counter's figure) are
// the installed Fluent2Localizations' and ui_core's, so an app in another
// language hears its own.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class _German extends Fluent2LocalizationsEn {
  const _German();

  @override
  String get hasEvents => 'Mit Terminen';
  @override
  String get taskDone => 'Erledigt';
  @override
  String get presenceAvailable => 'verfügbar';
}

class _Words extends LocalizationsDelegate<Fluent2Localizations> {
  const _Words();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<Fluent2Localizations> load(Locale locale) =>
      SynchronousFuture<Fluent2Localizations>(const _German());

  @override
  bool shouldReload(_Words old) => false;
}

Widget _app(Widget page) => WidgetsApp(
  color: const Color(0xFF000000),
  locale: const Locale('de'),
  supportedLocales: RawWidgetsLocalizations.supportedLocales,
  localizationsDelegates: const [_Words(), RawWidgetsLocalizations.delegate],
  builder: (context, child) => Fluent2Host(child: child!),
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, _, _) => Center(
      child: SizedBox(
        width: 360,
        child: Column(mainAxisSize: MainAxisSize.min, children: [page]),
      ),
    ),
  ),
);

void main() {
  testWidgets('a status glyph and a presence badge read the app\'s words', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Fluent2StatusGlyph(Fluent2TaskStatus.done),
            Fluent2PresenceBadge(Fluent2Presence.available),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Erledigt'), findsOneWidget);
    expect(find.bySemanticsLabel('verfügbar'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets(
    'a week day with events and a counter speak the app\'s language',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Fluent2WeekStrip(
                value: DateTime(2026, 11, 3),
                today: DateTime(2026, 11, 3),
                hasEvents: (day) => day.day == 5,
                onChanged: (_) {},
              ),
              const Fluent2Counter(value: 1284),
            ],
          ),
        ),
      );
      final names = RawWidgetsLocalizations.of(
        tester.element(find.byType(Fluent2WeekStrip)),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(names.formatFullDate(DateTime(2026, 11, 5))),
        ),
        isSemantics(value: 'Mit Terminen'),
      );
      expect(find.text(names.formatDecimal(1284)), findsOneWidget);
      expect(names.formatDecimal(1284), isNot('1,284'));
      semantics.dispose();
    },
  );
}
