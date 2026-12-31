import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A large title in the row of the bar's buttons, as in Apple's Music and App Store: the page starts right under the row.
void main() {
  setUpAll(loadGlass);

  late ScrollController scroll;
  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  GlassButtonGroup keys(List<String> names) => GlassButtonGroup(
    items: [
      for (final name in names)
        GlassBarItem(
          icon: const SizedBox.square(dimension: 20),
          semanticLabel: name,
          onPressed: () {},
        ),
    ],
  );

  double? top;
  Future<void> show(
    WidgetTester t, {
    String title = 'Walks',
    String? subtitle,
    double wide = 402,
    double scale = 1,
    TextDirection way = TextDirection.ltr,
    bool inRow = true,
    bool search = false,
    bool hides = false,
    List<Widget> leading = const [],
    List<Widget>? trailing,
  }) async {
    t.view
      ..physicalSize = Size(wide, 874) * 3
      ..devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
              padding: const EdgeInsets.only(top: 62, bottom: 34),
              viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: Directionality(
              textDirection: way,
              child: GlassBarRoom(
                bar: GlassNavigationBar(
                  title: Text(title),
                  subtitle: subtitle == null ? null : Text(subtitle),
                  large: true,
                  titleInRow: inRow,
                  controller: scroll,
                  leading: leading,
                  trailing:
                      trailing ??
                      [
                        keys(['Filter', 'Select']),
                        keys(['Add']),
                      ],
                  search: search ? const GlassToolbarSearch() : null,
                  searchStays: search,
                  hidesOnScroll: hides,
                ),
                builder: (context, room) {
                  top = room;
                  return ListView(
                    controller: scroll,
                    padding: EdgeInsets.only(top: room),
                    children: [
                      for (var i = 0; i < 80; i++)
                        SizedBox(height: 68, child: Text('Row $i')),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // The large title is the first of the two.
  Finder large(String title) => find.text(title).first;
  Finder small(String title) => find.text(title).last;
  double seen(WidgetTester t, Finder title) {
    var seen = 1.0;
    t.element(title).visitAncestorElements((e) {
      if (e.widget case Opacity(:final opacity)) seen *= opacity;
      if (e.widget case FadeTransition(:final opacity)) seen *= opacity.value;
      return e.widget is! GlassNavigationBar;
    });
    return seen;
  }

  testWidgets(
    'it stands in the middle of the row, at the start, and the page starts under the row',
    (t) async {
      await show(t);
      final title = t.getRect(large('Walks')),
          add = t.getRect(find.byType(GlassButtonGroup).last);
      expect(title.center.dy, moreOrLessEquals(add.center.dy, epsilon: .5));
      expect(title.left, moreOrLessEquals(16, epsilon: .5));
      expect(top, 62 + 54);
      await show(t, inRow: false);
      expect(t.getRect(large('Walks')).top, greaterThan(62 + 44));
      expect(top, greaterThan(62 + 54 + 40));
      await show(t, way: TextDirection.rtl);
      expect(
        t.getRect(large('Walks')).right,
        moreOrLessEquals(402 - 16, epsilon: .5),
      );
    },
  );

  testWidgets('over a subtitle it is 22 points, and the two fit the row', (
    t,
  ) async {
    await show(t, subtitle: '12 km');
    double size(Finder words) => t
        .widget<RichText>(
          find.descendant(of: words, matching: find.byType(RichText)),
        )
        .text
        .style!
        .fontSize!;
    final title = large('Walks'), under = find.text('12 km').first;
    expect((size(title), size(under)), (22, 11));
    // The two boxes are 40 high in the middle of the row's 44, the lower a point into the upper.
    expect(t.getRect(title).top, moreOrLessEquals(64, epsilon: .01));
    expect(t.getRect(under).top, t.getRect(title).bottom - 1);
    expect(t.getRect(under).bottom, moreOrLessEquals(103, epsilon: .01));
    expect(t.getRect(under).left, t.getRect(title).left);
    expect(top, 62 + 54);
    // Scrolled, both give way to the small ones, and come back at the top.
    scroll.jumpTo(40);
    await t.pumpAndSettle();
    expect(seen(t, title), 0);
    expect(seen(t, under), 0);
    expect(seen(t, small('Walks')), 1);
    expect((size(small('Walks')), size(find.text('12 km').last)), (15, 12));
    scroll.jumpTo(0);
    await t.pumpAndSettle();
    expect(seen(t, title), 1);
    expect(seen(t, under), 1);
    await show(t);
    expect(size(large('Walks')), 34);
  });

  testWidgets('a long title over a subtitle is drawn smaller alone', (t) async {
    const long = 'Walks along the northern coast in spring',
        many =
            '12 km in all, with a stop at the lighthouse and one at the mill';
    double high(String words) => t.getRect(large(words)).height;
    await show(t, subtitle: '12 km');
    final (title, under) = (high('Walks'), high('12 km'));
    // A long subtitle is cut, and the title over it stays as it is.
    await show(t, subtitle: many);
    expect((high('Walks'), high(many)), (title, under));
    await show(t, title: long, subtitle: '12 km');
    expect(high(long), inInclusiveRange(title * .6, title - 1));
    expect(high('12 km'), under);
    expect(
      t.getRect(large('12 km')).bottom,
      moreOrLessEquals(103, epsilon: .01),
    );
  });

  testWidgets(
    'with larger text the lines in the row grow by 4 points at the most',
    (t) async {
      double drawn(String words) {
        final text = t.renderObject<RenderParagraph>(
          find.descendant(of: large(words), matching: find.byType(RichText)),
        );
        return text.textScaler.scale(text.text.style!.fontSize!);
      }

      for (final (scale, more) in [
        (.8, 0.0),
        (19 / 17, 2.0),
        (21 / 17, 4.0),
        (53 / 17, 4.0),
      ]) {
        await show(t, scale: scale);
        expect(drawn('Walks'), moreOrLessEquals(34 + more, epsilon: .01));
        await show(t, scale: scale, subtitle: '12 km');
        expect(drawn('Walks'), moreOrLessEquals(22 + more, epsilon: .01));
        expect(drawn('12 km'), moreOrLessEquals(11 + more, epsilon: .01));
      }
    },
  );

  testWidgets('after a button at the start it stands beside that', (t) async {
    await show(
      t,
      leading: [
        keys(['Back']),
      ],
    );
    final back = t.getRect(find.byType(GlassButtonGroup).first);
    expect(
      t.getRect(large('Walks')).left,
      greaterThanOrEqualTo(back.right + 8),
    );
  });

  for (final way in TextDirection.values) {
    for (final wide in const [320.0, 375.0]) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets(
          'a long title keeps off three buttons, ${wide.round()} wide, ${way.name}, text at $scale',
          (t) async {
            const title = 'Walks along the northern coast in spring';
            await show(t, title: title, wide: wide, way: way, scale: scale);
            final box = t.getRect(large(title));
            final groups = [
              for (final e in find.byType(GlassButtonGroup).evaluate())
                t.getRect(find.byWidget(e.widget)),
            ];
            for (final group in groups) {
              if (way == TextDirection.ltr) {
                expect(box.right, lessThanOrEqualTo(group.left - 8));
              } else {
                expect(box.left, greaterThanOrEqualTo(group.right + 8));
              }
            }
            expect(box.width, greaterThan(40));
            expect(t.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets(
    'it stays where it is and fades into the small one once the page leaves its top',
    (t) async {
      await show(t);
      final rest = t.getRect(large('Walks'));
      void both(double one, double other, {double within = .001}) {
        expect(seen(t, large('Walks')), moreOrLessEquals(one, epsilon: within));
        expect(
          seen(t, small('Walks')),
          moreOrLessEquals(other, epsilon: within),
        );
        expect(t.getRect(large('Walks')), rest);
      }

      both(1, 0);
      scroll.jumpTo(3);
      await t.pumpAndSettle();
      both(1, 0);
      scroll.jumpTo(6);
      await t.pump();
      both(1, 0);
      await t.pump(const Duration(milliseconds: 80));
      both(.5, .5, within: .05);
      await t.pump(const Duration(milliseconds: 170));
      both(0, 1);
      scroll.jumpTo(300);
      await t.pumpAndSettle();
      both(0, 1);
      // Back at the top, the other way round.
      scroll.jumpTo(3);
      await t.pump();
      both(0, 1);
      await t.pump(const Duration(milliseconds: 80));
      both(.5, .5, within: .05);
      await t.pump(const Duration(milliseconds: 170));
      both(1, 0);
    },
  );

  testWidgets('faded, it leaves touches to what has gone under it', (t) async {
    await show(
      t,
      trailing: [
        keys(['Add']),
      ],
    );
    final at = t.getCenter(large('Walks'));
    bool taken() => t
        .hitTestOnBinding(at)
        .path
        .any((entry) => entry.target == t.renderObject(large('Walks')));
    expect(taken(), isTrue);
    scroll.jumpTo(40);
    await t.pumpAndSettle();
    expect(taken(), isFalse);
  });

  testWidgets('it stays there while the page is pulled down', (t) async {
    await show(t);
    final rest = t.getRect(large('Walks')).top,
        row = t.getRect(find.text('Row 0')).top;
    final finger = await t.startGesture(const Offset(200, 300));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(0, 16));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(t.getRect(find.text('Row 0')).top, greaterThan(row + 40));
    expect(t.getRect(large('Walks')).top, rest);
    expect(seen(t, large('Walks')), 1);
    await finger.up();
    await t.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'the small one stands in the middle, or at the start beside three buttons',
    (t) async {
      Future<Rect> scrolled(
        List<Widget> trailing, {
        String title = 'Walks',
      }) async {
        await show(t, title: title, trailing: trailing);
        scroll.jumpTo(100);
        await t.pumpAndSettle();
        final at = t.getRect(small(title));
        scroll.jumpTo(0);
        await t.pumpAndSettle();
        return at;
      }

      final add = keys(['Add']);
      expect(
        (await scrolled([])).center.dx,
        moreOrLessEquals(201, epsilon: .5),
      );
      expect(
        (await scrolled([add])).center.dx,
        moreOrLessEquals(201, epsilon: .5),
      );
      expect(
        (await scrolled([
          keys(['Filter', 'Select']),
          add,
        ])).left,
        moreOrLessEquals(16, epsilon: .5),
      );
      expect(
        (await scrolled([add], title: 'Walks along the coast in spring')).left,
        moreOrLessEquals(16, epsilon: .5),
      );
    },
  );

  testWidgets('a long title is drawn at six tenths of its size at the least', (
    t,
  ) async {
    double size(String title) {
      final box = t.renderObject<RenderBox>(large(title));
      return box.localToGlobal(Offset(0, box.size.height)).dy -
          box.localToGlobal(Offset.zero).dy;
    }

    await show(t);
    final full = size('Walks');
    const long = 'Walks along the northern coast in spring and in summer';
    await show(t, title: long);
    expect(size(long), moreOrLessEquals(full * .6, epsilon: .1));
    // It ends 12 before the buttons.
    expect(
      t.getRect(large(long)).right,
      lessThanOrEqualTo(
        t.getRect(find.byType(GlassButtonGroup).first).left - 11.5,
      ),
    );
  });

  testWidgets('in a bar that hides on scroll it comes back with the bar', (
    t,
  ) async {
    await show(t, hides: true);
    await t.dragFrom(const Offset(200, 700), const Offset(0, -400));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(200));
    expect(large('Walks').hitTestable(), findsNothing);
    await t.dragFrom(const Offset(200, 300), const Offset(0, 100));
    await t.pumpAndSettle();
    expect(scroll.offset, greaterThan(100));
    expect(
      t.getRect(large('Walks')).center.dy,
      moreOrLessEquals(84, epsilon: 1),
    );
    expect(seen(t, large('Walks')), 1);
    expect(seen(t, small('Walks')), 0);
  });

  testWidgets(
    'a search that stays is 10 under the row, at rest and once the page has scrolled',
    (t) async {
      await show(t, search: true);
      Rect field() => t.getRect(
        find
            .ancestor(
              of: find.byType(EditableText),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      double fill() =>
          ((t
                          .widget<DecoratedBox>(
                            find
                                .ancestor(
                                  of: find.byType(EditableText),
                                  matching: find.byType(DecoratedBox),
                                )
                                .last,
                          )
                          .decoration
                      as ShapeDecoration)
                  .color!)
              .a;
      expect(field().top, moreOrLessEquals(62 + 54, epsilon: .5));
      expect(field().height, moreOrLessEquals(44, epsilon: .5));
      expect(top, 62 + 54 + 54);
      expect(fill(), greaterThan(0));
      scroll.jumpTo(200);
      await t.pumpAndSettle();
      expect(field().top, moreOrLessEquals(62 + 54, epsilon: .5));
      expect(fill(), 0);
      scroll.jumpTo(0);
      await t.pumpAndSettle();
      expect(fill(), greaterThan(0));
    },
  );
}
