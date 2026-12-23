// RawAdaptiveShell.extendBody: the body under the navigation (a bar, a
// header, a rail), its padding the navigation's extent or the safe inset.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const List<RawNavigationDestination> _destinations = [
  RawNavigationDestination(label: 'Books', icon: Icon(IconData(0xe318))),
  RawNavigationDestination(label: 'Shelves', icon: Icon(IconData(0xe158))),
  RawNavigationDestination(label: 'Settings', icon: Icon(IconData(0xe57f))),
];

Widget _navigation(BuildContext context, RawNavigationDetails details) =>
    switch (details.mode) {
      RawNavigationMode.bar => SizedBox(
        key: const ValueKey('nav'),
        height: 64,
        child: Row(
          children: [for (final d in details.destinations) Expanded(child: d)],
        ),
      ),
      RawNavigationMode.top => SizedBox(
        key: const ValueKey('nav'),
        height: 56,
        child: Row(
          children: [for (final d in details.destinations) Expanded(child: d)],
        ),
      ),
      RawNavigationMode.rail || RawNavigationMode.sidebar => SizedBox(
        key: const ValueKey('nav'),
        width: 80,
        child: Column(children: details.destinations),
      ),
    };

EdgeInsets? _padding;

// The safe insets the window gives: a notch's side, a home indicator.
const EdgeInsets _safe = EdgeInsets.fromLTRB(44, 20, 44, 34);

Widget _shell({
  required RawNavigationMode mode,
  bool extendBody = true,
  bool showNavigation = true,
  ValueChanged<int>? onSelected,
}) => Builder(
  builder: (context) => MediaQuery(
    data: MediaQuery.of(context).copyWith(padding: _safe),
    child: RawAdaptiveShell(
      mode: mode,
      extendBody: extendBody,
      showNavigation: showNavigation,
      destinations: _destinations,
      selectedIndex: 0,
      onDestinationSelected: onSelected ?? (_) {},
      destinationBuilder: (context, destination, details) =>
          SizedBox(height: 48, child: Center(child: Text(destination.label))),
      navigationBuilder: _navigation,
      body: Builder(
        key: const ValueKey('body'),
        builder: (context) {
          _padding = MediaQuery.paddingOf(context);
          return ListView(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(
                  key: ValueKey('item $i'),
                  height: 50,
                  child: Text('Item $i'),
                ),
            ],
          );
        },
      ),
    ),
  ),
);

