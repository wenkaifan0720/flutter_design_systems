import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A tab's list and page as one page of its own, and a split view whose list comes and goes with a tab.
void main() {
  // The list's width, as in our captures of SwiftUI's split view on an iPad.
  const list = 340.0;
  const wide = Size(1210, 834);

  Future<void> show(
    WidgetTester t,
    Widget home, {
    TextDirection way = TextDirection.ltr,
    Brightness light = Brightness.light,
  }) async {
    t.view
      ..physicalSize = wide
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(platformBrightness: light),
          child: Directionality(
            textDirection: way,
            child: GlassScope(child: child!),
          ),
        ),
        home: home,
      ),
    );
    await t.pumpAndSettle();
  }

  late StateSetter set;
  late int tab;
  late GlassSplitColumns columns;
  setUp(() {
    tab = 0;
    columns = GlassSplitColumns.all;
  });

  Widget places() => GlassSidebar<int>.tabs(
    value: tab,
    onChanged: (v) => set(() => tab = v),
    sections: [
      GlassSidebarSection(
        items: [
          for (final (i, name) in ['Today', 'Mail', 'Settings'].indexed)
            GlassSidebarItem(
              value: i,
              icon: const SizedBox.square(dimension: 24),
              label: Text(name),
            ),
        ],
      ),
    ],
  );

  // An app of three tabs, the second with a list, each fading into the next.
  Widget app({Widget? mails, Widget? mail}) => StatefulBuilder(
    builder: (context, setState) {
      set = setState;
      return GlassSplitView.tabs(
        columns: columns,
        onColumnsChanged: (c) => setState(() => columns = c),
        sidebar: places(),
        detail: AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          child: KeyedSubtree(
            key: ValueKey(tab),
            child: tab == 1
                ? GlassSplitPage(
                    content:
                        mails ?? const SizedBox.expand(key: Key('content')),
                    detail: mail ?? const SizedBox.expand(key: Key('detail')),
                  )
                : SizedBox.expand(key: Key('page $tab')),
          ),
        ),
      );
    },
  );

  Rect at(WidgetTester t, String key) => t.getRect(find.byKey(Key(key)));
  double shown(WidgetTester t, String key) => t
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byKey(Key(key)),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets(
    'list and page come in as one, each in its place at once, and go so',
    (t) async {
      await show(t, app());
      final side = t.getRect(find.byType(GlassSidebar<int>)).right;
      await t.tap(find.text('Mail'));
      await t.pump();
      final content = at(t, 'content'), detail = at(t, 'detail');
      expect(content, Rect.fromLTWH(side, 0, list, wide.height));
      expect(detail, Rect.fromLTRB(side + list, 0, wide.width, wide.height));
      await t.pump(const Duration(milliseconds: 100));
      expect(shown(t, 'content'), closeTo(100 / 260, .001));
      expect(shown(t, 'detail'), shown(t, 'content'));
      // The page before is still there, as wide as it was.
      expect(shown(t, 'page 0'), closeTo(1 - 100 / 260, .001));
      expect(at(t, 'page 0'), Offset.zero & wide);
      await t.pumpAndSettle();
      expect(at(t, 'content'), content);
      expect(at(t, 'detail'), detail);
      await t.tap(find.text('Settings'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(at(t, 'content'), content);
      expect(at(t, 'detail'), detail);
      expect(shown(t, 'detail'), shown(t, 'content'));
      expect(at(t, 'page 2'), Offset.zero & wide);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('content')), findsNothing);
    },
  );

  for (final way in TextDirection.values) {
    testWidgets('both move aside together for the sidebar, ${way.name}', (
      t,
    ) async {
      tab = 1;
      await show(t, app(), way: way);
      final ltr = way == TextDirection.ltr;
      double from(Rect r) => ltr ? r.left : wide.width - r.right;
      double to(Rect r) => ltr ? r.right : wide.width - r.left;
      final side = from(at(t, 'content'));
      expect(side, greaterThan(200));
      await t.tap(find.bySemanticsLabel('Hide Sidebar'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(from(at(t, 'content')), allOf(greaterThan(0), lessThan(side)));
      expect(at(t, 'content').width, moreOrLessEquals(list));
      expect(from(at(t, 'detail')), moreOrLessEquals(to(at(t, 'content'))));
      expect(to(at(t, 'detail')), wide.width);
      await t.pumpAndSettle();
      expect(from(at(t, 'content')), 0);
      expect(from(at(t, 'detail')), list);
      set(() => columns = GlassSplitColumns.all);
      await t.pumpAndSettle();
      expect(from(at(t, 'content')), side);
    });
  }

  testWidgets(
    'the list is the column in use until the page or the sidebar is used',
    (t) async {
      Widget column(String name) => Builder(
        builder: (context) => Align(
          alignment: Alignment.topCenter,
          child: Column(
            children: [
              Text('$name ${GlassSplitView.activeOf(context) ? 'on' : 'off'}'),
              GlassButton(onPressed: () {}, child: Text('$name key')),
            ],
          ),
        ),
      );
      tab = 1;
      await show(t, app(mails: column('list'), mail: column('page')));
      String said() => [
        for (final text in t.widgetList<Text>(find.byType(Text)))
          if (text.data!.endsWith(' on')) text.data!,
      ].join(', ');
      expect(said(), 'list on');
      // Tab goes through the sidebar, the list and the page, each taking the use as it comes there; the keys of the sidebar's head take none.
      final seen = <String>[];
      for (var i = 0; i < 12 && !seen.contains('page on'); i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        if (seen.lastOrNull != said()) seen.add(said());
      }
      expect(seen, ['list on', '', 'list on', 'page on']);
      await t.tap(find.text('list off'));
      await t.pump();
      expect(said(), 'list on');
    },
  );

  for (final light in Brightness.values) {
    testWidgets(
      "on an iPad the list has a ground of its own under the sidebar too, on a desktop the app's, ${light.name}",
      (t) async {
        const ground = Color(0xFF123456);
        Iterable<Color> grounds() => t
            .widgetList<ColoredBox>(
              find.ancestor(
                of: find.byKey(const Key('content')),
                matching: find.byType(ColoredBox),
              ),
            )
            .map((box) => box.color);
        tab = 1;
        for (final desktop in [false, true]) {
          final page = ColoredBox(color: ground, child: app());
          await show(
            t,
            desktop
                ? GlassSizes.desktop(child: page)
                : GlassSizes.touch(child: page),
            light: light,
          );
          expect(grounds().first, switch ((desktop, light)) {
            (true, _) => ground,
            (_, Brightness.light) => const Color(0xFFFFFFFF),
            (_, Brightness.dark) => const Color(0xFF000000),
          });
          await t.pumpWidget(const SizedBox());
        }
      },
    );
  }

  testWidgets(
    'a list given to the split view is in its place as its tab comes, and page and sidebar keep their state',
    (t) async {
      await show(
        t,
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return GlassSplitView.tabs(
              sidebar: places(),
              // ignore: deprecated_member_use_from_same_package
              content: tab == 1
                  ? const SizedBox.expand(key: Key('content'))
                  : null,
              detail: const _Kept(key: Key('detail')),
            );
          },
        ),
      );
      final page = t.state(find.byType(_Kept)),
          sidebar = t.element(find.byType(GlassSidebar<int>)),
          side = t.getRect(find.byType(GlassSidebar<int>)).right;
      await t.tap(find.text('Mail'));
      await t.pump();
      expect(at(t, 'content').left, side);
      expect(at(t, 'detail').left, side + list);
      expect(t.state(find.byType(_Kept)), same(page));
      expect(t.element(find.byType(GlassSidebar<int>)), same(sidebar));
      await t.pumpAndSettle();
      expect(at(t, 'content').left, side);
      await t.tap(find.text('Settings'));
      await t.pump();
      expect(at(t, 'detail').left, 0);
      expect(t.state(find.byType(_Kept)), same(page));
      expect(t.element(find.byType(GlassSidebar<int>)), same(sidebar));
    },
  );
}

class _Kept extends StatefulWidget {
  const _Kept({super.key});

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
