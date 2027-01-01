import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:liquid_glass_design_ui/src/laws.dart' show GlassKind, GlassLaws;
import 'package:liquid_glass_design_ui/src/press_reach.dart' show RowTap;
import 'package:liquid_glass_design_ui/src/step_pane.dart' show stepColours;
import 'package:liquid_glass_design_ui/src/tone.dart' show GlassWords;

// Where an iPad's controls have measures, weights and colours of their own, beside the same ones on an iPhone.
void main() {
  const pad = Size(834, 1210), phone = Size(402, 874);

  Future<void> show(
    WidgetTester t,
    Widget child, {
    Size size = pad,
    String? font,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: DefaultTextStyle(
          style: TextStyle(fontFamily: font, color: const Color(0xFF000000)),
          child: child,
        ),
        builder: (context, child) => GlassHost(child: child!),
      ),
    );
    await t.pumpAndSettle();
  }

  const font = 'Roboto in two weights';
  setUpAll(() async {
    final loader = FontLoader(font);
    for (final weight in ['Regular', 'Bold']) {
      loader.addFont(
        File(
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      );
    }
    await loader.load();
  });

  // The names in the weight of the others take the room, not the chosen one's bolder one: beside them the same is left whatever they say.
  testWidgets("a strip's places are as wide as their names not chosen", (
    t,
  ) async {
    final left = <double>[];
    for (final names in [
      ['Now', 'Mine'],
      ['Every collection', 'Everything there is'],
    ]) {
      await show(
        t,
        Center(
          child: GlassTabBar.strip(
            index: 0,
            onChanged: (_) {},
            tabs: [for (final name in names) GlassTab(label: name)],
          ),
        ),
        font: font,
      );
      final words = names.map((name) {
        final painter = TextPainter(
          text: TextSpan(
            text: name,
            style: t
                .widget<RichText>(
                  find
                      .descendant(
                        of: find.text(names.last),
                        matching: find.byType(RichText),
                      )
                      .last,
                )
                .text
                .style,
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        addTearDown(painter.dispose);
        return painter.width;
      });
      final strip = t.getSize(
        find
            .descendant(
              of: find.byType(GlassTabBar),
              matching: find.byType(Glass),
            )
            .first,
      );
      left.add(strip.width - words.reduce((a, b) => a + b));
    }
    expect(left.first, closeTo(left.last, .1));
  });

  Widget dialog() => Center(
    child: GlassConfirmationDialog(
      open: true,
      title: 'Discard?',
      actions: [GlassAlertAction(label: 'Discard', onPressed: () {})],
      child: const SizedBox.square(dimension: 44),
    ),
  );
  for (final (size, desk, wide) in [
    (phone, false, 240.0),
    (pad, false, 288.0),
    // An alert's there.
    (pad, true, 260.0),
  ]) {
    testWidgets(
      'a confirmation dialog is $wide wide on ${size.width}${desk ? " with a Mac's sizes" : ''}',
      (t) async {
        await show(
          t,
          desk
              ? GlassSizes.desktop(child: dialog())
              : GlassSizes.touch(child: dialog()),
          size: size,
        );
        expect(
          t
              .getSize(
                find
                    .ancestor(
                      of: find.text('Discard?'),
                      matching: find.byType(SingleChildScrollView),
                    )
                    .first,
              )
              .width,
          wide,
        );
      },
    );
  }

  Widget bar(Widget button) => Align(
    alignment: Alignment.topCenter,
    child: GlassNavigationBar(title: const Text('Walk'), trailing: [button]),
  );
  GlassButtonGroup details([Key? key]) => GlassButtonGroup(
    key: key,
    items: [GlassBarItem(label: const Text('Details'), onPressed: () {})],
  );

  testWidgets(
    "a popover from a bar's button lies over it without a tail, one on a page points at it",
    (t) async {
      Widget popover({required bool open}) => GlassPopover(
        open: open,
        content: (context) => const SizedBox(
          width: 160,
          height: 90,
          child: Center(child: Text('Saved')),
        ),
        child: details(),
      );
      for (final inBar in [true, false]) {
        Widget page({required bool open}) => inBar
            ? bar(popover(open: open))
            : Center(child: popover(open: open));
        await show(t, page(open: false));
        final button = t.getRect(find.byType(GlassButtonGroup));
        await show(t, page(open: true));
        final glass = t.getRect(
          find
              .ancestor(of: find.text('Saved'), matching: find.byType(SizedBox))
              .first,
        );
        if (inBar) {
          expect(glass.top, button.top);
        } else {
          expect(glass.overlaps(button), isFalse);
        }
        expect(
          find.byWidgetPredicate((w) => w is Glass && w.tail != null),
          inBar ? findsNothing : findsOneWidget,
        );
      }
    },
  );

  for (final (size, over, end) in [(phone, 0.0, 3.7), (pad, 1.5, 2.0)]) {
    testWidgets("where a menu of a bar's button lies on ${size.width}", (
      t,
    ) async {
      await show(
        t,
        bar(
          GlassButtonGroup(
            items: [
              GlassBarItem.menu(
                icon: const SizedBox.square(dimension: 20),
                semanticLabel: 'More',
                menu: [
                  for (final name in ['Share', 'Rename', 'Delete'])
                    GlassMenuItem(label: name, onPressed: () {}),
                ],
              ),
            ],
          ),
        ),
        size: size,
      );
      final button = t.getRect(find.byType(GlassButtonGroup));
      await t.tapAt(button.center);
      await t.pumpAndSettle();
      final menu = t.getRect(
        find
            .ancestor(
              of: find.text('Rename'),
              matching: find.byType(GlassWords),
            )
            .first,
      );
      expect(menu.right - button.right, closeTo(end, .01));
      expect(button.top - menu.top, closeTo(over, .01));
    });
  }

  for (final (size, weight) in [(phone, null), (pad, FontWeight.w500)]) {
    testWidgets('the placeholder of a search in a bar on ${size.width}', (
      t,
    ) async {
      await show(
        t,
        const Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            title: Text('Walk'),
            trailing: [GlassToolbarSearch()],
          ),
        ),
        size: size,
      );
      final hint = find.text('Search');
      if (hint.evaluate().isEmpty) return expect(size, phone);
      expect(t.widget<Text>(hint).style?.fontWeight, weight);
    });
  }

  Widget side({required bool tabs}) {
    const sections = [
      GlassSidebarSection(
        items: [
          GlassSidebarItem(
            value: 0,
            icon: Icon(IconData(0xe001)),
            label: Text('Stays'),
          ),
          GlassSidebarItem(
            value: 1,
            icon: SizedBox(),
            label: Text('Liked'),
            badge: Text('3'),
          ),
        ],
      ),
      GlassSidebarSection(
        title: Text('Shared'),
        items: [
          GlassSidebarItem(
            value: 2,
            icon: SizedBox.square(dimension: 24, key: Key('drawn')),
            label: Text('Coast'),
          ),
        ],
      ),
    ];
    return tabs
        ? GlassSplitView.tabs(
            columns: GlassSplitColumns.all,
            sidebar: GlassSidebar<int>.tabs(
              value: 0,
              onChanged: (_) {},
              sections: sections,
            ),
            detail: const SizedBox.expand(),
          )
        : GlassSplitView(
            columns: GlassSplitColumns.all,
            sidebar: GlassSidebar<int>(
              value: 0,
              onChanged: (_) {},
              sections: sections,
            ),
            detail: const SizedBox.expand(),
          );
  }

  TextStyle styleOf(WidgetTester t, String words) => t
      .widget<RichText>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style!;

  testWidgets(
    "a split view's sidebar: its chosen place and its headings in medium, the headings in plain grey and a count in half the ink",
    (t) async {
      await show(t, side(tabs: false));
      expect(styleOf(t, 'Stays').fontWeight, FontWeight.w500);
      expect(styleOf(t, 'Liked').fontWeight, isNot(FontWeight.w500));
      expect(styleOf(t, 'Shared').fontWeight, FontWeight.w500);
      expect(styleOf(t, 'Shared').color, const Color(0x993C3C43));
      expect(styleOf(t, '3').color!.a, closeTo(.5, .01));
    },
  );

  for (final (bar, down) in [(24.0, 8.0), (0.0, 10.0)]) {
    testWidgets(
      "under a status bar of $bar the tabs' sidebar has Hide Sidebar $down down, a chosen place from 20 to 264",
      (t) async {
        t.view.padding = FakeViewPadding(top: bar);
        await show(t, side(tabs: true));
        final hide = t.getRect(
          find.descendant(
            of: find.bySemanticsLabel('Hide Sidebar'),
            matching: find.byType(Glass),
          ),
        );
        expect(hide.top, bar + down);
        final chosen = t
            .getRect(
              find
                  .ancestor(
                    of: find.text('Stays'),
                    matching: find.byType(RowTap),
                  )
                  .first,
            )
            .size;
        expect(chosen.width, 280);
        final fill = t.getRect(
          find
              .ancestor(
                of: find.text('Stays'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        expect((fill.left, fill.right), (20, 264));
      },
    );
  }

  testWidgets("a held place of an iPad's sidebar goes faint", (t) async {
    double seen(String words) => t
        .widgetList<Strength>(
          find.ancestor(of: find.text(words), matching: find.byType(Strength)),
        )
        .fold(1, (all, s) => all * s.strength);
    for (final tabs in [true, false]) {
      await show(t, side(tabs: tabs));
      final finger = await t.startGesture(t.getCenter(find.text('Coast')));
      await t.pump(const Duration(milliseconds: 150));
      await t.pump(const Duration(milliseconds: 500));
      expect(seen('Coast'), closeTo(.3, .01));
      expect(seen('Liked'), 1);
      await finger.moveBy(const Offset(0, 300));
      await finger.up();
      await t.pumpAndSettle();
      expect(seen('Coast'), 1);
    }
  });

  test('a column of glass throws no shadow on the page beside it', () {
    List<double> shadow({required bool column}) => GlassLaws(
      size: const Size(280, 1210),
      radius: 0,
      kind: GlassKind.regular,
      dark: false,
      rounded: true,
      column: column,
    ).shadow;
    expect(shadow(column: true).first, 0);
    expect(shadow(column: false).first, greaterThan(.05));
  });

  testWidgets('over the page the sidebar ends in a clean edge once it is out', (
    t,
  ) async {
    await show(t, side(tabs: true));
    final own = find.descendant(
      of: find.byType(GlassSidebar<int>),
      matching: find.byType(Stack),
    );
    expect(t.widget<Stack>(own.first).clipBehavior, Clip.hardEdge);
  });

  test("a stepper's held half is darker on a photograph too", () {
    Color over(Color page, double dark, {required bool held}) {
      final (:fill, held: pressed, line: _) = stepColours(dark, 0);
      return Color.alphaBlend(held ? pressed : fill, page);
    }

    double step(Color page, double dark) =>
        255 *
        (over(page, dark, held: false).g - over(page, dark, held: true).g);
    const meadow = Color(0xFF545D2E);
    expect(step(const Color(0xFFFFFFFF), 0), closeTo(20, 3));
    expect(step(const Color(0xFFF2F2F7), 0), closeTo(20, 3));
    expect(step(meadow, 0), greaterThan(8));
    for (final page in [const Color(0xFF000000), meadow]) {
      expect(step(page, 1), closeTo(20, 3));
    }
  });

  // Taller than the line, a symbol goes past it as far above as below: Apple's stand so in both sidebars.
  for (final tabs in [true, false]) {
    testWidgets(
      "a symbol's middle is its words' in a sidebar of ${tabs ? 'tabs' : 'a split view'}",
      (t) async {
        await show(t, side(tabs: tabs), font: font);
        double middle(Finder it) => t.getCenter(it).dy;
        expect(
          middle(find.byType(Icon)),
          closeTo(middle(find.text('Stays')), .1),
        );
        expect(
          middle(find.byKey(const Key('drawn'))),
          closeTo(middle(find.text('Coast')), .1),
        );
      },
    );
  }
}
