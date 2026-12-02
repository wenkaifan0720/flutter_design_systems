import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoScrollbar;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, MaterialScrollBehavior, Scrollbar;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A scroll area under each kind of app, on each desktop: the app's
// ScrollBehavior adds a scrollbar of its own on desktop (Material's
// Scrollbar, Cupertino's CupertinoScrollbar, the bare RawScrollbar under a
// WidgetsApp), and the area paints the look's. One scroll view shows one
// scrollbar: the area's own. A scroll view nested inside the area, on its own
// controller, keeps the app's.

const _thumbKey = ValueKey('thumb');
const _nestedKey = ValueKey('nested');

enum _Host { material, cupertino, widgets }

Widget _page(ScrollController area, ScrollController nested) => Align(
  alignment: Alignment.topLeft,
  child: SizedBox(
    width: 300,
    height: 400,
    child: RawScrollArea(
      controller: area,
      visibility: RawScrollbarVisibility.always,
      semanticLabel: 'Terms',
      thumbBuilder: (context, thumb) =>
          const ColoredBox(key: _thumbKey, color: Color(0xFF808080)),
      child: ListView(
        controller: area,
        children: [
          SizedBox(
            key: _nestedKey,
            height: 120,
            child: ListView.builder(
              controller: nested,
              itemCount: 20,
              itemExtent: 30,
              itemBuilder: (context, i) => Text('nested $i'),
            ),
          ),
          for (var i = 0; i < 40; i++)
            SizedBox(height: 50, child: Text('line $i')),
        ],
      ),
    ),
  ),
);

Widget _host(_Host host, Widget page) => switch (host) {
  _Host.material => MaterialApp(home: page),
  _Host.cupertino => CupertinoApp(home: page),
  _Host.widgets => WidgetsApp(
    color: const Color(0xFF000000),
    builder: (context, _) => page,
  ),
};

// Every scrollbar the app's behaviour can add is a RawScrollbar (Material's
// Scrollbar and CupertinoScrollbar build one): the ones on [c].
Iterable<RawScrollbar> _barsOn(WidgetTester tester, ScrollController c) =>
    tester
        .widgetList<RawScrollbar>(find.bySubtype<RawScrollbar>())
        .where((bar) => bar.controller == c);

void main() {
  for (final host in _Host.values) {
    testWidgets('under a ${host.name} app on desktop, the area\'s scroll view '
        'shows the area\'s scrollbar alone; a scroll view nested in it keeps '
        'the app\'s', (tester) async {
      final area = ScrollController();
      final nested = ScrollController();
      addTearDown(area.dispose);
      addTearDown(nested.dispose);
      await tester.pumpWidget(_host(host, _page(area, nested)));
      await tester.pump();

      expect(
        _barsOn(tester, area),
        isEmpty,
        reason: 'the app adds no scrollbar of its own to the area\'s view',
      );
      expect(
        find.byWidgetPredicate((w) => w is Scrollbar && w.controller == area),
        findsNothing,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is CupertinoScrollbar && w.controller == area,
        ),
        findsNothing,
      );
      final thumb = tester.getRect(find.byKey(_thumbKey));
      expect(thumb.right, 300, reason: 'the area paints its own thumb');
      expect(thumb.height, greaterThan(0));

      final hostBar = switch (host) {
        _Host.material => (
          Widget w,
        ) => w is Scrollbar && w.controller == nested,
        _Host.cupertino => (
          Widget w,
        ) => w is CupertinoScrollbar && w.controller == nested,
        _Host.widgets =>
          (Widget w) =>
              w.runtimeType == RawScrollbar &&
              (w as RawScrollbar).controller == nested,
      };
      expect(
        find.byWidgetPredicate(hostBar),
        findsOneWidget,
        reason:
            'a nested scroll view on its own controller keeps the app\'s '
            'bar',
      );
    }, variant: TargetPlatformVariant.desktop());
  }

  testWidgets('the area keeps the rest of the app\'s behaviour: its drag '
      'devices, physics and overscroll', (tester) async {
    final area = ScrollController();
    final nested = ScrollController();
    addTearDown(area.dispose);
    addTearDown(nested.dispose);
    const devices = {PointerDeviceKind.mouse, PointerDeviceKind.touch};
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: devices,
          physics: const ClampingScrollPhysics(),
        ),
        home: _page(area, nested),
      ),
    );
    await tester.pump();
    final inside = tester.element(find.text('line 0'));
    final behavior = ScrollConfiguration.of(inside);
    expect(behavior.dragDevices, devices);
    expect(behavior.getScrollPhysics(inside), isA<ClampingScrollPhysics>());
    expect(_barsOn(tester, area), isEmpty);

    // A mouse drags the list, as the app's drag devices say (Material's
    // desktop default leaves the mouse out).
    await tester.drag(
      find.text('line 3'),
      const Offset(0, -200),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(area.offset, greaterThan(0));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('on Android the area keeps Material\'s stretch overscroll', (
    tester,
  ) async {
    final area = ScrollController();
    final nested = ScrollController();
    addTearDown(area.dispose);
    addTearDown(nested.dispose);
    await tester.pumpWidget(MaterialApp(home: _page(area, nested)));
    await tester.pump();
    expect(
      find.ancestor(
        of: find.text('line 0'),
        matching: find.byType(StretchingOverscrollIndicator),
      ),
      findsWidgets,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the keys still scroll the area under a Material app on '
      'desktop', (tester) async {
    final area = ScrollController();
    final nested = ScrollController();
    addTearDown(area.dispose);
    addTearDown(nested.dispose);
    await tester.pumpWidget(MaterialApp(home: _page(area, nested)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(area.offset, area.position.maxScrollExtent);
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
