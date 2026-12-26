import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// The round mark before a task on a Mac, on each page that lists tasks: as far from the row's edge and at least as far from its words, however
// large the text.
void main() {
  for (final page in const ['today', 'tasks', 'project']) {
    testWidgets('a round mark keeps its room as the text grows: $page', variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1440, 1800);
      addTearDown(tester.view.reset);
      double? left, room;
      for (final scale in const ['1.0', '1.35', '1.6', '2.0']) {
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&page=$page&scale=$scale'));
        final settings = StintSettings(launch);
        addTearDown(settings.dispose);
        await tester.pumpWidget(
          StintLiquidGlassDesign(
            key: UniqueKey(),
            launch: launch.sharing(settings),
            repository: StintRepository(clock: () => studyMorning),
          ),
        );
        await tester.pumpAndSettle();
        final mark = find.descendant(of: find.byType(GlassCheckCircle), matching: find.byType(CustomPaint)).first, disc = tester.getRect(mark);
        final words = find
            .byType(RichText)
            .evaluate()
            .map((e) => tester.getRect(find.byWidget(e.widget)))
            .where((r) => r.left > disc.center.dx && r.top < disc.center.dy && r.bottom > disc.center.dy)
            .reduce((a, b) => a.left < b.left ? a : b);
        final gap = words.left - disc.right;
        left ??= disc.left;
        room ??= gap;
        expect(disc.left, closeTo(left, .5), reason: 'the edge at $scale');
        expect(gap, greaterThanOrEqualTo(room - .5), reason: 'the words at $scale');
      }
    });
  }

  // In a narrow window with larger text the timer's keys go under its time, and the week's hours have the whole width of their tile.
  for (final scale in const ['1.35', '2.0']) {
    testWidgets("the timer's keys and the week's hours stay within their cards, words at $scale", variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(1024, 1200);
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=en&page=today&scale=$scale'));
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StintLiquidGlassDesign(
          launch: launch.sharing(settings),
          repository: StintRepository(clock: () => studyMorning),
        ),
      );
      await tester.pumpAndSettle();
      final line = tester.getRect(find.byType(GlassProgressBar).first);
      for (final words in const ['Stop', 'Switch task']) {
        expect(tester.getRect(find.widgetWithText(GlassButton, words)).right, lessThanOrEqualTo(line.right), reason: words);
      }
    });
  }

  // Two tiles stand side by side as long as no word in them is broken.
  testWidgets("the week's tiles go one under another where a word has no room", variant: TargetPlatformVariant.only(TargetPlatform.macOS), (tester) async {
    Future<(Rect, Rect)> tiles(double width, String scale, [StintLanguage language = StintLanguage.es]) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = Size(width, 1200);
      addTearDown(tester.view.reset);
      final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?lang=${language.name}&page=today&scale=$scale'));
      final settings = StintSettings(launch);
      addTearDown(settings.dispose);
      await tester.pumpWidget(
        StintLiquidGlassDesign(
          key: UniqueKey(),
          launch: launch.sharing(settings),
          repository: StintRepository(clock: () => studyMorning),
        ),
      );
      await tester.pumpAndSettle();
      final words = StintWords(language);
      return (tester.getRect(find.text(words.openTasks)), tester.getRect(find.text(words.hoursThisWeek)));
    }

    final (open, hours) = await tiles(1440, '1.0', StintLanguage.en);
    expect(hours.top, open.top);
    expect(hours.left, greaterThan(open.right));
    // The hours are one figure: neither cut nor on two lines.
    await tiles(1024, '1.35', StintLanguage.en);
    final figure = tester.renderObject<RenderParagraph>(find.text(const StintWords().duration(945)).first);
    expect(figure.size.width, greaterThanOrEqualTo(figure.getMaxIntrinsicWidth(double.infinity)));
    expect(figure.size.height, lessThan(26 * 1.35 * 1.5));
    final (openLarge, hoursLarge) = await tiles(1024, '2.0');
    expect(hoursLarge.left, openLarge.left);
    expect(hoursLarge.top, greaterThan(openLarge.bottom));
    // What happened, and when, on one line of small words under it.
    expect(find.textContaining(RegExp('.+ · .+ min')), findsWidgets);
  });
}
