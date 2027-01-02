// What windows, dialogs, tool bars, sliders and tooltips do.

import 'dart:math' as math;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:windows_95_ui/src/parts/unroll.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

extension on RenderParagraph {
  /// The lines that it draws.
  int get lineCount => getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: text.toPlainText().length),
  ).map((box) => box.top.round()).toSet().length;
}

/// An app with a button that opens what [builder] builds.
Widget opener(
  WidgetBuilder builder, {
  ValueChanged<Object?>? onClosed,
  Win95Year year = Win95Year.y1998,
}) => WidgetsApp(
  color: const Color(0xFFC0C0C0),
  debugShowCheckedModeBanner: false,
  pageRouteBuilder: <T>(settings, page) => PageRouteBuilder<T>(
    settings: settings,
    transitionDuration: Duration.zero,
    pageBuilder: (context, _, _) => page(context),
  ),
  home: Win95Theme(
    data: Win95ThemeData(year: year),
    child: Win95Window(
      title: const Text('Notes'),
      menuBar: const Win95MenuBar(
        menus: [
          Win95MenuEntry(
            label: '&File',
            children: [Win95MenuEntry(label: 'New')],
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder: (context) => Win95Button(
            onPressed: () async {
              final result = await showWin95Dialog<Object>(
                context: context,
                builder: builder,
              );
              onClosed?.call(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  ),
);

Widget question({VoidCallback? help}) => Builder(
  builder: (context) => Win95Dialog(
    title: const Text('Save'),
    onHelp: help,
    actions: [
      Win95Button(
        isDefault: true,
        onPressed: () => Navigator.pop(context, 'yes'),
        child: const Text('Yes'),
      ),
      Win95Button(
        onPressed: () => Navigator.pop(context, 'no'),
        child: const Text('No'),
      ),
    ],
    child: const SizedBox(width: 200, height: 40),
  ),
);

Future<void> open(WidgetTester tester) async {
  await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
  await tester.pump();
  await tester.pump();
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

  group('a dialog', () {
    testWidgets('is there at once, in the middle', (tester) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final box = tester.getRect(find.byType(Win95Dialog));
      expect(box.center.dx, closeTo(400, 1));
      expect(box.center.dy, closeTo(300, 1));
      expect(tester.hasRunningAnimations, isFalse);
    }, variant: desktop);

    testWidgets('closes with Escape and with its box, and not with a click '
        'beside it', (tester) async {
      final closed = <Object?>[];
      await tester.pumpWidget(opener((_) => question(), onClosed: closed.add));
      await open(tester);
      await tester.tapAt(const Offset(700, 500));
      await tester.pump();
      expect(find.text('Yes'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Yes'), findsNothing);
      await open(tester);
      await tester.tap(find.byType(Win95TitleButton).last);
      await tester.pumpAndSettle();
      expect(find.text('Yes'), findsNothing);
      expect(closed, [null, null]);
    }, variant: desktop);

    testWidgets('gives Enter to its default button, or to the one with the '
        'focus', (tester) async {
      final closed = <Object?>[];
      await tester.pumpWidget(opener((_) => question(), onClosed: closed.add));
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, ['yes', 'no']);
    }, variant: desktop);

    testWidgets(
      'leaves Enter to a link with the focus, and not to a checkbox',
      (tester) async {
        final done = <String>[];
        await tester.pumpWidget(
          opener(
            (_) => Win95Dialog(
              title: const Text('Save'),
              actions: [
                Win95Button(
                  isDefault: true,
                  onPressed: () => done.add('OK'),
                  child: const Text('OK'),
                ),
              ],
              child: Column(
                children: [
                  Win95Link(
                    autofocus: true,
                    onPressed: () => done.add('link'),
                    child: const Text('Read more'),
                  ),
                  Win95Checkbox(
                    value: false,
                    onChanged: (_) => done.add('checkbox'),
                    label: const Text('All'),
                  ),
                ],
              ),
            ),
          ),
        );
        // The frame of the default button is black, its edge white without it.
        final button = find
            .descendant(
              of: find.widgetWithText(Win95Button, 'OK'),
              matching: find.byType(Win95Paint),
            )
            .first;
        const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
        await open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(done, ['link']);
        expect(
          button,
          paints
            ..rect()
            ..rect(color: white),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(done, ['link', 'OK']);
        expect(
          button,
          paints
            ..rect()
            ..rect(color: black),
        );
      },
      variant: desktop,
    );

    testWidgets('gives Enter in a field to its default button, and keeps it in '
        'a field of several lines', (tester) async {
      final closed = <Object?>[];
      Widget form(int lines) => Builder(
        builder: (context) => Win95Dialog(
          title: const Text('Name'),
          width: 240,
          actions: [
            Win95Button(
              isDefault: true,
              onPressed: () => Navigator.pop(context, lines),
              child: const Text('OK'),
            ),
          ],
          child: Win95TextField(maxLines: lines, autofocus: true),
        ),
      );
      await tester.pumpWidget(opener((_) => form(1), onClosed: closed.add));
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, [1]);
      await tester.pumpWidget(opener((_) => form(3), onClosed: closed.add));
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, [1]);
      expect(find.text('OK'), findsOneWidget);
    }, variant: desktop);

    testWidgets('leaves Enter and Escape to a list that is open in it', (
      tester,
    ) async {
      final closed = <Object?>[];
      Widget form() => Builder(
        builder: (context) => Win95Dialog(
          title: const Text('Look'),
          width: 200,
          actions: [
            Win95Button(
              isDefault: true,
              onPressed: () => Navigator.pop(context, 'ok'),
              child: const Text('OK'),
            ),
          ],
          child: Column(
            children: [
              Kept<String>(
                'Dark',
                (value, change) => Win95Select<String>(
                  items: [
                    for (final name in ['Dark', 'Light'])
                      Win95SelectItem(value: name, label: name),
                  ],
                  value: value,
                  onChanged: change,
                ),
              ),
              Win95Combobox<String>(
                options: const ['Large', 'Small'],
                onSelected: closed.add,
              ),
            ],
          ),
        ),
      );
      await tester.pumpWidget(opener((_) => form(), onClosed: closed.add));
      await open(tester);
      await tester.tap(
        find.byType(Win95Select<String>),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(valueOf<String>(tester), 'Light');
      expect(closed, isEmpty);
      await tester.tap(
        find.byType(Win95Combobox<String>),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, ['Small']);
      await tester.tap(
        find.byType(Win95Select<String>),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(closed, ['Small']);
      // Closed, Enter is for the dialog again.
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, ['Small', 'ok']);
    }, variant: desktop);

    testWidgets('moves when its title bar is let go, and not before', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final before = tester.getTopLeft(find.byType(Win95Dialog));
      final mouse = await tester.startGesture(
        before + const Offset(40, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(30, 20));
      await tester.pump();
      await mouse.moveBy(const Offset(30, 20));
      await tester.pump();
      expect(tester.getTopLeft(find.byType(Win95Dialog)), before);
      await mouse.up();
      await tester.pump();
      expect(
        tester.getTopLeft(find.byType(Win95Dialog)),
        before + const Offset(60, 40),
      );
    }, variant: desktop);

    testWidgets('can always be dragged back', (tester) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final at = tester.getTopLeft(find.byType(Win95Dialog));
      await tester.dragFrom(
        at + const Offset(40, 10),
        const Offset(3000, 3000),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      final box = tester.getTopLeft(find.byType(Win95Dialog));
      expect(box.dx, lessThan(800 - 20));
      expect(box.dy, lessThan(600 - 20));
    }, variant: desktop);

    for (final year in Win95Year.values) {
      testWidgets('greys the window behind it, and its menus in 1998 alone: '
          '${year.name}', (tester) async {
        await tester.pumpWidget(opener((_) => question(), year: year));
        Color ink() => tester
            .renderObject<RenderParagraph>(
              find.descendant(
                of: find.byType(Win95MenuBar),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color!;
        final active = ink();
        await open(tester);
        expect(ink(), year == Win95Year.y1995 ? active : isNot(active));
      }, variant: desktop);
    }

    testWidgets('gives the focus back', (tester) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(find.text('Yes'), findsOneWidget);
    }, variant: desktop);

    testWidgets('scrolls on a small screen and keeps its buttons', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 240);
      await tester.pumpWidget(
        opener(
          (_) => Win95Dialog(
            title: const Text('Long'),
            actions: [Win95Button(onPressed: () {}, child: const Text('OK'))],
            child: const SizedBox(width: 100, height: 900),
          ),
        ),
      );
      await open(tester);
      expect(tester.takeException(), isNull);
      expect(tester.getBottomLeft(find.text('OK')).dy, lessThan(240));
    }, variant: desktop);

    testWidgets('has targets of 40 for a finger', (tester) async {
      await tester.pumpWidget(opener((_) => question(help: () {})));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
        ),
      );
    }, variant: phone);

    testWidgets('is a dialog with a name for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      expect(find.semantics.byLabel('Save'), findsOne);
      expect(find.semantics.byLabel(RegExp('Close')), findsOne);
      semantics.dispose();
    }, variant: desktop);
  });

  testWidgets('the words of a label, a dialog and a status bar fit on every '
      'screen', (tester) async {
    addTearDown(tester.view.reset);
    final lines = <double, List<int>>{};
    for (final ratio in [1.0, 1.25, 1.5, 2.0, 2.5]) {
      final unit = ratio.round() / ratio;
      tester.view
        ..devicePixelRatio = ratio
        ..physicalSize = const Size(1600, 1200);
      await tester.pumpWidget(
        opener(
          (_) => const Win95Dialog(
            title: Text('Task'),
            width: 240,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Win95Field(
                  labelText: 'Assignee:',
                  labelWidth: 54,
                  child: Win95TextField(),
                ),
                Text('Somebody else has changed this task.'),
                Win95StatusBar(
                  panes: [
                    Win95StatusPane(Text('12 done'), width: 60),
                    Win95StatusPane(Text('Saved')),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await open(tester);
      final dialog = tester.getSize(find.byType(Win95Dialog));
      expect(dialog.width, moreOrLessEquals(240 * unit), reason: '$ratio');
      lines[ratio] = [
        for (final words in ['Assignee:', 'Somebody', '12 done'])
          tester
              .renderObject<RenderParagraph>(
                find.textContaining(words, findRichText: true).last,
              )
              .lineCount,
      ];
      await tester.pumpWidget(const SizedBox());
    }
    for (final MapEntry(key: ratio, value: count) in lines.entries) {
      expect(count, [1, 1, 1], reason: '$ratio');
    }
  }, variant: desktop);

  group('an underlined letter', () {
    final pressed = <String>[];
    final title = TextEditingController();
    setUp(() {
      pressed.clear();
      title.clear();
    });
    Widget form({bool canApply = true}) => Win95Dialog(
      title: const Text('Task'),
      width: 300,
      actions: [
        for (final name in ['&Apply', '&Help'])
          Win95Button(
            onPressed: canApply || name == '&Help'
                ? () => pressed.add(name)
                : null,
            child: Win95AccessText(name),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Win95Checkbox(
            value: false,
            onChanged: (_) => pressed.add('&Done'),
            label: const Win95AccessText('&Done'),
          ),
          Win95Field(
            labelText: '&Title:',
            labelWidth: 70,
            child: Win95TextField(controller: title),
          ),
          const Win95Field(
            labelText: '&Stage:',
            labelWidth: 70,
            child: Win95Select<String>(
              items: [Win95SelectItem(value: 'In work', label: 'In work')],
              value: 'In work',
              onChanged: print,
            ),
          ),
          Win95RadioGroup<String>(
            options: const ['&Low', 'H&igh'],
            groupValue: '&Low',
            labelOf: (option) => option,
            onChanged: pressed.add,
          ),
          Win95Button(
            onPressed: () => pressed.add('first S'),
            child: const Win95AccessText('&Save'),
          ),
        ],
      ),
    );
    Future<void> alt(WidgetTester tester, LogicalKeyboardKey letter) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
      await tester.sendKeyEvent(letter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
      await tester.pump();
    }

    bool focused(WidgetTester tester, Finder part) => tester
        .widgetList<Focus>(
          find.descendant(of: part, matching: find.byType(Focus)),
        )
        .any((focus) => focus.focusNode?.hasPrimaryFocus ?? false);

    testWidgets('with Alt presses a button and goes to a field', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => form()));
      await open(tester);
      await alt(tester, LogicalKeyboardKey.keyT);
      tester.testTextInput.enterText('Map');
      await tester.pump();
      expect(title.text, 'Map');
      // From inside the field, too.
      await alt(tester, LogicalKeyboardKey.keyA);
      await alt(tester, LogicalKeyboardKey.keyD);
      await alt(tester, LogicalKeyboardKey.keyI);
      expect(pressed, ['&Apply', '&Done', 'H&igh']);
    }, variant: desktop);

    testWidgets('works alone in a dialog, but not while typing', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => form()));
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      expect(pressed, ['&Help']);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyH);
      expect(pressed, ['&Help']);
    }, variant: desktop);

    testWidgets('does nothing for a button that is switched off', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => form(canApply: false)));
      await open(tester);
      await alt(tester, LogicalKeyboardKey.keyA);
      expect(pressed, isEmpty);
    }, variant: desktop);

    testWidgets('of two controls goes to each in turn and presses none', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => form()));
      await open(tester);
      final stage = find.byType(Win95Select<String>);
      final save = find.widgetWithText(Win95Button, 'Save');
      await alt(tester, LogicalKeyboardKey.keyS);
      final first = focused(tester, stage);
      expect(focused(tester, save), !first);
      await alt(tester, LogicalKeyboardKey.keyS);
      expect(focused(tester, stage), !first);
      expect(focused(tester, save), first);
      expect(pressed, isEmpty);
    }, variant: desktop);

    testWidgets('opens a menu of the window', (tester) async {
      await tester.pumpWidget(opener((_) => form()));
      await alt(tester, LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
    }, variant: desktop);

    testWidgets('is no part of the name for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(opener((_) => form()));
      await open(tester);
      expect(find.bySemanticsLabel(RegExp('&')), findsNothing);
      expect(tester.getSemantics(find.byType(EditableText)).label, 'Title:');
      handle.dispose();
    }, variant: desktop);

    testWidgets('stands in a label before its control', (tester) async {
      await tester.pumpWidget(opener((_) => form()));
      await open(tester);
      final label = tester.getRect(find.text('Title:'));
      final field = tester.getRect(find.byType(Win95TextField));
      final stage = tester.getRect(find.byType(Win95Select<String>));
      expect(field.left - label.left, 70);
      expect(stage.left, field.left);
      expect(label.top - field.top, 4);
      await tester.tapAt(label.center);
      await tester.pump();
      tester.testTextInput.enterText('Map');
      expect(title.text, 'Map');
    }, variant: desktop);
  });

  group('a window on a desktop', () {
    // A real mouse moves several times between two frames.
    Future<void> moves(
      WidgetTester tester,
      TestGesture mouse,
      Offset by,
    ) async {
      for (var i = 0; i < 4; i++) {
        await mouse.moveBy(by / 4);
      }
      await tester.pump();
    }

    Future<TestGesture> press(WidgetTester tester, Offset at) async {
      await tester.pumpWidget(app(const _Desk()));
      return tester.startGesture(at, kind: PointerDeviceKind.mouse);
    }

    Rect window(WidgetTester tester) =>
        tester.getRect(find.byType(Win95Window));

    testWidgets('goes where its title bar is let go', (tester) async {
      final mouse = await press(tester, const Offset(300, 70));
      await moves(tester, mouse, const Offset(100, 60));
      await moves(tester, mouse, const Offset(100, 60));
      expect(window(tester), const Rect.fromLTWH(100, 60, 320, 240));
      await mouse.up();
      await tester.pump();
      expect(window(tester), const Rect.fromLTWH(300, 180, 320, 240));
    }, variant: desktop);

    testWidgets('can always be reached again', (tester) async {
      final mouse = await press(tester, const Offset(300, 70));
      await moves(tester, mouse, const Offset(3000, 3000));
      await mouse.up();
      await tester.pump();
      // The point that the mouse held is still on the desktop.
      expect(window(tester).topLeft, const Offset(600, 590));
    }, variant: desktop);

    for (final (edge, from, cursor, to) in const [
      (
        'left',
        Offset(101, 180),
        SystemMouseCursors.resizeLeftRight,
        Rect.fromLTRB(70, 60, 420, 300),
      ),
      (
        'right',
        Offset(418, 180),
        SystemMouseCursors.resizeLeftRight,
        Rect.fromLTRB(100, 60, 390, 300),
      ),
      (
        'top',
        Offset(260, 61),
        SystemMouseCursors.resizeUpDown,
        Rect.fromLTRB(100, 40, 420, 300),
      ),
      (
        'bottom',
        Offset(260, 298),
        SystemMouseCursors.resizeUpDown,
        Rect.fromLTRB(100, 60, 420, 280),
      ),
      (
        'top left',
        Offset(112, 61),
        SystemMouseCursors.resizeUpLeftDownRight,
        Rect.fromLTRB(70, 40, 420, 300),
      ),
      (
        'top right',
        Offset(418, 75),
        SystemMouseCursors.resizeUpRightDownLeft,
        Rect.fromLTRB(100, 40, 390, 300),
      ),
      (
        'bottom left',
        Offset(101, 285),
        SystemMouseCursors.resizeUpRightDownLeft,
        Rect.fromLTRB(70, 60, 420, 280),
      ),
      (
        'bottom right',
        Offset(410, 298),
        SystemMouseCursors.resizeUpLeftDownRight,
        Rect.fromLTRB(100, 60, 390, 280),
      ),
      (
        'grip',
        Offset(412, 292),
        SystemMouseCursors.resizeUpLeftDownRight,
        Rect.fromLTRB(100, 60, 390, 280),
      ),
    ]) {
      testWidgets('takes its size from the $edge', (tester) async {
        final mouse = await press(tester, from);
        MouseCursor? cursor0() =>
            RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
        await tester.pump();
        expect(cursor0(), cursor);
        await moves(tester, mouse, const Offset(-30, -20));
        await mouse.up();
        await tester.pump();
        expect(window(tester), to);
      }, variant: desktop);
    }

    testWidgets('meets the mouse again after its smallest size', (
      tester,
    ) async {
      final mouse = await press(tester, const Offset(101, 285));
      await moves(tester, mouse, const Offset(400, -300));
      await moves(tester, mouse, const Offset(-250, 200));
      // Away from the corner, the mouse keeps its shape.
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.resizeUpRightDownLeft,
      );
      await mouse.up();
      await tester.pump();
      expect(window(tester), const Rect.fromLTRB(220, 60, 420, 200));
    }, variant: desktop);

    testWidgets('has no edges and no grip when its size is fixed', (
      tester,
    ) async {
      await tester.pumpWidget(app(const _Desk(isFixed: true)));
      await tester.dragFrom(
        const Offset(418, 298),
        const Offset(-30, -20),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(window(tester), const Rect.fromLTWH(100, 60, 320, 240));
      expect(find.byType(MouseRegion), findsNothing);
    }, variant: desktop);

    testWidgets('takes its size from a finger on the grip', (tester) async {
      await tester.pumpWidget(app(const _Desk()));
      await tester.dragFrom(const Offset(390, 290), const Offset(40, 30));
      await tester.pump();
      expect(window(tester), const Rect.fromLTWH(100, 60, 360, 270));
    }, variant: phone);
  });

  group('a window', () {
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
                Win95Window(
                  title: const Text('Notes'),
                  menuBar: const Win95MenuBar(
                    menus: [Win95MenuEntry(label: 'File', children: [])],
                  ),
                  toolbar: Win95Toolbar(
                    children: [
                      Win95ToolButton(
                        onPressed: () {},
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  statusBar: const Win95StatusBar(
                    panes: [Win95StatusPane(Text('Ready'))],
                  ),
                  child: const SizedBox.expand(),
                ),
              ],
            ),
          ),
        ),
      );
      final window = tester.getRect(find.byType(Win95Window));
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

    testWidgets('cuts off what is larger than it', (tester) async {
      await tester.pumpWidget(
        app(
          const SizedBox(
            width: 200,
            height: 120,
            child: Win95Window(
              title: Text('Notes'),
              child: OverflowBox(
                maxWidth: 400,
                child: SizedBox(width: 400, height: 20, key: Key('wide')),
              ),
            ),
          ),
        ),
      );
      final clip = find.ancestor(
        of: find.byKey(const Key('wide')),
        matching: find.byType(ClipRect),
      );
      final window = tester.getRect(find.byType(Win95Window));
      expect(
        tester.getRect(clip.first),
        window.intersect(tester.getRect(clip.first)),
      );
      expect(tester.getSize(clip.first).width, lessThan(200));
    }, variant: desktop);

    testWidgets('maximizes with a double click on its title', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 300,
            height: 200,
            child: Win95Window(
              title: const Text('Notes'),
              buttons: [
                Win95TitleButton.maximize(onPressed: () => pressed++),
                Win95TitleButton.close(onPressed: () {}),
              ],
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      const title = Offset(60, 12);
      await tester.tapAt(title, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(title, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(pressed, 1);
      await tester.tapAt(const Offset(269, 13), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(pressed, 2);
    }, variant: desktop);
  });

  group('a tooltip', () {
    Widget tips() => app(
      Row(
        children: [
          for (final name in ['Bold', 'Italic'])
            Win95Tooltip(
              message: 'Make $name',
              child: Win95ToolButton(onPressed: () {}, child: Text(name)),
            ),
        ],
      ),
    );

    testWidgets('comes below the pointer after it has rested', (tester) async {
      await tester.pumpWidget(tips());
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(300, 300));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(const Offset(12, 9));
      await tester.pump(const Duration(milliseconds: 550));
      expect(find.text('Make Bold'), findsNothing);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.pumpAndSettle();
      final tip = tester.getTopLeft(
        find
            .ancestor(
              of: find.text('Make Bold'),
              matching: find.byType(Win95Paint),
            )
            .first,
      );
      expect(tip, const Offset(12, 30));
      await mouse.moveTo(const Offset(300, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text('Make Bold'), findsNothing);
    }, variant: desktop);

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(
        app(
          reduceMotion: true,
          const Win95Tooltip(
            message: 'Make bold',
            child: SizedBox(width: 20, height: 20),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(300, 300));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(const Offset(12, 9));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(
        tester.widget<Win95Unroll>(find.byType(Win95Unroll)).animation.value,
        1,
      );
    }, variant: desktop);

    testWidgets('comes with a long press of a finger', (tester) async {
      await tester.pumpWidget(tips());
      await tester.longPress(find.text('Italic'));
      await tester.pumpAndSettle();
      expect(find.text('Make Italic'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
    }, variant: phone);
  });

  group('a slider', () {
    for (final (divisions, marks) in const [
      (null, 2),
      (4, 5),
      (20, 21),
      (50, 2),
    ]) {
      testWidgets('has $marks marks for $divisions steps', (tester) async {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 200,
              child: Win95Slider(
                value: 0,
                divisions: divisions,
                onChanged: (_) {},
              ),
            ),
          ),
        );
        // A mark is one pixel wide and two high, below the thumb.
        final found = <double>[];
        expect(
          find.byType(Win95Slider),
          paints..everything((method, arguments) {
            if (method == #drawRect &&
                (arguments.first as Rect).size == const Size(1, 2)) {
              found.add((arguments.first as Rect).top);
            }
            return true;
          }),
        );
        final lowest = found.reduce(math.max);
        expect(found.where((top) => top == lowest), hasLength(marks));
      }, variant: desktop);
    }

    Widget slider() => app(
      Kept<double>(
        0.5,
        (value, change) => Win95Slider(
          value: value,
          onChanged: change,
          divisions: 10,
          semanticLabel: 'Speed',
        ),
        width: 127 + 16 + 11,
      ),
    );

    testWidgets('follows the mouse and the arrow keys', (tester) async {
      await tester.pumpWidget(slider());
      final mouse = await tester.startGesture(
        const Offset(77, 12),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(const Offset(400, 12));
      await tester.pump();
      expect(valueOf<double>(tester), 1);
      await mouse.up();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(valueOf<double>(tester), closeTo(0.9, 1e-9));
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pump();
      expect(valueOf<double>(tester), 0);
    }, variant: desktop);
  });

  group('a tool bar', () {
    testWidgets('is one stop for Tab, with arrows inside', (tester) async {
      final pressed = <String>[];
      await tester.pumpWidget(
        app(
          Win95Toolbar(
            children: [
              for (final name in ['New', 'Done', 'Find'])
                Win95ToolButton(
                  onPressed: () => pressed.add(name),
                  child: Text(name),
                ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, ['Done']);
    }, variant: desktop);

    testWidgets('goes on in a second line when it is narrow', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 120,
            child: Win95Toolbar(
              children: [
                for (final name in ['New Task', 'Mark Done', 'Find'])
                  Win95ToolButton(onPressed: () {}, child: Text(name)),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('Mark Done')).dy,
        greaterThan(tester.getBottomLeft(find.text('New Task')).dy),
      );
    }, variant: desktop);
  });

  testWidgets('a split view moves with the mouse and the keys', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 404,
          height: 100,
          child: Win95SplitView(
            first: SizedBox.expand(key: Key('first')),
            second: SizedBox.expand(),
          ),
        ),
      ),
    );
    double width() => tester.getSize(find.byKey(const Key('first'))).width;
    expect(width(), 200);
    await tester.dragFrom(
      const Offset(202, 50),
      const Offset(50, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(width(), closeTo(250, 2));
  }, variant: desktop);

  testWidgets('a menu title shows its edge under the pointer', (tester) async {
    await tester.pumpWidget(
      app(
        const Win95MenuBar(
          menus: [
            Win95MenuEntry(
              label: 'File',
              children: [Win95MenuEntry(label: 'New')],
            ),
          ],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(300, 300));
    addTearDown(mouse.removePointer);
    final name = find.byWidgetPredicate(
      (widget) => widget is Win95Paint && widget.painter != null,
    );
    expect(name, isNot(paints..rect(color: const Color(0xFFFFFFFF))));
    await mouse.moveTo(const Offset(10, 9));
    await tester.pump();
    expect(name, paints..rect(color: const Color(0xFFFFFFFF)));
  }, variant: desktop);
}

// A desktop that keeps the place of its window.
class _Desk extends StatefulWidget {
  const _Desk({this.isFixed = false});

  final bool isFixed;

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  Rect _place = const Rect.fromLTWH(100, 60, 320, 240);

  void _put(Rect place) => setState(() => _place = place);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fromRect(
        rect: _place,
        child: Win95Window(
          title: const Text('Notes'),
          minSize: const Size(200, 120),
          place: _place,
          onPlaceChanged: _put,
          isResizable: !widget.isFixed,
          statusBar: const Win95StatusBar(panes: [Win95StatusPane(SizedBox())]),
          child: const SizedBox.expand(),
        ),
      ),
    ],
  );
}
