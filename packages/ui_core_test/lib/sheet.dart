/// Tests for a design system's sheets: on a phone a sheet must open at the
/// bottom, and in a wide window in the middle, as a dialog.
///
/// `testActionSheetPlace` tests the same for an action sheet, and
/// `testBesideSheet` a sheet at the bottom of a wide window.
///
/// ```dart
/// testSheetPlace(
///   app: (home) => PlannerApp(home: home),
///   open: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     builder: builder,
///   ),
///   openAtFoot: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     dialogFrom: null,
///     builder: builder,
///   ),
///   field: (controller, focusNode) =>
///       PlannerField(controller: controller, focusNode: focusNode),
/// );
/// ```
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

/// Tests that a sheet opens in the middle of a window that is 600 or wider, and
/// at the bottom of a narrower one, also when the window changes.
///
/// It also tests how the sheet closes and scrolls, and that a text field in it
/// keeps its text and its focus.
///
/// [open] opens the sheet from a context in the page, with what `builder`
/// builds, and without setting where it opens. [openAtFoot] does the same with
/// `dialogFrom: null`; null if there is no such option. [field] builds a text
/// field.
void testSheetPlace({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, WidgetBuilder builder) open,
  required Widget Function(TextEditingController controller, FocusNode focus)
  field,
  void Function(BuildContext context, WidgetBuilder builder)? openAtFoot,
  String name = 'a sheet',
}) {
  Widget note(BuildContext context) => const Text(_note);

  Future<void> show(
    WidgetTester tester,
    Size window, {
    WidgetBuilder? body,
    FocusNode? opener,
  }) => _show(
    tester,
    app: app,
    open: (context) => open(context, body ?? note),
    window: window,
    opener: opener,
  );

  _testPlace(
    name,
    app: app,
    open: (context) => open(context, note),
    openAtFoot: openAtFoot == null
        ? null
        : (context) => openAtFoot(context, note),
  );

  testWidgets(
    '$name goes with Escape and with a press beside it, and the focus '
    'goes back',
    (tester) async {
      final opener = FocusNode(debugLabel: 'opener');
      addTearDown(opener.dispose);
      for (final window in [_phone, const Size(1440, 900)]) {
        final beside = window == _phone
            ? const Offset(200, 20)
            : Offset(20, window.height / 2);
        for (final press in [false, true]) {
          await show(tester, window, opener: opener);
          expect(find.text(_note), findsOneWidget);
          expect(opener.hasPrimaryFocus, isFalse);
          if (press) {
            await tester.tapAt(beside);
          } else {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          }
          await tester.pumpAndSettle();
          final how = '${press ? 'a press beside it' : 'Escape'} at $window';
          expect(find.text(_note), findsNothing, reason: how);
          expect(opener.hasPrimaryFocus, isTrue, reason: how);
        }
      }
    },
  );

  testWidgets('$name in the middle appears where it stands with less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(
          disableAnimations: true,
          reduceMotion: true,
        );
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    const window = Size(1024, 800);
    await show(tester, window);
    final rest = await _drawn(tester);
    _inMiddle(rest, window);
    await _show(tester, app: app, open: (_) {}, window: window);
    open(tester.element(find.byKey(_page)), note);
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      if (find.text(_note).evaluate().isEmpty) continue;
      final sheet = await _drawn(tester, orNull: true);
      if (sheet.isEmpty) continue;
      expect(sheet.center, offsetMoreOrLessEquals(rest.center, epsilon: 2));
    }
    await tester.pumpAndSettle();
  });

  testWidgets('$name longer than a phone on its side scrolls', (tester) async {
    const window = Size(844, 390);
    tester.view
      ..padding = const FakeViewPadding(left: 47, right: 47, bottom: 21)
      ..viewPadding = const FakeViewPadding(left: 47, right: 47, bottom: 21);
    await show(
      tester,
      window,
      body: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 30; i++)
            SizedBox(height: 40, child: Text('Line $i')),
        ],
      ),
    );
    final sheet = await _drawn(tester);
    expect(sheet.top, greaterThanOrEqualTo(0));
    expect(sheet.bottom, lessThanOrEqualTo(window.height));
    final last = find.text('Line 30');
    for (var i = 0; i < 30 && last.hitTestable().evaluate().isEmpty; i++) {
      await tester.dragFrom(window.center(Offset.zero), const Offset(0, -120));
      await tester.pumpAndSettle();
    }
    expect(last.hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets("a tap on an iPhone's status bar leads what $name holds to its "
      'top', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 48)
      ..viewPadding = const FakeViewPadding(top: 48);
    await show(
      tester,
      _phone,
      body: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 40; i++)
            SizedBox(height: 40, child: Text('Line $i')),
        ],
      ),
    );
    final list = Scrollable.of(
      tester.element(find.text('Line 1')),
      axis: Axis.vertical,
    ).position;
    list.jumpTo(200);
    await tester.pump();
    tester.simulateStatusBarTap();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    expect(list.pixels, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a text field in $name keeps its words, its cursor and the '
      "keyboard as the window's width changes", (tester) async {
    final controller = TextEditingController(), focus = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focus.dispose);
    await show(tester, _phone, body: (context) => field(controller, focus));
    await tester.showKeyboard(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Leave it at the door');
    controller.selection = const TextSelection.collapsed(offset: 5);
    await tester.pumpAndSettle();
    final line = tester.state(find.byType(EditableText));
    for (final window in const [Size(1024, 874), _phone, Size(700, 900)]) {
      tester.view.physicalSize = window;
      await tester.pumpAndSettle();
      final now = 'in a window ${window.width.round()} wide';
      expect(tester.state(find.byType(EditableText)), same(line), reason: now);
      expect(focus.hasPrimaryFocus, isTrue, reason: now);
      expect(controller.text, 'Leave it at the door', reason: now);
      expect(controller.selection.baseOffset, 5, reason: now);
      expect(tester.testTextInput.isVisible, isTrue, reason: now);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('$name dragged half down stands open as the window grows wide', (
    tester,
  ) async {
    await show(
      tester,
      _phone,
      body: (_) => const SizedBox(height: 240, child: Text(_note)),
    );
    final sheet = await _drawn(tester);
    final finger = await tester.startGesture(
      sheet.topCenter + const Offset(0, 12),
    );
    for (var i = 0; i < 10; i++) {
      await finger.moveBy(Offset(0, sheet.height * .05));
      await tester.pump(const Duration(milliseconds: 16));
    }
    const window = Size(1024, 874);
    tester.view.physicalSize = window;
    await tester.pumpAndSettle();
    _inMiddle(await _drawn(tester), window);
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.text(_note), findsOneWidget);
    _inMiddle(await _drawn(tester), window);
  });
}

/// Tests that an action sheet opens in the middle of a window that is 600 or
/// wider, and at the bottom of a narrower one.
///
/// [app] puts a home page in the design system's app. [open] opens the action
/// sheet from a context in that page, with a title and an action for each of
/// `rows`, and without setting where it opens. [openAtFoot] does the same with
/// `dialogFrom: null`.
///
/// ```dart
/// testActionSheetPlace(
///   app: (home) => PlannerApp(home: home),
///   open: (context, rows) => showPlannerActionSheet(
///     context: context,
///     title: const Text('Move to'),
///     actions: [
///       for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
///     ],
///   ),
/// );
/// ```
void testActionSheetPlace({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, List<String> rows) open,
  void Function(BuildContext context, List<String> rows)? openAtFoot,
}) => _testPlace(
  'an action sheet',
  app: app,
  open: (context) => open(context, _rows),
  openAtFoot: openAtFoot == null
      ? null
      : (context) => openAtFoot(context, _rows),
);

