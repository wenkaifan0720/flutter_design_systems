// What a screen reader hears of a menu: its rows wherever the button stands, also on a sheet, and the page again as soon as the menu closes.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

List<String> _heard(WidgetTester tester) {
  final all = <String>[];
  void visit(SemanticsNode node) {
    if (node.label.isNotEmpty) all.add(node.label);
    node
        .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)
        .forEach(visit);
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return all;
}

Future<void> _pass(WidgetTester tester, int milliseconds) async {
  for (var i = 0; i < milliseconds; i += 20) {
    await tester.pump(const Duration(milliseconds: 20));
  }
}

Widget _picker(String size, ValueChanged<String> onChanged) => Center(
  child: GlassMenuPicker<String>(
    semanticLabel: 'Size',
    value: size,
    options: const ['Small', 'Large'],
    onChanged: onChanged,
  ),
);

void main() {
  testWidgets('the rows of a menu on a sheet are heard and can be chosen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var open = false, size = 'Small';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, set) => GlassApp(
          home: GlassSheet(
            open: open,
            onOpenChanged: (to) => set(() => open = to),
            content: (_) => SizedBox(
              height: 300,
              child: _picker(size, (to) => set(() => size = to)),
            ),
            child: GestureDetector(
              onTap: () => set(() => open = true),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    // Apple's screen readers hear what closes the sheet, too.
    final leave = [if (defaultTargetPlatform == TargetPlatform.iOS) 'Dismiss'];
    expect(_heard(tester), ['Size, Small', ...leave]);
    tester.semantics.tap(find.semantics.byLabel('Size, Small'));
    await _pass(tester, 1000);
    expect(_heard(tester), containsAll(['Small', 'Large']));
    tester.semantics.tap(find.semantics.byLabel('Large'));
    await _pass(tester, 1600);
    expect(_heard(tester), ['Size, Large', ...leave]);
    semantics.dispose();
  }, variant: TargetPlatformVariant.mobile());

  testWidgets('the page is heard again as soon as a menu closes', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var size = 'Small';
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, set) => GlassApp(
          home: Column(
            children: [
              const Text('Page'),
              Expanded(child: _picker(size, (to) => set(() => size = to))),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester.semantics.tap(find.semantics.byLabel('Size, Small'));
    await _pass(tester, 1000);
    expect(_heard(tester), isNot(contains('Page')));
    tester.semantics.tap(find.semantics.byLabel('Large'));
    // The row chosen stays marked for a moment, then the menu goes.
    var quiet = 0;
    for (; quiet < 1000 && !_heard(tester).contains('Page'); quiet += 20) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    expect(quiet, lessThan(400));
    expect(_heard(tester), isNot(contains('Small')));
    semantics.dispose();
  }, variant: TargetPlatformVariant.mobile());
}
