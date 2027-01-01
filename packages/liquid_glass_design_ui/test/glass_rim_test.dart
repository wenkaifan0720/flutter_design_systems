import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart' show GlassChoice;

import 'scene.dart';

// The rim of a glass with tabs or segments on it is theirs too, as on an iPhone, whose tab bar takes a tap from the top of its glass to the foot
// and at its round ends (iOS 27.2).
void main() {
  late int at, under;

  Future<void> show(
    WidgetTester t,
    Widget Function(int index, ValueChanged<int> choose) part, {
    bool mac = false,
    Size size = const Size(800, 400),
  }) async {
    at = 2;
    under = 0;
    await ready(t, size: size);
    final page = Stack(
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => under++,
          child: const SizedBox.expand(),
        ),
        Center(
          child: StatefulBuilder(
            builder: (context, set) => part(at, (i) => set(() => at = i)),
          ),
        ),
      ],
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: mac ? GlassSizes.desktop(child: page) : page,
      ),
    );
    await t.pump(const Duration(milliseconds: 600));
  }

  Future<void> rest(WidgetTester t) async {
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
  }

  final tabs = [
    for (var i = 0; i < 5; i++)
      GlassTab(label: 'Tab $i', icon: const SizedBox(width: 24, height: 24)),
  ];

  // Taps a point in from each side of the glass, and tells which place was chosen there.
  Future<Map<String, int>> rim(
    WidgetTester t, {
    PointerDeviceKind kind = PointerDeviceKind.touch,
    bool tall = false,
  }) async {
    final glass = t.getRect(find.byType(Glass).first),
        along = tall ? glass.height : glass.width;
    Offset on(double main, double cross) => tall
        ? Offset(glass.left + cross, glass.top + main)
        : Offset(glass.left + main, glass.top + cross);
    final wide = tall ? glass.width : glass.height, seen = <String, int>{};
    for (final (name, place) in [
      ('one side', on(along * .3, 1)),
      ('the other', on(along * .3, wide - 1)),
      ('start', on(1, wide / 2)),
      ('end', on(along - 1, wide / 2)),
    ]) {
      await t.tapAt(place, kind: kind);
      await rest(t);
      seen[name] = at;
      await t.tapAt(glass.center, kind: kind);
      await rest(t);
      expect(at, 2);
    }
    expect(under, 0);
    return seen;
  }

  const all = {'one side': 1, 'the other': 1, 'start': 0, 'end': 4};

  testWidgets('a tab bar along the bottom', (t) async {
    await show(
      t,
      (i, go) => GlassTabBar(tabs: tabs, index: i, onChanged: go),
      size: const Size(402, 400),
    );
    expect(await rim(t), all);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a strip of an iPad', (t) async {
    await show(
      t,
      (i, go) => GlassTabBar.strip(tabs: tabs, index: i, onChanged: go),
      size: const Size(1180, 820),
    );
    expect(await rim(t), all);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a strip of a Mac', (t) async {
    await show(
      t,
      (i, go) => GlassTabBar.strip(tabs: tabs, index: i, onChanged: go),
      mac: true,
    );
    expect(await rim(t, kind: PointerDeviceKind.mouse), all);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a rail', (t) async {
    await show(
      t,
      (i, go) => GlassTabBar.rail(tabs: tabs, index: i, onChanged: go),
      size: const Size(1180, 820),
    );
    expect(await rim(t, tall: true), all);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the pages of a list', (t) async {
    await show(
      t,
      (i, go) => GlassPagination(index: i, count: 5, onChanged: go),
      size: const Size(1180, 820),
    );
    final glass = t.getRect(
      find
          .ancestor(of: find.byType(GlassChoice), matching: find.byType(Glass))
          .first,
    );
    for (final y in [glass.top + 1, glass.bottom - 1]) {
      await t.tapAt(Offset(glass.left + glass.width * .3, y));
      await rest(t);
      expect(at, 1);
      await t.tapAt(glass.center);
      await rest(t);
      expect(at, 2);
    }
    expect(under, 0);
  });
}
