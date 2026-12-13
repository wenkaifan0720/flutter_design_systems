import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void _size(WidgetTester tester, Size size) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// A key that runs [open] with the page's context.
Widget _opener(String label, void Function(BuildContext context) open) =>
    Builder(
      builder: (context) =>
          PolariscopeButton(onPressed: () => open(context), child: Text(label)),
    );

void main() {
  testWidgets('a tooltip shows on a long press', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopeTooltip(
          message: 'Start a timer',
          child: PolariscopeIconButton(
            icon: const PolariscopeIcon(PolariscopeIcons.timer),
            semanticLabel: 'Timer',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.longPress(find.byType(PolariscopeIconButton));
    await tester.pumpAndSettle();
    expect(find.text('Start a timer'), findsOneWidget);
  });

  testWidgets('a popover opens, and Escape closes it', (tester) async {
    await tester.pumpWidget(
      host(
        PolariscopePopover(
          semanticLabel: 'Filters',
          builder: (context, anchor) => PolariscopeButton(
            onPressed: anchor.toggle,
            child: const Text('Filters'),
          ),
          content: (context, close) => const Text('Only open tasks'),
        ),
      ),
    );
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    expect(find.text('Only open tasks'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Only open tasks'), findsNothing);
  });

  testWidgets('a hover card opens under a resting pointer', (tester) async {
    _size(tester, const Size(1280, 800));
    await tester.pumpWidget(
      host(
        PolariscopeHoverCard(
          card: (context) => const Text('Ada Lovelace, analyst'),
          child: const Text('@ada'),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('@ada')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Ada Lovelace, analyst'), findsOneWidget);
  });

  testWidgets('a menu runs an item and closes; a context menu opens', (
    tester,
  ) async {
    _size(tester, const Size(1280, 800));
    var renamed = 0;
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeMenu(
              entries: [
                PolariscopeMenuEntry(
                  label: 'Rename',
                  onPressed: () => renamed++,
                ),
                const PolariscopeMenuEntry.divider(),
                PolariscopeMenuEntry(
                  label: 'Delete',
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              builder: (context, anchor) => PolariscopeIconButton(
                icon: const PolariscopeIcon(PolariscopeIcons.more),
                semanticLabel: 'More',
                onPressed: anchor.toggle,
              ),
            ),
            const SizedBox(height: 40),
            PolariscopeContextMenu(
              entries: [
                PolariscopeMenuEntry(
                  label: 'Copy',
                  shortcut: 'Ctrl+C',
                  onPressed: () {},
                ),
              ],
              child: const SizedBox(
                width: 200,
                height: 80,
                child: Text('Field guide'),
              ),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.bySemanticsLabel('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    expect(renamed, 1);
    expect(find.text('Delete'), findsNothing);
    await tester.tap(find.text('Field guide'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.text('Ctrl+C'), findsOneWidget);
  });

  testWidgets('a bottom sheet and a side sheet open and close', (tester) async {
    _size(tester, const Size(390, 844));
    await tester.pumpWidget(
      host(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _opener(
              'Sheet',
              (context) => showPolariscopeBottomSheet<void>(
                context: context,
                title: const Text('Session'),
                builder: (context) => const Text('Deep work, 50 minutes'),
              ),
            ),
            _opener(
              'Side',
              (context) => showPolariscopeSideSheet<void>(
                context: context,
                title: const Text('Filters'),
                builder: (context) => const Text('Only open tasks'),
              ),
            ),
          ],
        ),
      ),
    );
    for (final (key, words) in [
      ('Sheet', 'Deep work, 50 minutes'),
      ('Side', 'Only open tasks'),
    ]) {
      await tester.tap(find.text(key));
      await tester.pumpAndSettle();
      expect(find.text(words), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text(words), findsNothing);
    }
  });

  testWidgets('an action sheet runs the chosen action after closing', (
    tester,
  ) async {
    _size(tester, const Size(390, 844));
    var archived = 0;
    await tester.pumpWidget(
      host(
        _opener(
          'Actions',
          (context) => showPolariscopeActionSheet(
            context: context,
            title: const Text('Field guide'),
            actions: [
              PolariscopeSheetAction('Archive', onPressed: () => archived++),
              PolariscopeSheetAction(
                'Delete',
                isDestructiveAction: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Actions'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel'), findsOneWidget);
    await tester.tap(find.text('Archive'));
    await tester.pumpAndSettle();
    expect(archived, 1);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('a tour steps through and finishes', (tester) async {
    _size(tester, const Size(390, 844));
    final a = GlobalKey();
    final b = GlobalKey();
    int? step = 0;
    var done = false;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, set) => PolariscopeTour(
            step: step,
            onStepChanged: (s) => set(() => step = s),
            onFinish: () => done = true,
            steps: [
              PolariscopeTourStep(target: a, title: const Text('Your day')),
              PolariscopeTourStep(target: b, title: const Text('Start here')),
            ],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(key: a, width: 100, height: 40),
                SizedBox(key: b, width: 100, height: 40),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your day'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Start here'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(done, isTrue);
    expect(find.text('Start here'), findsNothing);
  });
}
