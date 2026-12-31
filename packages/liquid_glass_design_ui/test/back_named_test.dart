import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Back is named by the title of the page it goes to, as Apple's: on a page opened from Letters its button is called "Letters" there, on an
// iPhone and on an iPad (iOS 27.2).
void main() {
  Widget page(
    BuildContext context,
    Widget? title, {
    String? label,
    bool large = false,
    bool smallTitle = true,
    GlassRename? rename,
    List<Widget> trailing = const [],
  }) => Stack(
    children: [
      ListView(
        children: [
          for (var i = 0; i < 4; i++) GlassListRow(title: Text('Row $i')),
        ],
      ),
      Align(
        alignment: Alignment.topCenter,
        child: GlassNavigationBar(
          title: title,
          large: large,
          smallTitle: smallTitle,
          rename: rename,
          leading: [
            if (Navigator.canPop(context))
              GlassButtonGroup(
                items: [
                  GlassBarItem.back(
                    semanticLabel: label,
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
          ],
          trailing: trailing,
        ),
      ),
    ],
  );

  final nav = GlobalKey<NavigatorState>();
  Future<void> open(WidgetTester t, WidgetBuilder home) async {
    await ready(t, size: const Size(390, 800));
    await t.pumpWidget(
      GlassApp(
        navigatorKey: nav,
        debugShowCheckedModeBanner: false,
        home: Builder(builder: home),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> push(WidgetTester t, WidgetBuilder page) async {
    nav.currentState!.push(GlassPageRoute<void>(builder: page));
    await t.pumpAndSettle();
  }

  // What a screen reader reads first on the page in sight.
  String first(WidgetTester t) => t.semantics
      .simulatedAccessibilityTraversal()
      .firstWhere((node) => node.label.isNotEmpty)
      .label;

  testWidgets('Back is called by the title of the page before, each time', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await open(t, (c) => page(c, const Text('Letters')));
    await push(t, (c) => page(c, const Text('To Ada')));
    expect(first(t), 'Letters, Back');
    await push(t, (c) => page(c, const Text('Reply')));
    expect(first(t), 'To Ada, Back');
    await t.tap(find.bySemanticsLabel('To Ada, Back'));
    await t.pumpAndSettle();
    expect(first(t), 'Letters, Back');
    reader.dispose();
  });

  testWidgets('a title with a menu, and one renamed there', (t) async {
    final reader = t.ensureSemantics();
    var name = 'Letters';
    await open(
      t,
      (c) => StatefulBuilder(
        builder: (c, set) => page(
          c,
          Text(name),
          rename: GlassRename(
            name: name,
            onRenamed: (next) => set(() => name = next),
          ),
        ),
      ),
    );
    await push(t, (c) => page(c, const Text('To Ada')));
    expect(first(t), 'Letters, Back');
    nav.currentState!.pop();
    await t.pumpAndSettle();
    await t.tap(find.text('Letters'));
    await t.pumpAndSettle();
    await t.tap(find.text('Rename'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(EditableText), 'Parcels');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await push(t, (c) => page(c, const Text('To Ada')));
    expect(first(t), 'Parcels, Back');
    reader.dispose();
  });

  for (final (what, title, large, small) in [
    ('large', const Text('Letters'), true, true),
    ('large with no small one', const Text('Letters'), true, false),
    (
      'made of more than words',
      const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(dimension: 10),
          Text.rich(TextSpan(text: 'Letters')),
        ],
      ),
      false,
      true,
    ),
    (
      'said in other words',
      const Text('Ltrs', semanticsLabel: 'Letters'),
      false,
      true,
    ),
  ]) {
    testWidgets('a title $what', (t) async {
      final reader = t.ensureSemantics();
      await open(t, (c) => page(c, title, large: large, smallTitle: small));
      await push(t, (c) => page(c, const Text('To Ada')));
      expect(first(t), 'Letters, Back');
      reader.dispose();
    });
  }

  testWidgets('without a title before it, and with words of its own', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await open(t, (c) => page(c, null));
    await push(t, (c) => page(c, const Text('To Ada')));
    expect(first(t), 'Back');
    await push(t, (c) => page(c, const Text('Reply'), label: 'Close letter'));
    expect(first(t), 'Close letter');
    reader.dispose();
  });

  testWidgets('of the tabs of the page before, by the one in sight', (t) async {
    final reader = t.ensureSemantics();
    await open(
      t,
      (c) => IndexedStack(
        index: 1,
        children: [
          page(c, const Text('Inbox')),
          page(c, const Text('Archive')),
          page(c, const Text('Drafts')),
        ],
      ),
    );
    await push(t, (c) => page(c, const Text('To Ada')));
    expect(first(t), 'Archive, Back');
    reader.dispose();
  });

  testWidgets('a page that takes another bar while Back is built', (t) async {
    final reader = t.ensureSemantics();
    late StateSetter below, above;
    var title = 'Letters';
    await open(
      t,
      (c) => StatefulBuilder(
        builder: (c, set) {
          below = set;
          return KeyedSubtree(
            key: ValueKey(title),
            child: page(c, Text(title)),
          );
        },
      ),
    );
    nav.currentState!.push(
      GlassPageRoute<void>(
        builder: (c) => StatefulBuilder(
          builder: (c, set) {
            above = set;
            return page(c, const Text('To Ada'));
          },
        ),
      ),
    );
    // On its way in both are on the screen.
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    below(() => title = 'Drafts');
    above(() {});
    await t.pump();
    expect(t.takeException(), isNull);
    await t.pumpAndSettle();
    expect(first(t), endsWith(', Back'));
    reader.dispose();
  });

  testWidgets('a page that was taken away between two', (t) async {
    final reader = t.ensureSemantics();
    await open(t, (c) => page(c, const Text('Letters')));
    final between = GlassPageRoute<void>(
      builder: (c) => page(c, const Text('To Ada')),
    );
    nav.currentState!.push(between);
    await t.pumpAndSettle();
    late StateSetter again;
    await push(
      t,
      (c) => StatefulBuilder(
        builder: (c, set) {
          again = set;
          return page(c, const Text('Reply'));
        },
      ),
    );
    expect(first(t), 'To Ada, Back');
    nav.currentState!.removeRoute(between);
    await t.pumpAndSettle();
    again(() {});
    await t.pumpAndSettle();
    expect(first(t), 'Letters, Back');
    reader.dispose();
  });

  testWidgets('in the columns of a narrow split view', (t) async {
    final reader = t.ensureSemantics();
    await open(
      t,
      (c) => GlassSplitView(
        sidebar: GlassSidebar(
          title: const Text('Boxes'),
          value: 1,
          onChanged: (_) {},
          sections: const [
            GlassSidebarSection(
              items: [
                GlassSidebarItem(
                  value: 1,
                  icon: SizedBox.square(dimension: 20),
                  label: Text('Notes'),
                ),
              ],
            ),
          ],
        ),
        content: const Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(title: Text('Walks')),
        ),
        detail: const SizedBox(),
      ),
    );
    await t.tap(find.text('Notes'));
    await t.pumpAndSettle();
    expect(first(t), 'Boxes, Back');
    reader.dispose();
  });
}
