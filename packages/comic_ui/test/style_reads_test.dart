// Parts whose style, or a slot their doc named, nothing read through 2.0.0's first cut (and 1.x): a more link, an
// indicia and a media picture read none of theirs; a menu bar's padding, a range slider's and a wheel picker's text
// style and a tree's foreground and text style went unread. Each now draws the slots its doc names; untouched, each
// draws as before (the screens' goldens).
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFD02020);

Widget _app(Widget child) => ComicApp(
  debugShowCheckedModeBanner: false,
  home: ComicScaffold(body: child),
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

Set<double?> _spacings(WidgetTester tester, String words) => {
  for (final style in _drawn(tester, words)) style?.letterSpacing,
};

const _spaced = ComicStyle(
  textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 3)),
);

void main() {
  testWidgets("a more link draws its style's foreground and text style", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        ComicMoreLink(
          const Text('See all'),
          onPressed: () {},
          style: const ComicStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 3)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'See all'), contains(_red));
    expect(_spacings(tester, 'See all'), contains(3));
  });

  testWidgets("an indicia draws its style's foreground", (tester) async {
    await tester.pumpWidget(
      _app(
        const ComicIndicia(
          Text('No refunds on the cake.'),
          style: ComicStyle(foregroundColor: WidgetStatePropertyAll(_red)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'No refunds on the cake.'), contains(_red));
  });

  testWidgets("a media picture draws its style's side and corners", (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const ComicMedia(
          image: AssetImage('cover'),
          width: 200,
          style: ComicStyle(
            side: WidgetStatePropertyAll(BorderSide(color: _red, width: 5)),
            borderRadius: WidgetStatePropertyAll(
              BorderRadius.all(Radius.circular(24)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final framed = tester
        .widgetList<DecoratedBox>(
          find.descendant(
            of: find.byType(ComicMedia),
            matching: find.byType(DecoratedBox),
          ),
        )
        .map((box) => box.decoration)
        .whereType<ShapeDecoration>()
        .map((d) => d.shape)
        .whereType<OutlinedBorder>();
    expect(framed.map((s) => s.side.color), contains(_red));
    expect(
      framed.whereType<RoundedRectangleBorder>().map((s) => s.borderRadius),
      contains(const BorderRadius.all(Radius.circular(24))),
    );
  });

  testWidgets("a menu bar draws its style's padding", (tester) async {
    Future<double> heightWith(ComicStyle? style) async {
      await tester.pumpWidget(
        _app(
          Align(
            alignment: AlignmentDirectional.topStart,
            child: ComicMenuBar(
              style: style,
              menus: [
                RawMenuEntry(
                  label: 'File',
                  children: [RawMenuEntry(label: 'New', onPressed: () {})],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(ComicMenuBar)).height;
    }

    final own = await heightWith(null);
    final padded = await heightWith(
      const ComicStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(40))),
    );
    expect(padded, greaterThan(own + 40));
  });

  testWidgets("a range slider draws its style's text style", (tester) async {
    await tester.pumpWidget(
      _app(
        ComicRangeSlider(
          label: 'Price',
          values: const RawRangeValues(.2, .8),
          onChanged: (_) {},
          style: _spaced,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_spacings(tester, 'Price'), contains(3));
  });

  testWidgets("a wheel picker draws its style's text style", (tester) async {
    await tester.pumpWidget(
      _app(
        ComicWheelPicker<int>(
          semanticLabel: 'Copies',
          values: const [1, 2, 3, 4, 5],
          value: 2,
          labelOf: (copies) => '$copies',
          onChanged: (_) {},
          style: _spaced,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_spacings(tester, '4'), contains(3));
  });

  testWidgets("a tree draws its style's foreground and text style", (
    tester,
  ) async {
    final tree = RawTreeController<String>(
      roots: const ['Issues'],
      childrenOf: (node) => node == 'Issues' ? const ['Twelve'] : const [],
      expanded: const ['Issues'],
    );
    addTearDown(tree.dispose);
    await tester.pumpWidget(
      _app(
        ComicTreeView<String>(
          controller: tree,
          labelOf: (node) => node,
          style: const ComicStyle(
            foregroundColor: WidgetStatePropertyAll(_red),
            textStyle: WidgetStatePropertyAll(TextStyle(letterSpacing: 3)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_inks(tester, 'Twelve'), contains(_red));
    expect(_spacings(tester, 'Twelve'), contains(3));
  });
}
