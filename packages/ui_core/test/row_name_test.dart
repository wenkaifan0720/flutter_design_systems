// A screen reader hears a moving row's name once, with the actions that move
// it, whatever the row is made of.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _rows = ['Park', 'Market'];

Widget _list(
  Widget Function(
    BuildContext context,
    String item,
    RawReorderItemDetails reorder,
  )
  itemBuilder,
) => harness(
  SizedBox(
    width: 300,
    height: 300,
    child: RawReorderableList<String>(
      items: _rows,
      labelOf: (item) => item,
      onReorder: (from, to) {},
      itemBuilder: itemBuilder,
    ),
  ),
);

// The labels of the nodes that offer a custom action.
List<String> _names(WidgetTester tester) {
  final names = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent &&
        (data.customSemanticsActionIds?.isNotEmpty ?? false)) {
      names.add(data.label);
    }
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return names;
}

Widget _button(String text) => RawButton(
  onPressed: () {},
  builder: (context, _, _) => SizedBox(height: 40, child: Text(text)),
);

void main() {
  testWidgets('a row with its text says it once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _list((context, item, reorder) => reorder.handle(Text(item))),
    );
    expect(_names(tester), _rows);
    semantics.dispose();
  });

  testWidgets('a row that is a button has the name beside it', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _list((context, item, reorder) => _button('Open $item')),
    );
    expect(_names(tester), _rows);
    semantics.dispose();
  });

  testWidgets("a handle's own label comes after the name", (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _list(
        (context, item, reorder) => Row(
          children: [
            Expanded(child: _button(item)),
            reorder.handle(
              Semantics(
                label: 'Reorder',
                child: const SizedBox(width: 40, height: 40),
              ),
            ),
          ],
        ),
      ),
    );
    expect(_names(tester), ['Park\nReorder', 'Market\nReorder']);
    semantics.dispose();
  });

  testWidgets('the name follows the row', (tester) async {
    final semantics = tester.ensureSemantics();
    var plain = false;
    late StateSetter change;
    await tester.pumpWidget(
      harness(
        SizedBox(
          width: 300,
          height: 300,
          child: StatefulBuilder(
            builder: (context, setState) {
              change = setState;
              return RawReorderableList<String>(
                items: _rows,
                labelOf: (item) => item,
                onReorder: (from, to) {},
                itemBuilder: (context, item, reorder) => plain
                    ? SizedBox(height: 40, child: Text(item))
                    : _button(item),
              );
            },
          ),
        ),
      ),
    );
    expect(_names(tester), _rows);
    change(() => plain = true);
    await tester.pump();
    expect(_names(tester), _rows);
    semantics.dispose();
  });
}
