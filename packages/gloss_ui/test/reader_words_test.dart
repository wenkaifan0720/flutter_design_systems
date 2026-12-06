/// Gloss's figures in the reader's digits and its chrome words from ui_core:
/// a file's size, a badge's count, a meter's share, a skeleton's and a
/// one-time code field's names; and an act with no words wears its glyph.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('de'),
  bool settle = true,
}) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      locale: locale,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, page) => GlossHost(child: page!),
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(width: 358, child: child),
      ),
    ),
  );
  // A skeleton shimmers as long as it shows: pump a frame, not a settle.
  settle
      ? await tester.pumpAndSettle()
      : await tester.pump(const Duration(milliseconds: 100));
}

RawWidgetsLocalizations _words(WidgetTester tester, Type of) =>
    RawWidgetsLocalizations.of(tester.element(find.byType(of)));

void main() {
  testWidgets("a file's size is written in the reader's digits", (
    tester,
  ) async {
    await _pump(
      tester,
      const GlossFileDrop(
        chooseLabel: 'Dateien wählen',
        onChoose: null,
        files: [GlossFile(name: 'menu.pdf', bytes: 1572864)],
      ),
    );
    expect(find.text('1,5 MB'), findsOneWidget);
    expect(find.text('Dateien wählen'), findsOneWidget);
  });

  testWidgets("a badge counts in the reader's digits", (tester) async {
    await _pump(tester, const GlossBadge(count: 5), locale: const Locale('ar'));
    final five = _words(tester, GlossBadge).formatDecimal(5);
    expect(five, isNot('5'));
    expect(find.text(five), findsOneWidget);
  });

  testWidgets("a meter's share is written as the reader writes one", (
    tester,
  ) async {
    await _pump(tester, const GlossMeter(value: 0.6, label: Text('Vorrat')));
    final share = _words(tester, GlossMeter).formatPercent(0.6);
    expect(share, isNot('60%'));
    expect(find.text(share), findsOneWidget);
  });

  testWidgets("a skeleton and a one-time code field take ui_core's words", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        children: [GlossSkeleton(width: 120), GlossOtpField()],
      ),
      settle: false,
    );
    final words = _words(tester, GlossSkeleton);
    expect(words.loadingLabel, isNot('Loading'));
    expect(find.bySemanticsLabel(words.loadingLabel), findsOneWidget);
    expect(words.oneTimeCodeLabel, isNot('One-time code'));
    expect(find.bySemanticsLabel(words.oneTimeCodeLabel), findsWidgets);
    semantics.dispose();
  });

  testWidgets('an act with no words wears its glyph alone on a desk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      GlossActKey(
        icon: const Icon(LucideIcons.plus),
        label: '',
        onPressed: () {},
      ),
    );
    expect(find.byType(GlossIconButton), findsOneWidget);
    expect(find.byType(GlossButton), findsNothing);
  });
}
