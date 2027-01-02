import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph, RendererBinding;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The edge of a sidebar with a Mac's sizes, as an NSSplitViewController's on macOS 27.3: taken from 3 before it to 2.5 after it, it goes with
// the pointer and stops at the least and the largest width; past half the least the sidebar folds at once, and in the same drag it comes
// back at half the width it had; shown again by its button it is as wide as before.
void main() {
  SceneBinding.instance;
  const size = Size(1280, 800), middle = 400.0;
  late double inset;
  late List<double> told;
  late GlassSplitColumns columns;
  late double given;

  setUp(() {
    told = [];
    columns = GlassSplitColumns.all;
    given = 220;
  });

  Future<void> show(
    WidgetTester t, {
    bool desk = true,
    bool tabs = false,
    TextDirection way = TextDirection.ltr,
    Size size = size,
    String last = 'Sent',
  }) async {
    await ready(t, size: size);
    final sections = [
      GlassSidebarSection(
        items: [
          const GlassSidebarItem(
            value: 0,
            icon: SizedBox.square(dimension: 20),
            label: Text('Inbox'),
          ),
          GlassSidebarItem(
            value: 1,
            icon: const SizedBox.square(dimension: 20),
            label: Text(last),
          ),
        ],
      ),
    ];
    await t.pumpWidget(
      stage(
        Directionality(
          textDirection: way,
          child: (desk ? GlassSizes.desktop : GlassSizes.touch)(
            child: StatefulBuilder(
              builder: (context, set) {
                void changed(GlassSplitColumns now) => set(() => columns = now);
                final page = Builder(
                  builder: (context) {
                    final safe = MediaQuery.paddingOf(context);
                    inset = way == TextDirection.ltr ? safe.left : safe.right;
                    return const ColoredBox(
                      color: Color(0xFFFFFFFF),
                      child: SizedBox.expand(),
                    );
                  },
                );
                return tabs
                    ? GlassSplitView.tabs(
                        columns: columns,
                        onColumnsChanged: changed,
                        sidebarWidth: given,
                        onSidebarWidthChanged: told.add,
                        sidebar: GlassSidebar<int>.tabs(
                          sections: sections,
                          value: 0,
                          onChanged: (_) {},
                        ),
                        detail: page,
                      )
                    : GlassSplitView(
                        columns: columns,
                        onColumnsChanged: changed,
                        sidebarWidth: given,
                        minSidebarWidth: 160,
                        maxSidebarWidth: 300,
                        onSidebarWidthChanged: told.add,
                        sidebar: GlassSidebar<int>(
                          title: const Text('Mail'),
                          sections: sections,
                          value: 0,
                          onChanged: (_) {},
                        ),
                        detail: page,
                      );
              },
            ),
          ),
        ),
        size: size,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<TestGesture> take(WidgetTester t, double x) async {
    final hand = await t.startGesture(
      Offset(x, middle),
      kind: PointerDeviceKind.mouse,
    );
    await t.pump();
    return hand;
  }

  Future<void> to(WidgetTester t, TestGesture hand, double x) async {
    await hand.moveTo(Offset(x, middle));
    await t.pump();
    await t.pump();
  }

  MouseCursor? cursor() =>
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

  for (final tabs in [false, true]) {
    testWidgets(
      '${tabs ? 'a tab view\'s' : 'its'} edge goes with the pointer',
      (t) async {
        await show(t, tabs: tabs);
        expect(inset, 220);
        final hand = await take(t, 221);
        await to(t, hand, 251);
        expect(inset, 250);
        await to(t, hand, 231);
        expect(inset, 230);
        await hand.up();
        await t.pumpAndSettle();
        expect(inset, 230);
        expect(told.last, 230);
      },
    );
  }

  testWidgets('it stops at the least and the largest width', (t) async {
    await show(t);
    final hand = await take(t, 220);
    await to(t, hand, 700);
    expect(inset, 300);
    await to(t, hand, 100);
    expect(inset, 160);
    await to(t, hand, 200);
    expect(inset, 200, reason: 'it waited for the pointer');
    await hand.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    'past half the least it folds at once, and comes back in the same drag at half the width it had',
    (t) async {
      await show(t);
      final hand = await take(t, 220);
      await to(t, hand, 81);
      expect(inset, 160);
      await to(t, hand, 79);
      expect(inset, 0);
      expect(columns, GlassSplitColumns.detailOnly);
      await to(t, hand, 105);
      expect(inset, 0);
      await to(t, hand, 110);
      expect(inset, 160);
      expect(columns, GlassSplitColumns.all);
      await to(t, hand, 180);
      expect(inset, 180);
      await to(t, hand, 20);
      expect(inset, 0);
      await hand.up();
      await t.pumpAndSettle();
      // Folded, its edge isn't there to take.
      final again = await take(t, 1);
      await to(t, again, 200);
      expect(inset, 0);
      await again.up();
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      expect(inset, 220, reason: 'as wide as before that drag');
    },
  );

  testWidgets('the pointer takes it from 3 before it to 2.5 after it', (
    t,
  ) async {
    await show(t);
    for (final (off, takes) in [
      (-4.0, false),
      (-2.5, true),
      (2.0, true),
      (4.0, false),
    ]) {
      final was = inset, hand = await take(t, was + off);
      await to(t, hand, was + off + 20);
      await hand.up();
      await t.pumpAndSettle();
      expect(inset, takes ? was + 20 : was, reason: '$off beside it');
      if (takes) {
        final back = await take(t, inset);
        await to(t, back, 220);
        await back.up();
        await t.pumpAndSettle();
      }
    }
  });

  testWidgets('the pointer shows which ways it goes', (t) async {
    await show(t);
    final hand = await t.createGesture(kind: PointerDeviceKind.mouse);
    await hand.addPointer(location: const Offset(220, middle));
    await t.pump();
    expect(cursor(), SystemMouseCursors.resizeLeftRight);
    await hand.down(const Offset(220, middle));
    await to(t, hand, 600);
    expect(cursor(), SystemMouseCursors.resizeLeft);
    await to(t, hand, 250);
    expect(cursor(), SystemMouseCursors.resizeLeftRight);
    await hand.up();
    await t.pumpAndSettle();
    await hand.moveTo(const Offset(700, middle));
    await t.pump();
    expect(cursor(), SystemMouseCursors.basic);
  });

  for (final tabs in [false, true]) {
    testWidgets(
      'a double click makes ${tabs ? 'a tab view\'s' : 'it'} as wide as its longest row',
      (t) async {
        const last = 'Last summer';
        await show(t, tabs: tabs, last: last);
        final words = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byType(GlassSplitView),
            matching: find.text(last, findRichText: true),
          ),
        );
        double needs() => words.getMaxIntrinsicWidth(double.infinity);
        Future<void> twice(double x) async {
          for (var i = 0; i < 2; i++) {
            await t.tapAt(Offset(x, middle), kind: PointerDeviceKind.mouse);
            await t.pump(const Duration(milliseconds: 60));
          }
          await t.pumpAndSettle();
        }

        for (final from in [170.0, 290.0]) {
          final hand = await take(t, inset);
          await to(t, hand, from);
          await hand.up();
          await t.pumpAndSettle();
          expect(inset, from);
          await twice(from);
          expect(words.size.width, moreOrLessEquals(needs(), epsilon: .5));
          expect(words.didExceedMaxLines, isFalse);
          expect(told.last, inset);
        }
      },
    );
  }

  testWidgets('short rows leave it its least width', (t) async {
    await show(t);
    for (var i = 0; i < 2; i++) {
      await t.tapAt(const Offset(220, middle), kind: PointerDeviceKind.mouse);
      await t.pump(const Duration(milliseconds: 60));
    }
    await t.pumpAndSettle();
    expect(inset, 160);
  });

  testWidgets('right to left it goes the other way', (t) async {
    await show(t, way: TextDirection.rtl);
    final hand = await take(t, 1280 - 220);
    await to(t, hand, 1280 - 260);
    expect(inset, 260);
    await hand.up();
    await t.pumpAndSettle();
  });

  testWidgets('Tab reaches it after the sidebar and the arrows move it', (
    t,
  ) async {
    await show(t);
    var steps = 0;
    bool there() {
      var at = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((up) {
        at = up.widget.key == const ValueKey('edge');
        return !at;
      });
      return at;
    }

    while (!there() && steps < 12) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      steps++;
    }
    expect(there(), true);
    expect(steps, greaterThan(1), reason: 'not before the sidebar');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pumpAndSettle();
    expect(inset, 230);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(inset, 210);
    await t.sendKeyEvent(LogicalKeyboardKey.home);
    await t.pumpAndSettle();
    expect(inset, 160);
  });

  testWidgets('a screen reader makes it wider and narrower', (t) async {
    final reader = t.ensureSemantics();
    await show(t);
    final edge = find.semantics.byLabel('Resize');
    expect(edge, findsOne);
    t.semantics.increase(edge);
    await t.pumpAndSettle();
    expect(inset, 230);
    t.semantics.decrease(edge);
    await t.pumpAndSettle();
    expect(inset, 220);
    reader.dispose();
  });

  testWidgets('a width the app gives takes the place of the dragged one', (
    t,
  ) async {
    await show(t);
    final hand = await take(t, 220);
    await to(t, hand, 280);
    await hand.up();
    given = 200;
    await show(t);
    expect(inset, 200);
  });

  testWidgets('the page keeps some room in a narrow window', (t) async {
    await show(t, size: const Size(600, 800));
    final hand = await take(t, 220);
    await to(t, hand, 500);
    expect(inset, 280);
    await hand.up();
    await t.pumpAndSettle();
  });

  testWidgets("an iPad's sidebar has no edge to drag", (t) async {
    await show(t, desk: false);
    final was = inset, hand = await take(t, was);
    await to(t, hand, was + 60);
    await hand.up();
    await t.pumpAndSettle();
    expect(inset, was);
  });
}
