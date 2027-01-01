import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Scaffold;

// A page of a GlassApp brings the field one types in over an on-screen keyboard, and its last row too, without the app leaving any room for
// it. An app that leaves that room itself, in whatever way, doesn't get it twice.
void main() {
  const size = Size(402, 874), keyboard = 328.0, line = 546.0, rows = 20;
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  Future<void> keys(WidgetTester t, double high) async {
    final from = t.view.viewInsets.bottom;
    for (final share in [.5, .8, 1.0]) {
      final now = from + (high - from) * share;
      t.view
        ..viewInsets = FakeViewPadding(bottom: now)
        ..padding = FakeViewPadding(top: 62, bottom: math.max(0, 34 - now));
      await t.pump(const Duration(milliseconds: 16));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pumpAndSettle();
  }

  late ScrollController scroll;
  Future<void> open(WidgetTester t, Widget app) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34)
      ..padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(t.view.reset);
    await t.pumpWidget(app);
    await t.pumpAndSettle();
  }

  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  // Rows of 40, a field in each of [fields].
  List<Widget> form(Set<int> fields, {int count = rows, int most = 1}) => [
    for (var i = 0; i < count; i++)
      if (fields.contains(i))
        GlassTextField(
          key: Key('field $i'),
          semanticLabel: '$i',
          minLines: 1,
          maxLines: most,
        )
      else
        SizedBox(key: Key('row $i'), height: 40),
  ];

  const bar = GlassNavigationBar(title: Text('Form'));
  Widget page(Widget Function(BuildContext context, double top) list) =>
      GlassApp(
        home: GlassBarRoom(bar: bar, builder: list),
      );
  Widget asDocumented(List<Widget> children) => page(
    (context, top) => ListView(
      controller: scroll,
      padding: EdgeInsets.only(top: top),
      children: children,
    ),
  );

  double foot(WidgetTester t, String key) =>
      t.getRect(find.byKey(Key(key))).bottom;
  double end() => scroll.position.pixels;

  // Pulled up by a finger as far as it goes.
  Future<void> toEnd(WidgetTester t) async {
    for (var i = 0; i < 4; i++) {
      await t.dragFrom(const Offset(200, 400), const Offset(0, -260));
      await t.pumpAndSettle();
    }
  }

  testWidgets('a field at the foot of a page comes over the keyboard', (
    t,
  ) async {
    await open(t, asDocumented(form({16})));
    expect(foot(t, 'field 16'), inExclusiveRange(line, size.height));
    await t.tap(find.byKey(const Key('field 16')));
    await keys(t, keyboard);
    expect(foot(t, 'field 16'), inInclusiveRange(line - 20, line));
    expect(scroll.offset, greaterThan(0));
  }, variant: phones);

  testWidgets('also the last one of a page that is no longer than the screen', (
    t,
  ) async {
    await open(t, asDocumented(form({15}, count: 16)));
    await t.tap(find.byKey(const Key('field 15')));
    await keys(t, keyboard);
    expect(foot(t, 'field 15'), inInclusiveRange(line - 20, line));
    await t.dragFrom(const Offset(200, 300), const Offset(0, 300));
    await t.pumpAndSettle();
    expect(scroll.offset, 0, reason: 'a finger takes it back');
    await toEnd(t);
    expect(foot(t, 'field 15'), moreOrLessEquals(line, epsilon: .6));
  }, variant: phones);

  testWidgets('a field that is over it already stays where it is', (t) async {
    await open(t, asDocumented(form({3})));
    final was = foot(t, 'field 3');
    await t.tap(find.byKey(const Key('field 3')));
    await keys(t, keyboard);
    expect(foot(t, 'field 3'), was);
  }, variant: phones);

  testWidgets(
    'the next field comes over it too, and a growing one goes on over it',
    (t) async {
      await open(t, asDocumented(form({10, 14}, most: 5)));
      await t.tap(find.byKey(const Key('field 10')));
      await keys(t, keyboard);
      t
          .state<EditableTextState>(
            find.descendant(
              of: find.byKey(const Key('field 14')),
              matching: find.byType(EditableText),
              skipOffstage: false,
            ),
          )
          .widget
          .focusNode
          .requestFocus();
      await t.pumpAndSettle();
      expect(foot(t, 'field 14'), inInclusiveRange(line - 20, line));
      await t.enterText(find.byKey(const Key('field 14')), 'one\ntwo\nthree');
      await t.pumpAndSettle();
      expect(foot(t, 'field 14'), inInclusiveRange(line - 24, line));
    },
    variant: phones,
  );

  testWidgets(
    'its last row is scrolled over the keyboard, and back as that goes',
    (t) async {
      await open(t, asDocumented(form({2})));
      await t.tap(find.byKey(const Key('field 2')));
      await keys(t, keyboard);
      await toEnd(t);
      expect(foot(t, 'row 19'), moreOrLessEquals(line, epsilon: .6));
      t
          .state<EditableTextState>(
            find.byType(EditableText, skipOffstage: false),
          )
          .widget
          .focusNode
          .unfocus();
      await keys(t, 0);
      expect(
        scroll.offset,
        moreOrLessEquals(scroll.position.maxScrollExtent, epsilon: .6),
      );
      expect(foot(t, 'row 19'), moreOrLessEquals(size.height, epsilon: .6));
    },
    variant: phones,
  );

  testWidgets('a page in a SingleChildScrollView does the same', (t) async {
    await open(
      t,
      page(
        (context, top) => SingleChildScrollView(
          controller: scroll,
          padding: EdgeInsets.only(top: top),
          child: Column(children: form({17})),
        ),
      ),
    );
    await t.ensureVisible(find.byKey(const Key('field 17')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('field 17')));
    await keys(t, keyboard);
    expect(foot(t, 'field 17'), inInclusiveRange(line - 20, line));
    await toEnd(t);
    expect(foot(t, 'row 19'), moreOrLessEquals(line, epsilon: .6));
  }, variant: phones);

  // The ways apps leave the room by themselves, each with what is then between the last row and the keyboard.
  Widget outside(Widget child) => Builder(
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    ),
  );
  final byHand = <String, (double, Widget Function(List<Widget>))>{
    'a padding round the page': (
      0,
      (children) => GlassApp(
        home: outside(
          GlassBarRoom(
            bar: bar,
            builder: (context, top) => ListView(
              controller: scroll,
              padding: EdgeInsets.only(top: top),
              children: children,
            ),
          ),
        ),
      ),
    ),
    'a padding round the list': (
      0,
      (children) => page(
        (context, top) => outside(
          ListView(
            controller: scroll,
            padding: EdgeInsets.only(top: top),
            children: children,
          ),
        ),
      ),
    ),
    "the list's own padding, as in the skill's form": (
      24,
      (children) => GlassApp(
        home: Builder(
          builder: (context) {
            final keyboard = MediaQuery.viewInsetsOf(context).bottom,
                safe = MediaQuery.paddingOf(context);
            return GlassBarRoom(
              bar: bar,
              builder: (context, top) => GlassList(
                controller: scroll,
                padding: EdgeInsets.only(
                  top: top,
                  bottom: math.max(safe.bottom, keyboard) + 24,
                ),
                children: children,
              ),
            );
          },
        ),
      ),
    ),
    'a last sliver': (
      20,
      (children) => page(
        (context, top) => CustomScrollView(
          controller: scroll,
          slivers: [
            SliverPadding(padding: EdgeInsets.only(top: top)),
            SliverList.list(children: children),
            SliverPadding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
              ),
            ),
          ],
        ),
      ),
    ),
    "Material's Scaffold": (
      0,
      (children) => MaterialApp(
        builder: (context, child) => GlassHost(child: child!),
        home: Scaffold(
          body: ListView(controller: scroll, children: children),
        ),
      ),
    ),
  };
  for (final MapEntry(key: way, value: (room, app)) in byHand.entries) {
    testWidgets('an app that leaves the room by $way has it once', (t) async {
      await open(t, app(form({2, 17})));
      await t.tap(find.byKey(const Key('field 2')));
      await keys(t, keyboard);
      await toEnd(t);
      expect(foot(t, 'row 19'), moreOrLessEquals(line - room, epsilon: .6));
      await t.tap(find.byKey(const Key('field 17')));
      await t.pumpAndSettle();
      expect(foot(t, 'field 17'), lessThanOrEqualTo(line));
      expect(end(), lessThanOrEqualTo(scroll.position.maxScrollExtent + .6));
    }, variant: phones);
  }

  testWidgets('of the air under a last row as much stays as under a field', (
    t,
  ) async {
    await open(
      t,
      page(
        (context, top) => GlassList(
          controller: scroll,
          padding: EdgeInsets.only(
            top: top,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: form({2}),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('field 2')));
    await keys(t, keyboard);
    await toEnd(t);
    expect(foot(t, 'row 19'), moreOrLessEquals(line - 20, epsilon: .6));
  }, variant: phones);

  testWidgets('a keyboard that only the MediaQuery tells of is one', (t) async {
    final high = ValueNotifier(0.0);
    addTearDown(high.dispose);
    await open(
      t,
      ValueListenableBuilder(
        valueListenable: high,
        builder: (context, high, app) => MediaQuery(
          data: MediaQueryData.fromView(View.of(context))
              .copyWith(viewInsets: EdgeInsets.only(bottom: high)),
          child: app!,
        ),
        child: GlassApp(
          home: GlassBarRoom(
            bar: bar,
            builder: (context, top) => ListView(
              padding: EdgeInsets.only(top: top),
              children: form({16}),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('field 16')));
    high.value = keyboard;
    await t.pumpAndSettle();
    expect(foot(t, 'field 16'), inInclusiveRange(line - 20, line));
  }, variant: phones);

  testWidgets('in a sheet the page under it stays', (t) async {
    await open(
      t,
      GlassApp(
        home: GlassSheet(
          open: true,
          onOpenChanged: (_) {},
          content: (_) =>
              GlassList(shrinkWrap: true, children: form({3}, count: 5)),
          child: ListView(controller: scroll, children: form({})),
        ),
      ),
    );
    await t.tap(find.byKey(const Key('field 3')));
    await keys(t, keyboard);
    expect(scroll.offset, 0);
    expect(foot(t, 'field 3'), lessThanOrEqualTo(line));
  }, variant: phones);

  // A sheet as high as what is on it goes up for a keyboard, and only then there is less room than its rows need.
  for (final (how, comes) in [
    ('bit by bit', (WidgetTester t) => keys(t, keyboard)),
    // As a browser tells of it.
    (
      'at once',
      (WidgetTester t) async {
        t.view
          ..viewInsets = const FakeViewPadding(bottom: keyboard)
          ..padding = const FakeViewPadding(top: 62);
        await t.pumpAndSettle();
      },
    ),
  ]) {
    for (final most in [1, 3]) {
      testWidgets(
        'the last field of a sheet, ${most == 1 ? 'a line' : 'some lines'}, is over a keyboard that comes $how',
        (t) async {
          await open(
            t,
            GlassApp(
              home: GlassSheet(
                open: true,
                onOpenChanged: (_) {},
                content: (_) => GlassList(
                  shrinkWrap: true,
                  children: form({13}, count: 14, most: most),
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
          final field = find.byKey(const Key('field 13'));
          await t.tap(field);
          await comes(t);
          final there = t.getRect(field);
          // As far over it as on a page.
          expect(there.bottom, inInclusiveRange(line - 20, line));
          expect(t.testTextInput.isVisible, isTrue);
          await t.enterText(field, 'Word');
          await t.pumpAndSettle();
          expect(t.getRect(field).bottom, moreOrLessEquals(there.bottom));
        },
        variant: phones,
      );
    }
  }

  for (final by in ['a finger', 'a wheel', 'a trackpad']) {
    testWidgets('$by scrolls a sheet while the keyboard still raises it', (
      t,
    ) async {
      await open(
        t,
        GlassApp(
          home: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            content: (_) => GlassList(
              controller: scroll,
              shrinkWrap: true,
              children: form({13}, count: 14),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('field 13')));
      t.view
        ..viewInsets = const FakeViewPadding(bottom: keyboard)
        ..padding = const FakeViewPadding(top: 62);
      for (var i = 0; i < 24; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      final was = scroll.offset;
      expect(was, greaterThan(0));
      const at = Offset(200, 300);
      switch (by) {
        case 'a wheel':
          final wheel = TestPointer(7, PointerDeviceKind.mouse)..hover(at);
          await t.sendEventToBinding(wheel.scroll(Offset(0, -was - 30)));
        case 'a trackpad':
          final pad = TestPointer(8, PointerDeviceKind.trackpad);
          await t.sendEventToBinding(pad.panZoomStart(at));
          await t.sendEventToBinding(
            pad.panZoomUpdate(at, pan: const Offset(0, 30)),
          );
          await t.pump(const Duration(milliseconds: 16));
          await t.sendEventToBinding(
            pad.panZoomUpdate(at, pan: Offset(0, was + 60)),
          );
          await t.sendEventToBinding(pad.panZoomEnd());
        default:
          final finger = await t.startGesture(at);
          await finger.moveBy(const Offset(0, 30));
          await t.pump(const Duration(milliseconds: 16));
          await finger.moveBy(Offset(0, was + 30));
          await finger.up();
      }
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scroll.offset, lessThanOrEqualTo(0));
      await t.pumpAndSettle();
    }, variant: phones);
  }

  // As a phone in its frame on a page of documentation, with a keyboard of its own.
  for (final (sheet, host) in [(false, true), (true, true), (false, false)]) {
    testWidgets('a screen drawn in a page leaves that page where it is'
        '${sheet ? ', with a sheet' : ''}${host ? '' : ', without a host'}', (
      t,
    ) async {
      final high = ValueNotifier(0.0);
      addTearDown(high.dispose);
      await open(
        t,
        GlassApp(
          home: ListView(
            controller: scroll,
            children: [
              const SizedBox(height: 300),
              SizedBox(
                height: 600,
                child: ListenableBuilder(
                  listenable: high,
                  builder: (context, child) => MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: host ? const Size(402, 600) : null,
                      viewInsets: EdgeInsets.only(bottom: high.value),
                    ),
                    child: child!,
                  ),
                  child: !host
                      ? Column(children: form({9}, count: 10))
                      : GlassHost(
                          child: sheet
                              ? GlassSheet(
                                  open: true,
                                  onOpenChanged: (_) {},
                                  content: (_) => GlassList(
                                    shrinkWrap: true,
                                    children: form({5}, count: 6),
                                  ),
                                  child: const SizedBox.expand(),
                                )
                              : Column(children: form({9}, count: 10)),
                        ),
                ),
              ),
              const SizedBox(height: 900),
            ],
          ),
        ),
      );
      scroll.jumpTo(40);
      await t.pumpAndSettle();
      await t.tap(find.byKey(Key('field ${sheet ? 5 : 9}')));
      await t.pumpAndSettle();
      final was = scroll.offset;
      for (final now in [150.0, 300.0]) {
        high.value = now;
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.pumpAndSettle();
      expect(scroll.offset, was);
    }, variant: phones);
  }
}
