import 'dart:math' as math;

import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/press_reach.dart' show RowTap;

// A tab view's sidebar under 1,024 points wide, against a SwiftUI TabView with .sidebarAdaptable on the iPadOS 27.2
// simulator: an iPad mini upright (744 by 1133) and an 11-inch iPad upright (834 by 1210), Toggle sidebar on the strip tapped.
void main() {
  const mini = Size(744, 1133), eleven = Size(834, 1210);
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> pad(
    WidgetTester t,
    Widget home, {
    Size size = mini,
    TextDirection way = TextDirection.ltr,
    Brightness light = Brightness.light,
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(platformBrightness: light),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  late List<GlassSplitColumns> changes;
  late List<int> chosen;
  setUp(() {
    changes = [];
    chosen = [];
  });

  // The page with its tabs along the top, as an app's: Show Sidebar first on the strip.
  Widget app() {
    var value = 1;
    var columns = GlassSplitColumns.detailOnly;
    return StatefulBuilder(
      builder: (context, setState) => GlassSplitView.tabs(
        columns: columns,
        onColumnsChanged: (c) {
          changes.add(c);
          setState(() => columns = c);
        },
        sidebar: GlassSidebar<int>.tabs(
          value: value,
          onChanged: (v) {
            chosen.add(v);
            setState(() => value = v);
          },
          sections: [
            GlassSidebarSection(
              items: [
                for (final (i, name) in names.indexed)
                  GlassSidebarItem(
                    value: i,
                    icon: const SizedBox.square(dimension: 24),
                    label: Text(name),
                  ),
              ],
            ),
          ],
        ),
        detail: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFFFFFFFF))),
            Positioned(
              top: 10,
              left: 0,
              right: 0,
              child: Center(
                child: GlassTabBar.strip(
                  index: value,
                  onChanged: (i) => setState(() => value = i),
                  onShowSidebar: () =>
                      setState(() => columns = GlassSplitColumns.all),
                  tabs: [for (final name in names) GlassTab(label: name)],
                ),
              ),
            ),
            Center(
              child: Builder(
                builder: (context) =>
                    Text('inset ${MediaQuery.paddingOf(context).left}'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  final side = find.byType(GlassSidebar<int>);
  Finder place(String name) =>
      find.descendant(of: side, matching: find.text(name));
  Finder stripGlass() => find
      .descendant(of: find.byType(GlassTabBar), matching: find.byType(Glass))
      .first;
  Finder sideGlass() =>
      find.descendant(of: side, matching: find.byType(Glass)).first;
  double stripShows(WidgetTester t) => t
      .widget<Opacity>(
        find
            .descendant(
              of: find.byType(GlassTabBar),
              matching: find.byType(Opacity),
            )
            .first,
      )
      .opacity;
  // The shade on the page; in light the sidebar's glass sees less of it.
  final shade = find.byWidgetPredicate(
    (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_PageShade',
  );
  Color black(double alpha) => Color.fromRGBO(0, 0, 0, alpha);

  for (final size in [mini, eleven]) {
    testWidgets(
      'at ${size.width.toInt()} Show Sidebar brings the sidebar over the page: 280 wide at the start, the page where it was, a shade of 20 percent black on it; a tap on the shade sends it back',
      (t) async {
        await pad(t, app(), size: size);
        expect(side, findsNothing);
        expect(stripShows(t), 1);
        await t.tap(find.bySemanticsLabel('Show Sidebar'));
        await t.pumpAndSettle();
        expect(changes, isEmpty);
        expect(t.getRect(side), Rect.fromLTWH(0, 0, 280, size.height));
        for (final (i, name) in names.indexed) {
          expect(
            t
                .getRect(
                  find
                      .ancestor(of: place(name), matching: find.byType(RowTap))
                      .first,
                )
                .top,
            73 + 44.0 * i,
            reason: name,
          );
        }
        expect(find.text('inset 0.0'), findsOneWidget);
        expect(
          shade,
          paints
            ..drrect(
              outer: RRect.fromRectAndRadius(Offset.zero & size, Radius.zero),
              inner: RRect.fromLTRBR(0, 0, 280, size.height, Radius.zero),
              color: black(.2),
            )
            ..rrect(color: black(.09)),
        );
        // All but unseen: still painted under the shade, for the picture of its names that goes back into it.
        expect(stripShows(t), 1 / 255);
        await t.tapAt(Offset(size.width - 100, size.height / 2));
        await t.pumpAndSettle();
        expect(changes, [GlassSplitColumns.detailOnly]);
        expect(side, findsNothing);
        expect(shade, findsNothing);
        expect(stripShows(t), 1);
      },
    );
  }

  for (final way in TextDirection.values) {
    testWidgets('Hide Sidebar ends where its places do, ${way.name}', (
      t,
    ) async {
      await pad(t, app(), size: eleven, way: way);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      final hide = t.getRect(find.bySemanticsLabel('Hide Sidebar'));
      expect(
        way == TextDirection.ltr ? hide.right : eleven.width - hide.left,
        264,
      );
    });
  }

  testWidgets('a place chosen in it sends it back, and so does Hide Sidebar', (
    t,
  ) async {
    await pad(t, app());
    await t.tap(find.bySemanticsLabel('Show Sidebar'));
    await t.pumpAndSettle();
    await t.tap(place('Time'));
    await t.pumpAndSettle();
    expect(chosen, [2]);
    expect(changes, [GlassSplitColumns.detailOnly]);
    expect(side, findsNothing);
    await t.tap(find.bySemanticsLabel('Show Sidebar'));
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Hide Sidebar'));
    await t.pumpAndSettle();
    expect(side, findsNothing);
    expect(changes.last, GlassSplitColumns.detailOnly);
  });

  testWidgets(
    "its glass grows out of the strip's: to the start and the sidebar's width on a spring from 10 ms, the foot down to the screen's foot from 115 ms, the places showing as it comes; back the same way",
    (t) async {
      await pad(t, app());
      final strip = t.getRect(stripGlass());
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      var glass = t.getRect(sideGlass());
      expect(glass.top, closeTo(strip.top, .5));
      expect(glass.height, closeTo(strip.height, .5));
      // 100 ms in, 90 after it starts to slide on a spring with no bounce (ω 36): five sixths of the way, as an iPad's.
      final slid = 1 - (1 + 36 * .09) * math.exp(-36 * .09);
      expect(glass.left, closeTo(strip.left * (1 - slid), .5));
      expect(
        glass.right,
        closeTo(strip.right + (280 - strip.right) * slid, .5),
      );
      expect(
        t
            .widget<Opacity>(
              find
                  .ancestor(of: place('Time'), matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        0,
      );
      await t.pump(const Duration(milliseconds: 520));
      glass = t.getRect(sideGlass());
      expect(glass, Rect.fromLTRB(-40, -40, 280, mini.height + 40));
      expect(
        t
            .widget<Opacity>(
              find
                  .ancestor(of: place('Time'), matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        1,
      );
      await t.pumpAndSettle();
      await t.tapAt(const Offset(600, 600));
      await t.pump();
      // 140 ms on, its foot has come up all but 8 percent of the way, and it has not moved yet.
      await t.pump(const Duration(milliseconds: 140));
      glass = t.getRect(sideGlass());
      expect(glass.top, closeTo(strip.top, .08 * (strip.top + 40)));
      expect(
        glass.height - strip.height,
        inInclusiveRange(0, .08 * (mini.height + 80 - strip.height)),
      );
      expect(glass.right, 280);
      expect(glass.left, closeTo(0, .08 * 40));
      await t.pump(const Duration(milliseconds: 140));
      await t.pump();
      expect(side, findsNothing);
      expect(t.getRect(stripGlass()), strip);
    },
  );

  testWidgets('in dark its shade is 48 percent black', (t) async {
    await pad(t, app(), light: Brightness.dark);
    await t.tap(find.bySemanticsLabel('Show Sidebar'));
    await t.pumpAndSettle();
    expect(shade, paints..rect(color: black(.48)));
  });

  testWidgets('right to left it comes over the page at the right', (t) async {
    await pad(t, app(), way: TextDirection.rtl);
    await t.tap(find.bySemanticsLabel('Show Sidebar'));
    await t.pumpAndSettle();
    expect(
      t.getRect(side),
      Rect.fromLTWH(mini.width - 280, 0, 280, mini.height),
    );
    expect(
      t.getRect(sideGlass()),
      Rect.fromLTRB(mini.width - 280, -40, mini.width + 40, mini.height + 40),
    );
  });

  testWidgets(
    'from 1,024 points it stands beside the page, the page inset by it',
    (t) async {
      await pad(t, app(), size: const Size(1024, 768));
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      expect(shade, findsNothing);
      expect(find.text('inset 280.0'), findsOneWidget);
    },
  );

  // The sidebar over the page holds the keyboard as a modal drawer does (Material's goes on Escape too): what the keyboard is on, by what a
  // screen reader hears of it, and where it goes back to.
  String? keyboardOn() {
    final context = FocusManager.instance.primaryFocus?.context;
    String? said = context?.findRenderObject()?.debugSemantics?.label;
    if (said != null && said.isNotEmpty) return said;
    context?.visitAncestorElements((element) {
      final label = element.renderObject?.debugSemantics?.label;
      if (label == null || label.isEmpty) return true;
      said = label;
      return false;
    });
    return said;
  }

  bool onShowSidebar() =>
      FocusManager.instance.primaryFocus?.debugLabel == 'Show Sidebar';
  final showSidebar = find.byWidgetPredicate(
    (w) => w.runtimeType.toString() == '_ShowSidebar',
  );

  testWidgets(
    'Escape sends the sidebar over the page back, and gives the keyboard back to Show Sidebar',
    (t) async {
      await pad(t, app(), size: eleven);
      await t.tap(showSidebar);
      await t.pumpAndSettle();
      expect(side, findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(changes, [GlassSplitColumns.detailOnly]);
      expect(onShowSidebar(), isTrue);
    },
    semanticsEnabled: false,
  );

  testWidgets(
    'over the page Tab goes round the sidebar, its chosen place the one stop among them, and the arrows reach the others',
    (t) async {
      await pad(t, app(), size: eleven);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      final stops = <String?>[];
      for (var i = 0; i < 4; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        stops.add(keyboardOn());
      }
      expect(stops, ['Hide Sidebar', 'Tasks', 'Hide Sidebar', 'Tasks']);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await t.pumpAndSettle();
      expect(chosen, [0]);
      expect(keyboardOn(), 'Today');
      expect(side, findsOneWidget);
      for (final _ in [1, 2]) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pumpAndSettle();
      }
      expect(chosen, [0, 1, 2]);
      expect(keyboardOn(), 'Time');
      // Enter on a place chooses it and sends the sidebar back, the keyboard to Show Sidebar.
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(onShowSidebar(), isTrue);
    },
  );

  testWidgets(
    'a screen reader choosing a place sends the sidebar back as a tap does; with one on, the keyboard goes back to Show Sidebar',
    (t) async {
      await pad(t, app(), size: eleven);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      final time = t.getSemantics(place('Time'));
      time.owner!.performAction(time.id, SemanticsAction.tap);
      await t.pumpAndSettle();
      expect(chosen, [2]);
      expect(side, findsNothing);
      expect(onShowSidebar(), isTrue);
      // A tap on the shade too.
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pumpAndSettle();
      await t.tapAt(Offset(eleven.width - 60, eleven.height / 2));
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(onShowSidebar(), isTrue);
    },
  );

  testWidgets(
    'after a pointer the keyboard is left on the page, which marks nothing',
    (t) async {
      await pad(t, app(), size: eleven);
      await t.tap(showSidebar);
      await t.pumpAndSettle();
      await t.tap(place('Time'));
      await t.pumpAndSettle();
      expect(side, findsNothing);
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'GlassSplitView page',
      );
    },
    semanticsEnabled: false,
  );
}