/// Tests that a sheet at the bottom is as large as it is drawn. In a wide
/// window a press to its left or right closes it, and a drag there doesn't move
/// it. On a phone it closes when it is pulled down by more than half of its
/// height and let go.
///
/// [app] puts a home page in the design system's app. [open] opens the sheet
/// from a context in that page, at the bottom, with what `builder` builds.
/// [openActions] opens the action sheet, with an action for each of `rows`;
/// null if there is none.
///
/// ```dart
/// testBesideSheet(
///   app: (home) => PlannerApp(home: home),
///   open: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     dialogFrom: null,
///     builder: builder,
///   ),
/// );
/// ```
void testBesideSheet({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, WidgetBuilder builder) open,
  void Function(BuildContext context, List<String> rows)? openActions,
}) {
  void Function(BuildContext) holding(double height) =>
      (context) => open(
        context,
        (_) => SizedBox(height: height, child: const Text(_note)),
      );
  void actions(BuildContext context) => openActions!(context, _rows);
  for (final (name, show, tall) in [
    ('a sheet', holding(240), holding(400)),
    if (openActions != null) ('an action sheet', actions, actions),
  ]) {
    testWidgets('$name at the foot of a wide window ends at its sides', (
      tester,
    ) async {
      const window = Size(1440, 900);
      for (final end in [false, true]) {
        await _show(tester, app: app, open: show, window: window);
        final sheet = await _drawn(tester);
        _atFoot(sheet, window);
        final beside = Offset(
          end ? sheet.right + 40 : sheet.left - 40,
          sheet.center.dy,
        );
        expect(beside.dx, inExclusiveRange(0, window.width));
        final finger = await tester.startGesture(beside);
        for (var i = 0; i < 8; i++) {
          await finger.moveBy(const Offset(0, 10));
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(
          await _drawn(tester),
          sheet,
          reason: 'A drag at $beside moves it.',
        );
        await finger.up();
        await tester.pumpAndSettle();
        await tester.tapAt(beside);
        await tester.pumpAndSettle();
        expect(
          await _drawn(tester, orNull: true),
          Rect.zero,
          reason: 'A press at $beside leaves it open.',
        );
      }
    });

    testWidgets('$name pulled down by more than half of its height closes', (
      tester,
    ) async {
      await _show(tester, app: app, open: tall, window: const Size(390, 844));
      final sheet = await _drawn(tester);
      final finger = await tester.startGesture(
        sheet.topCenter + const Offset(0, 12),
      );
      // So far a finger may go before it drags.
      await finger.moveBy(const Offset(0, 20));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        await finger.moveBy(Offset(0, sheet.height * .06));
      }
      // It rests, so that it isn't thrown.
      await tester.pump(const Duration(milliseconds: 400));
      await finger.up();
      await tester.pumpAndSettle();
      expect(
        await _drawn(tester, orNull: true),
        Rect.zero,
        reason: 'It opens again, as if it were higher than it is drawn.',
      );
    });
  }
}