Future<void> _size(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

void main() {
  testWidgets('the body runs under the bar, its bottom padding the bar\'s '
      'height; a list scrolls its last row clear of the bar', (tester) async {
    await _size(tester);
    var chosen = -1;
    await tester.pumpWidget(
      harness(
        _shell(mode: RawNavigationMode.bar, onSelected: (i) => chosen = i),
      ),
    );
    expect(_rect(tester, 'body'), const Rect.fromLTWH(0, 0, 800, 700));
    expect(_rect(tester, 'nav'), const Rect.fromLTWH(0, 636, 800, 64));
    expect(_padding, const EdgeInsets.fromLTRB(44, 20, 44, 64));
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.pumpAndSettle();
    expect(_rect(tester, 'item 29').bottom, 636);
    // The bar is over the body: a tap on it is the bar's.
    await tester.tap(find.text('Shelves'));
    expect(chosen, 1);
  });

  testWidgets('as the bar leaves, the padding falls to the safe inset at '
      'once, and is the bar\'s height again when it is back', (tester) async {
    await _size(tester);
    await tester.pumpWidget(harness(_shell(mode: RawNavigationMode.bar)));
    await tester.pumpWidget(
      harness(_shell(mode: RawNavigationMode.bar, showNavigation: false)),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(_rect(tester, 'nav').top, inExclusiveRange(636, 700));
    expect(_padding!.bottom, 34);
    await tester.pumpAndSettle();
    expect(_padding!.bottom, 34);
    expect(_rect(tester, 'body'), const Rect.fromLTWH(0, 0, 800, 700));
    await tester.pumpWidget(harness(_shell(mode: RawNavigationMode.bar)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_rect(tester, 'nav').top, inExclusiveRange(636, 700));
    expect(_padding!.bottom, 34);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'nav').top, 636);
    expect(_padding!.bottom, 64);
  });

  testWidgets('a header: the body runs under it, its top padding the '
      'header\'s height', (tester) async {
    await _size(tester);
    await tester.pumpWidget(harness(_shell(mode: RawNavigationMode.top)));
    expect(_rect(tester, 'body'), const Rect.fromLTWH(0, 0, 800, 700));
    expect(_rect(tester, 'nav'), const Rect.fromLTWH(0, 0, 800, 56));
    expect(_padding, const EdgeInsets.fromLTRB(44, 56, 44, 34));
    expect(_rect(tester, 'item 0').top, 56);
  });

  testWidgets('a rail: the body runs under it on the reading start; the '
      'other side keeps its safe inset', (tester) async {
    await _size(tester);
    await tester.pumpWidget(harness(_shell(mode: RawNavigationMode.rail)));
    expect(_rect(tester, 'body'), const Rect.fromLTWH(0, 0, 800, 700));
    expect(_rect(tester, 'nav'), const Rect.fromLTWH(0, 0, 80, 700));
    expect(_padding, const EdgeInsets.fromLTRB(80, 20, 44, 34));
    await tester.pumpWidget(
      harness(
        _shell(mode: RawNavigationMode.rail),
        textDirection: TextDirection.rtl,
      ),
    );
    expect(_rect(tester, 'nav'), const Rect.fromLTWH(720, 0, 80, 700));
    expect(_padding, const EdgeInsets.fromLTRB(44, 20, 80, 34));
  });

  testWidgets('a screen reader meets the navigation and the body in the '
      'order it does beside each other', (tester) async {
    await _size(tester);
    final semantics = tester.ensureSemantics();
    List<String> order(RawNavigationMode mode, bool extendBody) {
      final labels = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal())
          // A tab's words are merged into its node.
          node.getSemanticsData().label,
      ];
      final tab = labels.indexWhere((l) => l.startsWith('Books'));
      final item = labels.indexWhere((l) => l == 'Item 1');
      expect(tab, isNonNegative, reason: '$mode $extendBody');
      expect(item, isNonNegative, reason: '$mode $extendBody');
      return tab < item ? ['nav', 'body'] : ['body', 'nav'];
    }

    for (final mode in RawNavigationMode.values) {
      await tester.pumpWidget(harness(_shell(mode: mode, extendBody: false)));
      final beside = order(mode, false);
      await tester.pumpWidget(harness(_shell(mode: mode)));
      expect(order(mode, true), beside, reason: '$mode');
    }
    semantics.dispose();
  });

  testWidgets('turning extendBody on and off keeps the body\'s state', (
    tester,
  ) async {
    await _size(tester);
    await tester.pumpWidget(
      harness(_shell(mode: RawNavigationMode.bar, extendBody: false)),
    );
    expect(_rect(tester, 'body'), const Rect.fromLTWH(0, 0, 800, 636));
    expect(_padding!.bottom, 0);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    final before = tester.state<ScrollableState>(find.byType(Scrollable));
    final offset = before.position.pixels;
    await tester.pumpWidget(harness(_shell(mode: RawNavigationMode.bar)));
    final after = tester.state<ScrollableState>(find.byType(Scrollable));
    expect(identical(after, before), isTrue);
    expect(after.position.pixels, offset);
  });

  test('diagnostics name extendBody', () {
    final shell = RawAdaptiveShell(
      extendBody: true,
      destinations: _destinations,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      destinationBuilder: (context, destination, details) =>
          Text(destination.label),
      navigationBuilder: _navigation,
      body: const SizedBox(),
    );
    final props = DiagnosticPropertiesBuilder();
    shell.debugFillProperties(props);
    expect(
      props.properties
          .firstWhere((p) => p.name == 'extendBody')
          .toDescription(),
      'body under the navigation',
    );
  });
}
