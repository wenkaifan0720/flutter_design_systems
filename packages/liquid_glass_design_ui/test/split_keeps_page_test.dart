// A split view keeps what is typed in its page and where its lists are as its window goes under 600 points wide, where its columns are a stack,
// and back, such as an app beside another on an iPad.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _wide = Size(1194, 834),
    _upright = Size(834, 1194),
    _narrow = Size(390, 844);

void main() {
  GlassSidebar<int> places({bool tabs = false, ValueChanged<int>? onChanged}) {
    final sections = [
      GlassSidebarSection(
        items: [
          for (final (i, name) in const ['Today', 'Coast', 'Moor'].indexed)
            GlassSidebarItem(
              value: i,
              icon: const SizedBox.square(dimension: 24),
              label: Text(name),
            ),
        ],
      ),
    ];
    return tabs
        ? GlassSidebar.tabs(
            value: 0,
            onChanged: onChanged ?? (_) {},
            sections: sections,
          )
        : GlassSidebar(
            value: 0,
            onChanged: onChanged ?? (_) {},
            sections: sections,
          );
  }

  final views = <String, Widget Function()>{
    'with tabs': () =>
        GlassSplitView.tabs(sidebar: places(tabs: true), detail: const _Page()),
    'of two columns': () =>
        GlassSplitView(sidebar: places(), detail: const _Page()),
    'of three columns': () => GlassSplitView(
      sidebar: places(),
      content: const _List(),
      detail: const _Page(),
    ),
  };

  Future<void> size(WidgetTester t, Size to) async {
    t.view
      ..physicalSize = to
      ..devicePixelRatio = 1;
    await t.pumpAndSettle();
  }

  Future<void> show(WidgetTester t, Widget view, Size at) async {
    addTearDown(t.view.reset);
    t.view
      ..physicalSize = at
      ..devicePixelRatio = 1;
    await t.pumpWidget(GlassApp(home: view));
    await t.pumpAndSettle();
  }

  double scrolled(WidgetTester t, Type of) => t
      .state<ScrollableState>(
        find
            .descendant(
              of: find.descendant(
                of: find.byType(of, skipOffstage: false),
                matching: find.byType(ListView, skipOffstage: false),
              ),
              matching: find.byType(Scrollable, skipOffstage: false),
            )
            .first,
      )
      .position
      .pixels;
  Finder back() => find.bySemanticsLabel('Back');

  for (final MapEntry(key: name, value: view) in views.entries) {
    testWidgets('$name, from wide to narrow and back', (t) async {
      await show(t, view(), _wide);
      await t.enterText(find.byType(EditableText), 'Heather on the moor');
      await t.drag(find.text('Line 8'), const Offset(0, -300));
      await t.pumpAndSettle();
      final at = scrolled(t, _Page);
      expect(at, greaterThan(200));
      for (final to in const [_narrow, _upright, _narrow, _wide]) {
        await size(t, to);
        expect(find.text('Heather on the moor'), findsOneWidget, reason: '$to');
        expect(scrolled(t, _Page), at, reason: '$to');
        // Its bar has the stack's Back there and only there.
        expect(
          back(),
          to == _narrow && name != 'with tabs' ? findsOneWidget : findsNothing,
          reason: '$to',
        );
      }
      expect(t.takeException(), isNull);
    });
  }

  for (final three in [false, true]) {
    testWidgets(
      'of ${three ? 'three' : 'two'} columns, from a page opened in the stack to wide and back',
      (t) async {
        await show(
          t,
          views[three ? 'of three columns' : 'of two columns']!(),
          _narrow,
        );
        await t.tap(find.text('Coast'));
        await t.pumpAndSettle();
        if (three) {
          await t.tap(find.text('Item 2'));
          await t.pumpAndSettle();
        }
        await t.enterText(find.byType(EditableText), 'Heather on the moor');
        await t.drag(find.text('Line 8'), const Offset(0, -300));
        await t.pumpAndSettle();
        final at = scrolled(t, _Page);
        for (final to in const [_upright, _narrow, _wide, _narrow]) {
          await size(t, to);
          expect(
            find.text('Heather on the moor'),
            findsOneWidget,
            reason: '$to',
          );
          expect(scrolled(t, _Page), at, reason: '$to');
        }
      },
    );
  }

  testWidgets('the list between them stays where it was scrolled to', (
    t,
  ) async {
    await show(t, views['of three columns']!(), _wide);
    await t.drag(find.text('Item 8'), const Offset(0, -300));
    await t.pumpAndSettle();
    final at = scrolled(t, _List);
    expect(at, greaterThan(200));
    for (final to in const [_narrow, _wide]) {
      await size(t, to);
      expect(scrolled(t, _List), at, reason: '$to');
    }
    await size(t, _narrow);
    await t.tap(back());
    await t.pumpAndSettle();
    expect(scrolled(t, _List), at);
    // And from the stack, with the list on top of it.
    await t.drag(find.text('Item 12'), const Offset(0, -200));
    await t.pumpAndSettle();
    final then = scrolled(t, _List);
    expect(then, greaterThan(at));
    for (final to in const [_wide, _upright, _narrow]) {
      await size(t, to);
      expect(scrolled(t, _List), then, reason: '$to');
    }
  });

  testWidgets(
    'in the stack a place chosen while the page before is still going brings up a page of its own',
    (t) async {
      await show(t, views['of two columns']!(), _narrow);
      await t.tap(find.text('Coast'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(EditableText), 'Heather on the moor');
      await t.tap(back());
      await t.pump();
      await t.pump(const Duration(milliseconds: 250));
      expect(find.byType(_Page), findsOneWidget);
      await t.tap(find.text('Moor'), warnIfMissed: false);
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(find.byType(_Page), findsNWidgets(2));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(find.byType(_Page), findsOneWidget);
      expect(find.text('Heather on the moor'), findsNothing);
      // The page that is there now is the one that goes on.
      await t.enterText(find.byType(EditableText), 'Birches');
      await size(t, _wide);
      expect(find.text('Birches'), findsOneWidget);
    },
  );

  testWidgets(
    'with a menu of the page open, and with the keyboard in its field',
    (t) async {
      await show(t, views['of two columns']!(), _wide);
      await t.showKeyboard(find.byType(EditableText));
      await t.enterText(find.byType(EditableText), 'Heather');
      bool typing() => t
          .state<EditableTextState>(find.byType(EditableText))
          .widget
          .focusNode
          .hasFocus;
      expect(typing(), isTrue);
      for (final to in const [_narrow, _wide]) {
        await size(t, to);
        expect(typing(), isTrue, reason: '$to');
      }
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      for (final to in const [_narrow, _wide]) {
        await size(t, to);
        expect(t.takeException(), isNull, reason: '$to');
        expect(find.text('Heather'), findsOneWidget, reason: '$to');
      }
    },
  );
}

class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => GlassBarRoom(
    bar: const GlassNavigationBar(title: Text('Page')),
    builder: (context, top) => Padding(
      padding: EdgeInsets.only(top: top),
      child: Column(
        children: [
          const GlassTextField(),
          GlassMenu(
            items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
            child: const Text('More'),
          ),
          Expanded(
            child: ListView(
              children: [
                for (var i = 0; i < 60; i++)
                  SizedBox(height: 44, child: Text('Line $i')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _List extends StatelessWidget {
  const _List();

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      for (var i = 0; i < 60; i++)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => GlassSplitView.showNext(context),
          child: SizedBox(height: 44, child: Text('Item $i')),
        ),
    ],
  );
}
