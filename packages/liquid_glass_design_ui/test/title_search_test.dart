import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/choice.dart';
import 'package:liquid_glass_design_ui/src/fields.dart' show SearchPill;
import 'package:liquid_glass_design_ui/src/glass.dart' show GlassShared;

final _iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

// The phone Apple's was filmed on.
const _safe = EdgeInsets.only(top: 68, bottom: 34);

void main() {
  setUpAll(loadGlass);

  late ScrollController scroll;
  late FocusNode focus;
  late List<bool> opened;
  setUp(() {
    scroll = ScrollController();
    focus = FocusNode();
    opened = [];
  });
  tearDown(() {
    scroll.dispose();
    focus.dispose();
  });

  Future<void> show(
    WidgetTester t, {
    Size size = const Size(420, 912),
    EdgeInsets safe = _safe,
    bool stays = false,
    bool large = true,
    int rows = 40,
    double text = 1,
    List<Widget> scopes = const [],
    List<GlassSearchToken> tokens = const [],
    TextDirection way = TextDirection.ltr,
    MediaQueryData Function(MediaQueryData)? media,
  }) async {
    t.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3;
    addTearDown(t.view.reset);
    var scope = 0;
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) {
            var data = MediaQuery.of(context).copyWith(
              padding: safe,
              viewPadding: safe,
              textScaler: TextScaler.linear(text),
            );
            data = media?.call(data) ?? data;
            return MediaQuery(
              data: data,
              child: Directionality(
                textDirection: way,
                child: StatefulBuilder(
                  builder: (context, set) => GlassBarRoom(
                    bar: GlassNavigationBar(
                      title: const Text('Trees'),
                      large: large,
                      controller: scroll,
                      searchStays: stays,
                      search: GlassToolbarSearch(
                        focusNode: focus,
                        onOpenChanged: opened.add,
                        scopes: scopes,
                        scope: scope,
                        onScopeChanged: (i) => set(() => scope = i),
                        tokens: tokens,
                      ),
                      trailing: [
                        GlassButtonGroup(
                          items: [
                            GlassBarItem(
                              icon: const SizedBox(width: 20, height: 20),
                              semanticLabel: 'About',
                              onPressed: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                    builder: (context, top) => ListView(
                      controller: scroll,
                      padding: EdgeInsets.only(top: top),
                      children: [
                        for (var i = 0; i < rows; i++)
                          SizedBox(height: 44, child: Text('Row $i')),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  double rowsTop(WidgetTester t) => t.getTopLeft(find.text('Row 0')).dy;
  // The capsule, and the words' line in it.
  Rect field(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byType(EditableText),
          matching: find.byType(DecoratedBox),
        )
        .last,
  );

  testWidgets("a pull brings the field out before the list gives, as Apple's", (
    t,
  ) async {
    await show(t);
    expect(rowsTop(t), 174);
    expect(field(t).height, 0);
    final finger = await t.startGesture(const Offset(200, 400));
    await finger.moveBy(const Offset(0, 20));
    await t.pump();
    final before = rowsTop(t);
    await finger.moveBy(const Offset(0, 10));
    await t.pump();
    expect(rowsTop(t) - before, closeTo(10, .01));
    expect(scroll.offset, 0);
    expect(field(t).height, closeTo(rowsTop(t) - 174, .01));
    await finger.moveBy(const Offset(0, 60));
    await t.pump();
    expect(field(t).height, 44);
    expect(scroll.offset, lessThan(0));
    // Past the field the list gives, and the field goes down with it.
    expect(field(t).top, closeTo(174 - scroll.offset, .01));
    await finger.up();
    await t.pumpAndSettle();
    expect(scroll.offset, 0);
    expect(rowsTop(t), 228);
    expect(field(t), const Rect.fromLTWH(20, 174, 380, 44));
    // Pushed up it goes in first.
    final up = await t.startGesture(const Offset(200, 400));
    await up.moveBy(const Offset(0, -20));
    await t.pump();
    final out = field(t).height, top = rowsTop(t);
    await up.moveBy(const Offset(0, -5));
    await t.pump();
    expect(rowsTop(t), closeTo(top - 5, .01));
    expect(scroll.offset, 0);
    expect(field(t).height, lessThanOrEqualTo(out));
    // Let go while most of it is out, it comes back.
    await up.up();
    await t.pumpAndSettle();
    expect(rowsTop(t), 228);
    // Pushed further, it goes, and the list scrolls.
    await t.drag(find.byType(ListView), const Offset(0, -150));
    await t.pumpAndSettle();
    expect(field(t).height, 0);
    expect(scroll.offset, greaterThan(40));
  }, variant: _iPhone);

  testWidgets('a page too short to scroll brings it out too', (t) async {
    await show(t, rows: 3);
    await t.drag(find.byType(ListView), const Offset(0, 90));
    await t.pumpAndSettle();
    expect(rowsTop(t), 228);
  }, variant: _iPhone);

  testWidgets('on Android it comes out too', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await show(t);
    await t.drag(find.byType(ListView), const Offset(0, 90));
    await t.pumpAndSettle();
    expect(rowsTop(t), 228);
    await t.drag(find.byType(ListView), const Offset(0, -150));
    await t.pumpAndSettle();
    expect(field(t).height, 0);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a wheel brings it out and takes it in', (t) async {
    await show(t);
    final mouse = TestPointer(1, PointerDeviceKind.mouse)
      ..hover(const Offset(200, 400));
    await t.sendEventToBinding(mouse.scroll(const Offset(0, -40)));
    await t.pump();
    expect(rowsTop(t), 214);
    await t.pump(const Duration(milliseconds: 200));
    await t.pumpAndSettle();
    expect(rowsTop(t), 228);
    await t.sendEventToBinding(mouse.scroll(const Offset(0, 80)));
    await t.pump();
    // Its 54 points first, then the page.
    expect(rowsTop(t), 148);
    expect(scroll.offset, 26);
    await t.pumpAndSettle();
  }, variant: _iPhone);

  testWidgets('used, it goes up into the bar with the page', (t) async {
    await show(t);
    await t.drag(find.byType(ListView), const Offset(0, 90));
    await t.pumpAndSettle();
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    // One share of the way for all.
    final y = (174 - field(t).top) / 106, x = (400 - field(t).right) / 55;
    expect(y, inExclusiveRange(.1, .95));
    expect(x, closeTo(y, .01));
    expect((228 - rowsTop(t)) / 106, closeTo(y, .01));
    await t.pumpAndSettle();
    expect(opened, [true]);
    expect(field(t), const Rect.fromLTWH(20, 68, 325, 44));
    expect(rowsTop(t), 122);
    final close = find.bySemanticsLabel('Close');
    expect(t.getRect(close), const Rect.fromLTWH(356, 68, 44, 44));
    expect(find.bySemanticsLabel('About').hitTestable(), findsNothing);
    await t.tap(close);
    await t.pumpAndSettle();
    expect(opened, [true, false]);
    expect(focus.hasFocus, isFalse);
    expect(rowsTop(t), 228);
    expect(field(t), const Rect.fromLTWH(20, 174, 380, 44));
  }, variant: _iPhone);

  testWidgets('a key reaches it while it is hidden', (t) async {
    await show(t);
    focus.requestFocus();
    await t.pumpAndSettle();
    expect(field(t), const Rect.fromLTWH(20, 68, 325, 44));
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(opened, [true, false]);
    expect(rowsTop(t), 228);
  }, variant: _iPhone);

  testWidgets('it may stay, and stops under the buttons', (t) async {
    await show(t, stays: true);
    expect(rowsTop(t), 228);
    scroll.jumpTo(30);
    await t.pump();
    expect(field(t).top, 144);
    scroll.jumpTo(300);
    await t.pump();
    expect(field(t), const Rect.fromLTWH(20, 122, 380, 44));
  }, variant: _iPhone);

  testWidgets(
    'it stays for a screen reader and over a page that has a way of its own to scroll',
    (t) async {
      await show(t, media: (m) => m.copyWith(accessibleNavigation: true));
      expect(rowsTop(t), 228);
    },
    variant: _iPhone,
  );

  testWidgets('right to left it is mirrored', (t) async {
    await show(t, stays: true, way: TextDirection.rtl);
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(field(t), const Rect.fromLTWH(75, 68, 325, 44));
    expect(
      t.getRect(find.bySemanticsLabel('Close')),
      const Rect.fromLTWH(20, 68, 44, 44),
    );
  }, variant: _iPhone);

  testWidgets("with larger words it is higher, as Apple's", (t) async {
    await show(t, stays: true, text: 40 / 17);
    expect(field(t).height, closeTo(96, 1));
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(rowsTop(t), closeTo(68 + 96 + 10, 1));
    // Its round button is as large.
    expect(t.getSize(find.byType(GlassButton).last).height, closeTo(96, 1));
    expect(t.takeException(), isNull);
  }, variant: _iPhone);

  testWidgets(
    "on an iPad it has no round button and ends by itself, as Apple's",
    (t) async {
      await show(
        t,
        size: const Size(834, 1210),
        safe: const EdgeInsets.only(top: 32, bottom: 20),
        stays: true,
      );
      expect(field(t), const Rect.fromLTWH(20, 138, 794, 44));
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      expect(field(t), const Rect.fromLTWH(20, 32, 794, 44));
      expect(find.bySemanticsLabel('Close'), findsNothing);
      await t.enterText(find.byType(EditableText), 'el');
      await t.tapAt(const Offset(400, 600));
      await t.pumpAndSettle();
      expect(opened, [true]);
      await t.enterText(find.byType(EditableText), '');
      await t.tapAt(const Offset(400, 600));
      await t.pumpAndSettle();
      expect(opened, [true, false]);
      expect(field(t).top, 138);
      // On its side.
      await show(
        t,
        size: const Size(1210, 834),
        safe: const EdgeInsets.only(top: 32, bottom: 20),
        stays: true,
        scopes: const [Text('All'), Text('Leaves'), Text('Needles')],
      );
      expect(field(t), const Rect.fromLTWH(20, 138, 1170, 44));
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      expect(field(t), const Rect.fromLTWH(157, 32, 896, 44));
      expect(
        t.getRect(find.byType(GlassChoice)).inflate(2),
        const Rect.fromLTWH(338, 86, 534, 36),
      );
      // Five of them have all of the width.
      await show(
        t,
        size: const Size(834, 1210),
        safe: const EdgeInsets.only(top: 32, bottom: 20),
        stays: true,
        scopes: [for (var i = 0; i < 5; i++) Text('$i')],
      );
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      expect(
        t.getRect(find.byType(GlassChoice)).inflate(2),
        const Rect.fromLTWH(20, 86, 794, 36),
      );
    },
    variant: _iPhone,
  );

  testWidgets('with less motion it is in its place at once', (t) async {
    await show(
      t,
      stays: true,
      media: (m) => m.copyWith(disableAnimations: true),
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.pump();
    expect(field(t), const Rect.fromLTWH(20, 68, 325, 44));
    expect(rowsTop(t), 122);
    await t.pumpAndSettle();
  }, variant: _iPhone);

  testWidgets('the scopes stand under the field while the search is on', (
    t,
  ) async {
    await show(
      t,
      stays: true,
      scopes: const [Text('All'), Text('Leaves'), Text('Needles')],
    );
    expect(find.text('Leaves').hitTestable(), findsNothing);
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(rowsTop(t), 158);
    final glass = t.getRect(find.byType(GlassChoice));
    expect(glass, const Rect.fromLTWH(22, 124, 376, 32));
    await t.tap(find.text('Leaves').first);
    await t.pumpAndSettle();
    expect(t.widget<GlassChoice>(find.byType(GlassChoice)).chosen, 1);
  }, variant: _iPhone);

  testWidgets(
    "on the way the round button rides with it, its scopes come after it and the title comes back last, as Apple's",
    (t) async {
      await show(
        t,
        stays: true,
        scopes: const [Text('All'), Text('Leaves'), Text('Needles')],
      );
      final scopes = find.byType(GlassChoice),
          close = find.bySemanticsLabel('Close', skipOffstage: false);
      double titled() => t
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.text('Trees').last,
                  matching: find.byType(Opacity),
                )
                .last,
          )
          .opacity;
      double seen() => t
          .widget<Opacity>(
            find.ancestor(of: scopes, matching: find.byType(Opacity)).first,
          )
          .opacity;
      Rect button() => t.getRect(close);
      // How far over the field the large title stands.
      double over() =>
          field(t).top -
          find
              .text('Trees')
              .evaluate()
              .map((e) => t.getRect(find.byElementPredicate((o) => o == e)))
              .firstWhere((r) => r.height > 35)
              .top;
      final gap = over();
      await t.tap(find.byType(EditableText));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(field(t).top, inExclusiveRange(80, 140));
      expect(over(), closeTo(gap, .01));
      expect(button().top, closeTo(field(t).top, .01));
      expect(button().height, 44);
      expect(scopes, findsNothing);
      await t.pump(const Duration(milliseconds: 100));
      // Measured on Apple's: .34 of them 50 ms after the first of them shows.
      expect(seen(), closeTo(.5, .2));
      expect(t.getRect(scopes).top, closeTo(field(t).top + 56, .01));
      await t.pumpAndSettle();
      expect(seen(), 1);
      expect(titled(), 0);

      await t.tap(close);
      await t.pump();
      await t.pump(const Duration(milliseconds: 1));
      expect(scopes, findsNothing);
      // The page sets off from under them.
      expect(rowsTop(t), closeTo(158, 1));
      await t.pump(const Duration(milliseconds: 84));
      expect(button().center.dy, closeTo(field(t).center.dy, .01));
      expect(button().height, inExclusiveRange(.89 * 44, 44));
      expect((rowsTop(t) - 158) / 70, closeTo((field(t).top - 68) / 106, .001));
      expect(over(), closeTo(gap, .01));
      expect(titled(), 0);
      await t.pump(const Duration(milliseconds: 100));
      // Measured on Apple's: half of it about 70 ms after its first picture.
      expect(titled(), closeTo(.6, .15));
      await t.pumpAndSettle();
      expect(titled(), 1);
      expect(close, findsNothing);
    },
    variant: _iPhone,
  );

  testWidgets(
    "it is flat under a large title and glass where the page goes under it, as Apple's",
    (t) async {
      bool flat() => t.widget<SearchPill>(find.byType(SearchPill)).flat;
      await show(t, stays: true);
      expect(flat(), isTrue);
      scroll.jumpTo(40);
      await t.pump();
      expect(flat(), isTrue);
      // By the clock, once it stands still.
      scroll.jumpTo(56);
      await t.pump();
      expect(field(t).top, 122);
      expect(flat(), isTrue);
      await t.pump(const Duration(milliseconds: 16));
      expect(flat(), isFalse);
      double glass() =>
          t.widget<GlassShared>(find.byType(GlassShared).first).share?.glass ??
          1;
      await t.pump(const Duration(milliseconds: 64));
      expect(glass(), closeTo(.6, .1));
      await t.pumpAndSettle();
      expect(glass(), 1);
      scroll.jumpTo(0);
      await t.pumpAndSettle();
      expect(flat(), isTrue);
      await show(t, stays: true, large: false);
      expect(field(t).top, 122);
      expect(flat(), isFalse);
    },
    variant: _iPhone,
  );

  testWidgets("a throw to the top brings the field out, as Apple's", (t) async {
    await show(t);
    scroll.jumpTo(300);
    await t.pump();
    await t.fling(find.byType(ListView), const Offset(0, 200), 3000);
    await t.pumpAndSettle();
    expect(rowsTop(t), 228);
    expect(field(t).height, 44);
  }, variant: _iPhone);

  // A search in the bar or at the foot of a page, with scopes.
  Future<void> elsewhere(
    WidgetTester t, {
    required Size size,
    required double top,
    required bool foot,
    bool calm = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    var scope = 0, open = false;
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) {
            final safe = EdgeInsets.only(top: top, bottom: 20);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                padding: safe,
                viewPadding: safe,
                disableAnimations: calm,
              ),
              child: Directionality(
                textDirection: way,
                child: StatefulBuilder(
                  builder: (context, set) {
                    final search = GlassToolbarSearch(
                      focusNode: focus,
                      onOpenChanged: (now) => set(() => open = now),
                      scopes: const [
                        Text('All'),
                        Text('Leaves'),
                        Text('Needles'),
                      ],
                      scope: scope,
                      onScopeChanged: (i) => set(() => scope = i),
                    );
                    return Stack(
                      children: [
                        GlassBarRoom(
                          bar: GlassNavigationBar(
                            title: const Text('Trees'),
                            large: true,
                            controller: scroll,
                            shown: !foot || !open,
                            trailing: [if (!foot) search],
                          ),
                          builder: (context, top) => ListView(
                            controller: scroll,
                            padding: EdgeInsets.only(top: top),
                            children: [
                              for (var i = 0; i < 60; i++)
                                SizedBox(height: 44, child: Text('Row $i')),
                            ],
                          ),
                        ),
                        if (foot)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: GlassToolbar(children: [search]),
                          ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Rect scopes(WidgetTester t) => t.getRect(find.byType(GlassChoice)).inflate(2);

  testWidgets("the scopes of a search in an iPad's bar stand under its title", (
    t,
  ) async {
    await elsewhere(t, size: const Size(834, 1210), top: 32, foot: false);
    expect(rowsTop(t), 138);
    expect(find.byType(GlassChoice), findsNothing);
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    // Measured on Apple's.
    expect(scopes(t), const Rect.fromLTWH(150, 138, 534, 36));
    expect(rowsTop(t), 174);
    await t.tap(find.text('Leaves').first);
    await t.pumpAndSettle();
    expect(t.widget<GlassChoice>(find.byType(GlassChoice)).chosen, 1);
    scroll.jumpTo(200);
    await t.pump();
    expect(scopes(t).top, 86);
    scroll.jumpTo(0);
    focus.unfocus();
    await t.pumpAndSettle();
    expect(find.byType(GlassChoice), findsNothing);
    expect(rowsTop(t), 138);
  }, variant: _iPhone);

  testWidgets(
    "the scopes of a search at the foot take the bar's place at the top",
    (t) async {
      await elsewhere(t, size: const Size(420, 912), top: 68, foot: true);
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      // Measured on Apple's.
      expect(scopes(t), const Rect.fromLTWH(20, 68, 380, 36));
      expect(rowsTop(t), 104);
      await t.tap(find.text('Needles').first);
      await t.pumpAndSettle();
      expect(t.widget<GlassChoice>(find.byType(GlassChoice)).chosen, 2);
      await t.tap(find.bySemanticsLabel('Close'));
      await t.pumpAndSettle();
      expect(find.byType(GlassChoice), findsNothing);
      expect(rowsTop(t), 174);
    },
    variant: _iPhone,
  );

  testWidgets('with less motion the scopes are there at once', (t) async {
    await elsewhere(
      t,
      size: const Size(420, 912),
      top: 68,
      foot: true,
      calm: true,
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.pump();
    expect(rowsTop(t), 104);
    expect(scopes(t).top, 68);
    await t.pumpAndSettle();
  }, variant: _iPhone);

  testWidgets('scopes without a room say so', (t) async {
    await t.pumpWidget(
      GlassApp(
        home: Align(
          alignment: Alignment.bottomCenter,
          child: GlassToolbar(
            children: [
              GlassToolbarSearch(focusNode: focus, scopes: const [Text('All')]),
            ],
          ),
        ),
      ),
    );
    focus.requestFocus();
    await t.pump();
    await t.pump();
    expect(t.takeException(), isA<AssertionError>());
    await t.pumpWidget(const SizedBox());
  }, variant: _iPhone);

  testWidgets('without a room it says so', (t) async {
    await t.pumpWidget(
      const GlassApp(
        home: GlassNavigationBar(
          title: Text('Trees'),
          search: GlassToolbarSearch(),
        ),
      ),
    );
    expect(t.takeException(), isA<FlutterError>());
  }, variant: _iPhone);
}
