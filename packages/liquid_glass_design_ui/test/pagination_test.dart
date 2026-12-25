import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart' show GlassChoice;

import 'scene.dart';

// Pages between a step back and a step on: places on glass where they fit, "3 of 20" and a menu on a phone.
void main() {
  SceneBinding.instance;
  const pad = Size(1024, 768), phone = Size(402, 874), mac = Size(900, 600);
  final went = <int>[];

  Future<void> show(
    WidgetTester t, {
    int index = 4,
    int count = 20,
    bool on = true,
    bool desk = false,
    Size size = pad,
    double? width,
    TextDirection way = TextDirection.ltr,
    double text = 1,
  }) async {
    await ready(t, size: size);
    // An overlay keeps its first entries: a new one each time.
    await t.pumpWidget(const SizedBox());
    went.clear();
    Widget sized(Widget child) => desk
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    final pages = GlassPagination(
      index: index,
      count: count,
      onChanged: on ? went.add : null,
      semanticLabel: 'Results',
    );
    await t.pumpWidget(
      stage(
        sized(
          Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => Center(
                  child: width == null
                      ? pages
                      : SizedBox(width: width, child: pages),
                ),
              ),
            ],
          ),
        ),
        way: way,
        text: text,
        size: size,
      ),
    );
    await t.pumpAndSettle();
  }

  Finder places() => find.byType(GlassChoice);

  testWidgets(
    'on an iPad the pages are places on glass, as many at every page, so the glass keeps its width',
    (t) async {
      final semantics = t.ensureSemantics();
      final widths = <double>{};
      for (final index in [0, 3, 4, 9, 16, 19]) {
        await show(t, index: index);
        expect(places(), findsOneWidget);
        expect(find.textContaining('of'), findsNothing);
        widths.add(t.getSize(places()).width);
      }
      // Seven places of 38: "1", a "…" or a page, three pages, a "…" or a page, "20".
      expect(widths, hasLength(1));
      expect(widths.single / 7, greaterThanOrEqualTo(38));
      expect(t.getSize(places()).height, 36);
      expect(t.getSize(find.bySemanticsLabel('Previous page')).height, 44);
      await show(t, index: 4);
      await t.tap(find.descendant(of: places(), matching: find.text('6')).last);
      await t.pumpAndSettle();
      expect(went, [5]);
      semantics.dispose();
    },
  );

  testWidgets(
    'a touch on "…" steps a run of pages that way, and a screen reader hears the page it goes to',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, index: 4);
      // Page 5 of 20: 1, … (2 and 3), 4, 5, 6, … (7 to 19), 20.
      expect(find.bySemanticsLabel('2 of 20'), findsOneWidget);
      expect(find.bySemanticsLabel('8 of 20'), findsOneWidget);
      await t.tap(find.descendant(of: places(), matching: find.text('…')).last);
      await t.pumpAndSettle();
      expect(went, [7]);
      // Near an end the run reaches no further than the pages folded away.
      await show(t, index: 0);
      await t.tap(find.descendant(of: places(), matching: find.text('…')).last);
      await t.pumpAndSettle();
      expect(went, [5]);
      semantics.dispose();
    },
  );

  testWidgets(
    'the page shown is selected, the steps are Previous and Next page, and the row is a region of its name',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, index: 4);
      expect(
        t.getSemantics(find.bySemanticsLabel('5 of 20')),
        isSemantics(isSelected: true, isButton: true, hasTapAction: true),
      );
      expect(
        t.getSemantics(find.bySemanticsLabel('6 of 20')),
        isSemantics(isSelected: false, isButton: true, hasTapAction: true),
      );
      expect(find.bySemanticsLabel('Results'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Next page'));
      await t.tap(find.bySemanticsLabel('Previous page'));
      expect(went, [5, 3]);
      await show(t, index: 0);
      await t.tap(find.bySemanticsLabel('Previous page'));
      expect(went, isEmpty);
      expect(
        t.getSemantics(find.bySemanticsLabel('Previous page')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      semantics.dispose();
    },
  );

  testWidgets(
    'on a phone "3 of 20" stands between the steps and opens a menu of every page',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, size: phone, index: 2);
      expect(places(), findsNothing);
      expect(find.text('…'), findsNothing);
      final count = find.textContaining('of');
      expect(count, findsOneWidget);
      expect(t.getSize(find.bySemanticsLabel('Next page')).height, 44);
      await t.tap(count);
      await t.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      await t.tap(find.text('7'));
      await t.pumpAndSettle();
      expect(went, [6]);
      semantics.dispose();
    },
  );

  testWidgets(
    "where the steps don't fit the places stand alone, and where the places don't the count stands there instead",
    (t) async {
      final semantics = t.ensureSemantics();
      // Seven places of 50 in the test's font, and 8 of glass round them: 358.
      await show(t, width: 380);
      expect(places(), findsOneWidget);
      expect(find.bySemanticsLabel('Next page'), findsNothing);
      expect(
        t.getSize(find.bySemanticsLabel('6 of 20')).height,
        greaterThan(30),
      );
      await show(t, width: 300);
      expect(places(), findsNothing);
      expect(find.textContaining('of'), findsOneWidget);
      expect(t.takeException(), isNull);
      semantics.dispose();
    },
  );

  testWidgets(
    'right to left, "5 of 12" still reads 5 of 12: its numbers set apart, its line in the words\' own direction',
    (t) async {
      await show(t, index: 4, count: 12, size: phone, way: TextDirection.rtl);
      final text = t.widget<Text>(find.textContaining('of'));
      expect(text.data, '\u{2068}5\u{2069} of \u{2068}12\u{2069}');
      expect(text.textDirection, TextDirection.ltr);
      final line = t.renderObject<RenderParagraph>(find.textContaining('of'));
      double at(int i) =>
          line.getOffsetForCaret(TextPosition(offset: i), Rect.zero).dx;
      expect(
        at(text.data!.indexOf('5')),
        lessThan(at(text.data!.indexOf('12'))),
      );
    },
  );

  testWidgets(
    'right to left the first page is at the right, and the step back with it',
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, way: TextDirection.rtl);
      double x(String label) => t.getCenter(find.bySemanticsLabel(label)).dx;
      expect(x('Previous page'), greaterThan(x('Next page')));
      expect(x('1 of 20'), greaterThan(x('20 of 20')));
      semantics.dispose();
    },
  );

  testWidgets(
    "with a Mac's sizes the places are 28 high, on glass as high as the steps",
    (t) async {
      final semantics = t.ensureSemantics();
      await show(t, desk: true, size: mac);
      expect(t.getSize(places()).height, 28);
      expect(t.getSize(places()).width / 7, greaterThanOrEqualTo(30));
      expect(t.getSize(find.bySemanticsLabel('Next page')).height, 36);
      semantics.dispose();
    },
  );

  testWidgets('off, nothing goes anywhere and the count opens no menu', (
    t,
  ) async {
    final semantics = t.ensureSemantics();
    await show(t, on: false);
    await t.tap(find.descendant(of: places(), matching: find.text('6')).last);
    await t.pumpAndSettle();
    expect(went, isEmpty);
    expect(
      t.getSemantics(find.bySemanticsLabel('Next page')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await show(t, on: false, size: phone);
    await t.tap(find.textContaining('of'));
    await t.pumpAndSettle();
    expect(find.text('7'), findsNothing);
    semantics.dispose();
  });

  testWidgets(
    'the keys take the places as one: the arrows go a page back or on, Home and End to the ends, mirrored right to left',
    (t) async {
      for (final way in TextDirection.values) {
        await show(t, index: 4, way: way);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.sendKeyEvent(LogicalKeyboardKey.home);
        await t.sendKeyEvent(LogicalKeyboardKey.end);
        expect(went, [way == TextDirection.ltr ? 5 : 3, 0, 19], reason: '$way');
      }
    },
  );

  testWidgets(
    'the row has one height at every text size, on a phone, an iPad and a Mac',
    (t) async {
      final semantics = t.ensureSemantics();
      for (final (size, desk) in [(phone, false), (pad, false), (mac, true)]) {
        for (final text in [1.0, 1.3, 1.5, 2.0, 3.0]) {
          await show(t, size: size, desk: desk, text: text);
          final middle = size == phone
              ? find.byType(GlassMenu)
              : find.ancestor(of: places(), matching: find.byType(Glass)).first;
          final heights = {
            for (final part in [
              find.bySemanticsLabel('Previous page'),
              find.bySemanticsLabel('Next page'),
              middle,
            ])
              t.getSize(part).height,
          };
          expect(
            heights,
            hasLength(1),
            reason: '${size.width} at $text: $heights',
          );
        }
      }
      semantics.dispose();
    },
  );

  testWidgets("larger words make it larger, as far as a bar's do", (t) async {
    await show(t, text: 2);
    // 44 and 1.2 times the 8.5 points that 17-point words grow by at 150 %.
    expect(
      t.getSize(places()).height,
      moreOrLessEquals(54.2 - 8, epsilon: .01),
    );
    expect(t.takeException(), isNull);
  });
}