/// Tests that on a phone the design system's sheet and its action sheet cover
/// the navigation bar, and don't change while a finger drags them.
///
/// [app], [open] and [openActions] are as in [testSheetPlace] and
/// [testActionSheetPlace]. [overBar] makes a page of the design system's own
/// shell, with its navigation bar under the body it is given.
///
/// Each has its content where it is in an app with no bar, above a phone's home
/// bar, and draws no line along the bottom of the screen.
///
/// ```dart
/// testSheetOverBar(
///   app: (home) => PlannerApp(home: home),
///   overBar: (body) => PlannerShell(body: body),
///   open: (context, builder) => showPlannerSheet<void>(
///     context: context,
///     title: const Text('New task'),
///     builder: builder,
///   ),
///   openActions: (context, rows) => showPlannerActionSheet(
///     context: context,
///     title: const Text('Move to'),
///     actions: [
///       for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
///     ],
///   ),
/// );
/// ```
void testSheetOverBar({
  required Widget Function(Widget home) app,
  required Widget Function(Widget body) overBar,
  required void Function(BuildContext context, WidgetBuilder builder) open,
  required void Function(BuildContext context, List<String> rows) openActions,
}) {
  const homeBar = 34.0;
  for (final (name, show, first) in [
    (
      'a sheet',
      (BuildContext context) => open(
        context,
        (_) => const SizedBox(
          height: 420,
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Text(_note),
          ),
        ),
      ),
      _note,
    ),
    (
      'an action sheet',
      (BuildContext context) => openActions(context, _manyRows),
      _manyRows.first,
    ),
  ]) {
    testWidgets('$name looks the same while a finger drags it', (tester) async {
      debugDisableShadows = false;
      try {
        await _show(tester, app: app, open: show, window: _phone);
        final words = find.textContaining(
          RegExp(RegExp.escape(first), caseSensitive: false),
        );
        final sheet = await _drawn(tester);
        final rest = await _overBoth(tester);
        final top = tester.getRect(words).top;
        final finger = await tester.startGesture(
          sheet.topCenter + const Offset(0, 12),
        );
        for (var i = 0; i < 12; i++) {
          await finger.moveBy(const Offset(0, 20));
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.pump(const Duration(milliseconds: 400));
        final lower = (tester.getRect(words).top - top).round();
        final held = await _overBoth(tester);
        // Its handle may look different while it is held.
        final body = Rect.fromLTRB(
          sheet.left,
          sheet.top + 48,
          sheet.right,
          _phone.height - lower,
        );
        final (through, other) = _changed(rest, held, body, lower);
        expect(
          through,
          lessThan(.01),
          reason: 'The page shows through it while it is dragged.',
        );
        expect(
          other,
          lessThan(.01),
          reason: 'It looks different while it is dragged.',
        );
        await finger.up();
        await tester.pumpAndSettle();
      } finally {
        debugDisableShadows = true;
      }
    });
  }
  for (final (name, show, last) in [
    (
      'a sheet',
      (BuildContext context) => open(context, (_) => const Text(_note)),
      _note,
    ),
    (
      'an action sheet',
      (BuildContext context) => openActions(context, _rows),
      _rows.last,
    ),
  ]) {
    testWidgets("$name covers a phone's navigation bar", (tester) async {
      // As an app draws them: a test's own are blocks with an edge.
      debugDisableShadows = false;
      try {
        tester.view
          ..padding = const FakeViewPadding(top: 47, bottom: homeBar)
          ..viewPadding = const FakeViewPadding(top: 47, bottom: homeBar);
        await _show(tester, app: app, open: show, window: _phone);
        // In capitals where the design system writes them so.
        final words = find.textContaining(
          RegExp(RegExp.escape(last), caseSensitive: false),
        );
        final alone = tester.getRect(words);
        await _show(
          tester,
          app: (home) => app(overBar(home)),
          open: show,
          window: _phone,
        );
        expect(
          tester.getRect(words),
          rectMoreOrLessEquals(alone, epsilon: 0.5),
          reason: 'It stands where it does with no bar.',
        );
        expect(alone.bottom, lessThanOrEqualTo(_phone.height - homeBar));
        final line = await _lineAtBottom(tester);
        // What the page has there itself shows round a sheet that floats.
        await _show(
          tester,
          app: (home) => app(overBar(home)),
          open: (_) {},
          window: _phone,
        );
        expect(
          line,
          lessThan(await _lineAtBottom(tester) + 4),
          reason: 'The sheet draws a line along the bottom of the screen.',
        );
      } finally {
        debugDisableShadows = true;
      }
    });
  }
}

