// What an adopter's first app found in 0.1.0, as laws: a dialog's actions
// follow its words at a desk; a description list's term and words share a
// baseline; the side column's header stands in the title's face on the app
// bar title's baseline; a screen's body starts 24 under the app bar's band;
// a second failed save keeps the focus on the first wrong field. Each reads
// only what the app shows, so it runs on 0.1.0 and on the head alike.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'law_support.dart';
import 'palettes.dart';
import 'support/host.dart';
import 'support/plain_page.dart';

/// Where [words]' first line stands its alphabetic baseline, globally: the
/// paragraph's top and its own words' baseline, laid out again as it is.
double baselineOf(WidgetTester tester, Finder words) {
  final p = paragraphOf(tester, words);
  final painter = TextPainter(
    text: p.text,
    textDirection: p.textDirection,
    textAlign: p.textAlign,
    textScaler: p.textScaler,
    maxLines: p.maxLines,
    locale: p.locale,
    strutStyle: p.strutStyle,
    textWidthBasis: p.textWidthBasis,
    textHeightBehavior: p.textHeightBehavior,
  )..layout(maxWidth: p.size.width);
  final baseline = painter.computeDistanceToActualBaseline(
    TextBaseline.alphabetic,
  );
  painter.dispose();
  return p.localToGlobal(Offset.zero).dy + baseline;
}

/// Words as Lacquer sets them (a button's in capitals), whatever their case.
Finder words(String text) => find.byWidgetPredicate(
  (w) =>
      w is RichText &&
      w.text.toPlainText().trim().toLowerCase() == text.toLowerCase(),
);

/// [home] in an app with Lacquer's host over its navigator, [width] wide.
Future<void> pumpApp(
  WidgetTester tester,
  Widget home, {
  double width = 390,
  Brightness brightness = Brightness.dark,
}) async {
  window(tester, width);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: lacquerPages,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [RawWidgetsLocalizations.delegate],
      builder: (context, child) =>
          LacquerHost(brightness: brightness, child: child!),
      home: home,
    ),
  );
  await settle(tester);
}

LacquerDialog _dialog({required bool crown}) => LacquerDialog(
  alignment: crown ? Alignment.center : AlignmentDirectional.centerStart,
  title: const Text('Move the book?'),
  content: const Text('It moves to Finished, with its notes.'),
  actions: [
    LacquerButton(onPressed: () {}, child: const Text('Keep')),
    LacquerButton.primary(onPressed: () {}, child: const Text('Move')),
  ],
);

Widget _shelf() => LacquerScaffold.branches(
  header: const Text('Shelf'),
  destinations: const [
    LacquerDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Books')),
    LacquerDestination(
      icon: Icon(LucideIcons.settings),
      label: Text('Settings'),
    ),
  ],
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  branches: [
    (context) => const LacquerScreen(
      topBar: LacquerAppBar(title: Text('Library')),
      body: Text('First line'),
    ),
    (context) => const LacquerScreen(
      topBar: LacquerAppBar(title: Text('Settings')),
      body: Text('Settings'),
    ),
  ],
);

