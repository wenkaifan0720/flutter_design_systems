// Theme slots that nothing read through 2.0.0's first cut: a section header's, a page heading's, an amount's, an
// empty state's, a list group's, a trail's, a back link's, a file upload's, a fieldset's and the dividers' styles were
// on CivicThemeData and drew nothing. Each is set here on the theme alone and read back where its part draws; with
// none set, each part draws as before (the screens' goldens).
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFD02020);
const _inked = CivicStyle(foregroundColor: WidgetStatePropertyAll(_red));

Widget _app(CivicThemeData Function(CivicThemeData own) theme, Widget child) =>
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: theme(CivicThemeData.light()),
      brightness: Brightness.light,
      home: CivicScaffold(body: SingleChildScrollView(child: child)),
    );

// The styles the words of every span carrying [words] are drawn in, each as the spans above it hand it down.
List<TextStyle?> _drawn(WidgetTester tester, String words) {
  final drawn = <TextStyle?>[];
  void walk(InlineSpan span, TextStyle? above) {
    if (span is! TextSpan) return;
    final own = above == null ? span.style : above.merge(span.style);
    if (span.text?.isNotEmpty ?? false) drawn.add(own);
    for (final child in span.children ?? const <InlineSpan>[]) {
      walk(child, own);
    }
  }

  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    if (rich.text.toPlainText().contains(words)) walk(rich.text, null);
  }
  return drawn;
}

Set<Color?> _inks(WidgetTester tester, String words) => {
  for (final style in _drawn(tester, words)) style?.color,
};

// The colours the boxes under [part] are filled with.
Set<Color?> _fills(WidgetTester tester, Finder part) => {
  for (final box in tester.widgetList<ColoredBox>(
    find.descendant(of: part, matching: find.byType(ColoredBox)),
  ))
    box.color,
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: part, matching: find.byType(DecoratedBox)),
  ))
    switch (box.decoration) {
      ShapeDecoration(:final color) => color,
      BoxDecoration(:final color) => color,
      _ => null,
    },
};

void main() {
  testWidgets(
    "a section header draws sectionHeaderStyle's foreground and padding",
    (tester) async {
      Future<double> heightWith(CivicStyle? style) async {
        await tester.pumpWidget(
          _app(
            (own) => own.copyWith(sectionHeaderStyle: style),
            const CivicSectionHeader(title: Text('Your permits')),
          ),
        );
        await tester.pumpAndSettle();
        return tester.getSize(find.byType(CivicSectionHeader)).height;
      }

      final own = await heightWith(null);
      final padded = await heightWith(
        const CivicStyle(
          foregroundColor: WidgetStatePropertyAll(_red),
          padding: WidgetStatePropertyAll(EdgeInsets.all(40)),
        ),
      );
      expect(_inks(tester, 'Your permits'), contains(_red));
      expect(padded, greaterThan(own + 40));
    },
  );

  testWidgets("a page heading draws pageHeadingStyle's foreground", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(pageHeadingStyle: _inked),
        const CivicPageHeading(Text('Add a book')),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'Add a book'), contains(_red));
  });

  testWidgets("an amount draws amountStyle's foreground", (tester) async {
    await tester.pumpWidget(
      _app((own) => own.copyWith(amountStyle: _inked), const CivicAmount(6250)),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, '62'), contains(_red));
  });

  testWidgets("an empty state draws emptyStateStyle's foreground", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(emptyStateStyle: _inked),
        const CivicEmptyState(title: Text('No applications yet')),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'No applications yet'), contains(_red));
  });

  testWidgets("a list group draws listGroupStyle's fill", (tester) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(
          listGroupStyle: const CivicStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
        const CivicListGroup(
          children: [CivicListRow(title: Text('Visitor permits'))],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_fills(tester, find.byType(CivicListGroup)), contains(_red));
  });

  testWidgets("a trail draws breadcrumbsStyle's foreground", (tester) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(breadcrumbsStyle: _inked),
        CivicBreadcrumbs(
          items: [
            CivicBreadcrumb(label: 'Home', onPressed: () {}),
            const CivicBreadcrumb(label: 'Your applications'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'Your applications'), contains(_red));
    expect(_inks(tester, 'Home'), contains(_red));
  });

  testWidgets("a back link draws backLinkStyle's foreground", (tester) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(backLinkStyle: _inked),
        CivicBackLink(onPressed: () {}, label: const Text('Back to permits')),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'Back to permits'), contains(_red));
  });

  testWidgets("a file upload draws fileUploadStyle's foreground", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(fileUploadStyle: _inked),
        CivicFileUpload(
          chooseLabel: 'Choose file',
          emptyLabel: 'No file chosen',
          onChoose: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'No file chosen'), contains(_red));
  });

  testWidgets("a fieldset draws fieldsetStyle's fill", (tester) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(
          fieldsetStyle: const CivicStyle(
            backgroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
        CivicFieldset(
          labelText: 'How should we contact you?',
          children: [
            CivicCheckbox(value: false, onChanged: (_) {}, labelText: 'Email'),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_fills(tester, find.byType(CivicFieldset)), contains(_red));
  });

  testWidgets("the dividers draw dividerStyle's edge and foreground", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(
          dividerStyle: const CivicStyle(
            sideColor: WidgetStatePropertyAll(_red),
            foregroundColor: WidgetStatePropertyAll(_red),
          ),
        ),
        const Column(
          children: [
            CivicSectionBreak(),
            CivicRadioDivider(label: Text('or')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_fills(tester, find.byType(CivicSectionBreak)), contains(_red));
    expect(_inks(tester, 'or'), contains(_red));
  });

  // Not no-ops: the audit's inventory shows the primary button alone. A start
  // button and a destructive one draw their kinds' theme styles.
  testWidgets("start and destructive buttons draw their kinds' theme styles", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        (own) => own.copyWith(
          startButtonStyle: _inked,
          destructiveButtonStyle: const CivicStyle(
            foregroundColor: WidgetStatePropertyAll(Color(0xFF2020D0)),
          ),
        ),
        Column(
          children: [
            CivicButton.start(onPressed: () {}, child: const Text('Start now')),
            CivicButton(
              onPressed: () {},
              isDestructiveAction: true,
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'Start now'), contains(_red));
    expect(_inks(tester, 'Delete'), contains(const Color(0xFF2020D0)));
  });
}