// The window over a white page and over a black one.
typedef _Both = ({ByteData white, ByteData black, int width});

Future<_Both> _overBoth(WidgetTester tester) async {
  final (white, width, _) = await _picture(tester);
  _pageColor.value = const Color(0xFF000000);
  await tester.pump();
  final (black, _, _) = await _picture(tester);
  _pageColor.value = const Color(0xFFFFFFFF);
  await tester.pump();
  return (white: white, black: black, width: width);
}

// The share of the pixels in [body] through which more of the page shows once
// the sheet is [lower], and the share of those that look different.
(double through, double other) _changed(
  _Both rest,
  _Both held,
  Rect body,
  int lower,
) {
  final width = rest.width;
  int page(_Both both, int at) => [
    for (var i = 0; i < 3; i++)
      (both.white.getUint8(at + i) - both.black.getUint8(at + i)).abs(),
  ].reduce(math.max);
  int between(ByteData one, int at, ByteData other, int below) => [
    for (var i = 0; i < 3; i++)
      (one.getUint8(at + i) - other.getUint8(below + i)).abs(),
  ].reduce(math.max);
  final barrier = page(rest, (8 * width + 8) * 4);
  var all = 0, through = 0, other = 0;
  for (var y = body.top.ceil(); y < body.bottom.floor(); y++) {
    for (var x = body.left.ceil(); x < body.right.floor(); x++) {
      final at = (y * width + x) * 4, below = at + lower * width * 4;
      final shows = page(rest, at);
      // The page beside a sheet that floats, and its shadow on it.
      if (shows * 2 > barrier) continue;
      all++;
      if (page(held, below) > shows + _faint) through++;
      if (between(rest.white, at, held.white, below) > _faint ||
          between(rest.black, at, held.black, below) > _faint) {
        other++;
      }
    }
  }
  expect(all, greaterThan(0), reason: 'No sheet is drawn.');
  return (through / all, other / all);
}

