import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';

// What a badge or a dot says is heard once and after the name of what it is on: "Today, 3 questions". On a Mac, where Flutter leaves out the value
// of much, it is in the name itself.
void main() {
  Widget badge({bool dot = false, String? sign}) {
    final icon = Semantics(
      label: sign,
      child: const SizedBox.square(dimension: 20),
    );
    return dot
        ? GlassBadge.dot(semanticLabel: '3 questions', child: icon)
        : GlassBadge(count: 3, semanticLabel: '3 questions', child: icon);
  }

  final tabs = [
    GlassTab(label: 'Today', icon: badge()),
    const GlassTab(label: 'Tasks', icon: SizedBox.square(dimension: 20)),
  ];
  List<GlassSidebarSection<int>> places(Widget icon) => [
    GlassSidebarSection(
      items: [
        GlassSidebarItem(value: 0, icon: icon, label: const Text('Today')),
        const GlassSidebarItem(
          value: 1,
          icon: SizedBox.square(dimension: 20),
          label: Text('Tasks'),
        ),
      ],
    ),
  ];
  Widget bar(GlassBarItem item) => SizedBox(
    width: 390,
    child: GlassNavigationBar(
      title: const Text('Notes'),
      trailing: [
        GlassButtonGroup(items: [item]),
      ],
    ),
  );

  final parts = <String, Widget Function()>{
    'a tab': () => GlassTabBar(tabs: tabs, index: 1, onChanged: (_) {}),
    'the chosen tab': () =>
        GlassTabBar(tabs: tabs, index: 0, onChanged: (_) {}),
    'a tab of a rail': () => SizedBox(
      height: 500,
      child: GlassTabBar.rail(tabs: tabs, index: 1, onChanged: (_) {}),
    ),
    'a tab of a strip': () =>
        GlassTabBar.strip(tabs: tabs, index: 1, onChanged: (_) {}),
    'the chosen tab of a strip': () =>
        GlassTabBar.strip(tabs: tabs, index: 0, onChanged: (_) {}),
    'a place of a sidebar': () => SizedBox(
      width: 280,
      height: 600,
      child: GlassSidebar<int>(
        sections: places(badge(sign: 'Tray')),
        value: 1,
        onChanged: (_) {},
      ),
    ),
    "a place of a tab view's sidebar": () => SizedBox(
      width: 280,
      height: 600,
      child: GlassSidebar<int>.tabs(
        sections: places(badge(dot: true)),
        value: 1,
        onChanged: (_) {},
      ),
    ),
    "a bar's button": () => bar(
      GlassBarItem(icon: badge(), semanticLabel: 'Today', onPressed: () {}),
    ),
    "a bar's button with words": () => bar(
      GlassBarItem(icon: badge(), label: const Text('Today'), onPressed: () {}),
    ),
    "a bar's button with a dot": () => bar(
      GlassBarItem(
        icon: badge(dot: true),
        semanticLabel: 'Today',
        onPressed: () {},
      ),
    ),
    'a row': () => SizedBox(
      width: 380,
      child: GlassListRow(
        leading: badge(),
        title: const Text('Today'),
        onTap: () {},
      ),
    ),
    'a row with a dot that does nothing': () => SizedBox(
      width: 380,
      child: GlassListRow(
        leading: badge(dot: true),
        title: const Text('Today'),
      ),
    ),
    'a button': () => GlassButton(
      onPressed: () {},
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [badge(), const Text('Today')],
      ),
    ),
  };

  // Each node that is heard, its name and its value in one.
  List<String> heard(WidgetTester t) {
    final all = <String>[];
    void look(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden &&
          (node.isPartOfNodeMerging || data.label.isNotEmpty)) {
        all.add([data.label, data.value].where((s) => s.isNotEmpty).join('\n'));
      }
      if (node.mergeAllDescendantsIntoThisNode) return;
      node.visitChildren((child) {
        look(child);
        return true;
      });
    }

    look(t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    return all;
  }

  for (final MapEntry(key: what, value: build) in parts.entries) {
    for (final device in GlassDevice.values) {
      testWidgets(
        'the name of $what is heard before its badge, ${device.name}',
        (t) async {
          await t.runAsync(GlassPrograms.load);
          final semantics = t.ensureSemantics();
          await t.pumpWidget(
            GlassApp(
              device: device,
              home: Center(child: build()),
            ),
          );
          await t.pump(const Duration(seconds: 1));
          expect(
            heard(t).where((said) => said.contains(RegExp('Today|questions'))),
            ['Today\n3 questions'],
          );
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 1));
          semantics.dispose();
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.iOS,
          TargetPlatform.android,
        }),
      );
    }
  }
}
