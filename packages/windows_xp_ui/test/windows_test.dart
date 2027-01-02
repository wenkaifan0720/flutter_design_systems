// What windows, dialogs, tooltips, the side and the task bar do.

import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:windows_xp_ui/src/parts/unroll.dart';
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
Widget opener(WidgetBuilder builder, {ValueChanged<Object?>? onClosed}) =>
    WidgetsApp(
      color: const Color(0xFFECE9D8),
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(settings, page) => PageRouteBuilder<T>(
        settings: settings,
        transitionDuration: Duration.zero,
        pageBuilder: (context, _, _) => page(context),
      ),
      home: WinXpTheme(
        data: WinXpThemeData.light(),
        child: WinXpWindow(
          title: const Text('Notes'),
          menuBar: const WinXpMenuBar(
            menus: [
              WinXpMenuEntry(
                label: '&File',
                children: [WinXpMenuEntry(label: 'New')],
              ),
            ],
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: Builder(
              builder: (context) => WinXpButton(
                onPressed: () async {
                  final result = await showWinXpDialog<Object>(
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
  builder: (context) => WinXpDialog(
    title: const Text('Save'),
    onHelp: help,
    actions: [
      WinXpButton(
        isDefault: true,
        onPressed: () => Navigator.pop(context, 'yes'),
        child: const Text('Yes'),
      ),
      WinXpButton(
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
      final box = tester.getRect(find.byType(WinXpDialog));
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
      await tester.tap(find.byType(WinXpTitleButton).last);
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

    testWidgets('gives Enter in a field to its default button, and keeps it in '
        'a field of several lines', (tester) async {
      final closed = <Object?>[];
      Widget form(int lines) => Builder(
        builder: (context) => WinXpDialog(
          title: const Text('Name'),
          width: 240,
          actions: [
            WinXpButton(
              isDefault: true,
              onPressed: () => Navigator.pop(context, lines),
              child: const Text('OK'),
            ),
          ],
          child: WinXpTextField(maxLines: lines, autofocus: true),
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
        builder: (context) => WinXpDialog(
          title: const Text('Look'),
          width: 200,
          actions: [
            WinXpButton(
              isDefault: true,
              onPressed: () => Navigator.pop(context, 'ok'),
              child: const Text('OK'),
            ),
          ],
          child: Column(
            children: [
              Kept<String>(
                'Dark',
                (value, change) => WinXpSelect<String>(
                  items: [
                    for (final name in ['Dark', 'Light'])
                      WinXpSelectItem(value: name, label: name),
                  ],
                  value: value,
                  onChanged: change,
                ),
              ),
              WinXpCombobox<String>(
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
        find.byType(WinXpSelect<String>),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(valueOf<String>(tester), 'Light');
      expect(closed, isEmpty);
      await tester.tap(
        find.byType(WinXpCombobox<String>),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(closed, ['Small']);
      await tester.tap(
        find.byType(WinXpSelect<String>),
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

    testWidgets('moves with the mouse on its title bar', (tester) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final box = find.byType(WinXpDialog);
      final before = tester.getTopLeft(box);
      final mouse = await tester.startGesture(
        before + const Offset(40, 10),
        kind: PointerDeviceKind.mouse,
      );
      // Twice before the next frame.
      await mouse.moveBy(const Offset(30, 20));
      await mouse.moveBy(const Offset(10, 10));
      await tester.pump();
      expect(tester.getTopLeft(box), before + const Offset(40, 30));
      await mouse.moveBy(const Offset(-20, 5));
      await tester.pump();
      expect(tester.getTopLeft(box), before + const Offset(20, 35));
      await mouse.up();
      await tester.pump();
      expect(tester.getTopLeft(box), before + const Offset(20, 35));
    }, variant: desktop);

    testWidgets('comes back under the pointer from beyond an edge', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final box = find.byType(WinXpDialog);
      final before = tester.getTopLeft(box);
      final mouse = await tester.startGesture(
        before + const Offset(40, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(0, -700));
      await tester.pump();
      expect(tester.getTopLeft(box).dy, 0);
      await mouse.moveBy(const Offset(0, 710));
      await tester.pump();
      expect(tester.getTopLeft(box), before + const Offset(0, 10));
      await mouse.up();
    }, variant: desktop);

    testWidgets('can always be dragged back', (tester) async {
      await tester.pumpWidget(opener((_) => question()));
      await open(tester);
      final at = tester.getTopLeft(find.byType(WinXpDialog));
      await tester.dragFrom(
        at + const Offset(40, 10),
        const Offset(3000, 3000),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      final box = tester.getTopLeft(find.byType(WinXpDialog));
      expect(box.dx, lessThan(800 - 20));
      expect(box.dy, lessThan(600 - 20));
    }, variant: desktop);

    testWidgets('makes the window behind it paler, and its menus grey', (
      tester,
    ) async {
      await tester.pumpWidget(opener((_) => question()));
      Color ink(Finder part) => tester
          .renderObject<RenderParagraph>(
            find.descendant(of: part, matching: find.byType(RichText)).first,
          )
          .text
          .style!
          .color!;
      const c = WinXpColors.light();
      final menus = find.byType(WinXpMenuBar);
      expect(ink(menus), c.text);
      expect(ink(find.text('Notes')), c.onTitle);
      await open(tester);
      expect(ink(menus), c.disabledText);
      expect(ink(find.text('Notes')), c.onInactiveTitle);
    }, variant: desktop);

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
          (_) => WinXpDialog(
            title: const Text('Long'),
            actions: [WinXpButton(onPressed: () {}, child: const Text('OK'))],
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
          (_) => const WinXpDialog(
            title: Text('Task'),
            width: 240,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                WinXpField(
                  labelText: 'Assignee:',
                  labelWidth: 54,
                  child: WinXpTextField(),
                ),
                Text('Somebody else has changed this task.'),
                WinXpStatusBar(
                  panes: [
                    WinXpStatusPane(Text('12 done'), width: 60),
                    WinXpStatusPane(Text('Saved')),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await open(tester);
      final dialog = tester.getSize(find.byType(WinXpDialog));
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
    Widget form({bool canApply = true}) => WinXpDialog(
      title: const Text('Task'),
      width: 300,
      actions: [
        for (final name in ['&Apply', '&Help'])
          WinXpButton(
            onPressed: canApply || name == '&Help'
                ? () => pressed.add(name)
                : null,
            child: WinXpAccessText(name),
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WinXpCheckbox(
            value: false,
            onChanged: (_) => pressed.add('&Done'),
            label: const WinXpAccessText('&Done'),
          ),
          WinXpField(
            labelText: '&Title:',
            labelWidth: 70,
            child: WinXpTextField(controller: title),
          ),
          const WinXpField(
            labelText: '&Stage:',
            labelWidth: 70,
            child: WinXpSelect<String>(
              items: [WinXpSelectItem(value: 'In work', label: 'In work')],
              value: 'In work',
              onChanged: print,
            ),
          ),
          WinXpRadioGroup<String>(
            options: const ['&Low', 'H&igh'],
            groupValue: '&Low',
            labelOf: (option) => option,
            onChanged: pressed.add,
          ),
          WinXpButton(
            onPressed: () => pressed.add('first S'),
            child: const WinXpAccessText('&Save'),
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
      final stage = find.byType(WinXpSelect<String>);
      final save = find.widgetWithText(WinXpButton, 'Save');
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
      final field = tester.getRect(find.byType(WinXpTextField));
      final stage = tester.getRect(find.byType(WinXpSelect<String>));
      expect(field.left - label.left, 70);
      expect(stage.left, field.left);
      expect(label.top - field.top, 4);
      await tester.tapAt(label.center);
      await tester.pump();
      tester.testTextInput.enterText('Map');
      expect(title.text, 'Map');
    }, variant: desktop);
  });

  group('a window', () {
    testWidgets('has a title that is as large as its bar on every screen', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      for (final ratio in [1.0, 1.25, 1.5, 2.0, 3.0]) {
        tester.view.devicePixelRatio = ratio;
        await tester.pumpWidget(opener((_) => question()));
        final title = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Notes'),
            matching: find.byType(RichText),
          ),
        );
        final bar = tester.getTopLeft(find.byType(WinXpMenuBar)).dy;
        expect(
          title.textScaler.scale(title.text.style!.fontSize!) *
              title.getTransformTo(null).storage[0],
          closeTo(bar * 13 / 30, .1),
          reason: '$ratio',
        );
      }
    }, variant: desktop);

    testWidgets('has an icon in the colour of its title', (tester) async {
      Color? ink;
      await tester.pumpWidget(
        app(
          WinXpWindow(
            icon: Builder(
              builder: (context) {
                ink = IconTheme.of(context).color;
                return const WinXpIcon(WinXpIcons.add);
              },
            ),
            title: const Text('Notes'),
            child: const SizedBox(),
          ),
        ),
      );
      expect(ink, const WinXpColors.light().onTitle);
    }, variant: desktop);

    group('with a place', () {
      const start = Rect.fromLTWH(200, 150, 300, 220);

      Future<ValueGetter<Rect>> pump(
        WidgetTester tester, {
        Rect Function(Rect place)? limit,
        bool isResizable = true,
        TextDirection direction = TextDirection.ltr,
      }) async {
        var place = start;
        await tester.pumpWidget(
          app(
            Directionality(
              textDirection: direction,
              child: StatefulBuilder(
                builder: (context, setState) => Stack(
                  children: [
                    Positioned.fromRect(
                      rect: place,
                      child: WinXpWindow(
                        title: const Text('Notes'),
                        place: place,
                        onPlaceChanged: (now) =>
                            setState(() => place = limit?.call(now) ?? now),
                        isResizable: isResizable,
                        minSize: const Size(160, 120),
                        statusBar: const WinXpStatusBar(
                          panes: [WinXpStatusPane(Text('Ready'))],
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        return () => tester.getRect(find.byType(WinXpWindow));
      }

      // Each side and corner: where it is pressed, and which sides follow.
      const sides = {
        'left': (Offset(1, 100), -1, 0),
        'right': (Offset(299, 100), 1, 0),
        'top': (Offset(150, 1), 0, -1),
        'bottom': (Offset(150, 219), 0, 1),
        'top left': (Offset(1, 10), -1, -1),
        'top right': (Offset(290, 1), 1, -1),
        'bottom left': (Offset(10, 219), -1, 1),
        'bottom right': (Offset(290, 210), 1, 1),
      };

      testWidgets('follows several moves in one frame', (tester) async {
        final place = await pump(tester);
        final at = place();
        final mouse = await tester.startGesture(
          at.topLeft + const Offset(60, 12),
          kind: PointerDeviceKind.mouse,
        );
        for (var i = 0; i < 4; i++) {
          await mouse.moveBy(const Offset(20, 10));
        }
        await tester.pump();
        expect(place(), at.shift(const Offset(80, 40)));
        await mouse.up();
      }, variant: desktop);

      testWidgets('comes back under the pointer after a limit', (tester) async {
        final place = await pump(
          tester,
          limit: (place) =>
              place.translate(place.left < 0 ? -place.left : 0, 0),
        );
        final at = place();
        final mouse = await tester.startGesture(
          at.topLeft + const Offset(60, 12),
          kind: PointerDeviceKind.mouse,
        );
        await mouse.moveBy(const Offset(-500, 0));
        await tester.pump();
        await mouse.moveBy(const Offset(510, 0));
        await tester.pump();
        expect(place(), at.shift(const Offset(10, 0)));
        await mouse.up();
      }, variant: desktop);

      testWidgets('changes its size at every side and corner', (tester) async {
        for (final MapEntry(key: name, value: (from, x, y)) in sides.entries) {
          await tester.pumpWidget(const SizedBox());
          final place = await pump(tester);
          final at = place();
          final mouse = await tester.startGesture(
            at.topLeft + from,
            kind: PointerDeviceKind.mouse,
          );
          final by = Offset(x == 0 ? 7 : x * 10, y == 0 ? 7 : y * 5);
          for (var i = 0; i < 4; i++) {
            await mouse.moveBy(by);
          }
          await tester.pump();
          Rect grown(double w, double h) => Rect.fromLTRB(
            at.left - (x < 0 ? w : 0),
            at.top - (y < 0 ? h : 0),
            at.right + (x > 0 ? w : 0),
            at.bottom + (y > 0 ? h : 0),
          );
          expect(place(), grown(40, 20), reason: name);
          // Past the smallest size and back.
          await mouse.moveTo(at.topLeft + from - Offset(x * 900.0, y * 900.0));
          await tester.pump();
          expect(place(), grown(x == 0 ? 0 : -140, y == 0 ? 0 : -100));
          await mouse.moveTo(at.topLeft + from);
          await tester.pump();
          expect(place(), at, reason: name);
          await mouse.up();
        }
      }, variant: desktop);

      testWidgets('shows at each side which way it goes', (tester) async {
        const cursors = {
          'left': SystemMouseCursors.resizeLeftRight,
          'right': SystemMouseCursors.resizeLeftRight,
          'top': SystemMouseCursors.resizeUpDown,
          'bottom': SystemMouseCursors.resizeUpDown,
          'top left': SystemMouseCursors.resizeUpLeftDownRight,
          'bottom right': SystemMouseCursors.resizeUpLeftDownRight,
          'top right': SystemMouseCursors.resizeUpRightDownLeft,
          'bottom left': SystemMouseCursors.resizeUpRightDownLeft,
        };
        final place = await pump(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        for (final MapEntry(key: name, value: (from, _, _)) in sides.entries) {
          await mouse.moveTo(place().topLeft + from);
          await tester.pump();
          expect(
            RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
            cursors[name],
            reason: name,
          );
        }
        await mouse.moveTo(place().center);
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.basic,
        );
      }, variant: desktop);

      testWidgets('keeps its size when it has one', (tester) async {
        final place = await pump(tester, isResizable: false);
        final at = place();
        for (final (from, _, _) in sides.values) {
          await tester.dragFrom(
            at.topLeft + from,
            const Offset(30, 30),
            kind: PointerDeviceKind.mouse,
          );
          await tester.pump();
          expect(place().size, at.size);
        }
      }, variant: desktop);

      testWidgets('has the dots at the left from right to left', (
        tester,
      ) async {
        final place = await pump(tester, direction: TextDirection.rtl);
        final at = place();
        await tester.dragFrom(
          at.bottomLeft + const Offset(12, -12),
          const Offset(-30, 20),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        expect(
          place(),
          Rect.fromLTRB(at.left - 30, at.top, at.right, at.bottom + 20),
        );
      }, variant: desktop);

      testWidgets('has a corner for a finger', (tester) async {
        final place = await pump(tester);
        final at = place();
        await tester.dragFrom(
          at.bottomRight - const Offset(30, 30),
          const Offset(60, 50),
        );
        await tester.pump();
        expect(place().topLeft, at.topLeft);
        expect(place().size, at.size + const Offset(60, 50));
      }, variant: phone);
    });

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
                WinXpWindow(
                  title: const Text('Notes'),
                  menuBar: const WinXpMenuBar(
                    menus: [WinXpMenuEntry(label: 'File', children: [])],
                  ),
                  toolbar: WinXpToolbar(
                    children: [
                      WinXpToolButton(
                        onPressed: () {},
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  statusBar: const WinXpStatusBar(
                    panes: [WinXpStatusPane(Text('Ready'))],
                  ),
                  child: const SizedBox.expand(),
                ),
              ],
            ),
          ),
        ),
      );
      final window = tester.getRect(find.byType(WinXpWindow));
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

    testWidgets('maximizes with a double click on its title', (tester) async {
      var pressed = 0;
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 300,
            height: 200,
            child: WinXpWindow(
              title: const Text('Notes'),
              buttons: [
                WinXpTitleButton.maximize(onPressed: () => pressed++),
                WinXpTitleButton.close(onPressed: () {}),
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
            WinXpTooltip(
              message: 'Make $name',
              child: WinXpToolButton(onPressed: () {}, child: Text(name)),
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
              matching: find.byType(WinXpPaint),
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
          const WinXpTooltip(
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
        tester.widget<WinXpFadeIn>(find.byType(WinXpFadeIn)).animation.value,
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

  group('a box at the side', () {
    final pressed = <String>[];
    setUp(pressed.clear);
    Widget side({bool reduceMotion = false}) => app(
      reduceMotion: reduceMotion,
      SizedBox(
        height: 300,
        child: WinXpSidebar(
          children: [
            WinXpSidebarBox(
              title: const Text('Tasks'),
              child: WinXpSidebarLink(
                onPressed: () => pressed.add('add'),
                child: const Text('Add a task'),
              ),
            ),
            const WinXpSidebarBox(
              title: Text('Details'),
              child: WinXpText('12 tasks'),
            ),
          ],
        ),
      ),
    );

    testWidgets('folds up with a press on its head', (tester) async {
      await tester.pumpWidget(side());
      final details = find.text('Details');
      final open = tester.getTopLeft(details).dy;
      await tester.tap(find.text('Tasks'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final half = tester.getTopLeft(details).dy;
      expect(half, lessThan(open));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(details).dy, lessThan(half));
      expect(find.text('Add a task'), findsNothing);
      await tester.tap(find.text('Tasks'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(details).dy, open);
    }, variant: desktop);

    testWidgets('folds up at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(side(reduceMotion: true));
      await tester.tap(find.text('Tasks'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump();
      expect(find.text('Add a task'), findsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    }, variant: desktop);

    testWidgets('works with the keyboard, and says whether it is open', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(side());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, ['add']);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tasks')),
        isSemantics(isButton: true, isExpanded: true, hasExpandedState: true),
      );
      semantics.dispose();
    }, variant: desktop);

    testWidgets('has an icon beside the first line of a link', (tester) async {
      await tester.pumpWidget(
        app(
          WinXpSidebarLink(
            icon: const WinXpIcon(WinXpIcons.check),
            onPressed: () {},
            child: const Text('Add'),
          ),
        ),
      );
      expect(
        tester.getCenter(find.byType(WinXpIcon)).dy,
        closeTo(tester.getCenter(find.text('Add')).dy, 1),
      );
    }, variant: both);

    testWidgets('underlines a link under the pointer', (tester) async {
      await tester.pumpWidget(side());
      TextStyle style() => tester
          .renderObject<RenderParagraph>(
            find.descendant(
              of: find.byType(WinXpSidebarLink),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(style().decoration, isNot(TextDecoration.underline));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(700, 500));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Add a task')));
      await tester.pump();
      expect(style().decoration, TextDecoration.underline);
    }, variant: desktop);

    testWidgets('has targets of 40 for a finger', (tester) async {
      await tester.pumpWidget(side());
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
        ),
      );
    }, variant: phone);
  });

  group('a task bar', () {
    final pressed = <String>[];
    setUp(pressed.clear);
    Widget bar({int windows = 2, double width = 600}) => app(
      SizedBox(
        width: width,
        child: WinXpTaskbar(
          start: WinXpStartButton(
            onPressed: () => pressed.add('start'),
            child: const Text('start'),
          ),
          trailing: const Text('10:58'),
          children: [
            for (var i = 0; i < windows; i++)
              WinXpTaskButton(
                isActive: i == 0,
                onPressed: () => pressed.add('$i'),
                child: Text('Window $i'),
              ),
          ],
        ),
      ),
    );

    testWidgets('has a button for each window, narrower when there are many', (
      tester,
    ) async {
      await tester.pumpWidget(bar());
      double width() =>
          tester.getSize(find.byType(WinXpTaskButton).first).width;
      expect(tester.getSize(find.byType(WinXpTaskbar)).height, 30);
      expect(width(), 160);
      await tester.tap(find.text('Window 1'), kind: PointerDeviceKind.mouse);
      await tester.tap(find.text('start'), kind: PointerDeviceKind.mouse);
      expect(pressed, ['1', 'start']);
      await tester.pumpWidget(bar(windows: 9));
      expect(tester.takeException(), isNull);
      expect(width(), lessThan(60));
    }, variant: desktop);

    testWidgets('moves between the windows with the arrows', (tester) async {
      await tester.pumpWidget(bar());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(pressed, ['1']);
    }, variant: desktop);

    testWidgets('keeps the start button pressed while its menu is open', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          WinXpMenu(
            entries: const [WinXpMenuEntry(label: 'Notes')],
            builder: (context, anchor) => WinXpStartButton(
              onPressed: anchor.toggle,
              child: const Text('start'),
            ),
          ),
        ),
      );
      final word = find.text('start');
      final rest = tester.getTopLeft(word);
      await tester.tap(word, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('Notes'), findsOneWidget);
      expect(tester.getTopLeft(word), rest + const Offset(1, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(word), rest);
    }, variant: desktop);

    testWidgets('has targets of 40 for a finger', (tester) async {
      await tester.pumpWidget(bar());
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
        ),
      );
    }, variant: phone);
  });

  testWidgets('a page is there at once, and gone at once', (tester) async {
    await tester.pumpWidget(
      WinXpApp(
        home: Builder(
          builder: (context) => WinXpButton(
            onPressed: () => Navigator.push(
              context,
              WinXpPageRoute<void>(
                builder: (context) => WinXpButton(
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

  testWidgets('an app with a router has the same theme', (tester) async {
    WinXpThemeData? seen;
    final pages = _OnePage((context) {
      seen = WinXpTheme.of(context);
      return const SizedBox();
    });
    addTearDown(pages.dispose);
    await tester.pumpWidget(
      WinXpApp.router(brightness: Brightness.dark, routerDelegate: pages),
    );
    expect(seen!.colors, const WinXpColors.dark());
  }, variant: desktop);
}

class _OnePage extends RouterDelegate<Object> with ChangeNotifier {
  _OnePage(this.page);

  final WidgetBuilder page;

  @override
  Widget build(BuildContext context) => Builder(builder: page);

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}
