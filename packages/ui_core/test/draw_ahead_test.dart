// RawDrawAhead: each piece is drawn once, unseen, after the first picture; a
// finger goes first.
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A piece that says its name and fills its box.
WidgetBuilder _piece(String name) =>
    (context) => Center(child: Text(name, semanticsLabel: 'piece $name'));

Widget _app({
  List<String> pieces = const ['a', 'b'],
  List<String> onWindow = const ['w'],
  bool? enabled = true,
  VoidCallback? onTap,
}) {
  final child = Center(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: const SizedBox.square(dimension: 80, child: Text('app')),
    ),
  );
  final builders = [for (final name in pieces) _piece(name)];
  final windowBuilders = [for (final name in onWindow) _piece(name)];
  return Directionality(
    textDirection: TextDirection.ltr,
    child: enabled == null
        ? RawDrawAhead(
            pieces: builders,
            windowPieces: windowBuilders,
            child: child,
          )
        : RawDrawAhead(
            pieces: builders,
            windowPieces: windowBuilders,
            enabled: enabled,
            child: child,
          ),
  );
}

// The piece that is drawn now, or null.
String? _drawn(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data!)
    .where((name) => name != 'app')
    .singleOrNull;

Future<void> _frame(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 16));

// What is drawn in each of the next [count] frames.
Future<List<String?>> _frames(WidgetTester tester, int count) async => [
  for (var i = 0; i < count; i++)
    await _frame(tester).then((_) => _drawn(tester)),
];

// Frames until something is drawn; how many it took.
Future<int> _untilDrawn(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    if (_drawn(tester) != null) return i;
    await _frame(tester);
  }
  fail('nothing was drawn');
}

void main() {
  testWidgets('it waits while the app holds back its first frame', (
    tester,
  ) async {
    tester.binding
      ..resetFirstFrameSent()
      ..deferFirstFrame();
    await tester.pumpWidget(_app());
    expect(await _frames(tester, 80), everyElement(isNull));
    tester.binding.allowFirstFrame();
    expect(await _frames(tester, 80), containsAllInOrder(['a', 'b', 'w']));
  });

  testWidgets('by default a debug build draws nothing ahead', (tester) async {
    await tester.pumpWidget(_app(enabled: null));
    expect(await _frames(tester, 80), everyElement(isNull));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });

  testWidgets('each piece has two frames, those on the window come last, and '
      'then it rests', (tester) async {
    await tester.pumpWidget(_app());
    expect(await _untilDrawn(tester), greaterThan(3), reason: 'the page first');
    final faint = find.byWidgetPredicate(
      (widget) => widget is Opacity && widget.opacity == 1 / 255,
    );
    expect(faint, findsOneWidget);
    expect(await _frames(tester, 3), ['a', 'b', 'b']);
    expect(await _frames(tester, 1), ['w']);
    expect(faint, findsNothing);
    expect(await _frames(tester, 3), ['w', null, null]);
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });

  testWidgets('it waits for frames that come quickly, but not for ever', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    var slow = 0;
    while (_drawn(tester) == null && slow++ < 100) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(slow, inInclusiveRange(55, 65));
  });

  testWidgets('nothing of a piece is pressed or heard', (tester) async {
    final semantics = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpWidget(_app(onTap: () => taps++));
    await _untilDrawn(tester);
    expect(find.bySemanticsLabel(RegExp('piece')), findsNothing);
    await tester.tapAt(tester.getCenter(find.byType(GestureDetector)));
    expect(taps, 1);
    semantics.dispose();
  });

  testWidgets('a touch has the next 40 frames, and the piece it broke off is '
      'drawn again', (tester) async {
    await tester.pumpWidget(_app());
    await _untilDrawn(tester);
    expect(_drawn(tester), 'a');
    await tester.tapAt(const Offset(5, 5));
    expect(await _frames(tester, 40), everyElement(isNull));
    await _untilDrawn(tester);
    expect(_drawn(tester), 'a');
  });

  testWidgets('it waits for a finger that stays down', (tester) async {
    await tester.pumpWidget(_app());
    await _untilDrawn(tester);
    final finger = await tester.startGesture(const Offset(5, 5));
    expect(await _frames(tester, 100), everyElement(isNull));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    await finger.up();
    expect(await _frames(tester, 40), everyElement(isNull));
    await _untilDrawn(tester);
    expect(_drawn(tester), 'a');
  });

  testWidgets('it waits for a list that scrolls by itself', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RawDrawAhead(
          enabled: true,
          pieces: [_piece('a'), _piece('b')],
          child: ListView(
            controller: scroll,
            children: const [SizedBox(height: 5000)],
          ),
        ),
      ),
    );
    await _untilDrawn(tester);
    unawaited(
      scroll.animateTo(
        2000,
        duration: const Duration(seconds: 2),
        curve: Curves.linear,
      ),
    );
    await _frames(tester, 2);
    expect(await _frames(tester, 120), everyElement(isNull));
    await _untilDrawn(tester);
    expect(scroll.offset, 2000);
  });

  testWidgets('it waits for a page that comes in', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    Route<void> page() => PageRouteBuilder(
      pageBuilder: (context, _, _) => const SizedBox.expand(),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RawDrawAhead(
          enabled: true,
          pieces: [_piece('a'), _piece('b')],
          child: Navigator(
            key: navigator,
            onGenerateRoute: (settings) => page(),
          ),
        ),
      ),
    );
    await _untilDrawn(tester);
    unawaited(navigator.currentState!.push(page()));
    await _frames(tester, 2);
    expect(await _frames(tester, 38), everyElement(isNull));
    await _untilDrawn(tester);
  });

  testWidgets('a mouse that only passes over breaks nothing off', (
    tester,
  ) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await tester.pumpWidget(_app());
    await _untilDrawn(tester);
    await mouse.moveTo(const Offset(200, 200));
    expect(await _frames(tester, 3), ['a', 'b', 'b']);
  });

  testWidgets('what turns up later goes before the rest, once', (tester) async {
    await tester.pumpWidget(_app());
    void add(String name) => RawDrawAhead.add(
      tester.element(find.text('app')),
      'glass on a picture',
      pieces: [_piece(name)],
    );
    await _untilDrawn(tester);
    add('late');
    add('again');
    expect(await _frames(tester, 7), ['a', 'late', 'late', 'b', 'b', 'w', 'w']);
    await _frame(tester);
    add('third');
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
    RawDrawAhead.add(
      tester.element(find.text('app')),
      'another kind',
      windowPieces: [_piece('new')],
    );
    await _untilDrawn(tester);
    expect(_drawn(tester), 'new', reason: 'it begins again');
  });

  testWidgets('without one round it, more pieces are nobody\'s', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Text('app'),
      ),
    );
    RawDrawAhead.add(
      tester.element(find.text('app')),
      'glass',
      pieces: [_piece('a')],
    );
    expect(await _frames(tester, 10), everyElement(isNull));
  });

  testWidgets('it leaves the app the room it has itself', (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RawDrawAhead(
            enabled: true,
            pieces: [_piece('a')],
            child: const SizedBox(width: 120, height: 40),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RawDrawAhead)), const Size(120, 40));
    await _untilDrawn(tester);
    expect(tester.getSize(find.byType(RawDrawAhead)), const Size(120, 40));
    expect(tester.takeException(), isNull);
  });
}
