import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawStat;

import 'roboto.dart';
import 'scene.dart';

void main() {
  SceneBinding.instance;
  setUpAll(loadRoboto);
  const page = Color(0xFFF2F2F7);
  Widget steps({
    RawStatTrend trend = RawStatTrend.up,
    bool increaseIsPositive = true,
    VoidCallback? onPressed,
  }) => SizedBox(
    width: 320,
    child: GlassStat(
      label: 'Steps today',
      value: '8,412',
      change: '12 %',
      trend: trend,
      increaseIsPositive: increaseIsPositive,
      comparison: 'more than last week',
      history: const [5200, 6100, 5800, 7300, 6900, 8100, 8412],
      historySummary: 'rising all week',
      onPressed: onPressed,
    ),
  );
  Color arrow(WidgetTester t) {
    final painter = t.widgetList<CustomPaint>(
      find.descendant(
        of: find.byType(GlassStat),
        matching: find.byType(CustomPaint),
      ),
    );
    final drawn = painter
        .map((p) => p.painter)
        .whereType<CustomPainter>()
        .where((p) => p.runtimeType.toString() == '_Arrow');
    return (drawn.single as dynamic).color as Color;
  }

  testWidgets(
    'its name small and grey, the figure large, the line of the week across the card under it, and under that how much it moved',
    (t) async {
      await t.pumpWidget(stage(steps(), color: page));
      final name = t.getRect(find.text('Steps today')),
          figure = t.getRect(find.text('8,412'));
      final line = t.getRect(find.byType(GlassSparkline)),
          moved = t.getRect(find.textContaining('more than last week'));
      expect(
        t.getTopLeft(find.text('Steps today')) -
            t.getTopLeft(find.byType(GlassStat)),
        const Offset(18, 18),
      );
      expect(figure.top, greaterThanOrEqualTo(name.bottom));
      expect(figure.height, greaterThan(2 * name.height));
      final card = t.getRect(find.byType(GlassStat));
      expect(line.height, 30);
      expect(
        line.left,
        closeTo(card.left + 18, .01),
        reason: 'across the card',
      );
      expect(
        line.right,
        closeTo(card.right - 18, .01),
        reason: 'across the card',
      );
      expect(
        line.top,
        greaterThanOrEqualTo(figure.bottom),
        reason: 'under the figure',
      );
      expect(moved.top, greaterThanOrEqualTo(line.bottom));
    },
  );

  testWidgets('its card has a soft shadow under it, or none', (t) async {
    await ready(t);
    Future<int> under({required bool shadow, VoidCallback? onPressed}) async {
      await t.pumpWidget(
        stage(
          SizedBox(
            width: 320,
            child: GlassStat(
              label: 'Steps today',
              value: '8,412',
              shadow: shadow,
              onPressed: onPressed,
            ),
          ),
          color: page,
        ),
      );
      final card = t.getRect(find.byType(GlassStat));
      final seen = await see(t);
      return seen.colour(card.bottomCenter + const Offset(0, 6))[0];
    }

    for (final press in [null, () {}]) {
      expect(await under(shadow: true, onPressed: press), lessThan(236));
      expect(await under(shadow: false, onPressed: press), 0xF2);
    }
  });

  testWidgets(
    'a rise is green and a fall red, unless less is better; the colour is never alone',
    (t) async {
      await t.pumpWidget(stage(steps(), color: page));
      expect(arrow(t), const Color(0xFF34C759));
      await t.pumpWidget(stage(steps(trend: RawStatTrend.down), color: page));
      expect(arrow(t), const Color(0xFFFF383C));
      await t.pumpWidget(
        stage(
          steps(trend: RawStatTrend.down, increaseIsPositive: false),
          color: page,
        ),
      );
      expect(arrow(t), const Color(0xFF34C759));
      expect(find.textContaining('more than last week'), findsOneWidget);
    },
  );

  testWidgets(
    'at 200 % the line goes under the figure, and right to left it all starts at the right',
    (t) async {
      await t.pumpWidget(stage(steps(), color: page, text: 2));
      final figure = t.getRect(find.text('8,412')),
          line = t.getRect(find.byType(GlassSparkline));
      expect(line.top, greaterThanOrEqualTo(figure.bottom - 1));
      expect(t.takeException(), isNull);
      await t.pumpWidget(stage(steps(), color: page, way: TextDirection.rtl));
      final card = t.getRect(find.byType(GlassStat));
      expect(card.right - t.getRect(find.text('Steps today')).right, 18);
      expect(t.getRect(find.byType(GlassSparkline)).left - card.left, 18);
    },
  );

  testWidgets(
    'a figure too long for a narrow card is drawn smaller, never past the card\'s sides',
    (t) async {
      await ready(t);
      for (final (label, value, rtl) in const [
        ('This week', '115 h 45 min', false),
        ('Esta semana', '115 h 45 min', false),
        ('本周', '115 小时 45 分钟', false),
        ('هذا الأسبوع', '١١٥ س ٤٥ د', true),
      ]) {
        for (final (desktop, inset) in [(true, 12.0), (false, 18.0)]) {
          for (final text in [1.0, 2.0]) {
            Future<(Rect, Rect, double)> at(double width) async {
              final stat = GlassStat(label: label, value: value);
              await t.pumpWidget(
                stage(
                  DefaultTextStyle.merge(
                    style: const TextStyle(fontFamily: roboto),
                    child: SizedBox(
                      width: width,
                      child: desktop
                          ? GlassSizes.desktop(child: stat)
                          : GlassSizes.touch(child: stat),
                    ),
                  ),
                  color: page,
                  text: text,
                  way: rtl ? TextDirection.rtl : TextDirection.ltr,
                ),
              );
              expect(t.takeException(), isNull);
              final figure = find.text(value);
              return (
                t.getRect(find.byType(GlassStat)),
                t.getRect(figure),
                t.getSize(figure).width,
              );
            }

            final why = '$value, desktop $desktop, words at $text';
            final (wide, whole, own) = await at(430);
            expect(whole.width, closeTo(own, .01), reason: why);
            expect(wide.width, 430);
            final (card, figure, _) = await at(130);
            expect(
              figure.left,
              greaterThanOrEqualTo(card.left + inset - .01),
              reason: why,
            );
            expect(
              figure.right,
              lessThanOrEqualTo(card.right - inset + .01),
              reason: why,
            );
            expect(
              rtl ? card.right - figure.right : figure.left - card.left,
              closeTo(inset, .01),
              reason: why,
            );
            expect(
              figure.width,
              closeTo(math.min(own, 130 - 2 * inset), .01),
              reason: why,
            );
          }
        }
      }
    },
  );

  testWidgets(
    'a screen reader hears it as one, and as a button when it opens something',
    (t) async {
      final heard = t.ensureSemantics();
      await t.pumpWidget(stage(steps(), color: page));
      final node = t.getSemantics(find.byType(RawStat)).getSemanticsData();
      expect(node.label, 'Steps today');
      expect(
        node.value,
        allOf(
          contains('8,412'),
          contains('12 %'),
          contains('more than last week'),
          contains('rising all week'),
        ),
      );
      var presses = 0;
      await t.pumpWidget(stage(steps(onPressed: () => presses++), color: page));
      final button = t.getSemantics(find.byType(GlassStat)).getSemanticsData();
      expect(button.flagsCollection.isButton, isTrue);
      expect(button.label, contains('Steps today'));
      expect(button.value, contains('8,412'));
      await t.tap(find.byType(GlassStat));
      expect(presses, 1);
      heard.dispose();
    },
  );

  testWidgets(
    'as high with a footnote as with a change, so that tiles side by side end together',
    (t) async {
      Future<Size> size({String? change, String? footnote}) async {
        await t.pumpWidget(
          stage(
            SizedBox(
              width: 320,
              child: GlassStat(
                label: 'Focus time',
                value: '15 h',
                change: change,
                trend: change == null ? null : RawStatTrend.up,
                footnote: footnote,
              ),
            ),
            color: page,
          ),
        );
        return t.getSize(find.byType(GlassStat));
      }

      final moved = await size(change: '12 %');
      expect(await size(footnote: 'this week'), moved);
      final both = await size(change: '12 %', footnote: 'this week');
      expect(both.height, greaterThan(moved.height + 13));
    },
  );

  testWidgets('right to left, the change keeps its figures before its sign', (
    t,
  ) async {
    await t.pumpWidget(stage(steps(), color: page, way: TextDirection.rtl));
    final words = find.textContaining('more than last week');
    final text = t
        .widget<RichText>(
          find
              .descendant(
                of: find.byType(GlassStat),
                matching: find.byType(RichText),
              )
              .at(2),
        )
        .text
        .toPlainText();
    expect(words, findsOneWidget);
    expect(text, contains('\u206612 %\u2069'));
  });
}
