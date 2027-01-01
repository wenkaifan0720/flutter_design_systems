import 'dart:math' as math;

import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer, SoftEdge;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/scroll_edge.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Stand-ins for icons: 24 points of ink-free room with a mark in the middle.
class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context),
        size =
            theme.size! *
            (theme.applyTextScaling!
                ? MediaQuery.textScalerOf(context).scale(1)
                : 1);
    return SizedBox.square(
      dimension: size,
      child: Center(
        child: SizedBox.square(
          dimension: size * .7,
          child: ColoredBox(color: theme.color!),
        ),
      ),
    );
  }
}

void main() {
  SceneBinding.instance;
  late List<String> pressed;
  setUp(() => pressed = []);

  GlassBarItem item(String name, {bool on = true, bool words = false}) =>
      GlassBarItem(
        icon: words ? null : const _Mark(),
        label: words ? Text(name) : null,
        semanticLabel: words ? null : name,
        onPressed: on ? () => pressed.add(name) : null,
      );

  void onPhone(WidgetTester t) {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // A phone's screen: 62 points over the page and 34 under it, as an iPhone 17 Pro Max.
  Widget phone(
    Widget child, {
    Brightness brightness = Brightness.light,
    double text = 1,
    TextDirection way = TextDirection.ltr,
    bool contrast = false,
    Size size = const Size(440, 956),
  }) => MediaQuery(
    data: MediaQueryData(
      size: size,
      padding: const EdgeInsets.only(top: 62, bottom: 34),
      platformBrightness: brightness,
      textScaler: TextScaler.linear(text),
      highContrast: contrast,
    ),
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: Directionality(
            textDirection: way,
            child: GlassScope(
              child: ColoredBox(color: const Color(0xFFFFFFFF), child: child),
            ),
          ),
        ),
      ),
    ),
  );

  Widget nav({
    bool large = false,
    ScrollController? controller,
    bool off = false,
  }) => Stack(
    children: [
      if (controller != null)
        ListView(
          controller: controller,
          padding: const EdgeInsets.only(top: 168),
          children: [
            for (var i = 0; i < 60; i++)
              SizedBox(height: 44, child: Text('Row $i')),
          ],
        ),
      Positioned(
        top: 0,
        left: 0,
        right: 0,
        child: GlassNavigationBar(
          title: const Text('Places'),
          large: large,
          controller: controller,
          leading: [
            GlassButtonGroup(
              items: [GlassBarItem.back(onPressed: () => pressed.add('Back'))],
            ),
          ],
          trailing: [
            GlassButtonGroup(
              items: [
                item('Share', on: !off),
                item('More'),
              ],
            ),
            GlassButtonGroup(items: [item('Done', words: true)]),
          ],
        ),
      ),
    ],
  );

  Widget tools() => Align(
    alignment: Alignment.bottomCenter,
    child: GlassToolbar(
      semanticLabel: 'Mail',
      children: [
        GlassButtonGroup(items: [item('Trash')]),
        const GlassBarSpacer(),
        GlassButtonGroup(items: [item('Move'), item('Reply')]),
        const GlassBarSpacer(),
        const GlassBarStatus(child: Text('Updated now')),
      ],
    ),
  );

  Rect glassOf(WidgetTester t, String name) => t.getRect(
    find
        .ancestor(of: find.bySemanticsLabel(name), matching: find.byType(Glass))
        .first,
  );

  testWidgets(
    'a navigation bar lies as Apple\'s does: under the safe area, 20 from the sides, buttons 44 high, groups 12 apart',
    (t) async {
      onPhone(t);
      await t.pumpWidget(phone(nav()));
      expect(
        glassOf(t, 'Back'),
        const Rect.fromLTWH(20, 62, 44, 44),
        reason: 'Apple: a circle of 44 at 20, 62',
      );
      final share = glassOf(t, 'Share'),
          done = t.getRect(
            find.ancestor(of: find.text('Done'), matching: find.byType(Glass)),
          );
      expect(done.right, 420);
      expect(done.left - share.right, 12, reason: 'two groups 12 apart');
      expect(share.height, 44);
      expect(
        share.width,
        4 + 40 + 16 + 40 + 4,
        reason:
            'two icons of 24, each with 8 a side, 16 apart, 4 inside the glass',
      );
      // The title in the middle of the bar, in the middle of the row of buttons.
      expect(t.getCenter(find.text('Places')).dy, 84);
      // With room, the title stands in the middle of the bar, whatever is at its sides.
      await t.pumpWidget(
        phone(
          GlassNavigationBar(
            title: const Text('Bay'),
            trailing: [
              GlassButtonGroup(items: [item('Share'), item('More')]),
            ],
          ),
        ),
      );
      expect(t.getCenter(find.text('Bay')).dx, 220);
      // Without, it keeps 8 points from the buttons.
      await t.pumpWidget(
        phone(
          GlassNavigationBar(
            title: const Text('A long title for a bar'),
            leading: [
              GlassButtonGroup(items: [item('Back')]),
            ],
            trailing: [
              GlassButtonGroup(items: [item('Share'), item('More')]),
            ],
          ),
        ),
      );
      final words = t.getRect(find.text('A long title for a bar'));
      expect(words.left, greaterThanOrEqualTo(20 + 44 + 8));
      expect(words.right, lessThanOrEqualTo(420 - 104 - 8));
    },
  );

  testWidgets(
    'a toolbar lies 28 from the sides and from the foot, its groups pushed apart by spacers',
    (t) async {
      onPhone(t);
      await t.pumpWidget(phone(tools()));
      final trash = glassOf(t, 'Trash'),
          status = t.getRect(
            find.ancestor(
              of: find.text('Updated now'),
              matching: find.byType(Glass),
            ),
          );
      expect(
        trash,
        const Rect.fromLTWH(28, 880, 48, 48),
        reason: 'Apple: 28, 880, 48 x 48',
      );
      expect(status.right, 412);
      expect(status.top, 880);
      final move = glassOf(t, 'Move');
      expect(
        move.left - trash.right,
        closeTo(status.left - move.right, .01),
        reason: 'the two spacers share the room',
      );
    },
  );

  testWidgets(
    'taps, Enter and Space press a button; a button that is off does nothing',
    (t) async {
      onPhone(t);
      await t.pumpWidget(phone(nav(off: true)));
      await t.tap(find.bySemanticsLabel('More'));
      await t.tap(find.bySemanticsLabel('Share'), warnIfMissed: false);
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(pressed, ['More', 'Done']);
      pressed.clear();
      // Back, (Share is off), More, Done.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(pressed, ['Back', 'More']);
    },
  );

  testWidgets(
    'a toolbar is one keyboard stop; the arrows move along it, mirrored right to left',
    (t) async {
      for (final way in TextDirection.values) {
        pressed.clear();
        onPhone(t);
        await t.pumpWidget(phone(tools(), way: way));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(
          way == TextDirection.ltr
              ? LogicalKeyboardKey.arrowRight
              : LogicalKeyboardKey.arrowLeft,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(pressed, ['Move'], reason: '$way');
        await t.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets(
    'a screen reader hears each button by its name, and the title as a heading',
    (t) async {
      final heard = t.ensureSemantics();
      onPhone(t);
      await t.pumpWidget(phone(nav(off: true)));
      final back = t
          .getSemantics(find.bySemanticsLabel('Back'))
          .getSemanticsData();
      expect(back.flagsCollection.isButton, isTrue);
      expect(back.hasAction(SemanticsAction.tap), isTrue);
      final share = t
          .getSemantics(find.bySemanticsLabel('Share'))
          .getSemanticsData();
      expect(share.flagsCollection.isEnabled, Tristate.isFalse);
      expect(
        t
            .getSemantics(find.text('Places'))
            .getSemanticsData()
            .flagsCollection
            .isHeader,
        isTrue,
      );
      heard.dispose();
    },
  );

  for (final dark in [false, true]) {
    testWidgets(
      'held, only the light washes what is on a button, ${dark ? 'dark' : 'light'}',
      (t) async {
        onPhone(t);
        await t.pumpWidget(
          phone(nav(), brightness: dark ? Brightness.dark : Brightness.light),
        );
        await t.pumpAndSettle();
        // The fade lies inside the button's node: find it from the mark.
        double markShown() => t
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: find.byType(_Mark).at(1),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;
        expect(markShown(), 1);
        final g = await t.startGesture(t.getCenter(find.byType(_Mark).at(1)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 80));
        // As in a UIKit bar.
        expect(markShown(), 1);
        // Past ui_core's least time a press shows (kPressTimeout).
        await t.pump(const Duration(milliseconds: 200));
        await g.up();
        await t.pump();
        await t.pump(const Duration(milliseconds: 167));
        expect(markShown(), 1);
        await t.pumpAndSettle();
        expect(pressed, ['More']);
      },
    );
  }

  testWidgets('a finger swells the whole group\'s glass, and nothing flashes', (
    t,
  ) async {
    await ready(t, size: const Size(440, 300));
    // Against the page without the group, so that its whole outline is followed, also where it swings through its size at rest.
    await t.pumpWidget(
      stage(
        const SizedBox(width: 160, height: 44),
        color: const Color(0xFFE0E0E0),
      ),
    );
    final empty = await see(t);
    await t.pumpWidget(
      stage(
        GlassButtonGroup(items: [item('Share'), item('More'), item('Star')]),
        color: const Color(0xFFE0E0E0),
      ),
    );
    await t.pumpAndSettle();
    final rest = await see(t),
        glass = t.getRect(find.byType(Glass)),
        g = await t.startGesture(t.getCenter(find.byType(_Mark).first));
    final frames = await film(t, 14);
    final held = frames.last.changed(rest, by: 2);
    expect(
      held.width,
      greaterThan(glass.width + 8),
      reason: 'the group grows as one: $held against $glass',
    );
    await g.up();
    frames.addAll(await film(t, 40));
    expectSteady(frames, empty, what: 'group');
  });

  testWidgets(
    'words on bars grow with the text, but no further than 21 points where they are 17',
    (t) async {
      onPhone(t);
      await t.pumpWidget(phone(nav(), text: 2));
      expect(
        t.getSize(find.text('Places')).height,
        closeTo(17 * 21 / 17 * 1.22, .5),
      );
      expect(t.getSize(find.text('Done')).height, closeTo(21 * 1.2, .5));
      expect(
        glassOf(t, 'Back').height,
        44,
        reason: 'the glass keeps its height',
      );
    },
  );

  testWidgets(
    'right to left, the bar is mirrored and the back chevron points right',
    (t) async {
      onPhone(t);
      await t.pumpWidget(phone(nav(), way: TextDirection.rtl));
      expect(glassOf(t, 'Back').right, 420);
      expect(
        t
            .getRect(
              find.ancestor(
                of: find.text('Done'),
                matching: find.byType(Glass),
              ),
            )
            .left,
        20,
      );
    },
  );

  testWidgets(
    'the sidebar button draws the sidebar and is called Show Sidebar',
    (t) async {
      onPhone(t);
      var shown = 0;
      await t.pumpWidget(
        phone(
          GlassNavigationBar(
            leading: [
              GlassButtonGroup(
                items: [GlassBarItem.sidebar(onPressed: () => shown++)],
              ),
            ],
          ),
        ),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == 'SidebarGlyph',
        ),
        findsOneWidget,
      );
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      expect(shown, 1);
    },
  );

  testWidgets(
    'a menu button and its group share one glass, as large as a plain group\'s; the menu comes out of it, from a tap or the keys, and the others act on their own',
    (t) async {
      final chosen = <String>[];
      Widget host(GlassBarItem more) => stage(
        Overlay.wrap(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: GlassButtonGroup(items: [item('Filters'), more]),
            ),
          ),
        ),
        size: const Size(800, 600),
      );
      await t.pumpWidget(host(item('More')));
      final plain = t.getRect(find.byType(GlassButtonGroup));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        host(
          GlassBarItem.menu(
            icon: const _Mark(),
            semanticLabel: 'More',
            menu: [
              GlassMenuItem(
                label: 'Select',
                onPressed: () => chosen.add('Select'),
              ),
            ],
          ),
        ),
      );
      expect(t.getRect(find.byType(GlassButtonGroup)), plain);
      expect(
        find.descendant(
          of: find.byType(GlassButtonGroup),
          matching: find.byType(GlassMenu),
        ),
        findsOneWidget,
      );
      await t.tap(find.bySemanticsLabel('Filters'));
      await t.pumpAndSettle();
      expect(pressed, ['Filters']);
      expect(find.text('Select'), findsNothing);
      await t.tap(find.bySemanticsLabel('More'));
      await t.pumpAndSettle();
      expect(find.text('Select'), findsOneWidget);
      await t.tap(find.text('Select'));
      await t.pumpAndSettle();
      expect(chosen, ['Select']);
      expect(find.text('Select'), findsNothing);
      // From the keys: Tab to More, then Enter.
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(find.text('Select'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(chosen, ['Select', 'Select']);
    },
  );

  testWidgets(
    'a click on a menu button opens its menu with no row marked, though Flutter counts a mouse as the keyboard\'s; Enter opens it on its first row',
    (t) async {
      Widget host() => stage(
        Overlay.wrap(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: GlassButtonGroup(
                items: [
                  item('Filters'),
                  GlassBarItem.menu(
                    icon: const _Mark(),
                    semanticLabel: 'More',
                    menu: [
                      GlassMenuItem(label: 'Select', onPressed: () {}),
                      GlassMenuItem(label: 'New', onPressed: () {}),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        size: const Size(800, 600),
      );
      bool onRow() =>
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<GlassRow>() !=
          null;
      await t.pumpWidget(host());
      await t.tap(find.bySemanticsLabel('More'), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(
        FocusManager.instance.highlightMode,
        FocusHighlightMode.traditional,
      );
      expect(find.text('Select'), findsOneWidget);
      expect(onRow(), isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(host());
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(find.text('Select'), findsOneWidget);
      expect(onRow(), isTrue);
    },
  );

  testWidgets(
    'a large title goes up with the page; under the buttons, the small one comes in its place, and back',
    (t) async {
      onPhone(t);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      onPhone(t);
      await t.pumpWidget(phone(nav(large: true, controller: controller)));
      Finder title(double size) => find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText() == 'Places' &&
            w.text.style?.fontSize == size,
      );
      double opacity(Finder f) => t
          .widget<FadeTransition>(
            find.ancestor(of: f, matching: find.byType(FadeTransition)).first,
          )
          .opacity
          .value;
      expect(
        t.getTopLeft(title(34)).dy,
        closeTo(62 + 44 + 13.67, .01),
        reason: 'Apple: 119.67',
      );
      expect(opacity(title(17)), 0);
      controller.jumpTo(40);
      await t.pump();
      expect(t.getTopLeft(title(34)).dy, closeTo(119.67 - 40, .01));
      expect(opacity(title(17)), 0, reason: 'not under the buttons yet');
      // Apple's under a slow finger: they change places at 52 points, both ways, the page under the small bar.
      Future<void> goes(double to, List<(int, double, double)> seen) async {
        controller.jumpTo(to);
        await t.pump();
        var at = 0;
        for (final (ms, small, large) in seen) {
          await t.pump(Duration(milliseconds: ms - at));
          at = ms;
          expect(opacity(title(17)), closeTo(small, .06), reason: '$ms ms');
          expect(opacity(title(34)), closeTo(large, .08), reason: '$ms ms');
        }
        await t.pumpAndSettle();
      }

      await goes(51, [(100, 0, 1)]);
      await goes(52, [(83, .34, .39), (117, .52, .08), (200, .82, 0)]);
      expect(opacity(title(17)), 1);
      expect(opacity(title(34)), 0);
      await goes(51, [(85, .88, .48), (173, .58, 1), (300, .28, 1)]);
      expect(opacity(title(17)), 0);
      expect(opacity(title(34)), 1);
    },
  );

  testWidgets(
    'dark and with more contrast the words are white, and off buttons stronger',
    (t) async {
      Color ink(WidgetTester t, Finder f) => t
          .widget<RichText>(
            find.descendant(of: f, matching: find.byType(RichText)).first,
          )
          .text
          .style!
          .color!;
      onPhone(t);
      await t.pumpWidget(
        phone(
          GlassButtonGroup(
            items: [
              item('Edit', words: true),
              item('Off', words: true, on: false),
            ],
          ),
          brightness: Brightness.dark,
        ),
      );
      await t.pumpAndSettle();
      expect(ink(t, find.byType(GlassButtonGroup)), const Color(0xFFFFFFFF));
      final off = ink(
        t,
        find
            .ancestor(
              of: find.text('Off'),
              matching: find.byType(DefaultTextStyle),
            )
            .first,
      );
      expect(
        off.a,
        closeTo(.23, .01),
        reason: 'Apple: 52 levels over dark glass',
      );
      onPhone(t);
      await t.pumpWidget(
        phone(
          GlassButtonGroup(items: [item('Off', words: true, on: false)]),
          contrast: true,
        ),
      );
      await t.pumpAndSettle();
      expect(
        ink(t, find.byType(GlassButtonGroup)).a,
        closeTo(.44, .01),
        reason: 'Apple: .42',
      );
    },
  );

  testWidgets(
    'with less transparency both bars blur what lies under them all but flat; with more contrast only a top bar with buttons does',
    (t) async {
      onPhone(t);
      List<double> blurs() => [
        for (final edge in t.layers.whereType<SoftEdge>())
          edge.blurAt(Rect.zero, t.layers.whereType<PageLayer>().first),
      ];
      Widget both({bool buttons = true}) => Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: GlassNavigationBar(
              title: const Text('Places'),
              scrollEdge: false,
              trailing: buttons
                  ? [
                      GlassButtonGroup(items: [item('More')]),
                    ]
                  : const [],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassToolbar(
              children: [
                GlassButtonGroup(items: [item('Trash')]),
              ],
            ),
          ),
        ],
      );
      await t.pumpWidget(phone(both()));
      expect(blurs(), isEmpty);
      await t.pumpWidget(
        phone(GlassScope(reduceTransparency: true, child: both())),
      );
      expect(blurs(), [
        10.0,
        10.0,
      ], reason: 'Apple: under the bar and under the toolbar');
      await t.pumpWidget(phone(both(), contrast: true));
      expect(blurs(), [10.0], reason: 'Apple: under the bar only');
      await t.pumpWidget(phone(both(buttons: false), contrast: true));
      expect(
        blurs(),
        isEmpty,
        reason: 'Apple: a bar with only a title keeps the photo as it is',
      );
    },
  );

  testWidgets(
    'with less transparency or more contrast, a large title blurs what goes under it and nothing at rest or pulled down',
    (t) async {
      onPhone(t);
      final controller = ScrollController();
      addTearDown(controller.dispose);
      for (final less in [true, false]) {
        await t.pumpWidget(
          phone(
            GlassScope(
              reduceTransparency: less,
              child: nav(large: true, controller: controller),
            ),
            contrast: !less,
          ),
        );
        // The refresh spinner, 40 under the bar, shows clear too.
        for (final at in [0.0, -30.0, -120.0]) {
          controller.jumpTo(at);
          await t.pump();
          expect(find.byType(GlassScrollEdge), findsNothing, reason: 'at $at');
        }
        // The band ends 54 under the safe area, and as far again as the large title stands under the bar.
        controller.jumpTo(20);
        await t.pump();
        expect(
          t.getSize(find.byType(GlassScrollEdge)).height,
          62 + 54 + GlassNavigationBar.largeHeight - 20,
        );
        controller.jumpTo(0);
      }
    },
  );
  testWidgets(
    'under a pointer, on a desktop a lone button darkens all over and a button of a group on its own place, at once and jumping from one to the next; on an iPad nothing',
    (t) async {
      await ready(t, size: const Size(440, 956));
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final desk = platform == TargetPlatform.macOS;
        await mouse.moveTo(Offset.zero);
        // An iPad's window, not an iPhone's.
        await t.pumpWidget(
          phone(
            RawPlatformScope(
              platform: platform,
              child: ColoredBox(color: const Color(0xFFFFFFFF), child: tools()),
            ),
            size: const Size(1024, 1366),
          ),
        );
        await t.pumpAndSettle();
        final rest = await see(t);
        Rect place(String name) => t.getRect(find.bySemanticsLabel(name));
        final trash = glassOf(t, 'Trash'),
            move = place('Move'),
            reply = place('Reply');
        if (!desk) {
          for (final at in [trash.center, move.center, reply.center]) {
            await mouse.moveTo(at);
            await t.pumpAndSettle();
            expect(
              (await see(t)).changed(rest, by: 0),
              Rect.zero,
              reason: 'an iPad marks nothing at $at',
            );
          }
          continue;
        }
        await mouse.moveTo(trash.center);
        final first = await see(t);
        await t.pumpAndSettle();
        final lone = await see(t),
            beside = place('Trash').centerLeft + const Offset(3, -10);
        expect(
          lone.changed(rest, by: 2),
          rectMoreOrLessEquals(trash, epsilon: 1.1),
        );
        // Black at 4.6 %: about 11 levels under glass that is all but white.
        expect(rest.at(beside) - lone.at(beside), inInclusiveRange(9, 13));
        expect(first.at(beside), lone.at(beside), reason: 'at once');
        await mouse.moveTo(move.center);
        await t.pumpAndSettle();
        expect(
          (await see(t)).changed(rest, by: 2),
          rectMoreOrLessEquals(move, epsilon: 1.1),
        );
        await mouse.moveTo(reply.center);
        expect(
          (await see(t)).changed(rest, by: 2),
          rectMoreOrLessEquals(reply, epsilon: 1.1),
          reason: 'it jumps',
        );
        await mouse.moveTo(Offset.zero);
        expect((await see(t)).changed(rest, by: 0), Rect.zero);
      }
    },
  );

  testWidgets(
    'a round button in a bar keeps its size at every size of text; only its symbol grows, no further than the words',
    (t) async {
      await ready(t);
      Widget round() => GlassButton.round(
        diameter: 45,
        onPressed: () {},
        semanticLabel: 'Cart',
        icon: const Icon(IconData(0x43)),
      );
      for (final text in const [1.0, 2.0]) {
        await t.pumpWidget(
          stage(GlassToolbar(children: [round()]), text: text),
        );
        expect(
          t.getSize(find.byType(GlassButton)),
          const Size(45, 45),
          reason: 'in a bar at $text',
        );
        expect(
          t.getSize(find.byType(Icon)).width,
          moreOrLessEquals(22.5 * math.min(text, 21 / 17), epsilon: .01),
        );
        await t.pumpWidget(stage(round(), text: text));
        expect(
          t.getSize(find.byType(GlassButton)).width,
          moreOrLessEquals(22.5 + 22.5 * text, epsilon: .01),
          reason: 'on a page it grows at $text',
        );
      }
    },
  );

  // Apple's on an iPhone (iOS 27.2): 40 points at the largest usual size, 48 at the second accessibility size and 60 at the fifth. The page
  // starts 2, 9.67 and 21 further down, as far under the letters as without.
  testWidgets('with larger text a large title makes room for its letters', (
    t,
  ) async {
    onPhone(t);
    late double told;
    Future<(double, double)> measure(double text) async {
      await t.pumpWidget(
        phone(
          text: text,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const GlassNavigationBar(title: Text('Places'), large: true),
              Builder(
                builder: (context) {
                  told = GlassNavigationBar.largeHeightOf(context);
                  return const SizedBox(key: Key('page'), height: 20);
                },
              ),
            ],
          ),
        ),
      );
      final title = t.getRect(find.text('Places').first),
          page = t.getRect(find.byKey(const Key('page')));
      return (page.top, page.top - title.bottom);
    }

    final (top, kept) = await measure(1);
    expect(top, 62 + 44 + GlassNavigationBar.largeHeight);
    expect(told, GlassNavigationBar.largeHeight);
    expect(kept, greaterThan(-.01));
    for (final (text, more) in [
      (21 / 17, 0.0),
      (23 / 17, 2.0),
      (33 / 17, 9.67),
      (53 / 17, 21.0),
      (4.0, 21.0),
    ]) {
      final (larger, kept) = await measure(text);
      expect(larger - top, moreOrLessEquals(more, epsilon: .15));
      expect(kept, greaterThan(-.01));
      expect(
        told,
        moreOrLessEquals(
          GlassNavigationBar.largeHeight + larger - top,
          epsilon: .01,
        ),
      );
    }
    expect((await measure(.8)).$1, top);
  });
}
