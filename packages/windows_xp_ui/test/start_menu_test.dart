import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMenuRow;

import 'app.dart';

void main() {
  useWholePixels();

  late List<String> done;
  setUp(() {
    done = [];
    TestWidgetsFlutterBinding
        .instance
        .platformDispatcher
        .views
        .first
        .physicalSize = const Size(
      800,
      600,
    );
  });

  WinXpStartEntry entry(
    String label, {
    String? detail,
    bool enabled = true,
    List<WinXpMenuEntry>? children,
  }) => WinXpStartEntry(
    icon: const SizedBox(),
    label: label,
    detail: detail,
    onPressed: enabled && children == null ? () => done.add(label) : null,
    children: children,
  );

  // A bar at the foot of the window, with the menu on its button.
  Widget bar({
    TextDirection textDirection = TextDirection.ltr,
    double textScale = 1,
    List<WinXpStartEntry>? pinned,
    List<WinXpStartEntry>? recent,
    List<WinXpStartEntry>? places,
    WinXpStyle? style,
  }) => app(
    textDirection: textDirection,
    textScale: textScale,
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Spacer(),
        WinXpTaskbar(
          start: WinXpStartMenu(
            picture: const SizedBox(key: ValueKey('picture')),
            name: const Text('Dana'),
            pinned:
                pinned ??
                [
                  entry('Today', detail: '5 tasks'),
                  entry('Mail', detail: '2 new'),
                ],
            recent:
                recent ??
                [entry('Notes'), entry('Maps', enabled: false), entry('Clock')],
            programs: entry(
              'All &Programs',
              children: [
                for (final name in ['Calendar', 'Paint', 'Radio'])
                  WinXpMenuEntry(label: name, onPressed: () => done.add(name)),
              ],
            ),
            places:
                places ??
                [
                  entry('My Projects'),
                  entry('My Pictures'),
                  const WinXpStartEntry.divider(),
                  entry('Settings'),
                  entry('Search'),
                ],
            actions: [
              WinXpStartEntry.logOff(
                label: '&Log Off',
                onPressed: () => done.add('log off'),
              ),
              WinXpStartEntry.turnOff(
                label: 'T&urn Off',
                onPressed: () => done.add('turn off'),
              ),
            ],
            onOpenChanged: (isOpen) => done.add(isOpen ? 'open' : 'closed'),
            semanticLabel: 'Start',
            style: style,
            builder: (context, anchor) => WinXpStartButton(
              onPressed: anchor.toggle,
              child: const Text('start'),
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> open(
    WidgetTester tester, [
    PointerDeviceKind kind = PointerDeviceKind.mouse,
  ]) async {
    await tester.tap(find.text('start'), kind: kind);
    await tester.pumpAndSettle();
  }

  Future<void> keys(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
    for (final key in keys) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
    }
  }

  // The label of the row that has the focus.
  String focused(WidgetTester tester) {
    final context = FocusManager.instance.primaryFocus!.context!;
    final texts = find
        .descendant(
          of: find.byWidget(context.widget),
          matching: find.byType(Text),
        )
        .evaluate();
    return (texts.first.widget as Text).data!;
  }

  const up = LogicalKeyboardKey.arrowUp, down = LogicalKeyboardKey.arrowDown;
  const left = LogicalKeyboardKey.arrowLeft;
  const right = LogicalKeyboardKey.arrowRight;
  const enter = LogicalKeyboardKey.enter, escape = LogicalKeyboardKey.escape;

  testWidgets('has the measures of the real one', (tester) async {
    await tester.pumpWidget(bar());
    await open(tester);
    // The head of 65, the line of 2, two rows of 40 with a second line, a line
    // of 8 and three more rows, the line and the row with the arrow, the foot.
    const top = 600 - 30 - (65 + 2 + 4 + 5 * 40 + 8 + 3 + 35 + 41);
    expect(
      tester.getRect(find.byKey(const ValueKey('picture'))),
      const Rect.fromLTWH(9, top + 9.0, 48, 48),
    );
    expect(tester.getTopLeft(find.text('Today')).dx, 45);
    expect(tester.getTopLeft(find.text('My Projects')).dx, 225);
    double row(String label) => tester.getTopLeft(find.text(label)).dy;
    expect(row('Mail') - row('Today'), 40);
    expect(row('Clock') - row('Maps'), 40);
    expect(row('My Pictures') - row('My Projects'), 32);
    expect(row('Settings') - row('My Pictures'), 40);
    expect(tester.getTopRight(find.text('Turn Off')).dx, closeTo(369, 2));
    expect(
      tester.getBottomLeft(find.text('5 tasks')).dy -
          tester.getTopLeft(find.text('Today')).dy,
      26,
    );
  }, variant: desktop);

  testWidgets('has the colours of the real one', (tester) async {
    await tester.pumpWidget(bar());
    await open(tester);
    // Of the menu alone, without the page.
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final colors = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = (await image.toByteData())!;
      final width = image.width;
      image.dispose();
      return (int x, int y) => data.getUint32((y * width + x) * 4) >> 8;
    }))!;
    for (final (part, x, y, real) in const [
      ('the head', 200, 32, 0x1C6FD6),
      ('its foot', 200, 63, 0x4893ED),
      ('the line below', 150, 65, 0xFF8716),
      ('the apps', 100, 72, 0xFFFFFF),
      ('the middle', 190, 200, 0x95BDEE),
      ('the places', 300, 72, 0xD3E5FA),
      ('the line of the foot', 100, 317, 0x1A66CD),
      ('the foot', 30, 318, 0x438BE4),
      ('the arrow', 131, 294, 0x80D580),
    ]) {
      for (final shift in const [16, 8, 0]) {
        expect(
          (colors(x, y) >> shift) & 0xFF,
          closeTo((real >> shift) & 0xFF, 5),
          reason: '$part: ${colors(x, y).toRadixString(16)}',
        );
      }
    }
  }, variant: desktop);

  testWidgets('opens and closes as the mouse goes down', (tester) async {
    await tester.pumpWidget(bar());
    final start = tester.getCenter(find.text('start'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.down(start);
    await tester.pumpAndSettle();
    expect(done, ['open']);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(done, ['open']);
    await mouse.down(start);
    await tester.pumpAndSettle();
    expect(done, ['open', 'closed']);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(done, ['open', 'closed']);

    // Let go somewhere else, the next press counts as well.
    await mouse.down(start);
    await tester.pumpAndSettle();
    await mouse.moveTo(const Offset(700, 100));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(done, ['open', 'closed', 'open']);
    await keys(tester, [LogicalKeyboardKey.escape, LogicalKeyboardKey.enter]);
    expect(done, ['open', 'closed', 'open', 'closed', 'open']);
  });

  testWidgets('opens for a finger when it is lifted', (tester) async {
    await tester.pumpWidget(bar());
    final finger = await tester.startGesture(
      tester.getCenter(find.text('start')),
    );
    await tester.pumpAndSettle();
    expect(done, isEmpty);
    await finger.up();
    await tester.pumpAndSettle();
    expect(done, ['open']);
  });

  testWidgets('runs a command and closes', (tester) async {
    await tester.pumpWidget(bar());
    await open(tester);
    await tester.tap(find.text('Maps'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(done, ['open']);
    await tester.tap(find.text('5 tasks'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(done, ['open', 'closed', 'Today']);
    expect(find.text('Today'), findsNothing);
    await open(tester);
    await tester.tap(find.text('Turn Off'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(done.last, 'turn off');
    await open(tester);
    await tester.tapAt(const Offset(600, 585), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Today'), findsNothing);
  }, variant: desktop);

  testWidgets('goes through both columns with the arrows', (tester) async {
    await tester.pumpWidget(bar());
    await open(tester);
    await keys(tester, [down]);
    expect(focused(tester), 'Today');
    await keys(tester, [down, down]);
    expect(focused(tester), 'Notes');
    // What is switched off is left out.
    await keys(tester, [down]);
    expect(focused(tester), 'Clock');
    await keys(tester, [up, up, up]);
    expect(focused(tester), 'Today');
    // Across, to the row beside it.
    await keys(tester, [right]);
    expect(focused(tester), 'My Projects');
    await keys(tester, [right]);
    expect(focused(tester), 'My Projects');
    await keys(tester, [down, down, down]);
    expect(focused(tester), 'Search');
    await keys(tester, [left]);
    expect(focused(tester), 'Notes');
    // Past the end of a column lies the foot, and after it the top.
    await keys(tester, [right]);
    expect(focused(tester), 'Search');
    await keys(tester, [down]);
    expect(focused(tester), 'Log Off');
    await keys(tester, [right]);
    expect(focused(tester), 'Turn Off');
    await keys(tester, [left, down]);
    expect(focused(tester), 'Today');
    await keys(tester, [up, up]);
    expect(focused(tester), 'Search');
    await keys(tester, [enter]);
    expect(done, ['open', 'closed', 'Search']);
  }, variant: desktop);

  testWidgets('mirrors with right-to-left text', (tester) async {
    await tester.pumpWidget(bar(textDirection: TextDirection.rtl));
    await open(tester);
    expect(
      tester.getTopRight(find.text('Today')).dx,
      greaterThan(tester.getTopRight(find.text('My Projects')).dx),
    );
    await keys(tester, [down, left]);
    expect(focused(tester), 'My Projects');
    await keys(tester, [right]);
    expect(focused(tester), 'Today');
  }, variant: desktop);

  testWidgets('goes to a row by its letter', (tester) async {
    await tester.pumpWidget(bar());
    await open(tester);
    await keys(tester, [LogicalKeyboardKey.keyN]);
    expect(focused(tester), 'Notes');
    await tester.pump(const Duration(seconds: 2));
    await keys(tester, [LogicalKeyboardKey.keyS]);
    expect(focused(tester), 'Settings');
    await tester.pump(const Duration(seconds: 2));
    // An underlined letter chooses at once.
    await keys(tester, [LogicalKeyboardKey.keyU]);
    expect(done, ['open', 'closed', 'turn off']);
  }, variant: desktop);

  testWidgets('closes with Escape and gives the focus back', (tester) async {
    await tester.pumpWidget(bar());
    await keys(tester, [LogicalKeyboardKey.tab, enter]);
    expect(find.text('Today'), findsOneWidget);
    await keys(tester, [down, escape]);
    expect(find.text('Today'), findsNothing);
    await keys(tester, [enter]);
    expect(done, ['open', 'closed', 'open']);
  }, variant: desktop);

  testWidgets('opens all the apps beside itself and above the bar', (
    tester,
  ) async {
    await tester.pumpWidget(bar());
    await open(tester);
    await keys(tester, [LogicalKeyboardKey.keyP]);
    expect(focused(tester), 'Calendar');
    expect(tester.getTopLeft(find.text('Calendar')).dx, greaterThan(184));
    expect(
      tester.getBottomLeft(find.text('Radio')).dy,
      allOf(lessThan(570), greaterThan(540)),
    );
    await keys(tester, [left]);
    expect(find.text('Calendar'), findsNothing);
    expect(focused(tester), 'All Programs');
    await keys(tester, [right, down, enter]);
    expect(done, ['open', 'closed', 'Paint']);
    expect(find.text('Today'), findsNothing);
  }, variant: desktop);

  testWidgets('says each row with its second line', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(bar());
    await open(tester);
    expect(
      tester.getSemantics(find.text('5 tasks')),
      isSemantics(label: 'Today, 5 tasks', isButton: true, isEnabled: true),
    );
    expect(
      tester.getSemantics(find.text('Maps')),
      isSemantics(label: 'Maps', isEnabled: false),
    );
    semantics.dispose();
  }, variant: desktop);

  testWidgets('has room for a finger and scrolls when it is too high', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 420);
    await tester.pumpWidget(bar());
    await open(tester, PointerDeviceKind.touch);
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('picture'))).dy,
      greaterThanOrEqualTo(0),
    );
    expect(tester.getBottomRight(find.text('Turn Off')).dx, lessThan(360));
    for (final word in ['Today', 'My Projects', 'Log Off']) {
      final row = find.ancestor(
        of: find.text(word),
        matching: find.byType(RawMenuRow),
      );
      expect(
        tester.getSize(row).height,
        greaterThanOrEqualTo(40),
        reason: word,
      );
    }
    await tester.ensureVisible(find.text('All Programs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Programs'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Radio'));
    await tester.pumpAndSettle();
    expect(done.last, 'Radio');
  }, variant: phone);

  testWidgets('grows with large text and keeps long words inside', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1400);
    await tester.pumpWidget(
      bar(
        textScale: 2,
        recent: [entry('The files and settings of everybody in the house')],
        places: [entry('The pictures of last summer at the lake')],
      ),
    );
    await open(tester);
    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(find.textContaining('The files')).dy,
      lessThan(tester.getTopLeft(find.text('All Programs')).dy),
    );
  }, variant: desktop);

  testWidgets('takes its parts as they come', (tester) async {
    await tester.pumpWidget(
      app(
        WinXpStartMenu(
          name: const Text('Dana'),
          places: [entry('Search')],
          builder: (context, anchor) => WinXpStartButton(
            onPressed: anchor.toggle,
            child: const Text('start'),
          ),
        ),
      ),
    );
    await open(tester);
    expect(tester.takeException(), isNull);
    await keys(tester, [down]);
    expect(focused(tester), 'Search');
    await keys(tester, [left, down, enter]);
    expect(done, ['Search']);
  }, variant: desktop);
}