void main() {
  setUpAll(loadLacquerFonts);

  group('a dialog at a desk', () {
    for (final crown in [true, false]) {
      testWidgets(
        crown
            ? 'a crowned dialog centres its actions under its centred words'
            : 'an uncrowned dialog stands its actions at the end',
        (tester) async {
          await pumpLacquer(tester, _dialog(crown: crown), width: 1440);
          final bar = rectOf(tester, find.byType(RawActionBar));
          final keep = rectOf(tester, words('Keep'));
          final move = rectOf(
            tester,
            find.ancestor(
              of: words('Move'),
              matching: find.byType(LacquerButton),
            ),
          );
          final first = rectOf(
            tester,
            find.ancestor(
              of: words('Keep'),
              matching: find.byType(LacquerButton),
            ),
          );
          expect(keep.left, lessThan(move.left));
          if (crown) {
            expect(
              (first.left + move.right) / 2,
              moreOrLessEquals(bar.center.dx, epsilon: 1),
              reason: 'actions ${first.left}..${move.right}, bar $bar',
            );
          } else {
            expect(
              move.right,
              moreOrLessEquals(bar.right, epsilon: 1),
              reason: 'the main action ends on the bar\'s end: $move in $bar',
            );
          }
        },
      );
    }
  });

  testWidgets('a description list sets its term on its words\' baseline when '
      'they stand side by side', (tester) async {
    await pumpLacquer(
      tester,
      const LacquerDescriptionList(
        entries: [
          LacquerDescription(Text('Author'), Text('Susanna Clarke')),
          LacquerDescription(Text('Started'), Text('Oct 2, 2026')),
        ],
      ),
      width: 1024,
    );
    for (final (term, words) in [
      ('AUTHOR', 'Susanna Clarke'),
      ('STARTED', 'Oct 2, 2026'),
    ]) {
      final t = baselineOf(tester, find.text(term));
      final w = baselineOf(tester, find.text(words));
      expect(
        t,
        moreOrLessEquals(w, epsilon: 0.5),
        reason: '$term $t, $words $w',
      );
    }
  });

  for (final b in Brightness.values) {
    testWidgets('the side column\'s header stands in the title\'s face on the '
        'app bar title\'s baseline, by ${b.name}', (tester) async {
      await pumpApp(tester, _shelf(), width: 1440, brightness: b);
      final theme = lacquerPreset('noire', b);
      final header = paragraphOf(tester, find.text('Shelf'));
      final style = header.text.style!;
      expect(style.fontSize, theme.textTheme.title.fontSize);
      expect(style.fontFamily, theme.textTheme.title.fontFamily);
      expect(style.color, theme.colors.text);
      expect(
        baselineOf(tester, find.text('Shelf')),
        moreOrLessEquals(
          baselineOf(tester, find.text('Library')),
          epsilon: 0.5,
        ),
      );
    });
  }

  testWidgets('the header keeps the app bar title\'s baseline at twice the '
      'size', (tester) async {
    window(tester, 1440);
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: lacquerPages,
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [RawWidgetsLocalizations.delegate],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: LacquerHost(child: child!),
        ),
        home: _shelf(),
      ),
    );
    await settle(tester);
    expect(
      baselineOf(tester, find.text('Shelf')),
      moreOrLessEquals(baselineOf(tester, find.text('Library')), epsilon: 0.5),
    );
  });

  for (final width in [390.0, 1440.0]) {
    testWidgets('a screen\'s body starts 24 under the app bar\'s band at '
        '${width.toInt()}', (tester) async {
      await pumpApp(
        tester,
        const LacquerScreen(
          topBar: LacquerAppBar(title: Text('Library')),
          body: Text('First line'),
        ),
        width: width,
      );
      final band = rectOf(tester, find.byType(LacquerFrameBand));
      final first = rectOf(tester, find.text('First line'));
      expect(first.top - band.bottom, moreOrLessEquals(24, epsilon: 0.5));
    });
  }

  testWidgets('a second failed save keeps the focus on the first wrong field '
      '(report F5)', (tester) async {
    final title = TextEditingController();
    addTearDown(title.dispose);
    var saved = 0;
    await pumpApp(
      tester,
      LacquerScreen(
        topBar: const LacquerAppBar(title: Text('Add a book')),
        body: RawForm(
          onSubmitted: () => saved++,
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LacquerTextField(
                  labelText: 'Title',
                  controller: title,
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Give the book a title.'
                      : null,
                ),
                const SizedBox(height: LacquerSpacing.large),
                LacquerButton.primary(
                  onPressed: () => RawForm.of(context).submit(),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    bool titleFocused() => tester
        .widget<EditableText>(find.byType(EditableText))
        .focusNode
        .hasPrimaryFocus;
    for (var attempt = 1; attempt <= 3; attempt++) {
      await tester.tap(words('Save'));
      await settle(tester, 20);
      expect(find.text('Give the book a title.'), findsOneWidget);
      expect(titleFocused(), isTrue, reason: 'after failed save $attempt');
      // Away from the field, so the next save has the focus to move.
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(tester, 5);
    }
    await tester.enterText(find.byType(EditableText), 'Piranesi');
    await tester.tap(words('Save'));
    await settle(tester, 20);
    expect(saved, 1);
  });
}