// How far the last row of pixels is from what stands a little above it, 0 to
// 255: a line drawn along the bottom of the screen stands out. Under a card that
// floats its shadow fades out there: what it changes by a little higher is no line.
Future<double> _lineAtBottom(WidgetTester tester) async {
  final (picture, width, height) = await _picture(tester);
  double mean(int y, int channel) {
    var sum = 0;
    for (var x = _least; x < width - _least; x++) {
      sum += picture.getUint8((y * width + x) * 4 + channel);
    }
    return sum / (width - 2 * _least);
  }

  double between(int one, int other) => [
    for (var i = 0; i < 3; i++)
      (mean(height - one, i) - mean(height - other, i)).abs(),
  ].reduce(math.max);

  // The nearer of two: at one of them something else may stand.
  final line = math.min(between(1, 6), between(1, 12));
  return math.max(0, line - between(6, 12));
}

void _testPlace(
  String name, {
  required Widget Function(Widget home) app,
  required void Function(BuildContext context) open,
  required void Function(BuildContext context)? openAtFoot,
}) => testWidgets('$name stands in the middle of a wide window, at the foot of '
    'a narrow one', (tester) async {
  for (final window in _wide) {
    await _show(tester, app: app, open: open, window: window);
    _inMiddle(await _drawn(tester), window);
  }
  for (final window in _narrow) {
    await _show(tester, app: app, open: open, window: window);
    _atFoot(await _drawn(tester), window);
  }
  if (openAtFoot != null) {
    const window = Size(1440, 900);
    await _show(tester, app: app, open: openAtFoot, window: window);
    _atFoot(await _drawn(tester), window);
  }
});

