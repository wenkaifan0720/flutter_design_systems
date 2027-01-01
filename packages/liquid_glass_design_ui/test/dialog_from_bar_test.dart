import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/glass.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/source.dart';

import 'scene.dart';

void _none([Object? _]) {}

// A confirmation dialog asked for by a button in a bar, against SwiftUI's on the iOS 27.2 simulator (an iPhone 17 Pro, 402 by 874, and an
// iPad Pro 11-inch): it grows out of the button's glass and goes back into it.
void main() {
  SceneBinding.instance;
  const button = Key('button');
  late bool open;
  late bool there;
  late StateSetter set;
  setUp(() {
    open = false;
    there = true;
  });

  // The dialog's button at the end of a bar at the top, or of one at the foot of the page, or on the page.
  Widget app({
    String at = 'top',
    bool dark = false,
    TextDirection way = TextDirection.ltr,
    bool desk = false,
    bool still = false,
    bool two = false,
    bool leading = false,
  }) {
    Widget dialog() => GlassConfirmationDialog(
      open: open,
      onOpenChanged: (on) => set(() => open = on),
      title: 'Discard it?',
      actions: const [
        GlassAlertAction(
          label: 'Discard',
          isDestructiveAction: true,
          onPressed: _none,
        ),
        GlassAlertAction(label: 'Cancel', cancel: true, onPressed: _none),
      ],
      child: Row(
        key: button,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < (there ? (two ? 2 : 1) : 0); i++)
            GlassButtonGroup(
              items: [
                GlassBarItem(
                  icon: const Icon(CupertinoIcons.add),
                  semanticLabel: 'Add',
                  onPressed: () => set(() => open = true),
                ),
              ],
            ),
        ],
      ),
    );
    return GlassApp(
      debugShowCheckedModeBanner: false,
      brightness: dark ? Brightness.dark : Brightness.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: Directionality(
          textDirection: way,
          child: desk
              ? GlassSizes.desktop(child: child!)
              : GlassSizes.touch(child: child!),
        ),
      ),
      home: StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return Stack(
            children: [
              const Positioned.fill(
                child: ColoredBox(color: Color(0xFF808080)),
              ),
              if (at == 'page') Center(child: dialog()),
              if (at == 'top')
                Align(
                  alignment: Alignment.topCenter,
                  child: GlassNavigationBar(
                    title: const Text('Cards'),
                    leading: [if (leading) dialog()],
                    trailing: [if (!leading) dialog()],
                  ),
                ),
              if (at == 'foot')
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GlassToolbar(
                    children: [const GlassBarSpacer(), dialog()],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void screen(WidgetTester t, Size size, {double top = 62, double foot = 34}) {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..padding = FakeViewPadding(top: top, bottom: foot)
      ..viewPadding = FakeViewPadding(top: top, bottom: foot);
    addTearDown(t.view.reset);
  }

  final answer = find.text('Discard'),
      glass = find.ancestor(of: answer, matching: find.byType(GlassPane));
  Rect dialog(WidgetTester t) => t.getRect(glass.last);
  GlassSourceBox source(WidgetTester t) =>
      loneGlassUnder(t.element(find.byKey(button)))!;

  for (final (name, size, at, way, leading) in [
    ('at the top of an iPhone', const Size(402, 874), 'top', 1, false),
    ('at its foot', const Size(402, 874), 'foot', 1, false),
    ('at the start', const Size(402, 874), 'top', 1, true),
    ('right to left', const Size(402, 874), 'top', -1, false),
    ('on an iPad', const Size(834, 1210), 'top', 1, false),
    ('on a wide one', const Size(1440, 900), 'foot', 1, false),
  ]) {
    testWidgets('lies over its button, 10 from the side: $name', (t) async {
      screen(t, size);
      await t.pumpWidget(
        app(
          at: at,
          way: way > 0 ? TextDirection.ltr : TextDirection.rtl,
          leading: leading,
        ),
      );
      final from = t.getRect(find.byKey(button));
      await t.tapAt(from.center);
      await t.pumpAndSettle();
      final to = dialog(t);
      expect(to.width, size.shortestSide >= 600 ? 288 : 240);
      if (leading || way < 0) {
        expect(to.left, 10);
      } else {
        expect(to.right, size.width - 10);
      }
      expect(to.top >= 62 && to.bottom <= size.height - 34, isTrue);
      at == 'top'
          ? expect(to.top, 62, reason: 'as high as it goes')
          : expect(to.bottom, size.height - 34, reason: 'as low as it goes');
      expect(source(t).lent, isTrue);
      await t.tapAt(size.center(Offset.zero));
      await t.pumpAndSettle();
      expect(answer, findsNothing);
      expect(source(t).lent, isFalse);
    });
  }

  for (final dark in [false, true]) {
    testWidgets(
      'grows out of the glass of its button and goes back into it${dark ? ', dark' : ''}',
      (t) async {
        screen(t, const Size(402, 874));
        await t.pumpWidget(app(dark: dark));
        final from = t.getRect(find.byKey(button));
        final still = t.widget<GlassPane>(
          find.descendant(
            of: find.byKey(button),
            matching: find.byType(GlassPane),
          ),
        );
        await t.tapAt(from.center);
        await t.pump();
        var widest = 0.0, lent = 0;
        final widths = <double>[];
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 8));
          expect(t.takeException(), isNull);
          if (source(t).lent) lent++;
          // The glass that stands for the button's is as the button's own.
          final copies = find.descendant(
            of: find.byType(LentGlass),
            matching: find.byType(GlassPane),
          );
          if (copies.evaluate().isNotEmpty) {
            expect(t.widget<GlassPane>(copies).look, still.look);
          }
          if (glass.evaluate().isEmpty) continue;
          final now = dialog(t);
          if (now.width < 200 && now.width > 1) {
            expect(now.overlaps(from), isTrue, reason: '$now over $from');
          }
          widths.add(now.width);
        }
        expect(lent, greaterThan(35));
        expect(widths.first, lessThan(120));
        expect(widths.last, closeTo(240, 8), reason: 'all but at rest');
        await t.pumpAndSettle();
        await t.tapAt(const Offset(200, 600));
        await t.pump();
        widths.clear();
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 8));
          expect(t.takeException(), isNull);
          if (glass.evaluate().isEmpty) continue;
          widths.add(dialog(t).width);
          widest = widest < widths.last ? widths.last : widest;
        }
        expect(widest, lessThan(262), reason: 'it opens no further');
        expect(widths.last, lessThan(60));
        await t.pumpAndSettle();
        expect(source(t).lent, isFalse);
        expect(t.getRect(find.byKey(button)), from);
      },
    );
  }

  for (final (at, dark) in [
    ('top', false),
    ('top', true),
    ('foot', false),
    ('foot', true),
  ]) {
    testWidgets(
      'nothing is gone or doubled for a frame: at the $at${dark ? ', dark' : ''}',
      (t) async {
        const size = Size(402, 874);
        screen(t, size);
        await ready(t, size: size);
        await t.pumpWidget(app(at: at, dark: dark));
        await t.pumpAndSettle();
        // Every frame of the way: it is drawn in its place, or where the dialog comes out of it, or that has taken its place.
        Future<void> watch(String way, int frames) async {
          final all = [await see(t, Duration.zero)];
          var empty = source(t).lent;
          set(() => open = way == 'out');
          for (var i = 1; i <= frames; i++) {
            all.add(await see(t, const Duration(milliseconds: 8)));
            final carried =
                find.byType(HeldBy).evaluate().isNotEmpty ||
                answer.evaluate().isNotEmpty;
            // What is lent once a frame is drawn leaves its place in the next one.
            if (empty) {
              expect(carried, isTrue, reason: '$way, gone in frame $i');
            }
            empty = source(t).lent;
            if (!empty) {
              expect(carried, isFalse, reason: '$way, twice in frame $i');
            }
          }
          // Nothing passes by before it sets off and after it is back.
          for (var i = 1; i < frames; i++) {
            if (way == 'out' ? i > 4 : i < 50) continue;
            expect(
              all[i].flash(all[i - 1], all[i + 1]),
              0,
              reason: '$way, points that flash in frame $i',
            );
          }
        }

        for (var time = 0; time < 2; time++) {
          await watch('out', 24);
          await t.pumpAndSettle();
          await watch('back', 80);
          await t.pumpAndSettle();
        }
      },
    );
  }

  testWidgets('turned round half way it goes on from where it is', (t) async {
    screen(t, const Size(402, 874));
    await t.pumpWidget(app());
    await t.tapAt(t.getCenter(find.byKey(button)));
    await t.pump();
    double? before;
    for (var i = 0; i < 90; i++) {
      if (i == 18 || i == 50) set(() => open = false);
      if (i == 34) set(() => open = true);
      await t.pump(const Duration(milliseconds: 8));
      expect(t.takeException(), isNull);
      final now = glass.evaluate().isEmpty ? null : dialog(t).width;
      if (before != null && now != null) {
        expect((now - before).abs(), lessThan(40), reason: 'frame $i');
      }
      before = now;
    }
    await t.pumpAndSettle();
    expect(answer, findsNothing);
    expect(source(t).lent, isFalse);
  });

  testWidgets('the keyboard goes into it and back to the button', (t) async {
    screen(t, const Size(402, 874));
    await t.pumpWidget(app());
    bool on(Finder part) =>
        FocusManager.instance.primaryFocus?.context != null &&
        find
            .ancestor(
              of: find.byWidget(
                FocusManager.instance.primaryFocus!.context!.widget,
              ),
              matching: part,
            )
            .evaluate()
            .isNotEmpty;
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(on(find.byKey(button)), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(on(glass), isTrue);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(open, isFalse);
    expect(on(find.byKey(button)), isTrue);
  });

  testWidgets('a screen reader reaches only the dialog', (t) async {
    final semantics = t.ensureSemantics();
    screen(t, const Size(402, 874));
    await t.runAsync(() => GlassPrograms.bring(GlassProgram.values));
    await t.pumpWidget(app());
    expect(find.bySemanticsLabel('Add'), findsOneWidget);
    await t.tap(find.bySemanticsLabel('Add'));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Add').hitTestable(), findsNothing);
    expect(find.semantics.byLabel('Add'), findsNothing);
    expect(find.semantics.byLabel('Discard'), findsOne);
    set(() => open = false);
    await t.pumpAndSettle();
    expect(find.semantics.byLabel('Add'), findsOne);
    semantics.dispose();
  });

  testWidgets('with less motion it fades where it is', (t) async {
    screen(t, const Size(402, 874));
    t.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await t.pumpWidget(app());
    await t.tapAt(t.getCenter(find.byKey(button)));
    await t.pump();
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      if (glass.evaluate().isNotEmpty && dialog(t).width > 1) {
        expect(dialog(t).width, 240, reason: 'frame $i');
      }
    }
    set(() => open = false);
    await t.pumpAndSettle();
    expect(source(t).lent, isFalse);
  });

  testWidgets('without its button it closes all the same', (t) async {
    screen(t, const Size(402, 874));
    await t.pumpWidget(app());
    await t.tapAt(t.getCenter(find.byKey(button)));
    await t.pumpAndSettle();
    set(() => there = false);
    await t.pump();
    set(() => open = false);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      expect(t.takeException(), isNull);
    }
    await t.pumpAndSettle();
    expect(answer, findsNothing);
  });

  // What lies on glass that unfolds is drawn in a layer of its own, where a step from the glass has nothing to be a step from.
  for (final (name, size) in [
    ('an iPhone', const Size(402, 874)),
    ('an iPad', const Size(834, 1210)),
  ]) {
    testWidgets(
      'its answers are never darker as it opens than once it is: $name',
      (t) async {
        screen(t, size);
        await t.runAsync(() => GlassPrograms.bring(GlassProgram.values));
        await t.pumpWidget(app());
        await t.pumpAndSettle();
        await t.tapAt(t.getCenter(find.byKey(button)));
        final page = await see(t), way = await film(t, 45);
        await t.pumpAndSettle();
        final there = await see(t),
            at = t.getCenter(answer) - const Offset(80, 0),
            darkest = [for (final seen in way) seen.at(at)].reduce(math.min);
        expect(darkest, greaterThan(math.min(page.at(at), there.at(at)) - 25));
      },
    );
  }

  // Anywhere else it points at what asked.
  for (final (name, at, two) in [
    ('on the page', 'page', false),
    ('from two pieces of glass', 'top', true),
  ]) {
    testWidgets('keeps its tail $name', (t) async {
      screen(t, const Size(1100, 874));
      await t.pumpWidget(app(at: at, two: two));
      set(() => open = true);
      await t.pumpAndSettle();
      expect(t.widget<GlassPane>(glass.last).tail?.value, isNotNull);
      expect(find.byType(LentGlass), findsNothing);
    });
  }

  testWidgets("with a Mac's sizes it is an alert in the middle of the window", (
    t,
  ) async {
    screen(t, const Size(1100, 874));
    await t.pumpWidget(app(desk: true));
    set(() => open = true);
    await t.pumpAndSettle();
    expect(find.byType(GlassAlert), findsOneWidget);
    expect(dialog(t).center.dx, 550);
    expect(find.byType(LentGlass), findsNothing);
    expect(find.text('Cancel'), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(open, isFalse);
  });
}
