import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart'
    show
        RawListSelection,
        RawListSelectionItem,
        RawMeterPart,
        RawPartsMeterBar,
        RawPlatformScope,
        RawTreeController;

import 'scene.dart';

void _no(double _) {}

// Where the keyboard's ring lies with a Mac's sizes on a part with neighbours: whole, and on none of them.
void main() {
  SceneBinding.instance;
  const window = Size(700, 460);

  Future<void> show(
    WidgetTester t,
    Widget child, {
    TargetPlatform platform = TargetPlatform.macOS,
  }) async {
    await ready(t, size: window);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: stage(
          Overlay.wrap(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(padding: const EdgeInsets.all(40), child: child),
            ),
          ),
          color: const Color(0xFFFFFFFF),
          size: window,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // Goes on with Tab, or with [then] from there, until the keyboard is on [what].
  Future<void> go(
    WidgetTester t,
    Finder what, {
    LogicalKeyboardKey? then,
  }) async {
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    for (var i = 0; i < 6 && !Focus.of(t.element(what)).hasFocus; i++) {
      await t.sendKeyEvent(then ?? LogicalKeyboardKey.tab);
      await t.pump();
    }
    expect(Focus.of(t.element(what)).hasFocus, isTrue);
    await t.pump(const Duration(milliseconds: 400));
  }

  // What has changed once it is there.
  Future<Rect> ringed(
    WidgetTester t,
    Finder what, {
    LogicalKeyboardKey? then,
  }) async {
    final rest = await see(t);
    await go(t, what, then: then);
    return (await see(t)).changed(rest);
  }

  void lies(Rect ring, Rect part) {
    expect(ring.left, closeTo(part.left, 1));
    expect(ring.top, closeTo(part.top, 1));
    expect(ring.right, closeTo(part.right, 1));
    expect(ring.bottom, closeTo(part.bottom, 1));
  }

  testWidgets('within a row, whose neighbours have a ground of their own', (
    t,
  ) async {
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassAnimatedRows<String>(
          items: const ['Passport', 'Charger', 'Book'],
          background: const Color(0xFFFFFFFF),
          itemBuilder: (context, item) =>
              GlassListRow(title: Text(item), onTap: () {}),
        ),
      ),
    );
    final row = t.getRect(find.widgetWithText(GlassListRow, 'Charger'));
    lies(await ringed(t, find.text('Charger')), row);
  });

  testWidgets("within a table's row, off the words of an open one", (t) async {
    await show(
      t,
      SizedBox(
        width: 500,
        height: 300,
        child: GlassTable(
          columns: const [
            GlassTableColumn(label: Text('Order')),
            GlassTableColumn(label: Text('Total')),
          ],
          rows: [
            for (final id in ['A-104', 'A-105'])
              GlassTableRow(
                cells: [Text(id), const Text('12')],
                detail: const Text('Two field guides'),
                expanded: id == 'A-104',
                onExpansionChanged: (_) {},
              ),
          ],
        ),
      ),
    );
    final words = t.getRect(find.text('Two field guides'));
    final ring = await ringed(t, find.text('A-104'));
    expect(ring.isEmpty, isFalse);
    expect(ring.bottom, lessThan(words.top));
  });

  testWidgets('none on the accent of the one row the arrows choose, as in a '
      'sidebar', (t) async {
    bool shown(String name) => t
        .widget<Ring>(
          find.ancestor(of: find.text(name), matching: find.byType(Ring)).first,
        )
        .shown;

    var chosen = 'Charger';
    final list = StatefulBuilder(
      builder: (context, setState) => SizedBox(
        width: 400,
        child: RawListSelection<String>(
          values: const ['Passport', 'Charger', 'Book'],
          selected: {chosen},
          onChanged: (now) => setState(() => chosen = now.single),
          child: GlassListSection(
            children: [
              for (final item in ['Passport', 'Charger', 'Book'])
                RawListSelectionItem<String>(
                  value: item,
                  builder: (context, row) => GlassListRow(
                    title: Text(item),
                    selected: row.selected,
                    focusNode: row.focusNode,
                    onTap: row.press,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await show(t, list);
    await go(t, find.text('Charger'));
    expect(shown('Charger'), isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump(const Duration(milliseconds: 400));
    expect(chosen, 'Book');
    expect(shown('Book'), isFalse);

    // A row that a Tab of its own reaches has it, chosen or not.
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassListSection(
          children: [
            GlassListRow(
              title: const Text('Alone'),
              selected: true,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
    await go(t, find.text('Alone'));
    expect(shown('Alone'), isTrue);

    // In a table one chosen row has none, and of several the keyboard's does.
    var keys = <LocalKey>{const ValueKey(0)};
    await show(
      t,
      StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 500,
          height: 300,
          child: GlassTable(
            columns: const [
              GlassTableColumn(label: Text('Order')),
              GlassTableColumn(label: Text('Total')),
            ],
            multipleSelection: true,
            selected: keys,
            onSelectionChanged: (now) => setState(() => keys = now),
            rows: [
              for (var i = 0; i < 3; i++)
                GlassTableRow(
                  key: ValueKey(i),
                  cells: [Text('order $i'), const Text('12')],
                ),
            ],
          ),
        ),
      ),
    );
    await go(t, find.text('order 0'));
    expect(shown('order 0'), isFalse);
    await t.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await t.pump(const Duration(milliseconds: 400));
    expect(keys, hasLength(2));
    expect(shown('order 1'), isTrue);
  });

  testWidgets("within a sidebar's place", (t) async {
    await show(
      t,
      SizedBox(
        width: 300,
        height: 340,
        child: GlassSidebar<int>(
          value: 0,
          onChanged: (_) {},
          sections: const [
            GlassSidebarSection(
              items: [
                GlassSidebarItem(
                  value: 0,
                  icon: SizedBox(),
                  label: Text('Home'),
                ),
                GlassSidebarItem(
                  value: 1,
                  icon: SizedBox(),
                  label: Text('Search'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    final home = t.getRect(
      find
          .ancestor(of: find.text('Home'), matching: find.byType(DecoratedBox))
          .first,
    );
    await go(t, find.text('Search'), then: LogicalKeyboardKey.arrowDown);
    final there = await see(t),
        fill = there.colour(home.center),
        foot = home.bottomCenter + const Offset(40, 0);
    expect(there.colour(foot - const Offset(0, .5)), fill);
    expect(there.colour(foot - const Offset(0, 2.5)), fill);
    expect(there.colour(foot + const Offset(0, 1.5)), isNot(fill));
  });

  testWidgets("within a rail's place, off the name over it", (t) async {
    await show(
      t,
      SizedBox(
        height: 300,
        child: GlassTabBar.rail(
          index: 0,
          onChanged: (_) {},
          tabs: const [
            GlassTab(label: 'Home', icon: SizedBox.square(dimension: 20)),
            GlassTab(label: 'Search', icon: SizedBox.square(dimension: 20)),
          ],
        ),
      ),
    );
    final name = t.getRect(find.text('Home').first);
    final ring = await ringed(
      t,
      find.text('Search').first,
      then: LogicalKeyboardKey.arrowDown,
    );
    expect(ring.isEmpty, isFalse);
    expect(ring.top, greaterThanOrEqualTo(name.bottom));
  });

  testWidgets('round the wash of a link with a card, the card over it', (
    t,
  ) async {
    await show(
      t,
      Padding(
        padding: const EdgeInsets.only(top: 200, left: 200),
        child: GlassHoverCard(
          onPressed: () {},
          content: (context) => const SizedBox(width: 160, height: 60),
          child: const Text('Mara Chen'),
        ),
      ),
    );
    final words = t.getRect(find.text('Mara Chen'));
    final ring = await ringed(t, find.text('Mara Chen'));
    expect(ring.left, closeTo(words.left - 3 - 3.5, 1));
    expect(ring.right, closeTo(words.right + 3 + 3.5, 1));
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    // The card's tail ends where the ring begins: over the middle of the words the ring is as blue as beside it.
    final there = await see(t), y = words.top - 4 - 1.5;
    expect(
      there.colour(Offset(words.center.dx, y)),
      there.colour(Offset(words.left + 6, y)),
    );
  });

  // The words are solid boxes here: what changes on them would lie on letters.
  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    for (final (name, part) in [
      ('a link', GlassLink(onPressed: () {}, child: const Text('Trail notes'))),
      (
        "a hover card's link",
        GlassHoverCard(
          onPressed: () {},
          content: (context) => const SizedBox(width: 160, height: 60),
          child: const Text('Trail notes'),
        ),
      ),
    ]) {
      testWidgets('beside the words of $name, ${platform.name}', (t) async {
        await show(
          t,
          Padding(
            padding: const EdgeInsets.only(top: 200, left: 200),
            child: part,
          ),
          platform: platform,
        );
        final words = t.getRect(find.text('Trail notes')), rest = await see(t);
        await go(t, find.text('Trail notes'));
        final now = await see(t);
        // But for the corners, which the ring rounds and letters don't reach.
        for (final at in [
          for (var x = words.left + 6; x < words.right - 6; x += 3) ...[
            Offset(x, words.top + .5),
            Offset(x, words.bottom - .5),
          ],
          for (var y = words.top + 5; y < words.bottom - 5; y++) ...[
            Offset(words.left + .5, y),
            Offset(words.right - .5, y),
          ],
        ]) {
          expect(now.at(at), closeTo(rest.at(at), 5), reason: '$at in $words');
        }
        expect(now.changed(rest).top, lessThan(words.top));
      });
    }

    testWidgets("within a card's row a field lies in, ${platform.name}", (
      t,
    ) async {
      await show(
        t,
        const SizedBox(
          width: 400,
          child: GlassListSection(
            margin: EdgeInsets.zero,
            children: [
              GlassTextField(
                hintText: 'Name',
                fieldStyle: GlassTextFieldStyle.plain,
              ),
            ],
          ),
        ),
        platform: platform,
      );
      final row = t.getRect(find.byType(GlassTextField)), rest = await see(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      lies((await see(t)).changed(rest), row);
    });
  }

  // On a touch screen it is drawn within its outline, so for a part that draws to its edge the outline lies further out.
  for (final (name, part, stop) in [
    (
      'the lines of a ruler',
      const GlassRulerPicker(value: 68, min: 40, max: 120, onChanged: _no),
      () => find.byType(GlassRulerPicker),
    ),
    (
      'the parts of a meter',
      const GlassMeter.parts(
        parts: [RawMeterPart('Photos', 84), RawMeterPart('Videos', 62)],
        semanticLabel: 'Storage',
        total: 256,
      ),
      () => find.byType(RawPartsMeterBar),
    ),
  ]) {
    testWidgets('round $name on a touch screen', (t) async {
      await show(
        t,
        Padding(
          padding: const EdgeInsets.only(top: 120, left: 40),
          child: SizedBox(width: 400, child: part),
        ),
        platform: TargetPlatform.iOS,
      );
      final box = t.getRect(stop()), rest = await see(t);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 600));
      final now = await see(t);
      // Blue out of the part at its foot and at both ends, and as before along its own edge.
      bool blue(Offset at) =>
          now.colour(at)[2] - now.colour(at)[0] > 60 &&
          rest.colour(at)[2] - rest.colour(at)[0] < 20;
      expect(
        blue(Offset(box.center.dx, box.bottom + Ring.within - .5)),
        isTrue,
      );
      expect(blue(Offset(box.left - Ring.within + .5, box.center.dy)), isTrue);
      expect(blue(Offset(box.right + Ring.within - .5, box.center.dy)), isTrue);
      for (var x = box.left + 6; x < box.right - 6; x += 5) {
        expect(blue(Offset(x, box.bottom - .5)), isFalse, reason: '$x');
      }
    });
  }

  for (final way in TextDirection.values) {
    testWidgets("on the band of a wheel alone, ${way.name}", (t) async {
      await show(
        t,
        Directionality(
          textDirection: way,
          child: SizedBox(
            width: 320,
            child: GlassPicker(
              items: [for (var i = 1; i < 31; i++) '$i'],
              value: 11,
              onChanged: (_) {},
            ),
          ),
        ),
        platform: TargetPlatform.iOS,
      );
      final wheel = t.getRect(find.byType(GlassPicker)), rest = await see(t);
      // The band's grey ends where the page's white starts.
      double end(int step) {
        var x = wheel.center.dx + 60 * step;
        while (rest.at(Offset(x, wheel.center.dy)) < 253) {
          x += step;
        }
        return x;
      }

      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump(const Duration(milliseconds: 400));
      final ring = (await see(t)).changed(rest);
      expect(ring.left, closeTo(end(-1), 1.5));
      expect(ring.right, closeTo(end(1), 1.5));
    });
  }

  testWidgets('round the eye of a password on a touch screen', (t) async {
    await show(
      t,
      const SizedBox(width: 300, child: GlassPasswordField(hintText: 'Key')),
      platform: TargetPlatform.iOS,
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump(const Duration(milliseconds: 400));
    final rest = await see(t);
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump(const Duration(milliseconds: 400));
    final eye = t.getRect(find.bySemanticsLabel('Show password')),
        now = await see(t);
    // Beside the eye's corners the field is as without the ring.
    final corner = [
      for (var x = eye.center.dx - 13; x < eye.center.dx + 13; x++)
        if (rest.at(Offset(x, eye.center.dy)) < 150) x,
    ];
    expect(corner, isNotEmpty);
    for (final x in [corner.first - 1.5, corner.last + 1.5]) {
      final at = Offset(x, eye.center.dy);
      expect(now.at(at), closeTo(rest.at(at), 6));
    }
  });

  testWidgets('in the place of the dashes of a drop zone', (t) async {
    await show(
      t,
      SizedBox(
        width: 400,
        child: GlassFileDrop(label: const Text('Files'), onChoose: () {}),
      ),
    );
    final box = t.getRect(find.byType(GlassFileDrop));
    double darkest(Seen seen) =>
        [for (var x = 0.0; x < 40; x++) seen.at(box.topCenter + Offset(x, .8))]
            .reduce((a, b) => a < b ? a : b);
    expect(darkest(await see(t)), lessThan(225));
    await ringed(t, find.text('Files'));
    expect(darkest(await see(t)), greaterThan(250));
  });

  testWidgets('page dots tell a screen reader of their focus', (t) async {
    final reader = t.ensureSemantics();
    await show(t, GlassPageDots(count: 3, index: 0, onChanged: (_) {}));
    final dots = t.getSemantics(find.byType(GlassPageDots));
    expect(
      dots,
      isSemantics(isFocusable: true, isFocused: false, hasFocusAction: true),
    );
    final rest = await see(t);
    t.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.focus,
        nodeId: dots.id,
        viewId: t.view.viewId,
      ),
    );
    await t.pump();
    await t.pump();
    expect(
      t.getSemantics(find.byType(GlassPageDots)),
      isSemantics(isFocused: true),
    );
    // A key makes it seen.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect((await see(t)).changed(rest).isEmpty, isFalse);
    reader.dispose();
  });

  testWidgets(
    "a tree on a card has the room beside its rows over and under them",
    (t) async {
      final folders = RawTreeController<String>(
        roots: const ['Files', 'Maps'],
        childrenOf: (_) => const [],
      );
      addTearDown(folders.dispose);
      await show(
        t,
        SizedBox(
          width: 400,
          height: 300,
          child: GlassList(
            children: [
              GlassListSection(
                children: [
                  GlassTree<String>(
                    controller: folders,
                    labelOf: (folder) => folder,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      Rect row(String name) => t.getRect(
        find
            .ancestor(of: find.text(name), matching: find.byType(DecoratedBox))
            .first,
      );
      final card = t.getRect(find.byType(GlassListSection)),
          first = row('Files');
      final tree = t.getRect(find.byType(GlassTree<String>));
      expect(first.top - tree.top, first.left - tree.left);
      expect(tree.bottom - row('Maps').bottom, first.left - tree.left);
      expect(card.contains(first.topLeft), isTrue);
    },
  );
}
