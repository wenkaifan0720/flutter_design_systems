import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

// Over a card stands one kind of heading, whatever the card holds: rows, a chart or a timeline.
void main() {
  final w = StintWords(StintLanguage.en);

  Future<void> open(WidgetTester tester, String page, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$page'));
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
  }

  // The headings a page's cards have, by their words: no title of a page or a bar, no greeting and no columns of a table.
  Map<String, (RenderParagraph, Rect)> headings(WidgetTester tester) {
    final titles = {w.greeting, for (final place in Place.values) w.place(place)};
    final said = find.byWidgetPredicate((e) => e is Semantics && (e.properties.header ?? false));
    bool within(Element e) {
      var found = false;
      e.visitAncestorElements((a) => !(found = a.widget is GlassNavigationBar || a.widget is GlassTable));
      return found;
    }

    return {
      for (final e in said.evaluate())
        if (!within(e))
          for (final words in find.descendant(of: find.byElementPredicate((o) => o == e), matching: find.byType(RichText)).evaluate().take(1))
            if ((words.renderObject! as RenderParagraph).text.toPlainText() case final text when !titles.contains(text))
              text: (words.renderObject! as RenderParagraph, tester.getRect(find.byElementPredicate((o) => o == words))),
    };
  }

  const pages = ['today', 'projects', 'team', 'time', 'report', 'settings', 'detail', 'project'];

  for (final (name, size, platform) in const [
    ('a phone', Size(402, 5000), TargetPlatform.iOS),
    ('an upright iPad', Size(820, 5000), TargetPlatform.iOS),
    ('an iPad on its side', Size(1180, 5000), TargetPlatform.iOS),
    ('a Mac', Size(1440, 5000), TargetPlatform.macOS),
  ]) {
    testWidgets('on $name every heading has one style', (tester) async {
      final styles = <Object, List<String>>{};
      for (final page in pages) {
        await open(tester, page, size);
        for (final MapEntry(key: text, value: (words, _)) in headings(tester).entries) {
          final style = words.text.style!;
          (styles[(style.fontSize, style.fontWeight, style.color, style.height)] ??= []).add('$text on $page');
        }
      }
      expect(styles.values.expand((e) => e), hasLength(greaterThan(12)));
      expect(styles, hasLength(1), reason: '$styles');
    }, variant: TargetPlatformVariant.only(platform));
  }

  for (final width in const [402.0, 820.0]) {
    testWidgets('${width.round()} wide the room over every heading is the same', (tester) async {
      for (final page in const ['today', 'time', 'report', 'project', 'settings']) {
        await open(tester, page, Size(width, 5000));
        bool part(Widget e) => e is GlassListSection || e is GlassReorderableSection || e is GlassCard;
        final parts = [
          for (final e in find.byWidgetPredicate(part).evaluate())
            if (find.ancestor(of: find.byElementPredicate((o) => o == e), matching: find.byWidgetPredicate(part)).evaluate().isEmpty)
              (e.widget, tester.getRect(find.byElementPredicate((o) => o == e))),
        ]..sort((a, b) => a.$2.top.compareTo(b.$2.top));
        expect(parts.length, greaterThan(2), reason: page);
        for (final (i, (widget, rect)) in parts.indexed.skip(1)) {
          final (over, above) = parts[i - 1];
          // Two cards side by side, and cards that go together.
          if (widget is GlassCard) continue;
          expect(rect.top - above.bottom, moreOrLessEquals(over is GlassCard ? 17.5 : 0, epsilon: .01), reason: '$page, part $i');
        }
      }
    });
  }

  for (final (width, words) in const [(402.0, 36.0), (440.0, 40.0), (820.0, 40.0)]) {
    testWidgets('${width.round()} wide a heading and what lies under it start on one line, ${words.round()} in', (tester) async {
      for (final (page, heading, part) in [
        ('today', w.recentActivity, GlassTimeline),
        ('report', w.hoursWorked, GlassHeatmap),
        ('report', w.estimateAndActual, GlassScatterChart),
        ('project', w.hoursToDate, GlassLineChart),
      ]) {
        await open(tester, page, Size(width, 5000));
        final (_, over) = headings(tester)[heading]!;
        final under = tester.getRect(find.byType(part).first);
        expect((over.left, under.left, width - under.right), (words, words, words), reason: heading);
      }
    });
  }
}