Future<void> _show(
  WidgetTester tester, {
  required Widget Function(Widget home) app,
  required void Function(BuildContext context) open,
  required Size window,
  FocusNode? opener,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  _pageColor = ValueNotifier(const Color(0xFFFFFFFF));
  addTearDown(_pageColor.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _window,
      child: KeyedSubtree(
        key: UniqueKey(),
        child: app(
          Focus(
            focusNode: opener,
            child: ValueListenableBuilder(
              valueListenable: _pageColor,
              builder: (context, color, _) => ColoredBox(
                key: _page,
                color: color,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (opener != null) {
    opener.requestFocus();
    await tester.pump();
  }
  open(tester.element(find.byKey(_page)));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void _inMiddle(Rect sheet, Size window) {
  expect(
    sheet.center,
    offsetMoreOrLessEquals(window.center(Offset.zero), epsilon: 5),
    reason: 'It stands at $sheet in a window of $window.',
  );
  expect(sheet.left, greaterThanOrEqualTo(12), reason: '$window');
  expect(sheet.top, greaterThanOrEqualTo(12), reason: '$window');
}

void _atFoot(Rect sheet, Size window) {
  expect(
    sheet.bottom,
    greaterThan(window.height - 48),
    reason: 'It stands at $sheet in a window of $window.',
  );
  expect(sheet.top, greaterThan(window.height * .3), reason: '$window');
}

// The sheet without its shadow and its glow: what hides the page. The page is
// drawn white and black; behind the barrier it changes, and under the sheet it
// doesn't, or far less where the sheet is glass.
Future<Rect> _drawn(WidgetTester tester, {bool orNull = false}) async {
  final (white, width, height) = await _picture(tester);
  _pageColor.value = const Color(0xFF000000);
  await tester.pump();
  final (black, _, _) = await _picture(tester);
  _pageColor.value = const Color(0xFFFFFFFF);
  await tester.pump();
  int change(int x, int y) {
    final at = (y * width + x) * 4;
    var sum = 0;
    for (var i = 0; i < 3; i++) {
      sum += (white.getUint8(at + i) - black.getUint8(at + i)).abs();
    }
    return sum;
  }

  // A barrier may be drawn in dots: its share is the most in the corner.
  var barrier = 0;
  for (var y = 0; y < _least; y++) {
    for (var x = 0; x < _least; x++) {
      barrier = math.max(barrier, change(x, y));
    }
  }
  // How far a square of hidden pixels goes up and to the left from each one.
  var over = List.filled(width + 1, 0);
  Rect? sheet;
  for (var y = 0; y < height; y++) {
    final row = List.filled(width + 1, 0);
    for (var x = 0; x < width; x++) {
      if (change(x, y) * 2 > barrier) continue;
      final int side = 1 + math.min(over[x], math.min(over[x + 1], row[x]));
      row[x + 1] = side;
      if (side < _least) continue;
      final square =
          Offset(x + 1.0 - _least, y + 1.0 - _least) &
          const Size.square(_least + 0.0);
      sheet = sheet?.expandToInclude(square) ?? square;
    }
    over = row;
  }
  if (sheet == null) {
    if (!orNull) fail('No sheet is drawn.');
    return Rect.zero;
  }
  // A key of glass beside the panel, such as Cancel, belongs to the sheet.
  for (final key in find.byType(RawButton).evaluate()) {
    final box = key.renderObject! as RenderBox;
    sheet = sheet!.expandToInclude(box.localToGlobal(Offset.zero) & box.size);
  }
  return sheet!;
}

Future<(ByteData, int, int)> _picture(WidgetTester tester) async =>
    (await tester.runAsync(() async {
      final image = await tester
          .renderObject<RenderRepaintBoundary>(find.byKey(_window))
          .toImage();
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      ))!;
      final size = (image.width, image.height);
      image.dispose();
      return (bytes, size.$1, size.$2);
    }))!;

// A mark, a dot of the barrier or a glint is smaller than this, and no sheet.
const _least = 24;
// Two channels nearer than this look the same.
const _faint = 10;
late ValueNotifier<Color> _pageColor;
const _window = ValueKey<String>('ui_core_test window');
const _page = ValueKey<String>('ui_core_test page');
const _note = 'Leave the parcel at the side door.';
const _rows = ['Rename', 'Duplicate', 'Archive'];
const _manyRows = [..._rows, 'Share', 'Print', 'Move', 'Pin', 'Download'];
const _phone = Size(402, 874);
const _narrow = [_phone, Size(599, 900)];
const _wide = [
  Size(600, 800),
  Size(834, 1194),
  Size(1024, 1300),
  Size(1440, 900),
  Size(2560, 1300),
];
