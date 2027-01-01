import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A tab's name keeps its size however long it is. iOS 27.2 in the simulator: an iPhone's are 10 points high, set up to 1.2 closer and then cut
// off with an ellipsis; an iPad's at the top 17, at most 200 wide, and cut off there. Each letter is a square here, as in all tests.
void main() {
  const long = 'Quarterly figures for the harbour, second draft';

  Future<void> show(
    WidgetTester t,
    Widget child, {
    bool desk = false,
    double width = 402,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = Size(width, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: way,
          child: GlassScope(
            child: desk
                ? GlassSizes.desktop(child: child!)
                : GlassSizes.touch(child: child!),
          ),
        ),
        home: Center(child: child),
      ),
    );
    await t.pump(const Duration(milliseconds: 500));
  }

  List<GlassTab> tabs(List<String> names) => [
    for (final name in names)
      GlassTab(label: name, icon: const SizedBox.square(dimension: 20)),
  ];
  Widget bar(List<String> names, {int index = 0}) =>
      GlassTabBar(tabs: tabs(names), index: index, onChanged: (_) {});
  Widget strip(List<String> names, {int index = 0}) =>
      GlassTabBar.strip(tabs: tabs(names), index: index, onChanged: (_) {});
  Widget rail(List<String> names) =>
      GlassTabBar.rail(tabs: tabs(names), index: 0, onChanged: (_) {});

  // The name as it stands in the bar, and how large it is drawn beside the size it was given.
  RenderParagraph name(WidgetTester t, String words) =>
      t.renderObject(find.text(words).hitTestable().first);
  double drawn(RenderParagraph name) =>
      MatrixUtils.transformRect(
        name.getTransformTo(null),
        const Rect.fromLTWH(0, 0, 1, 1),
      ).height *
      name.text.style!.fontSize!;
  double closer(RenderParagraph name) => name.text.style!.letterSpacing ?? 0;

  testWidgets("along the bottom: 10 points, set closer, then cut off", (
    t,
  ) async {
    await show(t, bar(['Today', 'Places', long, 'You']));
    final cut = name(t, long);
    expect(drawn(cut), 10);
    expect(cut.didExceedMaxLines, isTrue);
    expect(closer(cut), closeTo(-1.2, .001));
    // The others are as they were.
    for (final words in ['Today', 'Places', 'You']) {
      final whole = name(t, words);
      expect(drawn(whole), 10, reason: words);
      expect(whole.didExceedMaxLines, isFalse, reason: words);
      expect(closer(whole), 0, reason: words);
    }
    // All of them inside the bar, none over another.
    var end = t.getRect(find.byType(GlassTabBar)).left;
    for (final words in ['Today', 'Places', long, 'You']) {
      final at = t.getRect(find.text(words).hitTestable().first);
      expect(at.left, greaterThan(end), reason: words);
      end = at.right;
    }
    expect(end, lessThan(t.getRect(find.byType(GlassTabBar)).right));
  });

  testWidgets('a little too long: closer, and all of it there', (t) async {
    const words = ['Conversation', 'Announcement', 'You'];
    await show(t, bar(words), width: 280);
    for (final word in words) {
      final at = name(t, word);
      expect(drawn(at), 10, reason: word);
      expect(at.didExceedMaxLines, isFalse, reason: word);
      expect(
        closer(at),
        word == 'You' ? 0 : inExclusiveRange(-1.2, 0),
        reason: word,
      );
    }
  });

  testWidgets('letters that join are not pulled together', (t) async {
    final words = String.fromCharCodes([
      for (var i = 0; i < 40; i++) 0x628 + i % 3,
    ]);
    await show(t, bar(['Today', words, 'You']), way: TextDirection.rtl);
    final cut = name(t, words);
    expect(drawn(cut), 10);
    expect(cut.didExceedMaxLines, isTrue);
    expect(closer(cut), 0);
  });

  for (final desk in [false, true]) {
    testWidgets(
      "at the top${desk ? " with a Mac's sizes" : ''}: as wide as an iPad's at most",
      (t) async {
        final size = desk ? 13.0 : 17.0;
        for (final index in [0, 1]) {
          await show(
            t,
            strip([long, 'Places', 'You'], index: index),
            desk: desk,
            width: 1200,
          );
          final cut = name(t, long);
          expect(drawn(cut), size, reason: '$index');
          expect(cut.didExceedMaxLines, isTrue, reason: '$index');
          expect(cut.size.width, closeTo(size * 200 / 17, .01));
          expect(closer(cut), 0);
          expect(name(t, 'Places').didExceedMaxLines, isFalse);
          final glass = t.getSize(find.byType(GlassTabBar)).width;
          expect(
            glass,
            closeTo(8 + size * 200 / 17 + 9 * size + 6 * (desk ? 14 : 16), .5),
          );
        }
      },
    );

    testWidgets(
      "at the side${desk ? " with a Mac's sizes" : ''}: closer, then cut off",
      (t) async {
        await show(t, rail([long, 'Places', 'You']), desk: desk, width: 1200);
        final cut = name(t, long), size = desk ? 11.0 : 12.0;
        expect(drawn(cut), size);
        expect(cut.didExceedMaxLines, isTrue);
        expect(closer(cut), closeTo(-.12 * size, .001));
        expect(closer(name(t, 'You')), 0);
      },
    );
  }

  for (final (kind, build, width) in [
    ('at the top', strip, 1200.0),
    ('at the side', rail, 1200.0),
    ('along the bottom', bar, 500.0),
  ]) {
    testWidgets('$kind: a pointer that rests on a cut name brings all of it', (
      t,
    ) async {
      await show(
        t,
        build([long, 'Places', 'You', 'All']),
        desk: true,
        width: width,
      );
      final before = find.text(long, findRichText: true).evaluate().length;
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      final at = t.getCenter(find.text(long).hitTestable().first);
      await mouse.moveTo(at);
      await mouse.moveTo(at + const Offset(2, 0));
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(milliseconds: 150));
      Iterable<RenderParagraph> whole() => t
          .renderObjectList<RenderParagraph>(
            find.text(long, findRichText: true),
          )
          .where((p) => p.maxLines != 1);
      expect(whole(), hasLength(1));
      expect(find.text(long, findRichText: true), findsNWidgets(before + 1));
      // In their own spacing, however close the cut ones are.
      final size = name(t, long).text.style!.fontSize!;
      expect(whole().single.size.width, closeTo(long.length * size, .01));
      await mouse.moveTo(Offset.zero);
      await t.pump();
      await t.pump(const Duration(milliseconds: 150));
      await t.pump();
      expect(whole(), isEmpty);
    });
  }

  testWidgets('a screen reader hears all of a cut name', (t) async {
    final handle = t.ensureSemantics();
    await show(t, bar(['Today', long, 'You', 'All']));
    expect(find.bySemanticsLabel(RegExp(long)), findsOneWidget);
    handle.dispose();
  });
}
