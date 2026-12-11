// The overlays: tooltip, popover, hover card, context menu, bottom, side and
// action sheets, and the tour.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(
  WidgetBuilder builder, {
  TextDirection direction = TextDirection.ltr,
}) => PixelApp(
  // Routes take the app's direction, from its language.
  locale: Locale(direction == TextDirection.rtl ? 'ar' : 'en'),
  supportedLocales: const [Locale('en'), Locale('ar')],
  home: Directionality(
    textDirection: direction,
    child: Builder(
      builder: (context) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: builder(context),
        ),
      ),
    ),
  ),
);

Future<TestGesture> _hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await tester.pump();
  await mouse.moveTo(tester.getCenter(target));
  return mouse;
}

void main() {
  group('tooltip', () {
    testWidgets('a resting pointer shows it; a screen reader hears it on '
        'the control', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          (context) => PixelTooltip(
            message: 'Add a book',
            child: PixelIconButton(
              icon: const PixelIcon(PixelIcons.add),
              semanticLabel: 'Add',
              onPressed: () {},
            ),
          ),
        ),
      );
      expect(find.text('Add a book'), findsNothing);
      await _hover(tester, find.byType(PixelIconButton));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('Add a book'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(PixelIconButton)),
        matchesSemantics(
          label: 'Add',
          tooltip: 'Add a book',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('it stands over the control', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => const Padding(
            padding: EdgeInsets.only(top: 100),
            child: PixelTooltip(message: 'Add a book', child: Text('Add')),
          ),
        ),
      );
      await _hover(tester, find.text('Add'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Add a book')).bottom,
        lessThan(tester.getRect(find.text('Add')).top),
      );
    });
  });

  group('popover', () {
    testWidgets('its control opens it; Escape shuts it', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => PixelPopover(
            semanticLabel: 'Sort',
            builder: (context, anchor) => PixelButton(
              onPressed: anchor.toggle,
              child: const Text('Sort'),
            ),
            content: (context, close) => const Text('By title'),
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      expect(find.text('By title'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('By title'), findsNothing);
    });

    testWidgets('its content can close it', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => PixelPopover(
            builder: (context, anchor) => PixelButton(
              onPressed: anchor.toggle,
              child: const Text('Sort'),
            ),
            content: (context, close) =>
                PixelButton(onPressed: close, child: const Text('Done')),
          ),
        ),
      );
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Done'), findsNothing);
    });
  });

  testWidgets('a hover card shows under a resting pointer', (tester) async {
    await tester.pumpWidget(
      _host(
        (context) => PixelHoverCard(
          card: (context) => const Text('Ada keeps the shelf.'),
          child: const Text('@ada'),
        ),
      ),
    );
    final mouse = await _hover(tester, find.text('@ada'));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Ada keeps the shelf.'), findsOneWidget);
    await mouse.moveTo(const Offset(1, 1));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Ada keeps the shelf.'), findsNothing);
  });

  group('context menu', () {
    Widget menu(List<String> said) => _host(
      (context) => PixelContextMenu(
        entries: [
          PixelMenuEntry(
            label: 'Open',
            leading: const PixelIcon(PixelIcons.file),
            onPressed: () => said.add('open'),
          ),
          PixelMenuEntry(
            label: 'Rename',
            shortcut: 'F2',
            onPressed: () => said.add('rename'),
          ),
          const PixelMenuEntry(label: 'Archive'),
        ],
        child: const SizedBox(width: 200, height: 60, child: Text('Book')),
      ),
    );

    testWidgets('a right click opens it; a row runs and shuts it', (
      tester,
    ) async {
      final said = <String>[];
      await tester.pumpWidget(menu(said));
      await tester.tapAt(
        tester.getCenter(find.text('Book')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(find.text('F2'), findsOneWidget);
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(said, ['rename']);
      expect(find.text('Rename'), findsNothing);
    });

    testWidgets('a row with no glyph keeps its room: the labels line up', (
      tester,
    ) async {
      await tester.pumpWidget(menu([]));
      await tester.tapAt(
        tester.getCenter(find.text('Book')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('Rename')).dx,
        tester.getTopLeft(find.text('Open')).dx,
      );
    });

    testWidgets('a shortcut keeps 8 art pixels from its label', (tester) async {
      const label = 'Rename';
      await tester.pumpWidget(
        _host(
          (context) => PixelContextMenu(
            entries: [
              PixelMenuEntry(label: label, shortcut: 'F2', onPressed: () {}),
            ],
            child: const SizedBox(width: 200, height: 60, child: Text('Book')),
          ),
        ),
      );
      await tester.tapAt(
        tester.getCenter(find.text('Book')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.text('F2')).dx -
            tester.getTopRight(find.text(label)).dx,
        PixelGrid(devicePixelRatio: tester.view.devicePixelRatio).art(8),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    });

    testWidgets('a row with no press is off', (tester) async {
      final said = <String>[];
      await tester.pumpWidget(menu(said));
      await tester.tapAt(
        tester.getCenter(find.text('Book')),
        buttons: kSecondaryButton,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Archive'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(said, isEmpty);
    });
  });

  group('menu', () {
    Widget menu(
      List<String> said, {
      FocusNode? keyNode,
      TextDirection direction = TextDirection.ltr,
    }) => _host(
      direction: direction,
      (context) => PixelMenu(
        semanticLabel: 'Sort files',
        entries: [
          PixelMenuEntry(label: 'Name', onPressed: () => said.add('name')),
          const PixelMenuEntry(label: 'Size'),
          PixelMenuEntry(label: 'Date', onPressed: () => said.add('date')),
          const PixelMenuEntry.divider(),
          PixelMenuEntry(
            label: 'Delete',
            isDestructiveAction: true,
            onPressed: () => said.add('delete'),
          ),
        ],
        builder: (context, anchor) => PixelButton(
          focusNode: keyNode,
          onPressed: anchor.toggle,
          child: const Text('Sort'),
        ),
      ),
    );

    // The label of the row lit between the cursor bars.
    String? lit(WidgetTester tester) => [
      for (final row in tester.widgetList<PixelMenuRow>(
        find.byType(PixelMenuRow),
      ))
        if (row.states.contains(WidgetState.focused) ||
            row.states.contains(WidgetState.hovered))
          (row.label as Text).data,
    ].singleOrNull;

    testWidgets('it opens from the key; a row runs and shuts it', (
      tester,
    ) async {
      final said = <String>[];
      await tester.pumpWidget(menu(said));
      expect(find.text('Name'), findsNothing);
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      expect(find.byType(PixelMenuWindow), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      await tester.tap(find.text('Date'));
      await tester.pumpAndSettle();
      expect(said, ['date']);
      expect(find.byType(PixelMenuWindow), findsNothing);
    });

    testWidgets('the arrows move the lit row, past a row that is off, and '
        'Enter runs it', (tester) async {
      final said = <String>[];
      final keyNode = FocusNode();
      addTearDown(keyNode.dispose);
      await tester.pumpWidget(menu(said, keyNode: keyNode));
      keyNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(lit(tester), 'Name');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(lit(tester), 'Date');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(lit(tester), 'Name');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(lit(tester), 'Delete', reason: 'Up from the first row wraps');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(lit(tester), 'Date');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(said, ['date']);
      expect(find.byType(PixelMenuWindow), findsNothing);
      expect(keyNode.hasFocus, isTrue);
    });

    testWidgets('Escape shuts it and the focus goes back to the key', (
      tester,
    ) async {
      final said = <String>[];
      final keyNode = FocusNode();
      addTearDown(keyNode.dispose);
      await tester.pumpWidget(menu(said, keyNode: keyNode));
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      expect(find.byType(PixelMenuWindow), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(PixelMenuWindow), findsNothing);
      expect(keyNode.hasFocus, isTrue);
      expect(said, isEmpty);
    });

    testWidgets('a row with no press is off and runs nothing', (tester) async {
      final said = <String>[];
      await tester.pumpWidget(menu(said));
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Size'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(said, isEmpty);
      expect(find.byType(PixelMenuWindow), findsOneWidget);
      final row = tester.widget<PixelMenuRow>(
        find.ancestor(
          of: find.text('Size'),
          matching: find.byType(PixelMenuRow),
        ),
      );
      expect(row.states, contains(WidgetState.disabled));
    });

    testWidgets('a destructive row is in the danger colour', (tester) async {
      await tester.pumpWidget(menu([]));
      await tester.tap(find.text('Sort'));
      await tester.pumpAndSettle();
      final colors = PixelTheme.of(tester.element(find.text('Delete'))).colors;
      Color? ink(String label) => (tester.renderObject(
        find.text(label),
      ) as RenderParagraph).text.style?.color;
      expect(ink('Delete'), colors.danger.face);
      expect(ink('Name'), isNot(colors.danger.face));
    });

    testWidgets('it opens under the key from its start: the left, or the '
        'right right to left', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(menu([], direction: direction));
        await tester.tap(find.text('Sort'));
        await tester.pumpAndSettle();
        final key = tester.getRect(find.byType(PixelButton));
        final window = tester.getRect(find.byType(PixelMenuWindow));
        expect(window.top, greaterThan(key.bottom));
        if (direction == TextDirection.rtl) {
          expect(window.right, moreOrLessEquals(key.right, epsilon: 1));
        } else {
          expect(window.left, moreOrLessEquals(key.left, epsilon: 1));
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
      }
    });
  });

  group('sheets', () {
    testWidgets('a bottom sheet shows its title and words; its close key '
        'shuts it', (tester) async {
      await tester.pumpWidget(
        _host(
          (context) => PixelButton(
            onPressed: () => showPixelBottomSheet<void>(
              context: context,
              title: const Text('Share the shelf'),
              builder: (context) => const Text('Anyone with the link'),
            ),
            child: const Text('Share'),
          ),
        ),
      );
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.text('Share the shelf'), findsOneWidget);
      expect(find.text('Anyone with the link'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Share the shelf'), findsNothing);
    });

    testWidgets('on a wide screen it stands in the middle, and a press '
        'beside it shuts it', (tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          (context) => PixelButton(
            onPressed: () => showPixelBottomSheet<void>(
              context: context,
              title: const Text('Share the shelf'),
              builder: (context) => const Text('Anyone with the link'),
            ),
            child: const Text('Share'),
          ),
        ),
      );
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      final panel = tester.getRect(find.byType(PixelSheet));
      expect(panel.width, lessThan(1600));
      expect(panel.center.dx, closeTo(800, 1));
      expect(panel.bottom, 900);
      await tester.tapAt(Offset(panel.left / 2, 880));
      await tester.pumpAndSettle();
      expect(find.byType(PixelSheet), findsNothing);
    });

    testWidgets('a side sheet stands at the end: right, or left right to '
        'left', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          _host(
            (context) => PixelButton(
              onPressed: () => showPixelSideSheet<void>(
                context: context,
                title: const Text('Filters'),
                builder: (context) => const Text('Unread only'),
              ),
              child: const Text('Filter'),
            ),
            direction: direction,
          ),
        );
        await tester.tap(find.text('Filter'));
        await tester.pumpAndSettle();
        final panel = tester.getRect(find.byType(PixelSideSheet));
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        if (direction == TextDirection.ltr) {
          expect(panel.right, screen.width);
        } else {
          expect(panel.left, 0);
        }
        await tester.tap(
          find.descendant(
            of: find.byType(PixelSideSheet),
            matching: find.byType(PixelIconButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(PixelSideSheet), findsNothing);
      }
    });

    testWidgets('an action sheet closes, then runs the command', (
      tester,
    ) async {
      final said = <String>[];
      await tester.pumpWidget(
        _host(
          (context) => PixelButton(
            onPressed: () => showPixelActionSheet(
              context: context,
              title: const Text('The Hobbit'),
              actions: [
                PixelSheetAction(
                  const Text('Lend it'),
                  onPressed: () => said.add('lend'),
                ),
                PixelSheetAction(
                  const Text('Remove it'),
                  isDestructiveAction: true,
                  onPressed: () => said.add('remove'),
                ),
              ],
            ),
            child: const Text('Book'),
          ),
        ),
      );
      await tester.tap(find.text('Book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove it'));
      await tester.pumpAndSettle();
      expect(said, ['remove']);
      expect(find.text('The Hobbit'), findsNothing);
    });

    testWidgets('Cancel runs nothing', (tester) async {
      final said = <String>[];
      await tester.pumpWidget(
        _host(
          (context) => PixelButton(
            onPressed: () => showPixelActionSheet(
              context: context,
              actions: [
                PixelSheetAction(
                  const Text('Lend it'),
                  onPressed: () => said.add('lend'),
                ),
              ],
            ),
            child: const Text('Book'),
          ),
        ),
      );
      await tester.tap(find.text('Book'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(said, isEmpty);
      expect(find.text('Lend it'), findsNothing);
    });
  });

  group('tour', () {
    Widget tour({
      required int? step,
      required ValueChanged<int?> onStepChanged,
      VoidCallback? onSkip,
      VoidCallback? onFinish,
      required List<GlobalKey> keys,
    }) => PixelApp(
      home: PixelTour(
        step: step,
        onStepChanged: onStepChanged,
        onSkip: onSkip,
        onFinish: onFinish,
        steps: [
          PixelTourStep(target: keys[0], title: const Text('Sort the shelf')),
          PixelTourStep(target: keys[1], title: const Text('Add a book')),
        ],
        child: Column(
          children: [
            Text('Sort', key: keys[0]),
            const SizedBox(height: 200),
            Text('Add', key: keys[1]),
          ],
        ),
      ),
    );

    testWidgets('Next walks it; Done ends it', (tester) async {
      final keys = [GlobalKey(), GlobalKey()];
      int? step = 0;
      var finished = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => tour(
            step: step,
            onStepChanged: (s) => setState(() => step = s),
            onFinish: () => finished = true,
            keys: keys,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Sort the shelf'), findsOneWidget);
      expect(find.text('Step 1 of 2'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(step, 1);
      expect(find.text('Add a book'), findsOneWidget);
      expect(find.text('Back'), findsOneWidget);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(step, isNull);
      expect(finished, isTrue);
    });

    testWidgets('a step with no target stands its card in the middle', (
      tester,
    ) async {
      final key = GlobalKey();
      int? step = 0;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => PixelApp(
            home: PixelTour(
              step: step,
              onStepChanged: (s) => setState(() => step = s),
              steps: [
                PixelTourStep(target: key, title: const Text('Sort the shelf')),
                const PixelTourStep(title: Text('All set')),
              ],
              child: Align(
                alignment: Alignment.topLeft,
                child: Text('Sort', key: key),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('All set'), findsOneWidget);
      final screen = tester.getRect(find.byType(PixelTour));
      final card = tester.getRect(find.byType(PixelPopoverWindow));
      expect(card.center.dx, moreOrLessEquals(screen.center.dx, epsilon: 1));
      expect(card.center.dy, moreOrLessEquals(screen.center.dy, epsilon: 1));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(step, isNull);
    });

    testWidgets('Skip ends it at once', (tester) async {
      final keys = [GlobalKey(), GlobalKey()];
      int? step = 0;
      var skipped = false;
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => tour(
            step: step,
            onStepChanged: (s) => setState(() => step = s),
            onSkip: () => skipped = true,
            keys: keys,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(step, isNull);
      expect(skipped, isTrue);
      expect(find.text('Sort the shelf'), findsNothing);
    });
  });
}
