import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// The search of a tab bar with the keyboard, as iOS 27.2's on a phone of 420 by 912: the field goes up with the keyboard, 8 over it and from
// one side of the screen to the other, while the bar stays at the foot, where the tabs already are when the search is closed.
void main() {
  setUpAll(loadGlass);

  const size = Size(420, 912), keyboard = 336.0;

  Future<void> keys(WidgetTester t, double high) async {
    t.view.viewInsets = FakeViewPadding(bottom: high * 3);
    await t.pump();
  }

  // [lift] places the bar as an app would that does so itself.
  Future<void> show(
    WidgetTester t, {
    TextDirection way = TextDirection.ltr,
    bool still = false,
    Widget Function(BuildContext context, Widget bar)? lift,
  }) async {
    t.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3
      ..padding = const FakeViewPadding(top: 204, bottom: 102);
    addTearDown(t.view.reset);
    var tab = 0;
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: GlassApp(
          home: Directionality(
            textDirection: way,
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: still),
                child: StatefulBuilder(
                  builder: (context, set) {
                    final bar = GlassTabBar(
                      tabs: const [
                        GlassTab(label: 'Today'),
                        GlassTab(label: 'Places'),
                        GlassTab(label: 'Friends'),
                      ],
                      index: tab,
                      onChanged: (i) => set(() => tab = i),
                      search: const GlassSearchTab.field(),
                    );
                    return Stack(
                      children: [
                        const Positioned(
                          top: 100,
                          left: 20,
                          right: 20,
                          child: GlassTextField(hintText: 'Elsewhere'),
                        ),
                        lift?.call(context, bar) ??
                            Positioned(
                              left: 21,
                              right: 21,
                              bottom: 21,
                              child: bar,
                            ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // The field's glass, its round button's and the circle's.
  Rect field(WidgetTester t) => t.getRect(find.byType(GlassSearchField));
  Finder cross() => find.bySemanticsLabel(RegExp('Close|Cancel'));
  Rect tabs(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.bySemanticsLabel('Today'),
          matching: find.bySubtype<ClipPath>(),
        )
        .first,
  );

  Future<void> search(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Search'));
    await t.pumpAndSettle();
    expect(t.testTextInput.isVisible, isTrue);
  }

  void near(Rect r, Rect to, {double by = .1}) {
    for (final (a, b) in [
      (r.left, to.left),
      (r.top, to.top),
      (r.right, to.right),
      (r.bottom, to.bottom),
    ]) {
      expect(a, closeTo(b, by), reason: '$r is not $to');
    }
  }

  for (final way in TextDirection.values) {
    testWidgets('the field lies over the keyboard, ${way.name}', (t) async {
      await show(t, way: way);
      await search(t);
      final foot = tabs(t), row = field(t);
      expect(row.bottom, size.height - 28);
      expect(foot.width, 48);
      for (final high in [60.0, 130.0, 210.0, 280.0, keyboard]) {
        await keys(t, high);
        await t.pump(const Duration(milliseconds: 16));
        // It never lies under the keyboard nor leaves it behind.
        expect(field(t).bottom, closeTo(size.height - high - 8, 8));
      }
      await t.pumpAndSettle();
      near(
        field(t),
        const Rect.fromLTRB(8, 912 - 336 - 8 - 48, 412, 912 - 336 - 8),
      );
      final close = t.getRect(cross().first);
      expect(close.size, const Size(48, 48));
      expect(
        way == TextDirection.ltr ? close.right : close.left,
        way == TextDirection.ltr ? 412 : 8,
      );
      expect(tabs(t), foot);

      // Another height, as with the row of suggestions.
      await keys(t, 380);
      await t.pumpAndSettle();
      expect(field(t).bottom, closeTo(912 - 380 - 8, .1));

      // The whole of the round button answers, over the side of the bar too.
      await t.tapAt(
        way == TextDirection.ltr
            ? close.centerRight.translate(-3, -44)
            : close.centerLeft.translate(3, -44),
      );
      await t.pump();
      expect(find.byType(GlassSearchField), findsNothing);
      await t.pump(const Duration(milliseconds: 200));
      final back = tabs(t);
      expect(back.bottom, size.height - 21);
      expect(back.width, greaterThan(300));
      await keys(t, 200);
      await t.pump(const Duration(milliseconds: 16));
      expect(tabs(t), back);
      await keys(t, 0);
      await t.pumpAndSettle();
      expect(tabs(t), back);
    });
  }

  testWidgets('it rides to a keyboard that is there at once', (t) async {
    await show(t);
    await search(t);
    await keys(t, keyboard);
    await t.pump();
    final on = <double>[];
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 16));
      on.add(field(t).bottom);
    }
    expect(on.first, greaterThan(800));
    expect([
      for (var i = 1; i < on.length; i++) on[i] <= on[i - 1] + 1e-6,
    ], everyElement(isTrue));
    await t.pumpAndSettle();
    expect(field(t).bottom, closeTo(912 - 336 - 8, .1));
  });

  testWidgets('it goes there at once with reduced motion', (t) async {
    await show(t, still: true);
    await search(t);
    await keys(t, keyboard);
    await t.pump();
    near(field(t), const Rect.fromLTRB(8, 520, 412, 568));
  });

  testWidgets('it comes back into the row as the keyboard goes', (t) async {
    await show(t);
    await search(t);
    final row = field(t);
    await keys(t, keyboard);
    await t.enterText(find.byType(EditableText).last, 'ha');
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus!.unfocus();
    await keys(t, 0);
    await t.pumpAndSettle();
    near(field(t), row);
    expect(find.text('ha'), findsOneWidget);
  });

  for (final (name, lift) in <(String, Widget Function(BuildContext, Widget))>[
    (
      'with the keyboard',
      (context, bar) => Positioned(
        left: 21,
        right: 21,
        bottom: math.max(21, MediaQuery.viewInsetsOf(context).bottom + 1),
        child: bar,
      ),
    ),
    (
      'by a page that ends at the keyboard',
      (context, bar) {
        final foot = MediaQuery.viewInsetsOf(context).bottom;
        return Positioned.fill(
          bottom: foot,
          child: MediaQuery.removeViewInsets(
            context: context,
            removeBottom: true,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(21, 0, 21, 21),
                child: bar,
              ),
            ),
          ),
        );
      },
    ),
    (
      'slowly',
      (context, bar) => AnimatedPositioned(
        duration: const Duration(milliseconds: 250),
        left: 21,
        right: 21,
        bottom: math.max(21, MediaQuery.viewInsetsOf(context).bottom + 1),
        child: bar,
      ),
    ),
  ]) {
    testWidgets('a bar the app lifts $name is not lifted twice', (t) async {
      await show(t, lift: lift);
      await search(t);
      final row = field(t), foot = tabs(t);
      var most = 0.0;
      for (final high in [60.0, 130.0, 210.0, 280.0, keyboard]) {
        await keys(t, high);
        for (var i = 0; i < (name == 'slowly' ? 2 : 1); i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        most = math.max(most, (tabs(t).top - field(t).top).abs());
      }
      await t.pumpAndSettle();
      expect(tabs(t).top, lessThan(foot.top - 250));
      expect(field(t).left, row.left);
      expect(field(t).right, row.right);
      expect(field(t).top - tabs(t).top, closeTo(row.top - foot.top, .1));
      if (name != 'slowly') expect(most, closeTo(0, .1));
    });
  }

  testWidgets("another field's keyboard leaves the bar where it is", (t) async {
    await show(t);
    final foot = tabs(t);
    await t.tap(find.byType(GlassTextField));
    await keys(t, keyboard);
    await t.pumpAndSettle();
    expect(tabs(t), foot);
    expect(find.byType(GlassSearchField), findsNothing);
  });
}
