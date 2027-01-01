import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The index of letters beside a list: where it stands, what a touch shows, and where there is none.
void main() {
  const all = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ#', dpr = 3.0;
  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  // Of unequal length, some with a second line.
  int rowsOf(String l) => 3 + all.indexOf(l) * 5 % 7;
  Widget row(String l, int i) => GlassListRow(
    title: Text('$l row $i'),
    subtitle: i % 3 == 1 ? const Text('A second line') : null,
  );

  Future<void> page(
    WidgetTester t, {
    bool slivers = true,
    bool large = false,
    bool labelled = true,
    bool told = true,
    bool search = false,
    bool stays = false,
    double keyboard = 0,
    double text = 1,
    bool desktop = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = dpr
      ..physicalSize = const Size(402, 874) * dpr
      ..viewPadding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr)
      ..padding = FakeViewPadding(
        top: 62 * dpr,
        bottom: keyboard > 0 ? 0 : 34 * dpr,
      )
      ..viewInsets = FakeViewPadding(bottom: keyboard * dpr);
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    String? label(String l) => labelled ? l : null;
    Widget sized(Widget child) => desktop
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      sized(
        GlassApp(
          home: Directionality(
            textDirection: way,
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('People'),
                large: large,
                search: search ? const GlassToolbarSearch() : null,
                searchStays: stays,
              ),
              builder: (context, top) {
                final room = EdgeInsets.only(top: top, bottom: 34);
                return slivers
                    ? GlassListIndex(
                        padding: told ? room : null,
                        child: CustomScrollView(
                          slivers: [
                            SliverPadding(padding: EdgeInsets.only(top: top)),
                            for (final l in all.split(''))
                              GlassSliverListSection<int>(
                                indexLabel: label(l),
                                header: Text('Head $l'),
                                items: List.generate(rowsOf(l), (i) => i),
                                itemBuilder: (context, i) => row(l, i),
                              ),
                          ],
                        ),
                      )
                    : GlassList(
                        padding: room,
                        children: [
                          for (final l in all.split(''))
                            GlassListSection(
                              indexLabel: label(l),
                              header: Text('Head $l'),
                              children: [
                                for (var i = 0; i < rowsOf(l); i++) row(l, i),
                              ],
                            ),
                        ],
                      );
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder mark(String l) => find.byWidgetPredicate(
    (w) => w is Text && w.data == l && w.textScaler == TextScaler.noScaling,
  );
  double headOf(WidgetTester t, String l) =>
      t.getTopLeft(find.text('Head $l')).dy;

  Future<void> touch(WidgetTester t, String l) async {
    final finger = await t.startGesture(t.getCenter(mark(l)));
    await t.pump();
    await finger.up();
  }

  for (final slivers in [true, false]) {
    final kind = slivers ? 'a scroll view' : 'a list';
    testWidgets('$kind has its letters in the margin beside the cards', (
      t,
    ) async {
      await page(t, slivers: slivers);
      final a = t.getCenter(mark('A')), last = t.getCenter(mark('#'));
      expect(a.dx, closeTo(394.5, .1));
      expect(last.dy - a.dy, closeTo(26 * 13.75, .01));
      // In the middle between the bar, 116 high, and the system's at the foot.
      expect((a.dy + last.dy) / 2, closeTo((116 + 840) / 2, .01));
      // The cards end 16 from the side, and it stands in those.
      final marks = find.ancestor(of: mark('A'), matching: find.byType(Column));
      expect(t.getSize(marks.first).width, inInclusiveRange(15, 16));
      expect(find.byType(RawScrollbar), findsNothing);
    }, variant: iPhone);

    testWidgets('a touch in $kind shows a section under the bar in the next '
        'frame', (t) async {
      await page(t, slivers: slivers);
      final under = headOf(t, 'A');
      for (final l in ['W', 'C', 'M', 'B', 'T']) {
        await touch(t, l);
        expect(headOf(t, l), closeTo(under, .1), reason: l);
        await t.pump(const Duration(milliseconds: 100));
        expect(headOf(t, l), closeTo(under, .1), reason: '$l later');
      }
    }, variant: iPhone);

    testWidgets('$kind under a large title goes to its head under the small '
        'one', (t) async {
      await page(t, slivers: slivers);
      final under = headOf(t, 'A');
      await page(t, slivers: slivers, large: true);
      expect(headOf(t, 'A'), greaterThan(under + 40));
      final before = t.getCenter(mark('A'));
      await touch(t, 'M');
      await t.pumpAndSettle();
      expect(headOf(t, 'M'), closeTo(under, .1));
      expect(t.getCenter(mark('A')), before, reason: 'the letters stay');
    }, variant: iPhone);
  }

  testWidgets('under a bar the letters needn\'t be told of it', (t) async {
    for (final large in [false, true]) {
      await page(t, large: large);
      final a = t.getCenter(mark('A')), under = headOf(t, 'A');
      await page(t, large: large, told: false);
      expect(t.getCenter(mark('A')), a);
      expect(headOf(t, 'A'), under);
      await touch(t, 'M');
      await t.pumpAndSettle();
      // As under the bar that has no large title.
      expect(headOf(t, 'M'), closeTo(large ? under - 52 : under, .1));
      expect(t.getCenter(mark('A')), a, reason: 'the letters stay');
      await t.pumpWidget(const SizedBox());
    }
  }, variant: iPhone);

  testWidgets('back at the first letter the title stays small', (t) async {
    // How much of a title there is to see: the large one is 34 points.
    double seen(double size) {
      final title = find.byElementPredicate(
        (e) =>
            e.widget is RichText &&
            (e.widget as RichText).text.toPlainText() == 'People' &&
            (e.renderObject! as RenderParagraph).text.style?.fontSize == size,
      );
      if (title.evaluate().isEmpty) return 0;
      return [
        for (final e
            in find
                .ancestor(of: title, matching: find.byType(FadeTransition))
                .evaluate())
          (e.widget as FadeTransition).opacity.value,
        for (final e
            in find
                .ancestor(of: title, matching: find.byType(Opacity))
                .evaluate())
          (e.widget as Opacity).opacity,
      ].fold(1, (a, b) => a * b);
    }

    for (final search in [false, true]) {
      await t.pumpWidget(const SizedBox());
      await page(t, large: true, search: search, stays: search);
      expect((seen(34), seen(17)), (1, 0));
      for (final l in ['M', 'A']) {
        await touch(t, l);
        await t.pumpAndSettle();
        expect((seen(34), seen(17)), (0, 1), reason: '$l, search: $search');
      }
      await t.drag(find.text('A row 0'), const Offset(0, 300));
      await t.pumpAndSettle();
      expect((seen(34), seen(17)), (1, 0), reason: 'pulled down');
    }
  }, variant: iPhone);

  testWidgets('among 5,000 of unequal height only those in sight are built', (
    t,
  ) async {
    t.view
      ..devicePixelRatio = dpr
      ..physicalSize = const Size(402, 874) * dpr;
    addTearDown(t.view.reset);
    var built = 0;
    await t.pumpWidget(
      GlassApp(
        home: GlassListIndex(
          padding: EdgeInsets.zero,
          child: CustomScrollView(
            slivers: [
              for (final (n, l) in all.split('').indexed)
                GlassSliverListSection<int>(
                  indexLabel: l,
                  header: Text('Head $l'),
                  items: List.generate(n.isEven ? 40 : 330, (i) => i),
                  itemBuilder: (context, i) {
                    built++;
                    return row(l, i);
                  },
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final top = headOf(t, 'A');
    for (final l in ['W', 'C', 'Q', 'B', 'X', 'M']) {
      built = 0;
      await touch(t, l);
      expect(headOf(t, l), closeTo(top, .1), reason: l);
      expect(find.text('$l row 0'), findsOneWidget);
      expect(built, lessThan(60), reason: l);
      await t.pump(const Duration(milliseconds: 300));
      expect(headOf(t, l), closeTo(top, .1), reason: '$l later');
    }
  }, variant: iPhone);

  testWidgets('a search under the title covers no head', (t) async {
    await page(t);
    final under = headOf(t, 'A');
    for (final large in [true, false]) {
      for (final stays in [true, false]) {
        await t.pumpWidget(const SizedBox());
        await page(t, large: large, search: true, stays: stays);
        for (final l in ['M', 'C', 'W', 'A']) {
          await touch(t, l);
          await t.pumpAndSettle();
          final field = find.byType(EditableText).hitTestable();
          final foot = field.evaluate().isEmpty ? 116 : t.getRect(field).bottom;
          expect(
            headOf(t, l),
            closeTo(stays ? under + 54 : under, .1),
            reason: '$l, large: $large, stays: $stays',
          );
          expect(headOf(t, l), greaterThan(foot), reason: l);
        }
      }
    }
  }, variant: iPhone);

  testWidgets('without a letter there is none, and the scroll bar is back', (
    t,
  ) async {
    await page(t, slivers: false, labelled: false);
    expect(mark('A'), findsNothing);
    expect(find.byType(GlassListIndex), findsNothing);
    await page(t, labelled: false);
    expect(mark('A'), findsNothing);
  }, variant: iPhone);

  testWidgets("with a Mac's sizes there is none", (t) async {
    await page(t, desktop: true);
    expect(mark('A'), findsNothing);
    expect(find.text('Head A'), findsOneWidget);
  }, variant: iPhone);

  testWidgets('larger text leaves the letters their size', (t) async {
    await page(t);
    final size = t.getSize(mark('A')), at = t.getCenter(mark('A'));
    await page(t, text: 2);
    expect(t.getSize(mark('A')), size);
    expect(t.getCenter(mark('A')), at);
  }, variant: iPhone);

  testWidgets('from right to left it stands at the left', (t) async {
    await page(t, way: TextDirection.rtl);
    expect(t.getCenter(mark('A')).dx, 7.5);
  }, variant: iPhone);

  testWidgets("on an iPad the letters stand as far apart as an iPad's", (
    t,
  ) async {
    t.view
      ..devicePixelRatio = 2
      ..physicalSize = const Size(834, 1210) * 2
      ..viewPadding = const FakeViewPadding(top: 64, bottom: 40)
      ..padding = const FakeViewPadding(top: 64, bottom: 40);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: GlassBarRoom(
          bar: const GlassNavigationBar(title: Text('People')),
          builder: (context, top) => GlassList(
            padding: EdgeInsets.only(top: top, bottom: 20),
            children: [
              for (final l in all.split(''))
                GlassListSection(
                  indexLabel: l,
                  header: Text('Head $l'),
                  children: [for (var i = 0; i < 3; i++) row(l, i)],
                ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final a = t.getCenter(mark('A')), last = t.getCenter(mark('#'));
    expect(834 - a.dx, closeTo(15, .1));
    expect(last.dy - a.dy, closeTo(26 * 24, .01));
    expect((a.dy + last.dy) / 2, closeTo((86 + 1190) / 2, .01));
    // The rows end where the touch begins, 30 from the side.
    final first = t.getRect(find.byType(GlassListRow).first);
    expect((first.left, first.right), (20, 804));
    final under = headOf(t, 'A');
    final finger = await t.startGesture(
      Offset(834 - 29, t.getCenter(mark('M')).dy),
    );
    await t.pump();
    await finger.up();
    expect(headOf(t, 'M'), closeTo(under, .1));
    // In 300 points an iPad shows seven letters and five dots, over 254.
    t.view.viewInsets = const FakeViewPadding(bottom: (1210 - 386) * 2);
    await t.pumpAndSettle();
    expect(t.getCenter(mark('A')).dy, closeTo(109, .01));
    expect(t.getCenter(mark('#')).dy, closeTo(363, .01));
  }, variant: iPhone);

  testWidgets('the keyboard moves it up', (t) async {
    await page(t);
    await page(t, keyboard: 328);
    double middle() =>
        (t.getCenter(mark('A')).dy + t.getCenter(mark('#')).dy) / 2;
    expect(middle(), closeTo((116 + 874 - 328) / 2, .01));
  }, variant: iPhone);

  testWidgets(
    'on a sheet it stands beside the list there, above the keyboard',
    (t) async {
      t.view
        ..devicePixelRatio = dpr
        ..physicalSize = const Size(402, 874) * dpr
        ..padding = const FakeViewPadding(top: 62 * dpr, bottom: 34 * dpr);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        GlassApp(
          home: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            content: (_) => GlassList(
              padding: EdgeInsets.zero,
              children: [
                for (final l in all.split('').take(12))
                  GlassListSection(
                    indexLabel: l,
                    header: Text('Head $l'),
                    children: [for (var i = 0; i < 8; i++) row(l, i)],
                  ),
              ],
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await t.pumpAndSettle();
      final list = find.byType(GlassList);
      double middle() =>
          (t.getCenter(mark('A')).dy + t.getCenter(mark('L')).dy) / 2;
      expect(middle(), closeTo(t.getCenter(list).dy, .5));
      t.view
        ..padding = const FakeViewPadding(top: 62 * dpr)
        ..viewInsets = const FakeViewPadding(bottom: 328 * dpr);
      await t.pumpAndSettle();
      final box = t.getRect(list), foot = box.bottom.clamp(0, 874 - 328);
      expect(middle(), closeTo((box.top + foot) / 2, .5));
      await touch(t, 'H');
      expect(headOf(t, 'H'), inInclusiveRange(box.top, box.top + 40));
    },
    variant: iPhone,
  );
}
