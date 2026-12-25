// While a menu or a popover is open, a screen reader reaches only its
// surface: the page behind it, its anchor too, is hidden as behind a modal
// route, in the order a reader moves in and in the one it explores by touch.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:ui_core/ui_core.dart';

Widget _button(String label, [VoidCallback? onPressed]) => RawButton(
  onPressed: onPressed ?? () {},
  semanticLabel: label,
  excludeSemantics: true,
  builder: (_, _, _) => SizedBox(width: 80, height: 40, child: Text(label)),
);

Widget _page(Widget popover) => MaterialApp(
  home: Column(
    mainAxisSize: MainAxisSize.min,
    children: [_button('Before'), popover, _button('After')],
  ),
);

Widget _popover(
  MenuController controller, {
  bool? blockSemantics,
  bool arrowKeyNavigation = false,
  bool focusOnOpen = true,
  RawPopoverTrigger trigger = RawPopoverTrigger.press,
  String anchor = 'Open',
  String label = 'Surface',
  Widget? inside,
}) => RawPopover(
  controller: controller,
  semanticLabel: label,
  blockSemantics: blockSemantics,
  arrowKeyNavigation: arrowKeyNavigation,
  focusOnOpen: focusOnOpen,
  trigger: trigger,
  anchorBuilder: (_, a) => _button(anchor, a.toggle),
  overlayBuilder: (_, _) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [inside ?? _button('Inside')],
  ),
);

// The labels a reader reaches from the root, in [order].
List<String> _reached(DebugSemanticsDumpOrder order) {
  final root = RendererBinding
      .instance
      .renderViews
      .first
      .owner!
      .semanticsOwner!
      .rootSemanticsNode!;
  final labels = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) labels.add(node.label);
    node.debugListChildrenInOrder(order).forEach(visit);
  }

  visit(root);
  return labels;
}

void _expectReached(List<String> labels, {required String reason}) {
  for (final order in [
    DebugSemanticsDumpOrder.traversalOrder,
    DebugSemanticsDumpOrder.inverseHitTest,
  ]) {
    expect(_reached(order).toSet(), labels.toSet(), reason: '$reason, $order');
  }
}

