// A list or a bar that does not all fit shows that it goes on: what scrolls
// slides under the rim, which shades the edge more lies past. And a toolbar
// at a phone's width keeps what fits, folding the rest into its More key.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/rim_scroll.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  setUpAll(streamlineLoadFonts);

  group('rim shade', () {
    final key = GlobalKey();

    // White rows in a 200 x 100 window under a RimScroll (or two, nested).
    Widget list(
      ScrollController controller, {
      int rows = 20,
      Axis axis = Axis.vertical,
      bool rtl = false,
      bool nested = false,
    }) {
      Widget scroll = RimScroll(
        clip: false,
        child: ListView(
          controller: controller,
          scrollDirection: axis,
          children: [
            for (var i = 0; i < rows; i++)
              const SizedBox.square(
                dimension: 30,
                child: ColoredBox(color: Color(0xFFFFFFFF)),
              ),
          ],
        ),
      );
      if (nested) scroll = RimScroll(clip: false, child: scroll);
      return host(
        rtl: rtl,
        RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: SizedBox(width: 200, height: 100, child: scroll),
          ),
        ),
      );
    }

    // The darkness of the shade at each edge: 255 less the red of a pixel
    // one in from that edge's middle.
    Future<({int top, int bottom, int left, int right})> edges(
      WidgetTester tester,
    ) async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = (await tester.runAsync(() => b.toImage()))!;
      final data = (await tester.runAsync(
        () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
      ))!;
      int at(int x, int y) => 255 - data.getUint8((y * image.width + x) * 4);
      final r = (
        top: at(100, 1),
        bottom: at(100, 98),
        left: at(1, 50),
        right: at(198, 50),
      );
      image.dispose();
      return r;
    }

    testWidgets('a list that fits has no shade', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller, rows: 3));
      await tester.pumpAndSettle();
      final e = await edges(tester);
      expect(e.top + e.bottom + e.left + e.right, 0);
    });

    testWidgets('the shade falls on the edge more lies past', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));
      await tester.pumpAndSettle();
      var e = await edges(tester);
      expect(e.top, 0, reason: 'nothing above the first row');
      expect(e.bottom, greaterThan(40), reason: 'rows go on below');

      controller.jumpTo(controller.position.maxScrollExtent / 2);
      await tester.pump();
      e = await edges(tester);
      expect(e.top, greaterThan(40));
      expect(e.bottom, greaterThan(40));

      controller.jumpTo(controller.position.maxScrollExtent);
      await tester.pump();
      e = await edges(tester);
      expect(e.top, greaterThan(40));
      expect(e.bottom, 0, reason: 'nothing below the last row');
    });

    testWidgets('it grows with what lies past, up to a row', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));
      await tester.pumpAndSettle();
      final darks = <int>[];
      for (final offset in [4.0, 12.0, 40.0]) {
        controller.jumpTo(offset);
        await tester.pump();
        darks.add((await edges(tester)).top);
      }
      expect(darks[0], lessThan(darks[1]));
      expect(darks[1], lessThan(darks[2]));
    });

    testWidgets('a row that scrolls sideways shades its own ends, in RTL '
        'too', (tester) async {
      for (final rtl in [false, true]) {
        final controller = ScrollController();
        await tester.pumpWidget(
          list(controller, axis: Axis.horizontal, rtl: rtl),
        );
        await tester.pumpAndSettle();
        final e = await edges(tester);
        // The row starts at the start: the more lies at the end.
        expect(rtl ? e.right : e.left, 0, reason: 'rtl $rtl');
        expect(rtl ? e.left : e.right, greaterThan(40), reason: 'rtl $rtl');
        expect(e.top + e.bottom, 0);
        await tester.pumpWidget(const SizedBox());
        controller.dispose();
      }
    });

    testWidgets('nested round one list, it shades once', (tester) async {
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(list(controller));
      await tester.pumpAndSettle();
      final once = (await edges(tester)).bottom;
      // A fresh tree, so neither keeps what the single one saw.
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(list(controller, nested: true));
      await tester.pumpAndSettle();
      expect((await edges(tester)).bottom, once);
    });
  });

  group('lists cut by their room', () {
    // Rows of 44 under 8 of padding in a box at most [room] tall.
    Widget rows(int count, double room) => host(
      Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 200, maxHeight: room),
          child: RimScroll(
            rowExtent: 44,
            rowLead: 8,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < count; i++) const SizedBox(height: 44),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    double height(WidgetTester tester) =>
        tester.getSize(find.byType(RimScroll)).height;

    testWidgets('rows that fit keep their height', (tester) async {
      await tester.pumpWidget(rows(2, 112));
      await tester.pumpAndSettle();
      expect(height(tester), 8 + 2 * 44 + 8);
    });

    testWidgets('rows cut near a row\'s edge end through its words', (
      tester,
    ) async {
      // 2.36 rows' room: the third would show a strip with no words, so the
      // box ends through the second's.
      await tester.pumpWidget(rows(10, 112));
      await tester.pumpAndSettle();
      expect(height(tester), closeTo(8 + 1.6 * 44, 0.01));
      // 2.9 rows' room: the third's words would show whole, so it is cut
      // through them.
      await tester.pumpWidget(rows(10, 8 + 2.9 * 44));
      await tester.pumpAndSettle();
      expect(height(tester), closeTo(8 + 2.6 * 44, 0.01));
    });

    testWidgets('a cut already through a row\'s words stays', (tester) async {
      await tester.pumpWidget(rows(10, 8 + 2.65 * 44));
      await tester.pumpAndSettle();
      expect(height(tester), closeTo(8 + 2.65 * 44, 0.01));
    });

    // How far down its last row a plate ends, as a share of the row.
    double cut(WidgetTester tester, Type row) {
      final plate = tester.getRect(find.byType(StreamlineMenuSurface));
      for (final e in find.byType(row).evaluate()) {
        final r = tester.getRect(find.byElementPredicate((x) => x == e));
        if (r.top < plate.bottom - 0.5 && r.bottom > plate.bottom + 0.5) {
          return (plate.bottom - r.top) / r.height;
        }
      }
      return -1;
    }

    final sizes = ['A4', 'A5', 'Letter', 'Legal', 'Tabloid', 'Ledger'];

    testWidgets('an open select that does not fit ends in a row\'s words', (
      tester,
    ) async {
      for (final h in [230.0, 252.0, 270.0, 300.0]) {
        tester.view
          ..physicalSize = Size(390, h)
          ..devicePixelRatio = 1;
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 300,
                child: StreamlineSelect<String>(
                  label: 'Paper size',
                  items: [
                    for (final s in sizes)
                      StreamlineSelectItem(value: s, label: s),
                  ],
                  value: 'A4',
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.text('A4'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: find.byType(StreamlineMenuSurface),
            matching: find.byType(RimScroll),
          ),
          findsOneWidget,
        );
        expect(
          cut(tester, StreamlineMenuItem),
          inInclusiveRange(0.49, 0.73),
          reason: 'view $h tall',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      tester.view.reset();
    });

    testWidgets('an open multi-select that does not fit ends in a row\'s '
        'words', (tester) async {
      for (final h in [240.0, 266.0, 300.0]) {
        tester.view
          ..physicalSize = Size(390, h)
          ..devicePixelRatio = 1;
        await tester.pumpWidget(
          host(
            Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 300,
                child: StreamlineMultiSelect<String>(
                  label: 'Sizes',
                  items: [
                    for (final s in sizes)
                      StreamlineSelectItem(value: s, label: s),
                  ],
                  values: const {'A4'},
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(StreamlineMultiSelect<String>));
        await tester.pumpAndSettle();
        final plate = tester.getRect(find.byType(StreamlineMenuSurface));
        // Rows of 48 from 8 below the plate's top.
        final share = ((plate.height - 8) / 48) % 1;
        expect(share, inInclusiveRange(0.49, 0.73), reason: 'view $h tall');
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
      tester.view.reset();
    });
  });

  group('toolbar', () {
    Widget bar({bool fold = true}) => StreamlineToolbar(
      semanticLabel: 'Text formatting',
      overflowBuilder: fold
          ? (context, hidden) => StreamlineIconButton(
              icon: const StreamlineIcon(StreamlineIcons.more),
              semanticLabel: 'More formatting',
              flat: true,
              onPressed: () {},
            )
          : null,
      children: [
        StreamlineToggleGroup<String>(
          semanticLabel: 'Style',
          options: const [
            StreamlineToggleOption(value: 'b', label: 'Bold'),
            StreamlineToggleOption(value: 'i', label: 'Italic'),
            StreamlineToggleOption(value: 'u', label: 'Underline'),
          ],
          selected: const {},
          onSelectionChanged: (_) {},
        ),
        const StreamlineToolbarDivider(),
        StreamlineButton(
          small: true,
          onPressed: () {},
          child: const Text('Clear formatting'),
        ),
      ],
    );

    testWidgets('its toggles are as wide as their own words', (tester) async {
      await tester.pumpWidget(host(bar()));
      await tester.pumpAndSettle();
      final inBar = tester.getSize(find.byType(StreamlineToggleGroup<String>));
      final bold = tester.getSize(find.text('BOLD')).width;
      final italic = tester.getSize(find.text('ITALIC')).width;
      final underline = tester.getSize(find.text('UNDERLINE')).width;
      await tester.pumpWidget(
        host(
          StreamlineToggleGroup<String>(
            options: const [
              StreamlineToggleOption(value: 'b', label: 'Bold'),
              StreamlineToggleOption(value: 'i', label: 'Italic'),
              StreamlineToggleOption(value: 'u', label: 'Underline'),
            ],
            selected: const {},
            onSelectionChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final alone = tester.getSize(find.byType(StreamlineToggleGroup<String>));
      // Alone, three keys as wide as UNDERLINE's; in the bar, each as its
      // own words, so the bar's bank is narrower by what BOLD and ITALIC
      // fall short of UNDERLINE.
      expect(
        alone.width - inBar.width,
        closeTo(2 * underline - bold - italic, 1),
      );
    });

    testWidgets('at a phone, what does not fit folds and the rest stays', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(Padding(padding: const EdgeInsets.all(16), child: bar())),
      );
      await tester.pumpAndSettle();
      // A folded key stays in the tree, unpainted and out of reach.
      expect(find.text('UNDERLINE').hitTestable(), findsOneWidget);
      expect(find.text('CLEAR FORMATTING').hitTestable(), findsNothing);
      expect(find.bySemanticsLabel('More formatting'), findsOneWidget);
    });

    testWidgets('a bar that scrolls runs its keys under the bezel', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(390, 300)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          Padding(padding: const EdgeInsets.all(16), child: bar(fold: false)),
        ),
      );
      await tester.pumpAndSettle();
      final plate = tester.getRect(find.byType(StreamlineToolbar));
      final clear = tester.getRect(find.text('CLEAR FORMATTING'));
      // The last key goes on past the bar's end, under its bezel.
      expect(clear.right, greaterThan(plate.right - 3));
      expect(
        find.descendant(
          of: find.byType(StreamlineToolbar),
          matching: find.byType(RimScroll),
        ),
        findsOneWidget,
      );
    });
  });
}
