import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tooltip.dart' show TipPlate;

// Words that are cut off come whole in their place while a pointer rests on them, as AppKit's do in a table and in its headings: the frame that
// its text field gives for them begins 2 points before the cut ones and ends 2 after the last letter, and it gives none where they fit or stand
// on two lines.
void main() {
  const long = 'Quarterly figures for the harbour, second draft';

  Future<void> show(
    WidgetTester t,
    Widget child, {
    bool desk = true,
    TextDirection way = TextDirection.ltr,
    Offset at = const Offset(100, 100),
    double width = 300,
    double height = 400,
  }) async {
    t.view
      ..physicalSize = const Size(1200, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => Directionality(
          textDirection: way,
          child: GlassScope(
            child: desk
                ? GlassSizes.desktop(child: child!)
                : GlassSizes.touch(child: child!),
          ),
        ),
        home: Stack(
          children: [
            Positioned(
              left: at.dx,
              top: at.dy,
              width: width,
              height: height,
              child: child,
            ),
          ],
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 500));
  }

  Widget table({
    List<String> cells = const [long, 'Lisbon'],
    List<String> titles = const ['Name', 'Place'],
    Widget Function(String words) cell = Text.new,
    VoidCallback? onTap,
    List<String> next = const ['-', '-'],
  }) => GlassTable(
    columns: [for (final title in titles) GlassTableColumn(label: Text(title))],
    rows: [
      for (final row in [cells, next])
        GlassTableRow(
          selected: false,
          onSelectChanged: onTap == null ? null : (_) => onTap(),
          cells: [
            for (final words in row)
              words == '-' ? const Text('-') : cell(words),
          ],
        ),
    ],
  );

  final plate = find.byType(TipPlate);
  Rect whole(WidgetTester t) => t.getRect(plate);
  RichText words(WidgetTester t) => t.widget<RichText>(
    find.descendant(of: plate, matching: find.byType(RichText)),
  );

  Future<TestGesture> rest(
    WidgetTester t,
    Finder on, {
    Duration wait = const Duration(seconds: 1),
  }) async {
    final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getTopLeft(on) + const Offset(12, 8));
    await t.pump(wait);
    await t.pump(const Duration(milliseconds: 150));
    return mouse;
  }

  Future<void> gone(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 150));
    await t.pump();
  }

  testWidgets('a cell: all its words, letter on letter', (t) async {
    await show(t, table());
    final cut = find.text(long),
        paragraph = t.renderObject<RenderParagraph>(cut);
    expect(paragraph.didExceedMaxLines, isTrue);
    final mouse = await rest(t, cut, wait: const Duration(milliseconds: 800));
    expect(plate, findsNothing);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 150));
    expect(plate, findsOne);
    final here = t.getRect(cut);
    expect(whole(t).left, moreOrLessEquals(here.left - 2, epsilon: .01));
    expect(whole(t).center.dy, moreOrLessEquals(here.center.dy, epsilon: 1));
    expect(
      whole(t).width,
      moreOrLessEquals(
        paragraph.getMaxIntrinsicWidth(double.infinity) + 4,
        epsilon: 1,
      ),
    );
    expect(whole(t).height, 21);
    expect(words(t).text.toPlainText(), long);
    expect(words(t).text.style!.fontSize, 13);
    await mouse.moveTo(const Offset(5, 5));
    await gone(t);
    expect(plate, findsNothing);
  });

  testWidgets('a column heading', (t) async {
    await show(
      t,
      table(titles: const [long, 'Place'], cells: const ['a', 'b']),
    );
    await rest(t, find.text(long));
    expect(words(t).text.toPlainText(), long);
    expect(whole(t).left, t.getRect(find.text(long).first).left - 2);
  });

  testWidgets('a place in a sidebar', (t) async {
    await show(
      t,
      GlassSidebar<int>(
        value: 0,
        onChanged: (_) {},
        sections: [
          const GlassSidebarSection(
            items: [
              GlassSidebarItem(
                value: 0,
                icon: SizedBox.square(dimension: 16),
                label: Text(long),
              ),
            ],
          ),
        ],
      ),
      width: 220,
    );
    await rest(t, find.text(long));
    expect(words(t).text.toPlainText(), long);
    // The place is chosen, and its words are white on the accent; on the plate they are dark.
    expect(words(t).text.style!.color, const Color(0xD9000000));
  });

  testWidgets('a node of a tree, a column\'s item and a row of one line', (
    t,
  ) async {
    final files = RawTreeController<String>(
      roots: const [long],
      childrenOf: (_) => const [],
    );
    addTearDown(files.dispose);
    for (final part in [
      GlassTree<String>(controller: files, labelOf: (name) => name),
      GlassColumnList<int>(
        value: 1,
        onChanged: (_) {},
        items: const [GlassColumnItem(value: 0, title: Text(long))],
      ),
      const GlassListSection(
        children: [
          GlassListRow(
            title: Text(long, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    ]) {
      await show(t, part, width: 220);
      final mouse = await rest(t, find.text(long));
      expect(plate, findsOne, reason: '${part.runtimeType}');
      expect(words(t).text.toPlainText(), long);
      await mouse.removePointer();
      await gone(t);
      expect(plate, findsNothing);
    }
  });

  testWidgets(
    'none where they fit, on two lines, and with the sizes of touch',
    (t) async {
      await show(t, table());
      var mouse = await rest(t, find.text('Lisbon'));
      expect(plate, findsNothing);
      await mouse.removePointer();
      await show(
        t,
        const GlassListSection(children: [GlassListRow(title: Text(long))]),
        width: 220,
      );
      mouse = await rest(t, find.text(long));
      expect(plate, findsNothing);
      await mouse.removePointer();
      await show(t, table(), desk: false);
      await rest(t, find.text(long));
      expect(plate, findsNothing);
    },
  );

  testWidgets('never beside a tooltip of the app, in them or round them', (
    t,
  ) async {
    await show(
      t,
      table(
        cell: (words) =>
            GlassTooltip(message: 'Last changed on Monday', child: Text(words)),
      ),
    );
    final mouse = await rest(t, find.text(long));
    expect(plate, findsOne);
    expect(find.text('Last changed on Monday'), findsOne);
    await mouse.removePointer();
    await show(t, GlassTooltip(message: 'The harbour', child: table()));
    await rest(t, find.text(long));
    expect(plate, findsOne);
    expect(find.text('The harbour'), findsOne);
  });

  testWidgets('in a popover that a button with a tooltip has opened', (
    t,
  ) async {
    await show(
      t,
      GlassTooltip(
        message: 'All letters',
        child: OverlayPortal(
          controller: OverlayPortalController()..show(),
          overlayChildBuilder: (context) => Positioned(
            left: 500,
            top: 300,
            width: 300,
            height: 200,
            child: table(),
          ),
          child: const SizedBox.square(dimension: 30),
        ),
      ),
      width: 30,
      height: 30,
    );
    await rest(t, find.text(long));
    expect(words(t).text.toPlainText(), long);
  });

  testWidgets(
    'a press goes to the row and closes it until the pointer has left',
    (t) async {
      var tapped = 0;
      await show(t, table(onTap: () => tapped++));
      final mouse = await rest(t, find.text(long));
      expect(plate, findsOne);
      final at = t.getTopLeft(find.text(long)) + const Offset(12, 8);
      await mouse.down(at);
      await mouse.up();
      await gone(t);
      expect(tapped, 1);
      expect(plate, findsNothing);
      await mouse.moveTo(at + const Offset(1, 0));
      await t.pump(const Duration(seconds: 2));
      expect(plate, findsNothing);
      await mouse.moveTo(const Offset(5, 5));
      await t.pump();
      await mouse.moveTo(at);
      await t.pump(const Duration(seconds: 1));
      await t.pump();
      expect(plate, findsOne);
    },
  );

  testWidgets('Escape and a wheel close it', (t) async {
    await show(t, table());
    final mouse = await rest(t, find.text(long));
    expect(plate, findsOne);
    expect(await t.sendKeyEvent(LogicalKeyboardKey.escape), isTrue);
    await gone(t);
    expect(plate, findsNothing);
    expect(await t.sendKeyEvent(LogicalKeyboardKey.escape), isFalse);
    await mouse.removePointer();
    await rest(t, find.text(long));
    expect(plate, findsOne);
    await t.sendEventToBinding(
      PointerScrollEvent(
        position: t.getTopLeft(find.text(long)) + const Offset(12, 8),
        scrollDelta: const Offset(0, 20),
      ),
    );
    await gone(t);
    expect(plate, findsNothing);
  });

  testWidgets('it is gone at once as the words move, change or have room', (
    t,
  ) async {
    Future<void> then(Widget part, {double x = 100, double width = 300}) async {
      await show(t, table());
      final mouse = await rest(t, find.text(long));
      expect(plate, findsOne);
      await show(t, part, at: Offset(x, 100), width: width);
      expect(plate, findsNothing);
      await mouse.removePointer();
    }

    await then(table(), x: 104);
    await then(table(cells: const ['Short', 'b']));
    await then(
      table(cells: const [long], titles: const ['Name'], next: const ['-']),
      width: 1090,
    );
    await t.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the pointer goes along it, over other words; the next cut ones come at once',
    (t) async {
      const other = 'Lisbon, on the other side of the river';
      await show(
        t,
        table(cells: const [long, 'Lisbon'], next: const [other, '-']),
      );
      final mouse = await rest(t, find.text(long));
      final beside = t.getCenter(find.text('Lisbon'));
      expect(whole(t).contains(beside), isTrue);
      await mouse.moveTo(beside);
      await t.pump(const Duration(seconds: 2));
      expect(words(t).text.toPlainText(), long);
      await mouse.moveTo(t.getTopLeft(find.text(other)) + const Offset(12, 8));
      await gone(t);
      expect(words(t).text.toPlainText(), other);
    },
  );

  testWidgets('from the right in a right-to-left page', (t) async {
    const hebrew = 'נתוני הרבעון של הנמל, טיוטה שנייה ואחרונה';
    await show(
      t,
      table(cells: const [hebrew, 'א']),
      way: TextDirection.rtl,
      at: const Offset(600, 100),
      width: 220,
    );
    final cut = find.text(hebrew),
        mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(t.getTopRight(cut) + const Offset(-12, 8));
    await t.pump(const Duration(seconds: 1));
    await gone(t);
    expect(words(t).text.toPlainText(), hebrew);
    expect(whole(t).right, moreOrLessEquals(t.getRect(cut).right + 2));
  });

  testWidgets('inside the window, on more lines where it is narrow', (t) async {
    await show(t, table(), at: const Offset(900, 100), width: 280);
    final mouse = await rest(t, find.text(long));
    expect(whole(t).right, lessThanOrEqualTo(1196));
    await mouse.removePointer();
    final longer = List.filled(6, long).join(' ');
    await show(t, table(cells: [longer, 'b']), at: const Offset(10, 700));
    await rest(t, find.text(longer));
    expect(whole(t).left, greaterThanOrEqualTo(4));
    expect(whole(t).right, lessThanOrEqualTo(1196));
    expect(whole(t).bottom, lessThanOrEqualTo(796));
    expect(whole(t).height, greaterThan(30));
  });

  testWidgets('a screen reader hears the words once', (t) async {
    final handle = t.ensureSemantics();
    await show(t, table());
    await rest(t, find.text(long));
    expect(plate, findsOne);
    expect(
      find.semantics.byPredicate((node) => node.label.contains(long)),
      findsOne,
    );
    handle.dispose();
  });
}
