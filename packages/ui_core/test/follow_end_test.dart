// A list that stays at its end until its reader looks elsewhere.
import 'dart:async' show unawaited;

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

void main() {
  late ScrollController scroll;
  final told = <bool>[];
  setUp(() {
    scroll = ScrollController();
    told.clear();
  });
  tearDown(() => scroll.dispose());

  Widget list(int rows, {bool still = false, double last = 50}) => _host(
    still: still,
    SizedBox(
      width: 200,
      height: 200,
      child: RawFollowEnd(
        controller: scroll,
        onFollowingChanged: told.add,
        builder: (context, details, child) => Stack(
          children: [
            child,
            if (!details.isFollowing)
              GestureDetector(onTap: details.toEnd, child: const Text('back')),
          ],
        ),
        child: ListView(
          controller: scroll,
          children: [
            for (var i = 0; i < rows; i++)
              SizedBox(
                height: i == rows - 1 ? last : 50,
                child: Text('row $i'),
              ),
          ],
        ),
      ),
    ),
  );
  double left() => scroll.position.extentAfter;

  Future<void> wheel(WidgetTester tester, double by) async {
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await tester.sendEventToBinding(
      pointer.hover(tester.getCenter(find.byType(ListView))),
    );
    await tester.sendEventToBinding(pointer.scroll(Offset(0, by)));
    await tester.pump();
  }

  // For a screen reader the browser scrolls an element of its own. As the list
  // gets shorter it moves that to the new end, and reports it a frame late, in
  // whole pixels.
  for (final (how, ends) in [
    ('after more came in', [450.0]),
    ('from half way there', [475.0, 450.0]),
  ]) {
    testWidgets(
      'the browser moving its own element to a shorter end is no reader, $how',
      (tester) async {
        const frame = Duration(milliseconds: 16);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(list(10));
        await tester.pumpAndSettle();
        // The last row goes, at once or in two steps.
        for (final end in ends) {
          await tester.pumpWidget(list(10, last: end - 450));
          await tester.pump(frame);
        }
        final short = scroll.position.maxScrollExtent;
        expect(short, 250);
        if (ends.length == 1) {
          await tester.pumpWidget(list(14));
          scroll.jumpTo(short + 1);
        } else {
          // The end it had on the way: past the end by now.
          scroll.jumpTo(ends.first - 200 + 1);
          await tester.pump(frame);
          await tester.pumpWidget(list(14));
        }
        for (var i = 0; i < 6; i++) {
          await tester.pump(frame);
        }
        expect(scroll.offset, greaterThan(short));
        await tester.pumpAndSettle();
        expect(left(), 0);
        expect(told, isEmpty);
        // The same place again is the reader's own scroll.
        scroll.jumpTo(short);
        await tester.pumpAndSettle();
        expect(scroll.offset, short);
        expect(told, [false]);
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }

  testWidgets('it starts at its end and follows what comes', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    expect(left(), 0);
    await tester.pumpWidget(list(11));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(left(), allOf(greaterThan(0), lessThan(50)), reason: 'on its way');
    await tester.pumpAndSettle();
    expect(left(), 0);
    expect(told, isEmpty);
  });

  testWidgets('one turn of the wheel lets go, and nothing moves then', (
    tester,
  ) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    await wheel(tester, -10);
    expect(told, [false]);
    final at = scroll.offset;
    await tester.pumpWidget(list(20));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    expect(left(), 0);
    expect(told, [false, true]);
    await tester.pumpWidget(list(21));
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('back at the end by hand, it follows again', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    await wheel(tester, -60);
    await wheel(tester, 80);
    expect(told, [false, true]);
    await tester.pumpWidget(list(12));
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('a tap on the status bar leads up while more comes in', (
    tester,
  ) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    var rows = 10;
    Future<void> comeIn(int frames) async {
      for (var i = 0; i < frames; i++) {
        if (i % 6 == 0) await tester.pumpWidget(list(++rows));
        await tester.pump(const Duration(milliseconds: 16));
      }
    }

    await comeIn(20);
    expect(left(), greaterThan(0), reason: 'on its way to the end');
    // As [RawStatusBarScrollToTop] does.
    final up = scroll.animateTo(
      0,
      duration: const Duration(seconds: 1),
      curve: Curves.easeOutCirc,
    );
    await comeIn(70);
    await up;
    expect(scroll.offset, 0);
    expect(told, [false]);
    // And down again by the app, it follows from there.
    unawaited(
      scroll.animateTo(
        rows * 50 - 200,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(rows + 4));
    await tester.pumpAndSettle();
    expect(left(), 0);
    expect(told, [false, true]);
  });

  testWidgets('a finger on the list holds it still', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    final finger = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
    );
    final at = scroll.offset;
    await tester.pumpWidget(list(11));
    await tester.pump(const Duration(milliseconds: 200));
    expect(scroll.offset, at);
    await finger.up();
    await tester.pumpAndSettle();
    expect(left(), 0);
  });

  testWidgets('a mouse dragged over the text lets go', (tester) async {
    await tester.pumpWidget(list(10));
    await tester.pump();
    final mouse = await tester.startGesture(
      tester.getCenter(find.byType(ListView)),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(40, 0));
    await mouse.up();
    await tester.pump();
    final at = scroll.offset;
    await tester.pumpWidget(list(11));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    expect(told, [false]);
  });

  testWidgets('Reduce Motion: at its new end at once', (tester) async {
    await tester.pumpWidget(list(10, still: true));
    await tester.pump();
    await tester.pumpWidget(list(12, still: true));
    await tester.pump();
    expect(left(), 0);
  });

  // Rows that come in on every frame, the text of an answer say.
  for (final frame in [16, 8]) {
    testWidgets('the end stays in view while it grows on every frame of '
        '$frame ms', (tester) async {
      Widget growing(double height) => _host(
        SizedBox(
          width: 200,
          height: 200,
          child: RawFollowEnd(
            controller: scroll,
            motion: const RawMotion.spring(dampingRatio: .95, stiffness: 120),
            builder: (context, details, child) => child,
            child: ListView(
              controller: scroll,
              children: [SizedBox(height: height)],
            ),
          ),
        ),
      );
      var height = 300.0;
      await tester.pumpWidget(growing(height));
      await tester.pump();
      // 400 pixels a second: some twenty lines.
      for (var ms = 0; ms < 3000; ms += frame) {
        height += .4 * frame;
        await tester.pumpWidget(growing(height));
        await tester.pump(Duration(milliseconds: frame));
        expect(left(), lessThan(48), reason: 'after $ms ms');
      }
      await tester.pumpAndSettle();
      expect(left(), 0);
    });
  }

  testWidgets('a mouse wheel lets go of an end that runs ahead', (
    tester,
  ) async {
    await tester.pumpWidget(list(20));
    await tester.pumpAndSettle();
    await tester.pumpWidget(list(24));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 32));
    await wheel(tester, -120);
    final at = scroll.offset;
    await tester.pumpWidget(list(28));
    await tester.pumpAndSettle();
    expect(scroll.offset, at);
    expect(told, [false]);
  });

  group('with a row to keep in view', () {
    final first = GlobalKey(), second = GlobalKey();

    // A chat under a bar 20 high: old rows, a question of 50 and its answer,
    // perhaps a second one.
    Widget chat(
      double answer, {
      double? next,
      double height = 200,
      double foot = 0,
      bool single = false,
      bool still = false,
    }) => _host(
      still: still,
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 200,
          height: height,
          child: RawFollowEnd(
            controller: scroll,
            keepInView: next == null ? first : second,
            onFollowingChanged: told.add,
            builder: (context, details, child) => Stack(
              children: [
                child,
                if (!details.isFollowing)
                  GestureDetector(
                    onTap: details.toEnd,
                    child: const Text('back'),
                  ),
              ],
            ),
            child: () {
              final padding = EdgeInsets.only(top: 20, bottom: foot);
              final rows = [
                for (var i = 0; i < 6; i++) const SizedBox(height: 50),
                SizedBox(key: first, height: 50),
                SizedBox(height: answer),
                if (next != null) ...[
                  SizedBox(key: second, height: 50),
                  SizedBox(height: next),
                ],
              ];
              return single
                  ? SingleChildScrollView(
                      controller: scroll,
                      padding: padding,
                      child: Column(children: rows),
                    )
                  : ListView(
                      controller: scroll,
                      padding: padding,
                      children: rows,
                    );
            }(),
          ),
        ),
      ),
    );
    double topOf(WidgetTester tester, GlobalKey row) =>
        tester.getTopLeft(find.byKey(row)).dy -
        tester.getTopLeft(find.byType(ListView)).dy;

    testWidgets('a short answer: it follows the end', (tester) async {
      await tester.pumpWidget(chat(0));
      await tester.pump();
      for (var answer = 10.0; answer <= 120; answer += 10) {
        await tester.pumpWidget(chat(answer));
        await tester.pump(const Duration(milliseconds: 16));
      }
      await tester.pumpAndSettle();
      expect(left(), 0);
      expect(topOf(tester, first), greaterThan(20));
      expect(told, isEmpty);
    });

    for (final still in [false, true]) {
      testWidgets('a long answer: it stops with the question at the top'
          '${still ? ', Reduce Motion' : ''}', (tester) async {
        await tester.pumpWidget(chat(0, still: still));
        await tester.pump();
        for (var answer = 10.0; answer <= 500; answer += 10) {
          await tester.pumpWidget(chat(answer, still: still));
          await tester.pump(const Duration(milliseconds: 16));
          expect(topOf(tester, first), greaterThanOrEqualTo(20));
        }
        await tester.pumpAndSettle();
        expect(topOf(tester, first), 20);
        expect(told, [false]);
        await tester.tap(find.text('back'));
        await tester.pumpAndSettle();
        expect(left(), 0);
        expect(told, [false, true]);
        // The end has no limit any more.
        await tester.pumpWidget(chat(700, still: still));
        await tester.pumpAndSettle();
        expect(left(), 0);
        expect(told, [false, true]);
      });
    }

    for (final single in [false, true]) {
      testWidgets('it lets go for a hidden row, not for the padding below the '
          'last${single ? ', one child' : ''}', (tester) async {
        // Below the question at the top there is room for 130.
        Widget answered(double answer) =>
            chat(answer, foot: 40, single: single);
        await tester.pumpWidget(answered(0));
        await tester.pumpAndSettle();
        await tester.pumpWidget(answered(120));
        await tester.pumpAndSettle();
        expect(left(), 30);
        expect(find.text('back'), findsNothing);
        // The lower half of a line, then of a row.
        await tester.pumpWidget(answered(140));
        await tester.pumpAndSettle();
        expect(find.text('back'), findsNothing);
        expect(told, isEmpty);
        await tester.pumpWidget(answered(160));
        await tester.pumpAndSettle();
        expect(find.text('back'), findsOneWidget);
        expect(told, [false]);
        await tester.pumpWidget(answered(120));
        await tester.pumpAndSettle();
        expect(find.text('back'), findsNothing);
        expect(told, [false, true]);
      });
    }

    testWidgets('a card at the end of an answer does not push it out', (
      tester,
    ) async {
      await tester.pumpWidget(chat(100));
      await tester.pumpAndSettle();
      expect(left(), 0);
      expect(told, isEmpty);
      await tester.pumpWidget(chat(350));
      await tester.pumpAndSettle();
      expect(topOf(tester, first), 20);
      expect(told, [false]);
    });

    testWidgets('a list that opens on a long answer shows its question', (
      tester,
    ) async {
      await tester.pumpWidget(chat(230));
      await tester.pumpAndSettle();
      expect(topOf(tester, first), 20);
      expect(told, [false]);
    });

    testWidgets('the next question follows anew', (tester) async {
      await tester.pumpWidget(chat(500));
      await tester.pumpAndSettle();
      await wheel(tester, -200);
      await tester.pumpWidget(chat(500, next: 0));
      await tester.pumpAndSettle();
      expect(left(), 0);
      expect(told.last, isTrue);
      await tester.pumpWidget(chat(500, next: 400));
      await tester.pumpAndSettle();
      expect(topOf(tester, second), 20);
      expect(told.last, isFalse);
    });

    testWidgets('its reader may go on to the end by hand', (tester) async {
      await tester.pumpWidget(chat(300));
      await tester.pumpAndSettle();
      await wheel(tester, 40);
      expect(told, [false]);
      await wheel(tester, 400);
      expect(told, [false, true]);
      await tester.pumpWidget(chat(380));
      await tester.pumpAndSettle();
      expect(left(), 0);
    });

    testWidgets('a view that gets smaller keeps the question', (tester) async {
      await tester.pumpWidget(chat(100));
      await tester.pumpAndSettle();
      expect(left(), 0);
      await tester.pumpWidget(chat(100, height: 120));
      await tester.pumpAndSettle();
      expect(topOf(tester, first), 20);
      expect(left(), greaterThan(0));
      expect(told, [false]);
      await tester.pumpWidget(chat(100));
      await tester.pumpAndSettle();
      expect(left(), 0);
      expect(told, [false, true]);
    });
  });

  testWidgets("the way back's place follows the reader's direction", (
    tester,
  ) async {
    final places = <Alignment>[];
    Widget aligned(AlignmentGeometry? alignment, TextDirection direction) {
      Widget build(
        BuildContext context,
        RawFollowEndDetails details,
        Widget child,
      ) {
        places.add(details.alignment);
        return child;
      }

      final list = ListView(controller: scroll);
      return _host(
        direction: direction,
        SizedBox.square(
          dimension: 200,
          child: alignment == null
              ? RawFollowEnd(controller: scroll, builder: build, child: list)
              : RawFollowEnd(
                  controller: scroll,
                  alignment: alignment,
                  builder: build,
                  child: list,
                ),
        ),
      );
    }

    for (final (alignment, direction, place) in [
      (null, TextDirection.rtl, Alignment.bottomCenter),
      (
        AlignmentDirectional.bottomEnd,
        TextDirection.ltr,
        Alignment.bottomRight,
      ),
      (AlignmentDirectional.bottomEnd, TextDirection.rtl, Alignment.bottomLeft),
      (Alignment.bottomRight, TextDirection.rtl, Alignment.bottomRight),
    ]) {
      await tester.pumpWidget(aligned(alignment, direction));
      expect(places.last, place);
    }
  });
}
