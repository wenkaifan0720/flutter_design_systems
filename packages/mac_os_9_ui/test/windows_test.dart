// What windows, dialogs and the smaller parts round them do.

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:mac_os_9_ui/src/parts/arrows.dart';
import 'package:mac_os_9_ui/src/parts/outlines.dart';

import 'app.dart';

/// A desktop with a window that its user moves and changes.
class _Desk extends StatefulWidget {
  const _Desk({this.opensFrom, this.isResizable = true});

  final Rect? opensFrom;
  final bool isResizable;

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  Rect place = const Rect.fromLTWH(100, 80, 240, 160);
  bool isCollapsed = false;
  int changes = 0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 800,
    height: 600,
    child: Stack(
      children: [
        Positioned.fromRect(
          rect: place,
          child: Align(
            alignment: Alignment.topLeft,
            child: MacOs9Window(
              title: const Text('Notes'),
              opensFrom: widget.opensFrom,
              onClose: () {},
              onZoom: () {},
              isCollapsed: isCollapsed,
              onCollapsedChanged: (value) =>
                  setState(() => isCollapsed = value),
              place: place,
              onPlaceChanged: (now) => setState(() {
                place = now;
                changes++;
              }),
              isResizable: widget.isResizable,
              minSize: const Size(150, 100),
              child: const _Counter(),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topLeft,
    child: MacOs9Button(
      onPressed: () => setState(() => _count++),
      child: Text('Count $_count'),
    ),
  );
}

/// An app with a button that opens what [builder] builds.
Widget _opener(WidgetBuilder builder, {ValueChanged<Object?>? onClosed}) =>
    MacOs9App(
      debugShowCheckedModeBanner: false,
      home: Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder: (context) => MacOs9Button(
            onPressed: () async {
              final result = await showMacOs9Dialog<Object>(
                context: context,
                builder: builder,
              );
              onClosed?.call(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    );

Widget _question(BuildContext context) => MacOs9Dialog(
  title: const Text('Options'),
  actions: [
    MacOs9Button(
      isCancel: true,
      onPressed: () => Navigator.pop(context, 'no'),
      child: const Text('No'),
    ),
    MacOs9Button(
      isDefault: true,
      onPressed: () => Navigator.pop(context, 'yes'),
      child: const Text('Yes'),
    ),
  ],
  child: const SizedBox(width: 200, height: 40),
);

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

/// What a finger needs.
const _finger = MinimumTapTargetGuideline(
  size: Size(40, 40),
  link: 'https://m3.material.io/foundations/designing/structure',
);

/// A mouse at [at], which goes at the end of the test.
Future<TestGesture> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pump();
  return mouse;
}

void main() {
  useWholePixels();
  setUp(
    () =>
        TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .views
            .first
            .physicalSize = const Size(
          800,
          600,
        ),
  );

  final window = find.byType(MacOs9Window);
  final outline = find.byType(MacOs9Outlines);

  group('a window', () {
    testWidgets('moves when its outline is let go', (tester) async {
      await tester.pumpWidget(app(const _Desk()));
      final mouse = await tester.startGesture(
        const Offset(150, 91),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(outline, findsOneWidget);
      await mouse.moveBy(const Offset(40, 30));
      await mouse.moveBy(const Offset(10, -5));
      await tester.pump();
      expect(tester.getTopLeft(window), const Offset(100, 80));
      await mouse.up();
      await tester.pump();
      expect(outline, findsNothing);
      expect(tester.getTopLeft(window), const Offset(150, 105));
      await tester.pumpAndSettle();
    }, variant: desktop);

    testWidgets('gets the size that its corner is dragged to', (tester) async {
      await tester.pumpWidget(app(const _Desk()));
      Future<void> drag(Offset by) async {
        final corner = tester.getBottomRight(window) - const Offset(10, 10);
        final mouse = await tester.startGesture(
          corner,
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveBy(by);
        await tester.pump();
        await mouse.up();
        await tester.pump();
      }

      await drag(const Offset(30, 20));
      expect(tester.getSize(window), const Size(270, 180));
      // It stays large enough to take it again.
      await drag(const Offset(-400, -400));
      expect(tester.getSize(window), const Size(150, 100));
    }, variant: desktop);

    testWidgets('tells its new place once, counted from the press', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Desk()));
      final desk = tester.state<_DeskState>(find.byType(_Desk));
      final corner = tester.getBottomRight(window) - const Offset(10, 10);
      final mouse = await tester.startGesture(
        corner,
        kind: PointerDeviceKind.mouse,
      );
      // Several moves in a frame, past the smallest size and back.
      for (final to in const [
        Offset(-60, -10),
        Offset(-300, -300),
        Offset(-90, -40),
        Offset(25, 15),
      ]) {
        await mouse.moveTo(corner + to);
      }
      await tester.pump();
      expect(desk.changes, 0);
      await mouse.up();
      await tester.pump();
      expect(desk.changes, 1);
      expect(desk.place, const Rect.fromLTWH(100, 80, 265, 175));

      // A press that goes nowhere tells nothing.
      await tester.tapAt(const Offset(150, 91), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(desk.changes, 1);
    }, variant: desktop);

    testWidgets('only moves when its size is fixed', (tester) async {
      await tester.pumpWidget(app(const _Desk(isResizable: false)));
      final desk = tester.state<_DeskState>(find.byType(_Desk));
      await tester.dragFrom(
        tester.getBottomRight(window) - const Offset(10, 10),
        const Offset(30, 20),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(desk.changes, 0);
      await tester.dragFrom(
        const Offset(150, 91),
        const Offset(30, 20),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(desk.place, const Rect.fromLTWH(130, 100, 240, 160));
    }, variant: desktop);

    testWidgets('keeps its content while only its title shows', (tester) async {
      await tester.pumpWidget(app(const _Desk()));
      await tester.tap(find.text('Count 0'));
      await tester.pump();
      await tester.tapAt(const Offset(150, 91));
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(const Offset(150, 91));
      await tester.pumpAndSettle();
      expect(tester.getSize(window), const Size(240, 23));
      expect(find.text('Count 1'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Expand'));
      await tester.pump();
      expect(tester.getSize(window), const Size(240, 160));
      expect(find.text('Count 1'), findsOneWidget);
    }, variant: desktop);

    testWidgets('at the back only comes to the front with the first press', (
      tester,
    ) async {
      final log = <String>[];
      Widget desk({required bool isActive}) => app(
        SizedBox(
          width: 200,
          height: 120,
          child: MacOs9Window(
            title: const Text('Notes'),
            isActive: isActive,
            onActivate: () => log.add('front'),
            onClose: () => log.add('close'),
            child: MacOs9Button(
              onPressed: () => log.add('press'),
              child: const Text('Add'),
            ),
          ),
        ),
      );
      await tester.pumpWidget(desk(isActive: false));
      expect(find.bySemanticsLabel('Close'), findsNothing);
      await tester.tap(find.text('Add'), warnIfMissed: false);
      await tester.pump();
      expect(log, ['front']);
      await tester.pumpWidget(desk(isActive: true));
      await tester.tap(find.text('Add'));
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(log, ['front', 'press', 'close']);
    }, variant: desktop);

    testWidgets('keeps every press from the window behind it', (tester) async {
      var behind = 0;
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 300,
            height: 200,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: (_) => behind++,
                ),
                MacOs9Window(
                  title: const Text('Notes'),
                  info: const Text('3 items'),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: MacOs9Button(
                      onPressed: () {},
                      child: const Text('Add'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final window = tester.getRect(find.byType(MacOs9Window));
      for (var y = window.top + 1; y < window.bottom; y += 6) {
        for (var x = window.left + 1; x < window.right; x += 12) {
          final gesture = await tester.startGesture(
            Offset(x, y),
            kind: PointerDeviceKind.mouse,
          );
          await gesture.cancel();
          expect(behind, 0, reason: 'at $x, $y');
        }
      }
    }, variant: desktop);

    testWidgets('at the back has grey words, and a list with black ones', (
      tester,
    ) async {
      for (final isActive in [true, false]) {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 240,
              height: 160,
              child: MacOs9Window(
                title: const Text('Notes'),
                isActive: isActive,
                child: Column(
                  children: [
                    const MacOs9Text('Three notes'),
                    Expanded(
                      child: MacOs9ListBox<String>(
                        items: const ['Map'],
                        labelOf: (item) => item,
                        selected: const {},
                        onSelected: (items) {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        final colors = MacOs9ThemeData().colors;
        Color? colorOf(String words) =>
            DefaultTextStyle.of(tester.element(find.text(words))).style.color;
        expect(
          colorOf('Three notes'),
          isActive ? colors.text : colors.disabledText,
        );
        expect(colorOf('Map'), colors.text);
      }
    });

    testWidgets('opens from a folder with outlines', (tester) async {
      const folder = Rect.fromLTWH(600, 500, 32, 32);
      await tester.pumpWidget(app(const _Desk(opensFrom: folder)));
      await tester.pump();
      expect(outline, findsOneWidget);
      expect(
        tester.widget<MacOs9Outlines>(outline).windows.first.center.dx,
        greaterThan(500),
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump();
      expect(outline, findsNothing);
      expect(find.text('Count 0'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        app(const _Desk(opensFrom: folder), reduceMotion: true),
      );
      expect(outline, findsNothing);
      expect(find.text('Count 0'), findsOneWidget);
    }, variant: desktop);

    testWidgets('has boxes large enough for a finger', (tester) async {
      await tester.pumpWidget(app(const _Desk()));
      await tester.tapAt(const Offset(102, 82));
      await expectLater(tester, meetsGuideline(_finger));
      await tester.tap(find.bySemanticsLabel('Collapse'));
      await tester.pumpAndSettle();
      expect(find.text('Count 0'), findsNothing);
    }, variant: phone);
  });

  group('a dialog', () {
    testWidgets('closes with Return and Escape, not with a click beside it', (
      tester,
    ) async {
      final closed = <Object?>[];
      await tester.pumpWidget(_opener(_question, onClosed: closed.add));
      await _open(tester);
      await tester.tapAt(const Offset(780, 580));
      await tester.pumpAndSettle();
      expect(find.text('Yes'), findsOneWidget);
      // The button is dark first.
      const dark = Duration(milliseconds: 150);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump(dark);
      await tester.pumpAndSettle();
      await _open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump(dark);
      await tester.pumpAndSettle();
      expect(find.text('Yes'), findsNothing);
      expect(closed, ['yes', 'no']);
    }, variant: desktop);

    testWidgets('stands near the top and moves by its title', (tester) async {
      await tester.pumpWidget(_opener(_question));
      await _open(tester);
      final dialog = find.byType(MacOs9Dialog);
      final before = tester.getRect(dialog);
      expect(before.center.dx, closeTo(400, 1));
      expect(before.top, closeTo((600 - before.height) / 5, 1));
      await tester.dragFrom(
        before.topLeft + const Offset(30, 10),
        const Offset(-50, 60),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(dialog), before.topLeft + const Offset(-50, 60));
    }, variant: desktop);

    testWidgets('scrolls where there is no room for it', (tester) async {
      tester.view.physicalSize = const Size(320, 240);
      await tester.pumpWidget(
        _opener(
          (context) => MacOs9Dialog(
            title: const Text('Options'),
            actions: [MacOs9Button(onPressed: () {}, child: const Text('OK'))],
            child: Column(
              children: [
                for (var i = 0; i < 20; i++)
                  MacOs9Checkbox(
                    value: i.isEven,
                    onChanged: (_) {},
                    label: Text('Option $i'),
                  ),
              ],
            ),
          ),
        ),
      );
      await _open(tester);
      expect(tester.takeException(), isNull);
      final dialog = tester.getRect(find.byType(MacOs9Dialog));
      expect(dialog.bottom, lessThanOrEqualTo(240));
      expect(find.text('OK').hitTestable(), findsOneWidget);
    }, variant: both);
  });

  testWidgets('a progress bar says its value, and its stripes stand still with '
      'less motion', (tester) async {
    await tester.pumpWidget(
      app(const MacOs9ProgressBar(value: .4, semanticLabel: 'Copying')),
    );
    // VoiceOver on a Mac reads no value of its own.
    expect(
      tester.getSemantics(find.byType(MacOs9ProgressBar)),
      defaultTargetPlatform == TargetPlatform.macOS
          ? isSemantics(label: 'Copying, 40%')
          : isSemantics(label: 'Copying', value: '40'),
    );
    await tester.pumpWidget(app(const MacOs9ProgressBar(value: null)));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(
      app(const MacOs9ProgressBar(value: null), reduceMotion: true),
    );
    expect(tester.hasRunningAnimations, isFalse);
  }, variant: both);

  testWidgets('a slider goes from mark to mark', (tester) async {
    await tester.pumpWidget(
      app(
        Kept<double>(
          .5,
          (value, change) => MacOs9Slider(
            value: value,
            divisions: 4,
            autofocus: true,
            onChanged: change,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(valueOf<double>(tester), .75);
    await tester.drag(find.byType(MacOs9Slider), const Offset(-90, 0));
    await tester.pump();
    expect(valueOf<double>(tester), 0);
  }, variant: both);

  testWidgets('a balloon waits until the mouse rests, and goes soon after it', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        MacOs9Tooltip(
          message: 'Stops the timer.',
          child: MacOs9Button(onPressed: () {}, child: const Text('Stop')),
        ),
      ),
    );
    final message = find.text('Stops the timer.');
    final mouse = await _hover(tester, const Offset(20, 10));
    await tester.pump(const Duration(milliseconds: 400));
    expect(message, findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(message, findsOneWidget);
    await mouse.moveTo(const Offset(500, 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    expect(message, findsNothing);
  }, variant: desktop);

  testWidgets('a balloon stays on the screen on every side', (tester) async {
    for (final at in [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ]) {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 800,
            height: 600,
            child: Align(
              alignment: at,
              child: MacOs9Tooltip(
                key: ValueKey(at),
                message: 'Stops the timer and keeps the time in the report.',
                child: const SizedBox(width: 40, height: 20),
              ),
            ),
          ),
        ),
      );
      final target = tester.getRect(find.byType(MacOs9Tooltip));
      await tester.longPressAt(target.center);
      await tester.pump();
      final text = tester.getRect(find.textContaining('Stops the timer'));
      expect(
        const Rect.fromLTWH(0, 0, 800, 600).intersect(text),
        text,
        reason: '$at',
      );
      expect(text.overlaps(target), isFalse, reason: '$at');
      await tester.pumpAndSettle(const Duration(seconds: 2));
    }
  }, variant: phone);

  testWidgets('a triangle shows and hides what is below', (tester) async {
    await tester.pumpWidget(
      app(
        const MacOs9Disclosure(
          label: Text('More Options'),
          child: SizedBox(height: 40, child: Text('Below')),
        ),
      ),
    );
    expect(find.text('Below'), findsNothing);
    await tester.tap(find.text('More Options'));
    await tester.pumpAndSettle();
    expect(find.text('Below'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('More Options')),
      isSemantics(hasExpandedState: true, isExpanded: true, isButton: true),
    );
    await tester.tap(find.text('More Options'));
    await tester.pumpAndSettle();
    expect(find.text('Below'), findsNothing);
  }, variant: both);

  group('a date field', () {
    Widget field() => Kept<DateTime?>(
      DateTime(2026, 1, 31),
      (value, change) =>
          MacOs9DateField(labelText: 'Due:', value: value, onChanged: change),
      width: 240,
    );
    Finder arrow({required bool isUp}) => find.byWidgetPredicate(
      (widget) => widget is MacOs9ArrowFace && widget.isUp == isUp,
    );

    testWidgets('changes the part with the focus by its arrows', (
      tester,
    ) async {
      await tester.pumpWidget(app(field()));
      await tester.tap(arrow(isUp: true), kind: PointerDeviceKind.mouse);
      await tester.pump();
      // The month comes first; February ends earlier.
      expect(valueOf<DateTime?>(tester), DateTime(2026, 2, 28));
      await tester.tap(find.text('2026'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.tap(arrow(isUp: false), kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(valueOf<DateTime?>(tester), DateTime(2025, 2, 28));
    }, variant: desktop);

    testWidgets('goes on while an arrow is held', (tester) async {
      await tester.pumpWidget(app(field()));
      await tester.tap(find.text('31'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      final mouse = await tester.startGesture(
        tester.getCenter(arrow(isUp: false)),
        kind: PointerDeviceKind.mouse,
      );
      for (var i = 0; i < 9; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await mouse.up();
      await tester.pump(const Duration(seconds: 1));
      expect(valueOf<DateTime?>(tester), DateTime(2026, 1, 27));
    }, variant: desktop);

    testWidgets('steps with a finger without the focus', (tester) async {
      await tester.pumpWidget(app(field()));
      await tester.tap(arrow(isUp: false));
      await tester.pump();
      expect(valueOf<DateTime?>(tester), DateTime(2026, 1, 30));
      for (final isUp in const [true, false]) {
        final size = tester.getSize(arrow(isUp: isUp));
        expect(size.width, greaterThanOrEqualTo(40));
        expect(size.height, greaterThanOrEqualTo(34));
      }
    }, variant: phone);
  });

  testWidgets('the bar between two areas is dragged', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 407,
          height: 200,
          child: MacOs9SplitView(
            first: Text('Left'),
            second: Text('Right'),
            semanticLabel: 'Sidebar',
          ),
        ),
      ),
    );
    final before = tester.getTopLeft(find.text('Right')).dx;
    await tester.dragFrom(
      Offset(before - 4, 100),
      const Offset(60, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(tester.getTopLeft(find.text('Right')).dx, closeTo(before + 60, 1));
  }, variant: desktop);

  testWidgets('a page is there at once, and gone at once', (tester) async {
    await tester.pumpWidget(
      MacOs9App(
        home: Builder(
          builder: (context) => MacOs9Button(
            onPressed: () => Navigator.push(
              context,
              MacOs9PageRoute<void>(
                builder: (context) => MacOs9Button(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ),
            ),
            child: const Text('Next'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Next'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Next'), findsNothing);
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Next'), findsOneWidget);
  }, variant: desktop);
}
