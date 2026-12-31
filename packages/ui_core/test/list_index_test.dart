import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The index of letters beside a list: which marks stand where, and what a finger, a mouse, a wheel and a screen reader do with it.
void main() {
  const all = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ#', high = 50.0;
  final control = ScrollController();
  tearDownAll(control.dispose);
  final tapped = <String>[];

  Widget page({
    String letters = all,
    double height = 600,
    EdgeInsets? padding = EdgeInsets.zero,
    EdgeInsets safe = EdgeInsets.zero,
    double? landing,
    TextDirection way = TextDirection.ltr,
    bool enabled = true,
    double? dotExtent,
    int rows = 3,
    double from = 0,
    double keyboard = 0,
  }) => Directionality(
    textDirection: way,
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 800),
        padding: safe,
        viewInsets: EdgeInsets.only(bottom: keyboard),
      ),
      child: Container(
        alignment: Alignment.topLeft,
        padding: EdgeInsets.only(top: from),
        child: SizedBox(
          width: 400,
          height: height,
          child: RawListIndex(
            markExtent: 14,
            dotExtent: dotExtent,
            minWidth: 15,
            padding: padding,
            landing: landing,
            enabled: enabled,
            markBuilder: (context, mark) => SizedBox(
              width: 10,
              child: Text(
                '${mark.label ?? '•'}${mark.touched ? '!' : ''}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 8, height: 1),
              ),
            ),
            child: CustomScrollView(
              controller: control,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(top: (padding ?? safe).top),
                ),
                for (final letter in letters.split(''))
                  RawSliverList(
                    indexLabels: {0: letter},
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => GestureDetector(
                        onTap: () => tapped.add('$letter$i'),
                        child: SizedBox(
                          height: high,
                          child: Text(i == 0 ? 'Head $letter' : '$letter$i'),
                        ),
                      ),
                      childCount: rows + 1,
                    ),
                  ),
                SliverPadding(
                  padding: EdgeInsets.only(bottom: (padding ?? safe).bottom),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  final marks = find.descendant(
    of: find.byType(Column),
    matching: find.byType(Text),
  );
  String shown(WidgetTester t) =>
      t.widgetList<Text>(marks).map((m) => m.data).join();
  double headOf(WidgetTester t, String letter) =>
      t.getTopLeft(find.text('Head $letter')).dy;

  // What the platform was asked to play.
  List<Object?> ticks(WidgetTester t) {
    final played = <Object?>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') played.add(call.arguments);
        return null;
      },
    );
    addTearDown(
      () => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return played;
  }

  setUp(tapped.clear);

  void tall(WidgetTester t) {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(t.view.reset);
  }

  testWidgets('all letters stand in the middle, from the first frame', (
    t,
  ) async {
    await t.pumpWidget(page(padding: const EdgeInsets.only(top: 100)));
    expect(shown(t), all);
    // 27 of 14 in the room from 100 to 600.
    expect(t.getCenter(marks.first).dy, 350 - 27 * 7 + 7);
    expect(t.getCenter(marks.last).dy, 350 + 27 * 7 - 7);
    expect(t.getCenter(marks.first).dx, 392.5);
  });

  testWidgets('where there is too little room, every other one is a dot', (
    t,
  ) async {
    for (final (height, line) in [
      (27 * 14.0, all),
      (300.0, 'A•D•G•I•L•O•R•T•W•Z#'),
      (200.0, 'A•E•I•N•R•V•Z#'),
      (120.0, 'A•I•R•Z#'),
      (60.0, 'A•Z#'),
      (50.0, ''),
    ]) {
      await t.pumpWidget(page(height: height));
      expect(shown(t), line, reason: '$height');
    }
    // A few letters need no dots, and one needs no room.
    await t.pumpWidget(page(letters: 'AMZ', height: 60, rows: 40));
    expect(shown(t), 'AMZ');
    // Lower dots leave the letters closer.
    await t.pumpWidget(page(height: 200, dotExtent: 10));
    expect(shown(t), 'A•E•I•N•R•V•Z#');
    expect(t.getCenter(marks.at(2)).dy - t.getCenter(marks.at(0)).dy, 24);
  });

  testWidgets('a finger shows a section as it touches, and each as it slides', (
    t,
  ) async {
    final played = ticks(t);
    await t.pumpWidget(page());
    final finger = await t.startGesture(t.getCenter(find.text('C')));
    await t.pump();
    expect(headOf(t, 'C'), 0);
    expect(find.text('C!'), findsOneWidget);
    expect(played, hasLength(1));
    // Within the letter nothing more happens.
    await finger.moveBy(const Offset(0, 3));
    await t.pump();
    expect(played, hasLength(1));
    // Far to the side it still leads.
    for (final letter in ['D', 'E', 'F']) {
      await finger.moveBy(const Offset(-60, 14));
      await t.pump();
      expect(headOf(t, letter), 0, reason: letter);
    }
    expect(played, hasLength(4));
    // Over the first and under the last.
    await finger.moveTo(const Offset(390, 2));
    await t.pump();
    expect(control.offset, 0);
    await finger.moveTo(const Offset(390, 598));
    await t.pump();
    expect(control.position.extentAfter, 0);
    expect(control.position.outOfRange, isFalse);
    await finger.up();
    await t.pumpAndSettle();
    expect(find.textContaining('!'), findsNothing);
    expect(tapped, isEmpty);
  });

  testWidgets('every section is found where dots stand for some', (t) async {
    await t.pumpWidget(page(height: 200, rows: 12));
    final finger = await t.startGesture(const Offset(392, 1));
    for (var y = 1.0; y < 200; y += 1) {
      await finger.moveTo(Offset(392, y));
      await t.pump();
      for (final letter in all.split('')) {
        if (find.text('Head $letter').evaluate().isNotEmpty &&
            headOf(t, letter) == 0 &&
            !tapped.contains(letter)) {
          tapped.add(letter);
        }
      }
    }
    await finger.up();
    expect(tapped.join(), all);
  });

  testWidgets('a finger that begins on a row scrolls, and a row beside it is '
      'tapped', (t) async {
    await t.pumpWidget(page());
    final finger = await t.startGesture(const Offset(300, 400));
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(const Offset(10, -20));
      await t.pump();
    }
    expect(control.offset, inInclusiveRange(150, 200));
    await finger.up();
    await t.pumpAndSettle();
    control.jumpTo(0);
    await t.pump();
    await t.tapAt(const Offset(384, 60));
    expect(tapped, ['A1']);
    await t.tapAt(const Offset(386, 60));
    expect(tapped, ['A1']);
  });

  testWidgets('a mouse holds it with its first button; a wheel and a trackpad '
      'scroll the list from there', (t) async {
    await t.pumpWidget(page());
    final at = t.getCenter(find.text('F'));
    final mouse = await t.startGesture(at, kind: PointerDeviceKind.mouse);
    await t.pump();
    expect(headOf(t, 'F'), 0);
    await mouse.up();
    await t.pump();
    final other = await t.startGesture(
      t.getCenter(find.text('B')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryMouseButton,
    );
    await t.pump();
    expect(headOf(t, 'F'), 0);
    await other.up();
    await t.pump();
    final wheel = TestPointer(9, PointerDeviceKind.mouse)..hover(at);
    await t.sendEventToBinding(wheel.scroll(const Offset(0, 30)));
    await t.pump();
    expect(headOf(t, 'F'), -30);
    final pad = await t.createGesture(kind: PointerDeviceKind.trackpad);
    await pad.panZoomStart(at);
    for (var i = 1; i <= 5; i++) {
      await pad.panZoomUpdate(at, pan: Offset(0, 20.0 * i));
      await t.pump();
    }
    expect(headOf(t, 'F'), greaterThan(0));
    await pad.panZoomEnd();
    await t.pumpAndSettle();
  });

  testWidgets('a head lands under the bar, and the letters keep clear of it '
      'and of the keyboard', (t) async {
    tall(t);
    await t.pumpWidget(
      page(
        padding: const EdgeInsets.only(top: 160, bottom: 40),
        landing: 110,
        height: 800,
      ),
    );
    expect(t.getCenter(marks.at(13)).dy, 460);
    await t.tapAt(t.getCenter(find.text('K')));
    await t.pump();
    expect(headOf(t, 'K'), 110);
    // The first is as far down as it goes.
    await t.tapAt(t.getCenter(find.text('A')));
    await t.pump();
    expect(headOf(t, 'A'), 110);
    // The keyboard comes.
    await t.pumpWidget(
      page(
        padding: const EdgeInsets.only(top: 160, bottom: 340),
        landing: 110,
        height: 800,
      ),
    );
    expect(shown(t), 'A•D•G•I•L•O•R•T•W•Z#');
    expect(
      (t.getCenter(marks.first).dy + t.getCenter(marks.last).dy) / 2,
      moreOrLessEquals(310, epsilon: .001),
    );
  });

  testWidgets(
    'the letters stand above the keyboard, as far as it lies over the '
    'list',
    (t) async {
      tall(t);
      double middle() =>
          (t.getCenter(marks.first).dy + t.getCenter(marks.last).dy) / 2;
      await t.pumpWidget(page(height: 800));
      expect(middle(), 400);
      await t.pumpWidget(page(height: 800, keyboard: 300));
      expect(middle(), 250);
      // A bar at the foot is under it.
      const bar = EdgeInsets.only(bottom: 80);
      await t.pumpWidget(page(height: 800, keyboard: 300, padding: bar));
      expect(middle(), 250);
      await t.pumpWidget(page(height: 800, padding: bar));
      expect(middle(), 360);
      // A list that ends at the keyboard has none of it over itself.
      await t.pumpWidget(page(height: 500, keyboard: 300));
      expect(middle(), 250);
      // One that begins further down.
      await t.pumpWidget(page(from: 100, height: 700, keyboard: 300));
      await t.pump();
      expect(middle(), 300);
      // And one that comes while the keyboard is there.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(page(from: 100, height: 700, keyboard: 300));
      await t.pump();
      expect(middle(), 300);
      expect(t.binding.hasScheduledFrame, isFalse);
    },
  );

  testWidgets('it is laid out before a list whose room changes', (t) async {
    tall(t);
    await t.pumpWidget(page());
    await t.tapAt(t.getCenter(marks.at(20)));
    await t.pump();
    await t.pumpWidget(page(padding: const EdgeInsets.only(top: 60)));
    expect(t.takeException(), isNull);
    expect(shown(t), all);
  });

  testWidgets('told of no bars, it keeps clear of the safe area', (t) async {
    const bars = EdgeInsets.only(top: 100, bottom: 60);
    Future<(double, double)> places(
      EdgeInsets? padding,
      EdgeInsets safe,
    ) async {
      await t.pumpWidget(
        page(letters: 'ABCDE', padding: padding, safe: safe, rows: 20),
      );
      control.jumpTo(0);
      await t.pump();
      final first = t.getTopLeft(marks.first).dy;
      await t.tapAt(t.getCenter(marks.at(2)));
      await t.pump();
      return (first, headOf(t, 'C'));
    }

    final told = await places(bars, EdgeInsets.zero);
    expect(told.$2, 100);
    expect(await places(null, bars), told);
    // What it is told counts alone.
    final none = await places(EdgeInsets.zero, bars);
    expect(none.$2, 0);
    expect(none.$1, lessThan(told.$1));
    expect(await places(EdgeInsets.zero, EdgeInsets.zero), none);
  });

  testWidgets('under a bar that says what it covers it asks that', (t) async {
    Future<(double, double)> places({
      EdgeInsets? padding,
      double? landing,
    }) async {
      await t.pumpWidget(
        RawScrollPadding(
          padding: const EdgeInsets.only(top: 100, bottom: 60),
          scrolled: const EdgeInsets.only(top: 70, bottom: 60),
          child: page(
            letters: 'ABCDE',
            padding: padding,
            landing: landing,
            safe: const EdgeInsets.only(top: 40),
            rows: 20,
          ),
        ),
      );
      control.jumpTo(0);
      await t.pump();
      final first = t.getTopLeft(marks.first).dy;
      await t.tapAt(t.getCenter(marks.at(2)));
      await t.pump();
      expect(t.getTopLeft(marks.first).dy, first);
      return (first, headOf(t, 'C'));
    }

    final (first, head) = await places();
    // In the middle of the room between them, and under the bar as it is then.
    expect(first, (100 + 540) / 2 - 5 * 14 / 2 + 3);
    expect(head, 70);
    expect(await places(landing: 90), (first, 90));
    expect(await places(padding: const EdgeInsets.only(top: 50)), (
      (50 + 600) / 2 - 5 * 14 / 2 + 3,
      50,
    ));
  });

  testWidgets('from right to left it stands at the left', (t) async {
    await t.pumpWidget(page(way: TextDirection.rtl));
    expect(t.getCenter(marks.first).dx, 7.5);
    await t.tapAt(t.getCenter(find.text('H')));
    await t.pump();
    expect(headOf(t, 'H'), 0);
  });

  testWidgets(
    'no scrollbar beside it, and one without it',
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    (t) async {
      await t.pumpWidget(page());
      expect(find.byType(RawScrollbar), findsNothing);
      await t.pumpWidget(page(enabled: false));
      expect(marks, findsNothing);
      expect(find.byType(RawScrollbar), findsOneWidget);
      expect(headOf(t, 'A'), 0);
    },
  );

  testWidgets('letters come and go with their sections', (t) async {
    await t.pumpWidget(page(letters: 'ABC', rows: 20));
    expect(shown(t), 'ABC');
    await t.pumpWidget(page(letters: 'ABDX', rows: 20));
    await t.pump();
    expect(shown(t), 'ABDX');
    await t.tapAt(t.getCenter(find.text('D')));
    await t.pump();
    expect(headOf(t, 'D'), 0);
  });

  testWidgets('a screen reader goes from section to section', (t) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(page());
    SemanticsNode node() =>
        t.getSemantics(find.bySemanticsLabel('Section index'));
    SemanticsData said() => node().getSemanticsData();
    expect(
      (said().value, said().increasedValue, said().decreasedValue),
      ('A', 'B', ''),
    );
    expect(said().hasAction(SemanticsAction.decrease), isFalse);
    t.semantics.increase(find.semantics.byLabel('Section index'));
    await t.pump();
    expect(headOf(t, 'B'), 0);
    expect(
      (said().value, said().increasedValue, said().decreasedValue),
      ('B', 'C', 'A'),
    );
    // Scrolled by hand it says the section at the top.
    control.jumpTo(4 * high * 6 + 30);
    await t.pump();
    await t.pump();
    expect(said().value, 'G');
    t.semantics.decrease(find.semantics.byLabel('Section index'));
    await t.pump();
    expect(headOf(t, 'F'), 0);
    reader.dispose();
  });

  testWidgets('its name comes in the languages', (t) async {
    final reader = t.ensureSemantics();
    await t.pumpWidget(
      Localizations(
        locale: const Locale('de'),
        delegates: const [
          RawWidgetsLocalizations.delegate,
          RawWidgetsLocalizations.widgetsDelegate,
        ],
        child: page(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Abschnittsindex'), findsOneWidget);
    reader.dispose();
  });

  testWidgets('rows that go above the screen move nothing on it', (t) async {
    await t.pumpWidget(page(rows: 30));
    await t.tapAt(t.getCenter(find.text('M')));
    await t.pump();
    expect(headOf(t, 'M'), 0);
    await t.pumpWidget(page(rows: 28));
    await t.pump();
    expect(headOf(t, 'M'), 0);
    await t.pumpWidget(page(rows: 33));
    await t.pump();
    expect(headOf(t, 'M'), 0);
  });
}
