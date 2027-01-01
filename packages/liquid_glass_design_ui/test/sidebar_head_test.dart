import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'roboto.dart';

// The sidebar's head beside the page's bar, and the counts at its places' ends, against a NavigationSplitView with badges on an 11-inch iPad
// (iPadOS 27.2, 834 by 1210): both titles' middle 54 under the top, the first place's capsule from 86; a count of 17 points regular in grey
// 16 before the capsule's end, white at half on the chosen place. A Mac's (macOS 27): 10 points semibold, 11 before the end.
void main() {
  setUpAll(loadRoboto);

  Future<void> show(
    WidgetTester t,
    Size size, {
    double top = 0,
    bool tabs = false,
    TargetPlatform platform = TargetPlatform.iOS,
    TextDirection way = TextDirection.ltr,
    double text = 1,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    const sections = [
      GlassSidebarSection<int>(
        items: [
          GlassSidebarItem(
            value: 0,
            icon: SizedBox(),
            label: Text('Inbox'),
            badge: Text('12'),
          ),
          GlassSidebarItem(
            value: 1,
            icon: SizedBox(),
            label: Text('Drafts'),
            badge: Text('3'),
          ),
          GlassSidebarItem(value: 2, icon: SizedBox(), label: Text('Sent')),
        ],
      ),
    ];
    const detail = Stack(children: [GlassNavigationBar(title: Text('Kyoto'))]);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: WidgetsApp(
          color: const Color(0xFF0088FF),
          debugShowCheckedModeBanner: false,
          builder: (context, _) => MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: top),
              textScaler: TextScaler.linear(text),
            ),
            child: Directionality(
              textDirection: way,
              child: DefaultTextStyle(
                style: const TextStyle(fontFamily: roboto),
                child: GlassScope(
                  child: Overlay.wrap(
                    child: tabs
                        ? GlassSplitView.tabs(
                            columns: GlassSplitColumns.all,
                            onColumnsChanged: (_) {},
                            sidebar: GlassSidebar<int>.tabs(
                              value: 0,
                              onChanged: (_) {},
                              sections: sections,
                            ),
                            detail: detail,
                          )
                        : GlassSplitView(
                            sidebar: GlassSidebar<int>(
                              title: const Text('Mail'),
                              value: 0,
                              onChanged: (_) {},
                              sections: sections,
                            ),
                            detail: detail,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  double mid(WidgetTester t, String words) => t.getCenter(find.text(words)).dy;
  Rect capsule(WidgetTester t, String name) => t.getRect(
    find
        .ancestor(
          of: find.text(name),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        )
        .first,
  );

  for (final (name, size, top, middle) in [
    ('an iPad under its status bar', const Size(1210, 834), 32.0, 54.0),
    ('a window with nothing above it', const Size(1376, 1032), 0.0, 32.0),
    ('a low window', const Size(1376, 560), 0.0, 46.0),
  ]) {
    testWidgets("the sidebar's title is on the line of the page's in $name", (
      t,
    ) async {
      await show(t, size, top: top);
      expect(mid(t, 'Mail'), moreOrLessEquals(middle, epsilon: .5));
      expect(mid(t, 'Kyoto'), moreOrLessEquals(mid(t, 'Mail'), epsilon: .5));
      expect(
        t.getRect(find.byType(GlassButtonGroup).first).center.dy,
        moreOrLessEquals(middle, epsilon: .5),
      );
    });
  }

  testWidgets("a Mac's low window and a low tab view keep to one line too", (
    t,
  ) async {
    // With a Mac's sizes a low window has the line of any other window.
    await show(
      t,
      const Size(1376, 560),
      tabs: true,
      platform: TargetPlatform.macOS,
    );
    expect(mid(t, 'Kyoto'), moreOrLessEquals(32, epsilon: .5));
    // On a Mac Hide Sidebar is the split view's own, where the page's bar has Show Sidebar.
    expect(
      t.getCenter(find.bySemanticsLabel('Hide Sidebar')).dy,
      moreOrLessEquals(32, epsilon: .5),
    );
    await show(t, const Size(1376, 560), tabs: true);
    expect(
      t.getCenter(find.byType(GlassButton).first).dy,
      moreOrLessEquals(46, epsilon: .5),
    );
  });

  TextStyle style(WidgetTester t, String words) => t
      .widget<RichText>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      )
      .text
      .style!;

  testWidgets("a place's count stands at its end, as an iPad's", (t) async {
    for (final way in TextDirection.values) {
      await show(t, const Size(1210, 834), top: 32, way: way);
      final inbox = capsule(t, 'Inbox'), count = t.getRect(find.text('12'));
      expect(
        way == TextDirection.ltr
            ? inbox.right - count.right
            : count.left - inbox.left,
        moreOrLessEquals(16, epsilon: .01),
      );
      expect(count.center.dy, moreOrLessEquals(inbox.center.dy, epsilon: .5));
      expect(style(t, '12').fontSize, 17);
      expect(style(t, '12').color, const Color(0xCCFFFFFF));
      expect(style(t, '3').color, isNot(const Color(0xCCFFFFFF)));
    }
  });

  testWidgets(
    "a Mac's count is small and heavier, and all grow with the text",
    (t) async {
      await show(
        t,
        const Size(1440, 900),
        tabs: true,
        platform: TargetPlatform.macOS,
      );
      expect(style(t, '3').fontSize, 10);
      expect(
        capsule(t, 'Drafts').right - t.getRect(find.text('3')).right,
        moreOrLessEquals(11, epsilon: .01),
      );
      await show(t, const Size(1376, 1032), text: 2);
      expect(t.takeException(), isNull);
      expect(
        t.getSize(find.text('3')).height,
        moreOrLessEquals(17 * 1.2 * 2, epsilon: 1),
      );
      expect(mid(t, '3'), moreOrLessEquals(mid(t, 'Drafts'), epsilon: 1));
    },
  );

  testWidgets('a screen reader hears the count with the place', (t) async {
    final heard = t.ensureSemantics();
    await show(t, const Size(1210, 834), top: 32);
    expect(
      t.getSemantics(find.text('Inbox')).getSemanticsData().label,
      'Inbox\n12',
    );
    heard.dispose();
  });

  testWidgets(
    'on a phone, where the sidebar is a list, the count is the row\'s',
    (t) async {
      await show(t, const Size(402, 874), top: 62);
      expect(find.text('Inbox'), findsOneWidget);
      final row = t.widget<GlassListRow>(find.byType(GlassListRow).first);
      expect(row.badge, isNotNull);
    },
  );
}