void main() {
  testWidgets('a menu hides the page, its anchor too, while it is open', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final menu = MenuController();
    await tester.pumpWidget(_page(_popover(menu, arrowKeyNavigation: true)));
    _expectReached(['Before', 'Open', 'After'], reason: 'shut');
    menu.open();
    await tester.pump();
    _expectReached(['Surface', 'Inside'], reason: 'its first frame');
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'Inside'], reason: 'open');
    menu.close();
    await tester.pump();
    _expectReached([
      'Before',
      'Open',
      'After',
      'Surface',
      'Inside',
    ], reason: 'the page is back as it starts to close');
    await tester.pumpAndSettle();
    _expectReached(['Before', 'Open', 'After'], reason: 'closed');
    semantics.dispose();
  });

  testWidgets('a popover that takes the focus hides the page', (tester) async {
    final semantics = tester.ensureSemantics();
    final popover = MenuController();
    await tester.pumpWidget(_page(_popover(popover)));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'Inside'], reason: 'open');
    semantics.dispose();
  });

  testWidgets('blockSemantics: false leaves the page in reach', (tester) async {
    final semantics = tester.ensureSemantics();
    final menu = MenuController();
    await tester.pumpWidget(
      _page(_popover(menu, arrowKeyNavigation: true, blockSemantics: false)),
    );
    menu.open();
    await tester.pumpAndSettle();
    _expectReached([
      'Before',
      'Open',
      'After',
      'Surface',
      'Inside',
    ], reason: 'open');
    semantics.dispose();
  });

  testWidgets('blockSemantics may change while it is open', (tester) async {
    final semantics = tester.ensureSemantics();
    final menu = MenuController();
    Widget page({required bool blocks}) =>
        _page(_popover(menu, blockSemantics: blocks));
    await tester.pumpWidget(page(blocks: false));
    menu.open();
    await tester.pumpAndSettle();
    const all = ['Before', 'Open', 'After', 'Surface', 'Inside'];
    _expectReached(all, reason: 'open');
    await tester.pumpWidget(page(blocks: true));
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'Inside'], reason: 'the page is hidden');
    await tester.pumpWidget(page(blocks: false));
    await tester.pumpAndSettle();
    _expectReached(all, reason: 'the page is back');
    semantics.dispose();
  });

  testWidgets('a hover card, and a surface that leaves the focus where it '
      'is, leave the page in reach', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final (trigger, focusOnOpen) in [
      (RawPopoverTrigger.hover, false),
      (RawPopoverTrigger.press, false),
    ]) {
      final popover = MenuController();
      await tester.pumpWidget(
        _page(_popover(popover, trigger: trigger, focusOnOpen: focusOnOpen)),
      );
      popover.open();
      await tester.pumpAndSettle();
      _expectReached([
        'Before',
        'Open',
        'After',
        'Surface',
        'Inside',
      ], reason: '$trigger, focusOnOpen $focusOnOpen');
      popover.close();
      await tester.pumpAndSettle();
    }
    semantics.dispose();
  });

  testWidgets('a submenu leaves its menu in reach; the page stays hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final menu = MenuController();
    final submenu = MenuController();
    await tester.pumpWidget(
      _page(
        _popover(
          menu,
          arrowKeyNavigation: true,
          inside: _popover(
            submenu,
            arrowKeyNavigation: true,
            anchor: 'More',
            label: 'Submenu',
            inside: _button('Deep'),
          ),
        ),
      ),
    );
    menu.open();
    await tester.pumpAndSettle();
    submenu.open();
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'More', 'Submenu', 'Deep'], reason: 'both open');
    submenu.close();
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'More'], reason: 'the submenu closed');
    semantics.dispose();
  });

  testWidgets('a menu opened again as one opened after it closes hides the '
      'page', (tester) async {
    final semantics = tester.ensureSemantics();
    final first = MenuController();
    final second = MenuController();
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _button('Before'),
            _popover(first, arrowKeyNavigation: true),
            _popover(
              second,
              arrowKeyNavigation: true,
              anchor: 'Edit',
              label: 'Second',
              inside: _button('Paste'),
            ),
          ],
        ),
      ),
    );
    first.open();
    await tester.pumpAndSettle();
    // As a menu bar's Right and Left: the first closes as the second opens,
    // then opens again as the second closes, before either close ends.
    first.close();
    second.open();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));
    first.open();
    second.close();
    await tester.pump();
    _expectReached([
      'Surface',
      'Inside',
    ], reason: 'the first open again over the second, closing');
    await tester.pumpAndSettle();
    _expectReached(['Surface', 'Inside'], reason: 'the second closed');
    semantics.dispose();
  });

  testWidgets('a context menu hides the page while it is open', (tester) async {
    final semantics = tester.ensureSemantics();
    final menu = MenuController();
    await tester.pumpWidget(
      _page(
        RawContextMenu(
          controller: menu,
          semanticLabel: 'Actions',
          regionLabel: 'Region',
          menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
          itemBuilder: (_, entry, _, _) =>
              SizedBox(width: 120, height: 40, child: Text(entry.label)),
          surfaceBuilder: (_, _, items) =>
              Column(mainAxisSize: MainAxisSize.min, children: items),
          child: const SizedBox(width: 200, height: 100),
        ),
      ),
    );
    menu.open(position: const Offset(10, 10));
    await tester.pumpAndSettle();
    final reached = _reached(DebugSemanticsDumpOrder.traversalOrder);
    expect(reached, containsAll(['Actions', 'Copy']));
    expect(reached, isNot(contains('Before')));
    expect(reached, isNot(contains('Region')));
    expect(
      _reached(DebugSemanticsDumpOrder.inverseHitTest),
      containsAll(['Actions', 'Copy']),
    );
    menu.close();
    await tester.pumpAndSettle();
    expect(
      _reached(DebugSemanticsDumpOrder.traversalOrder),
      containsAll(['Before', 'Region', 'After']),
    );
    semantics.dispose();
  });
}
