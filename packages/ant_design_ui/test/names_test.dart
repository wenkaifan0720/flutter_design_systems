import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  String heard(WidgetTester tester) {
    final said = <String>[];
    bool visit(SemanticsNode node) {
      final label = node.getSemanticsData().label;
      if (!node.isMergedIntoParent && label.isNotEmpty) said.add(label);
      node.visitChildren(visit);
      return true;
    }

    visit(
      tester
          .binding
          .renderViews
          .first
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
    );
    return said.join('\n');
  }

  const words = Text('Shown');
  for (final (name, part) in [
    (
      'a button',
      const AntButton(onPressed: _none, semanticLabel: 'Said', child: words),
    ),
    (
      'a link',
      const AntLink(onPressed: _none, semanticLabel: 'Said', child: words),
    ),
    (
      'a tag',
      AntCheckableTag(
        checked: false,
        onChanged: (_) {},
        semanticLabel: 'Said',
        child: words,
      ),
    ),
    (
      'a check box',
      AntCheckbox(
        value: false,
        onChanged: (_) {},
        semanticLabel: 'Said',
        label: words,
      ),
    ),
    (
      'a radio button',
      AntRadio<int>(
        value: 1,
        groupValue: 2,
        onChanged: (_) {},
        semanticLabel: 'Said',
        label: words,
      ),
    ),
    (
      'an icon of a bar',
      const AntNavBarAction(
        icon: AntIcon(AntIcons.plusOutlined),
        onPressed: _none,
        semanticLabel: 'Said',
        label: words,
      ),
    ),
    (
      'a row',
      const AntListItem(title: words, onPressed: _none, semanticLabel: 'Said'),
    ),
    (
      'a place',
      AntTabBar(
        selectedIndex: 0,
        onChanged: (_) {},
        items: const [
          AntTabBarItem(
            label: 'Shown',
            badge: AntBadge(count: 3),
            semanticLabel: 'Said',
          ),
        ],
      ),
    ),
  ]) {
    testWidgets('$name is heard by the name it was given alone', (
      tester,
    ) async {
      await show(tester, part);
      expect(heard(tester), name == 'a place' ? 'Said\nTab 1 of 1' : 'Said');
    });
  }

  testWidgets('a message field keeps its name beside other words', (
    tester,
  ) async {
    await show(
      tester,
      Semantics(
        container: true,
        child: Column(
          children: [
            const Text('Comments'),
            AntSender(
              semanticLabel: 'Write a comment',
              sendLabel: 'Send',
              onSubmitted: (_) {},
            ),
          ],
        ),
      ),
    );
    final field = find.semantics.byLabel('Write a comment').evaluate().single;
    expect(field.getSemanticsData().flagsCollection.isTextField, isTrue);
  });

  testWidgets("a fold's title is heard before what stands at its end", (
    tester,
  ) async {
    await show(
      tester,
      const AntCollapse<int>(
        panels: [
          AntCollapsePanel(
            value: 1,
            title: Text('Friday'),
            extra: Text('2 h'),
            child: Text('Under it'),
          ),
        ],
      ),
    );
    expect(heard(tester), startsWith('Friday\n2 h'));
  });
}

void _none() {}
