import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/dim.dart' show LateTint, Tinted;
import 'package:liquid_glass_design_ui/src/glass.dart' show controlTint;

// The tint of a page's controls greys under what is presented, against SwiftUI's on the iOS 27.2 simulator, an iPhone 17 Pro and an iPad Pro 13-inch (a
// menu picker's value, drawn in the tint, and the chosen tab or sidebar place, filmed at 60 frames a second, light and dark). An alert, a
// confirmation dialog, a sheet and a popover grey it from the frame they set off, in .22 s, and give it back from the frame they start to
// go, in .25 s; what they show keeps its colour; an iPad's sidebar greys once they have come to rest. The calendar of a compact date picker leaves it as it is.
void main() {
  const blue = Color(0xFF0088FF),
      grey = Color(0x4D3C3C43),
      greyDark = Color(0x4DEBEBF5),
      onGlass = Color(0xFFA1A3A8);
  final seen = <String, Color>{};

  Widget probe(String name) => Builder(
    builder: (context) {
      final accent = GlassScope.accentOf(context);
      seen[name] = controlTint(context, accent, Tinted.words);
      seen['$name words'] = accent;
      return const SizedBox.square(dimension: 20);
    },
  );

  Future<void> show(
    WidgetTester t,
    Widget home, {
    Brightness? brightness,
  }) async {
    seen.clear();
    await t.pumpWidget(GlassApp(brightness: brightness, home: home));
    await t.pumpAndSettle();
  }

  // Frames until [done], up to a second and a half; how long it took.
  Future<Duration> until(WidgetTester t, bool Function() done) async {
    var waited = Duration.zero;
    while (!done() && waited < const Duration(milliseconds: 1500)) {
      await t.pump(const Duration(milliseconds: 16));
      waited += const Duration(milliseconds: 16);
    }
    return waited;
  }

  // [name] sets off back to its colour at once and is there within .25 s.
  Future<void> comesBack(WidgetTester t, String name) async {
    final from = seen[name];
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 16));
    expect(seen[name], isNot(from), reason: '$name has set off');
    expect(seen[name], isNot(blue), reason: '$name is on its way');
    final took = await until(t, () => seen[name] == blue);
    expect(took, lessThanOrEqualTo(const Duration(milliseconds: 250)));
    expect(seen[name], blue);
  }

  Widget popover(ValueNotifier<bool> open, {bool greys = true, Widget? page}) =>
      Center(
        child: ValueListenableBuilder(
          valueListenable: open,
          builder: (context, on, _) => GlassPopover.internal(
            open: on,
            onOpenChanged: (v) => open.value = v,
            greysTint: greys,
            content: (_) => probe('in'),
            child: page ?? probe('page'),
          ),
        ),
      );

  testWidgets('a popover greys the tint under it and keeps its own', (t) async {
    final open = ValueNotifier(false);
    await show(t, popover(open));
    expect(seen['page'], blue);
    open.value = true;
    await until(t, () => seen['page'] == grey);
    expect(seen['page'], grey);
    expect(seen['in'], blue);
    await t.pumpAndSettle();
    expect(seen['page'], grey);
    expect(seen['in'], blue);
    open.value = false;
    await comesBack(t, 'page');
    await t.pumpAndSettle();
    expect(seen['page'], blue);
  });

  testWidgets('in the dark the grey is darker', (t) async {
    final open = ValueNotifier(false);
    await show(t, popover(open), brightness: Brightness.dark);
    expect(seen['page'], const Color(0xFF0091FF));
    open.value = true;
    await t.pumpAndSettle();
    expect(seen['page'], greyDark);
    expect(seen['in'], const Color(0xFF0091FF));
  });

  // On a Mac (macOS 27.2): under a popover's glass a green button and a switch keep their colour, and so does all
  // else on the window.
  testWidgets(
    'presented as a desktop, a popover leaves the tint under it, as a Mac does',
    (t) async {
      final open = ValueNotifier(false);
      await show(t, popover(open));
      open.value = true;
      await t.pumpAndSettle();
      const mac = Color(0xFF007AFF);
      expect(seen['page'], mac);
      expect(seen['in'], mac);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'a popover told not to, as a date picker\'s calendar, leaves it',
    (t) async {
      final open = ValueNotifier(false);
      await show(t, popover(open, greys: false));
      open.value = true;
      await t.pumpAndSettle();
      expect(seen['in'], blue);
      expect(seen['page'], blue);
    },
  );

  testWidgets('a sidebar greys once the popover has come to rest', (t) async {
    final open = ValueNotifier(false);
    await show(
      t,
      popover(
        open,
        page: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LateTint(child: probe('side')),
            probe('page'),
          ],
        ),
      ),
    );
    open.value = true;
    await until(t, () => seen['page'] == grey);
    expect(seen['page'], grey);
    expect(seen['side'], blue);
    final rest = await until(t, () => seen['side'] == grey);
    expect(seen['side'], onGlass);
    expect(rest, greaterThan(Duration.zero));
    open.value = false;
    await comesBack(t, 'side');
    expect(seen['page'], blue);
    await t.pumpAndSettle();
  });

  testWidgets(
    'a sheet greys the tint under it, and a popover on it leaves the sheet\'s',
    (t) async {
      final sheet = ValueNotifier(false), pop = ValueNotifier(false);
      await show(
        t,
        ValueListenableBuilder(
          valueListenable: sheet,
          builder: (context, on, _) => GlassSheet(
            open: on,
            onOpenChanged: (v) => sheet.value = v,
            content: (_) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [probe('sheet'), popover(pop)],
            ),
            child: Center(child: probe('under')),
          ),
        ),
      );
      expect(seen['under'], blue);
      sheet.value = true;
      await until(t, () => seen['under'] == grey);
      expect(seen['under'], grey);
      expect(seen['sheet'], blue);
      await t.pumpAndSettle();
      pop.value = true;
      await t.pumpAndSettle();
      expect(seen['under'], grey);
      expect(seen['sheet'], blue);
      expect(seen['page'], blue);
      expect(seen['in'], blue);
      pop.value = false;
      await t.pumpAndSettle();
      expect(seen['page'], blue);
      expect(seen['under'], grey);
      sheet.value = false;
      await comesBack(t, 'under');
      await t.pumpAndSettle();
    },
  );

  testWidgets('an alert greys the tint under it while it is there', (t) async {
    await show(
      t,
      Center(
        child: Builder(
          builder: (context) => GestureDetector(
            key: const Key('ask'),
            behavior: HitTestBehavior.opaque,
            onTap: () => showGlassAlert(
              context,
              title: 'Sign out?',
              content: probe('alert'),
              actions: [
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  onPressed: () {},
                ),
              ],
            ),
            child: probe('page'),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('ask')));
    await until(t, () => seen['page'] == grey);
    expect(seen['page'], grey);
    expect(seen['page words'], blue);
    expect(seen['alert'], blue);
    await t.pumpAndSettle();
    expect(seen['page'], grey);
    await t.tap(find.text('Cancel'));
    await comesBack(t, 'page');
    await t.pumpAndSettle();
    expect(find.text('Sign out?'), findsNothing);
  });

  // An iPhone's chosen tab under a confirmation dialog: grey in .22 s and back in .25 s, easing out.
  testWidgets("an iPhone's chosen tab fades grey and back, easing out", (
    t,
  ) async {
    final open = ValueNotifier(false);
    const barGrey = Color(0xFFB1B3B7);
    // The chosen name is drawn twice: in black under the lens and in the tint in it.
    Color tab() => t.widget<Text>(find.text('One').last).style!.color!;
    await show(
      t,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          popover(open),
          SizedBox(
            width: 300,
            child: GlassTabBar(
              tabs: const [
                GlassTab(label: 'One'),
                GlassTab(label: 'Two'),
              ],
              index: 0,
              onChanged: (_) {},
              semanticLabel: 'Tabs',
            ),
          ),
        ],
      ),
    );
    final rest = tab();
    double greyed() => (tab().r - rest.r) / (barGrey.r - rest.r);
    open.value = true;
    // The first frame of its way, 16 ms in.
    await until(t, () => tab() != rest);
    await t.pump(const Duration(milliseconds: 94));
    expect(
      greyed(),
      inInclusiveRange(.6, .9),
      reason: 'three quarters of the way at half the time',
    );
    await t.pump(const Duration(milliseconds: 130));
    expect(tab(), barGrey);
    open.value = false;
    await until(t, () => tab() != barGrey);
    await t.pump(const Duration(milliseconds: 109));
    expect(
      greyed(),
      inInclusiveRange(.1, .4),
      reason: 'three quarters of the way back at half the time',
    );
    await t.pumpAndSettle();
    expect(tab(), rest);
  });

  testWidgets("a slider's filled track greys with the tint, as UIKit's does", (
    t,
  ) async {
    final open = ValueNotifier(false);
    Color track() =>
        (t
                        .widgetList<CustomPaint>(find.byType(CustomPaint))
                        .map((p) => p.painter)
                        .firstWhere(
                          (p) => p.runtimeType.toString() == '_SliderTrack',
                        )
                    as dynamic)
                .color
            as Color;
    await show(
      t,
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          popover(open),
          SizedBox(
            width: 300,
            child: GlassSlider(value: .5, onChanged: (_) {}),
          ),
        ],
      ),
    );
    expect(track(), blue);
    open.value = true;
    await t.pumpAndSettle();
    expect(track(), const Color(0xFF989898));
    open.value = false;
    await t.pumpAndSettle();
    expect(track(), blue);
  });
}
