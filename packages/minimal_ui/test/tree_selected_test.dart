import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

void main() {
  testWidgets('a tree selects the node its app keeps, and follows it', (
    tester,
  ) async {
    final heard = <String>[];
    Widget tree(String chosen) => MinimalApp(
      debugShowCheckedModeBanner: false,
      home: MinimalTreeView<String>(
        roots: const ['Clients', 'Studio'],
        childrenOf: (node) => node == 'Clients'
            ? const ['Field guide', 'Trail signs']
            : const <String>[],
        labelOf: (node) => node,
        initiallyExpanded: const ['Clients'],
        selected: chosen,
        onSelected: heard.add,
      ),
    );
    await tester.pumpWidget(tree('Trail signs'));
    expect(
      tester.getSemantics(find.text('Trail signs')),
      isSemantics(isSelected: true),
    );
    await tester.pumpWidget(tree('Field guide'));
    expect(
      tester.getSemantics(find.text('Field guide')),
      isSemantics(isSelected: true),
    );
    expect(
      tester.getSemantics(find.text('Trail signs')),
      isNot(isSemantics(isSelected: true)),
    );
    // The app's own choice is not told back to it.
    expect(heard, isEmpty);
  });
}
