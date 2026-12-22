import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A sidebar the app wraps in a widget of its own, and what a screen reader hears over and beside a split view.
void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> show(WidgetTester t, Size size, Widget home) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(GlassApp(home: GlassScope(child: home)));
    await t.pumpAndSettle();
  }

  Widget sidebar({bool tabs = true}) {
    final sections = [
      GlassSidebarSection(
        items: [
          for (final (i, name) in names.indexed)
            GlassSidebarItem(
              value: i,
              icon: const SizedBox.square(dimension: 24),
              label: Text(name),
            ),
        ],
      ),
    ];
    return tabs
        ? GlassSidebar<int>.tabs(
            value: 1,
            onChanged: (_) {},
            sections: sections,
          )
        : GlassSidebar<int>(value: 1, onChanged: (_) {}, sections: sections);
  }

  // Where the sidebar's rows and the page stand.
  List<Rect> places(WidgetTester t) => [
    for (final word in ['Today', 'Settings', 'Page'])
      if (find.text(word).evaluate().isNotEmpty) t.getRect(find.text(word)),
  ];

  for (final size in const [
    Size(402, 874),
    Size(700, 900),
    Size(834, 1194),
    Size(1376, 1032),
  ]) {
    testWidgets(
      "a tab view's sidebar in a widget of the app's own stands as it does alone at $size",
      (t) async {
        Widget view(Widget sidebar) => GlassSplitView.tabs(
          sidebar: sidebar,
          detail: const Center(child: Text('Page')),
        );
        await show(t, size, view(sidebar()));
        final alone = places(t);
        await t.pumpWidget(const SizedBox());
        await show(t, size, view(_Own(child: sidebar())));
        expect(places(t), alone);
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets("a tab's list stands between the sidebar and the page", (
    t,
  ) async {
    Widget view({GlassSplitColumns columns = GlassSplitColumns.all}) =>
        GlassSplitView.tabs(
          columns: columns,
          sidebar: sidebar(),
          content: const SizedBox.expand(key: ValueKey('list')),
          detail: const SizedBox.expand(key: ValueKey('page')),
        );
    Rect at(String key) => t.getRect(find.byKey(ValueKey(key)));
    await show(t, const Size(1376, 1032), view());
    expect(t.takeException(), isNull);
    final side = t.getRect(find.byType(GlassSidebar<int>));
    expect(at('list').left, greaterThanOrEqualTo(side.right));
    expect(at('page').left, greaterThanOrEqualTo(at('list').right));
    expect(at('page').right, 1376);
    await t.pumpWidget(const SizedBox());
    await show(
      t,
      const Size(1376, 1032),
      view(columns: GlassSplitColumns.doubleColumn),
    );
    expect(at('list').left, 0);
    expect(at('page').left, at('list').right);
    // On a phone the page is alone.
    await t.pumpWidget(const SizedBox());
    await show(t, const Size(402, 874), view());
    expect(find.byKey(const ValueKey('list')), findsNothing);
    expect(at('page').width, 402);
  });

  testWidgets('a sidebar of tabs in a split view of columns is an error', (
    t,
  ) async {
    await show(
      t,
      const Size(1376, 1032),
      GlassSplitView(
        sidebar: _Own(child: sidebar()),
        detail: const Center(child: Text('Page')),
      ),
    );
    expect(t.takeException(), isAssertionError);
  });

  for (final size in const [Size(402, 874), Size(1376, 1032)]) {
    testWidgets(
      'what stands before and after a split view is heard too, at $size',
      (t) async {
        final heard = t.ensureSemantics();
        await show(
          t,
          size,
          Column(
            children: [
              const Text('You are offline'),
              Expanded(
                child: GlassSplitView(
                  sidebar: sidebar(tabs: false),
                  detail: const Center(child: Text('Page')),
                ),
              ),
              const Text('Synced yesterday'),
            ],
          ),
        );
        final said = <String>[];
        void visit(SemanticsNode node) {
          if (!node.isInvisible && !node.flagsCollection.isHidden) {
            said.add(node.label);
          }
          node.visitChildren((child) {
            visit(child);
            return true;
          });
        }

        visit(
          t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
        );
        expect(said.join('\n'), contains('You are offline'));
        expect(said.join('\n'), contains('Synced yesterday'));
        heard.dispose();
      },
    );
  }
}

class _Own extends StatelessWidget {
  const _Own({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
