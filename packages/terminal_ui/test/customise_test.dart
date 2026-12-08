// An app making Terminal its own, held to its laws: a theme of the other
// brightness inside another paints its own ground, so its words read; the
// box frames' corners are square or rounded (box drawing's arcs), on the same
// cells; a press and a frame's move settle within 150 ms; a toast stays long
// enough to read, and longer with an action.
import 'dart:ui' as ui;

import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_parts.dart'
    show RawTapTargets, TermFramePainter, termFrameRadius;
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Finder _groundOf(Color colour) =>
    find.byWidgetPredicate((w) => w is ColoredBox && w.color == colour);

// How long a spring takes to come within 1% of where it goes, and stay.
int _settleMs(({double dampingRatio, double stiffness}) token) {
  final spring = SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: token.stiffness,
      ratio: token.dampingRatio,
    ),
    0,
    1,
    0,
  );
  var last = 0;
  for (var ms = 0; ms <= 1000; ms++) {
    if ((spring.x(ms / 1000) - 1).abs() > 0.01) last = ms;
  }
  return last;
}

void main() {
  setUpAll(loadFaces);

  testWidgets('a theme of the other brightness brings its own ground', (
    tester,
  ) async {
    final paper = TermThemeData.light();
    final night = TermThemeData.dark();
    Widget page(TermThemeData inner) => WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      builder: (context, child) => TermTheme(data: paper, child: child!),
      home: Center(
        child: TermTheme(
          data: inner,
          child: const TermPane(title: Text('log'), child: Text('deploy ok')),
        ),
      ),
    );

    // A ground the inner theme paints: below it, above the pane.
    Finder under(Finder ground) => find.ancestor(
      of: find.byType(TermPane),
      matching: find.descendant(
        of: find.byType(TermTheme).last,
        matching: ground,
      ),
    );
    await tester.pumpWidget(page(night));
    expect(under(_groundOf(night.background)), findsOneWidget);
    // The words stand on the night ground, wherever they are.
    final words = tester.getRect(find.text('deploy ok'));
    final ground = tester.getRect(under(_groundOf(night.background)));
    expect(
      ground.contains(words.topLeft) && ground.contains(words.bottomRight),
      isTrue,
    );

    // The same brightness, or none around it: no ground of its own.
    await tester.pumpWidget(
      page(TermThemeData.light(accentSlot: TermAnsi.magenta)),
    );
    expect(under(_groundOf(paper.background)), findsNothing);
    await tester.pumpWidget(
      TermTheme(data: night, child: const SizedBox.expand()),
    );
    expect(
      find.ancestor(
        of: find.byType(SizedBox),
        matching: _groundOf(night.background),
      ),
      findsNothing,
    );
  });

  test('the box set travels through every way a theme is made', () {
    const rounded = TermBoxSet.rounded;
    expect(TermThemeData.dark().box, TermBoxSet.light);
    expect(TermThemeData.dark(box: rounded).box, rounded);
    expect(TermThemeData.light(box: rounded).box, rounded);
    expect(TermThemeData.from(TermPalette.night, box: rounded).box, rounded);
    final square = TermThemeData.dark();
    final round = square.copyWith(box: rounded);
    expect(round == square, isFalse);
    expect(round, square.copyWith(box: rounded));
    expect(TermThemeData.lerp(square, round, 0.4).box, TermBoxSet.light);
    expect(TermThemeData.lerp(square, round, 0.6).box, rounded);
    expect(TermThemeData.dark(box: TermBoxSet.heavy).strokeWidth, 2);
  });

  testWidgets('a rounded frame turns its corners on the same cells', (
    tester,
  ) async {
    final grid = TermThemeData.dark().grid;
    expect(termFrameRadius(grid), grid.cellWidth / 2);
    // The ink at a pixel of a ten cell, three line frame.
    Future<int Function(int, int)> frame({required bool rounded}) async {
      final recorder = ui.PictureRecorder();
      final size = Size(grid.cellWidth * 10, grid.lineHeight * 3);
      TermFramePainter(
        grid: grid,
        color: const Color(0xFFFFFFFF),
        stroke: 1,
        box: rounded ? TermBoxSet.rounded : TermBoxSet.light,
      ).paint(Canvas(recorder), size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(
        size.width.ceil(),
        size.height.ceil(),
      );
      picture.dispose();
      final data = (await image.toByteData())!;
      final width = image.width;
      image.dispose();
      return (int x, int y) => data.getUint8((y * width + x) * 4 + 3);
    }

    await tester.runAsync(() async {
      final square = await frame(rounded: false);
      final round = await frame(rounded: true);
      final x = (grid.cellWidth / 2).floor(), y = (grid.lineHeight / 2).floor();
      // The square corner is drawn; the arc leaves it and runs inside it.
      expect(square(x, y), greaterThan(200));
      expect(round(x, y), lessThan(40));
      final r = termFrameRadius(grid);
      final along = (r - r / 1.4142135).floor();
      expect(round(x + along, y + along), greaterThan(40));
      // Away from the corners the lines are the same.
      expect(round(x + 20, y), square(x + 20, y));
      expect(
        round(x, y + grid.lineHeight.round()),
        square(x, y + grid.lineHeight.round()),
      );
    });

    // A raised pane and a field build in rounded frames.
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        builder: (context, child) => TermTheme(
          data: TermThemeData.dark(box: TermBoxSet.rounded),
          child: child!,
        ),
        home: const Column(
          children: [
            TermPane(raised: true, title: Text('ship'), child: Text('ok')),
            TermTextField(labelText: 'name'),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  test('a press and a frame moving settle within 150 ms', () {
    expect(_settleMs(TermMotion.standard.press), lessThanOrEqualTo(150));
    expect(_settleMs(TermMotion.standard.move), lessThanOrEqualTo(150));
  });

  testWidgets('a toast stays 4 s at least, 10 s with an action', (
    tester,
  ) async {
    late BuildContext at;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        builder: (context, child) => TermTheme(
          data: TermThemeData.dark(),
          child: TermToaster(child: child!),
        ),
        home: Builder(
          builder: (context) {
            at = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showTermToast(at, message: 'saved', duration: const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('saved'), findsNothing);
    showTermToast(
      at,
      message: 'deleted',
      actionLabel: 'undo',
      onAction: () {},
      duration: const Duration(seconds: 4),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 8));
    expect(find.textContaining('deleted'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('deleted'), findsNothing);
  });

  testWidgets(
    "an app's tap areas are used as given; Terminal's own round up to whole cells",
    (tester) async {
      Future<Size> boxOf(TermThemeData theme) async {
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: termPages,
            home: TermTheme(
              data: theme,
              child: Center(
                child: TermCheckbox(value: true, onChanged: (_) {}),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(TermCheckbox));
      }

      const given = RawTapTargets(
        touch: Size.square(44),
        pointer: Size.square(44),
      );
      expect(
        await boxOf(TermThemeData.dark().copyWith(tapTargets: given)),
        const Size.square(44),
      );
      final own = await boxOf(TermThemeData.dark());
      final grid = TermThemeData.dark().grid;
      expect(own.width % grid.cellWidth, 0);
      expect(own.height % grid.lineHeight, 0);
    },
  );
}
