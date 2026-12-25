import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/row_exit.dart';

import 'scene.dart';

// A section that builds only the rows on the screen looks and moves as one that builds them all.
void main() {
  SceneBinding.instance;

  const size = Size(400, 480);
  final scroll = ScrollController();
  tearDownAll(scroll.dispose);

  // The rows that were built since it was last cleared.
  final built = <String>{};

  Widget row(String name) => Builder(
    builder: (context) {
      built.add(name);
      return GlassSwipeRow(
        endActions: [
          GlassSwipeAction(
            icon: const SizedBox.square(dimension: 20),
            label: 'Flag',
            onPressed: () {},
          ),
          GlassSwipeAction(
            icon: const SizedBox.square(dimension: 20),
            label: 'Delete',
            destructive: true,
            onPressed: () {},
          ),
        ],
        child: GlassListRow(
          title: Text(name),
          subtitle: name.endsWith('5')
              ? const Text('With a second line')
              : null,
          accessory: GlassRowAccessory.chevron,
          onTap: () {},
        ),
      );
    },
  );

  Widget page(
    List<String> names, {
    required bool lazily,
    Widget? header,
    Widget? footer,
    Widget Function(String name)? of,
    TextDirection way = TextDirection.ltr,
    Brightness brightness = Brightness.light,
    bool contrast = false,
    bool still = false,
    double text = 1,
    int? count,
    double cache = 250,
  }) {
    final each = of ?? row,
        ground = brightness == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFF2F2F7),
        // In a ListView what follows a section covers a last row that comes or goes; the one of slivers ends there itself.
        after = ColoredBox(
          color: ground,
          child: const SizedBox(height: 200, child: Text('After it')),
        );
    return stage(
      size: size,
      color: ground,
      brightness: brightness,
      way: way,
      contrast: contrast,
      text: text,
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Overlay.wrap(
            child: lazily
                ? CustomScrollView(
                    controller: scroll,
                    semanticChildCount: count,
                    scrollCacheExtent: ScrollCacheExtent.pixels(cache),
                    slivers: [
                      GlassSliverListSection<String>(
                        header: header,
                        footer: footer,
                        items: names,
                        itemBuilder: (context, name) => each(name),
                      ),
                      SliverToBoxAdapter(child: after),
                    ],
                  )
                : ListView(
                    controller: scroll,
                    children: [
                      GlassListSection(
                        header: header,
                        footer: footer,
                        children: [
                          for (final name in names)
                            KeyedSubtree(
                              key: ValueKey(name),
                              child: each(name),
                            ),
                        ],
                      ),
                      after,
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  List<String> many(int n) => [for (var i = 0; i < n; i++) 'Row $i'];
  const header = Text('Inbox'), footer = Text('Updated just now');

  // What [act] makes of the page with each kind of section, picture by picture.
  Future<void> same(
    WidgetTester t,
    Future<List<(Seen, double)>> Function(
      Widget Function(List<String> names) page,
    )
    act, {
    TextDirection way = TextDirection.ltr,
    Brightness brightness = Brightness.light,
    bool contrast = false,
    double text = 1,
    bool moving = false,
    Widget? head = header,
    Widget? foot = footer,
    Widget Function(String name)? of,
  }) async {
    await ready(t, size: size);
    final films = <List<(Seen, double)>>[];
    for (final lazily in [false, true]) {
      films.add(
        await act(
          (names) => page(
            names,
            lazily: lazily,
            header: head,
            footer: foot,
            of: of,
            way: way,
            brightness: brightness,
            contrast: contrast,
            text: text,
          ),
        ),
      );
      await t.pumpWidget(const SizedBox());
    }
    expect(films[0].length, films[1].length);
    for (final (i, (whole, end)) in films[0].indexed) {
      final (lazily, _) = films[1][i];
      if (!moving) {
        expect(lazily.changed(whole, by: 1), Rect.zero, reason: 'picture $i');
        continue;
      }
      // A last row is covered from the section's end in one and cut off there in the other: the points along that edge are mixed otherwise.
      final apart = lazily.changed(whole, by: 4);
      expect(
        apart == Rect.zero || apart.top > end - 5 && apart.bottom < end + 2,
        isTrue,
        reason: 'picture $i: $apart, the section ends at $end',
      );
    }
  }

  // A picture, and where the section ends in it.
  Future<(Seen, double)> shoot(WidgetTester t, [int milliseconds = 17]) async {
    final seen = await see(t, Duration(milliseconds: milliseconds));
    final after = find.text('After it');
    return (
      seen,
      after.evaluate().isEmpty ? double.infinity : t.getTopLeft(after).dy,
    );
  }

  for (final (what, n, head, foot) in [
    ('with a header and a footer', 5, true, true),
    ('without them', 5, false, false),
    ('of one row', 1, true, true),
    ('of none', 0, true, true),
    ('longer than the screen', 40, true, true),
  ]) {
    testWidgets('a section $what looks the same, scrolled too', (t) async {
      await same(t, head: head ? header : null, foot: foot ? footer : null, (
        page,
      ) async {
        await t.pumpWidget(page(many(n)));
        final film = [await shoot(t)];
        // How far a long one goes is only guessed until its end is built.
        for (final at
            in n < 40 ? <double>[] : [3.0, 30.0, 61.5, 700.0, 1700.0, 1900.0]) {
          scroll.jumpTo(at);
          film.add(await shoot(t));
        }
        return film;
      });
    });
  }

  for (final (what, way, brightness, contrast, text) in [
    ('right to left', TextDirection.rtl, Brightness.light, false, 1.0),
    ('in the dark', TextDirection.ltr, Brightness.dark, false, 1.0),
    (
      'in the dark with more contrast',
      TextDirection.ltr,
      Brightness.dark,
      true,
      1.0,
    ),
    ('with larger words', TextDirection.ltr, Brightness.light, false, 1.6),
  ]) {
    testWidgets('it looks the same $what', (t) async {
      await same(
        t,
        way: way,
        brightness: brightness,
        contrast: contrast,
        text: text,
        (page) async {
          await t.pumpWidget(page(many(12)));
          return [await shoot(t)];
        },
      );
    });
  }

  for (final (what, from, to) in [
    ('the first goes', [0, 1, 2, 3], [1, 2, 3]),
    ('one between two goes', [0, 1, 2, 3], [0, 1, 3]),
    ('the last goes', [0, 1, 2, 3], [0, 1, 2]),
    ('the last two go', [0, 1, 2, 3], [0, 1]),
    ('the only one goes', [0], <int>[]),
    ('one comes first', [1, 2], [0, 1, 2]),
    ('one comes last', [1, 2], [1, 2, 3]),
    ('two come between two others', [0, 3], [0, 1, 2, 3]),
    ('one comes into none', <int>[], [0]),
    ('one goes as another comes', [0, 1, 2], [0, 2, 3]),
    ('two change places', [0, 1, 2], [0, 2, 1]),
  ]) {
    testWidgets('its rows come and go the same: $what', (t) async {
      await same(t, moving: true, (page) async {
        await t.pumpWidget(page([for (final i in from) 'Row $i']));
        await shoot(t);
        await t.pumpWidget(page([for (final i in to) 'Row $i']));
        final film = [for (var i = 0; i < 8; i++) await shoot(t, 40)];
        await t.pump(const Duration(seconds: 2));
        return [...film, await shoot(t)];
      });
    });
  }

  testWidgets('a row taken back while it goes comes again from where it is', (
    t,
  ) async {
    await same(t, moving: true, (page) async {
      await t.pumpWidget(page(many(4)));
      await t.pumpWidget(page(['Row 0', 'Row 2', 'Row 3']));
      await shoot(t);
      await shoot(t, 60);
      await t.pumpWidget(page(many(4)));
      return [for (var i = 0; i < 6; i++) await shoot(t, 40)];
    });
  });

  for (final way in TextDirection.values) {
    testWidgets(
      'a row swiped aside shows the page, and one deleted is covered: $way',
      (t) async {
        await same(t, moving: true, way: way, (page) async {
          final film = <(Seen, double)>[];
          for (final (rows, name) in [
            (6, 'Row 0'),
            (6, 'Row 2'),
            (6, 'Row 5'),
            (1, 'Row 0'),
          ]) {
            await t.pumpWidget(page(many(rows)));
            await t.pump(const Duration(seconds: 1));
            await t.drag(
              find.text(name),
              Offset(way == TextDirection.ltr ? -120 : 120, 0),
            );
            await t.pump();
            await t.pump(const Duration(seconds: 1));
            film.add(await shoot(t));
            RowExit.swiped(t.element(find.text(name)));
            await t.pumpWidget(page([...many(rows)]..remove(name)));
            for (var i = 0; i < 5; i++) {
              film.add(await shoot(t, 40));
            }
            await t.pump(const Duration(seconds: 2));
            film.add(await shoot(t));
          }
          return film;
        });
      },
    );
  }

  testWidgets('a row that grows moves those under it the same', (t) async {
    final tall = ValueNotifier(false);
    addTearDown(tall.dispose);
    await same(
      t,
      of: (name) => name != 'Row 1'
          ? row(name)
          : ValueListenableBuilder(
              valueListenable: tall,
              builder: (context, tall, _) =>
                  SizedBox(height: tall ? 130 : 40, child: Text(name)),
            ),
      (page) async {
        tall.value = false;
        await t.pumpWidget(page(many(5)));
        final film = [await shoot(t)];
        tall.value = true;
        return [...film, await shoot(t)];
      },
    );
  });

  // How far down [name]'s row stands.
  double top(WidgetTester t, String name) => t.getTopLeft(find.text(name)).dy;
  bool open(WidgetTester t, String name) =>
      RowExit.of(t.element(find.text(name)))!.aside != null;

  testWidgets(
    'only the rows on the screen are built, and those that stand not again as another goes',
    (t) async {
      await ready(t, size: size);
      built.clear();
      final names = many(5000);
      await t.pumpWidget(page(names, lazily: true, header: header));
      expect(built.length, inInclusiveRange(8, 20));
      scroll.jumpTo(1500);
      await t.pump();
      expect(built.length, inInclusiveRange(16, 45));
      scroll.jumpTo(0);
      await t.pump();
      await t.pumpWidget(
        page([...names]..remove('Row 2'), lazily: true, header: header),
      );
      built.clear();
      await t.pump(const Duration(milliseconds: 40));
      await t.pump(const Duration(milliseconds: 40));
      // One may come on the screen from under it.
      expect(built.length, lessThan(3));
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'rows outside the screen, and very many new ones, are there or gone at once',
    (t) async {
      await ready(t, size: size);
      final names = many(300);
      await t.pumpWidget(page(names, lazily: true));
      final fourth = top(t, 'Row 3');
      built.clear();
      await t.pumpWidget(page(names.sublist(0, 200), lazily: true));
      expect(t.binding.transientCallbackCount, 0);
      final more = [for (var i = 0; i < 80; i++) 'New $i'];
      await t.pumpWidget(
        page([...names.take(3), ...more, ...names.skip(3)], lazily: true),
      );
      expect(t.binding.transientCallbackCount, 0);
      expect(top(t, 'New 0'), fourth);
      expect(built.length, lessThan(60));
      // With no animations every row moves at once.
      await t.pumpWidget(page(names, lazily: true, still: true));
      await t.pumpWidget(
        page([...names]..remove('Row 1'), lazily: true, still: true),
      );
      expect(t.binding.transientCallbackCount, 0);
      expect(find.text('Row 1'), findsNothing);
    },
  );

  testWidgets('one row is open at a time, and it closes as the list scrolls', (
    t,
  ) async {
    await ready(t, size: size);
    await t.pumpWidget(page(many(300), lazily: true));
    await t.drag(find.text('Row 1'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(open(t, 'Row 1'), isTrue);
    // As in every list, the next touch on another row only closes the open one.
    await t.drag(find.text('Row 3'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect([open(t, 'Row 1'), open(t, 'Row 3')], [false, false]);
    await t.drag(find.text('Row 3'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(open(t, 'Row 3'), isTrue);
    await t.drag(find.text('Row 5'), const Offset(0, -60));
    await t.pumpAndSettle();
    expect(open(t, 'Row 3'), isFalse);
    // Taken off the screen without a finger it isn't told to close, and comes back closed.
    await t.drag(find.text('Row 3'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(open(t, 'Row 3'), isTrue);
    scroll.jumpTo(5000);
    await t.pump();
    expect(find.text('Row 3', skipOffstage: false), findsNothing);
    scroll.jumpTo(0);
    await t.pumpAndSettle();
    expect(open(t, 'Row 3'), isFalse);
    // And another opens.
    await t.drag(find.text('Row 2'), const Offset(-120, 0));
    await t.pumpAndSettle();
    expect(open(t, 'Row 2'), isTrue);
  });

  testWidgets(
    'a row deleted by its action goes, and the one after it stands there and answers',
    (t) async {
      await ready(t, size: size);
      var names = many(100);
      late StateSetter set;
      final tapped = <String>[];
      await t.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return page(
              names,
              lazily: true,
              of: (name) => GlassSwipeRow(
                endActions: [
                  GlassSwipeAction(
                    icon: const SizedBox.square(dimension: 20),
                    label: 'Delete',
                    destructive: true,
                    onPressed: () =>
                        set(() => names = [...names]..remove(name)),
                  ),
                ],
                child: GlassListRow(
                  title: Text(name),
                  onTap: () => tapped.add(name),
                ),
              ),
            );
          },
        ),
      );
      final at = top(t, 'Row 2');
      await t.drag(find.text('Row 2'), const Offset(-100, 0));
      await t.pumpAndSettle();
      await t.tapAt(Offset(size.width - 50, at + 10));
      await t.pumpAndSettle();
      expect(find.text('Row 2'), findsNothing);
      expect(top(t, 'Row 3'), moreOrLessEquals(at));
      await t.tap(find.text('Row 3'));
      await t.pumpAndSettle();
      expect(tapped, ['Row 3']);
    },
  );

  testWidgets(
    'a row with the text cursor in it stays while it is out of sight',
    (t) async {
      await ready(t, size: size);
      final words = TextEditingController();
      addTearDown(words.dispose);
      await t.pumpWidget(
        page(
          many(300),
          lazily: true,
          of: (name) =>
              name == 'Row 1' ? GlassTextField(controller: words) : row(name),
        ),
      );
      await t.tap(find.byType(GlassTextField));
      await t.pump();
      scroll.jumpTo(5000);
      await t.pumpAndSettle();
      t.testTextInput.enterText('still here');
      await t.pump();
      expect(words.text, 'still here');
      // Its row goes from the list, and others come and go, while it is kept.
      await t.pumpWidget(page(many(300).sublist(2), lazily: true));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'a screen reader is told which rows of how many are on the screen',
    (t) async {
      final handle = t.ensureSemantics();
      await ready(t, size: size);
      await t.pumpWidget(
        page(many(300), lazily: true, count: 300, header: header, cache: 0),
      );
      SemanticsNode list() {
        SemanticsNode? found;
        void look(SemanticsNode node) {
          if (node.scrollChildCount != null) found = node;
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(
          t.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
        );
        return found!;
      }

      expect(list().scrollChildCount, 300);
      expect(
        t.getSemantics(find.text('Inbox')).flagsCollection.isHeader,
        isTrue,
      );
      // Fifty rows down, and one of those above it gone.
      await t.pumpWidget(
        page(
          [...many(300)]..remove('Row 3'),
          lazily: true,
          count: 299,
          header: header,
          cache: 0,
        ),
      );
      await t.pump();
      int place(String name) {
        SemanticsNode? node = t.getSemantics(find.text(name));
        while (node != null && node.indexInParent == null) {
          node = node.parent;
        }
        return node!.indexInParent!;
      }

      // The row that goes isn't counted, though it still shows.
      expect(find.text('Row 3'), findsOneWidget);
      expect([place('Row 2'), place('Row 4')], [2, 3]);
      await t.pumpAndSettle();
      expect([place('Row 2'), place('Row 4')], [2, 3]);
      scroll.jumpTo(4000);
      await t.pumpAndSettle();
      expect(list().scrollIndex, greaterThan(60));
      handle.dispose();
    },
  );

  testWidgets('the keyboard goes down the rows, and the list follows', (
    t,
  ) async {
    await ready(t, size: size);
    await t.pumpWidget(page(many(100), lazily: true, header: header));
    for (var i = 0; i < 14; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
    }
    expect(scroll.offset, greaterThan(100));
    expect(top(t, 'Row 13'), inInclusiveRange(0, size.height - 20));
  });

  // The first thing [page] is told off for.
  Future<String> wrong(WidgetTester t, Widget page) async {
    final said = <String>[], was = FlutterError.onError;
    FlutterError.onError = (error) => said.add('${error.exception}');
    await t.pumpWidget(page);
    FlutterError.onError = was;
    return said.first;
  }

  testWidgets('it says so when two items have the same key', (t) async {
    await ready(t, size: size);
    expect(
      await wrong(t, page(['Ana', 'Ben', 'Ana'], lazily: true)),
      contains('the same key'),
    );
  });

  testWidgets('it says that its scroll view has to go down', (t) async {
    await ready(t, size: size);
    final list = CustomScrollView(
      reverse: true,
      slivers: [
        GlassSliverListSection<String>(
          items: many(3),
          itemBuilder: (context, name) => row(name),
        ),
      ],
    );
    expect(await wrong(t, stage(size: size, list)), contains('goes down'));
  });
}
