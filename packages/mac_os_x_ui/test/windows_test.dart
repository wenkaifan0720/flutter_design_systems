// What windows, sheets, dialogs, tool bars and notes do.
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:mac_os_x_ui/src/paint/window_light.dart';
import 'package:mac_os_x_ui/src/parts/sheet.dart';

import 'app.dart';

/// Opens something over a page.
typedef ShowPart = Future<Object?> Function({
  required BuildContext context,
  required WidgetBuilder builder,
});

Future<Object?> _dialog({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showMacOsXDialog<Object>(context: context, builder: builder);

Future<Object?> _sheet({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showMacOsXSheet<Object>(context: context, builder: builder);

/// A window with a button that opens what [builder] builds.
Widget opener(
  ShowPart show,
  WidgetBuilder builder, {
  ValueChanged<Object?>? onClosed,
  VoidCallback? onClose,
  VoidCallback? onMinimize,
}) => page(
  Padding(
    padding: const EdgeInsets.fromLTRB(40, 30, 60, 20),
    child: MacOsXWindow(
      title: const Text('Notes'),
      onClose: onClose ?? () {},
      onMinimize: onMinimize ?? () {},
      toolbar: MacOsXToolbar(
        items: [
          MacOsXToolbarItem(
            label: 'New',
            icon: const MacOsXIcon(MacOsXIcons.compose),
            onPressed: () {},
          ),
        ],
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Builder(
          builder: (context) => MacOsXButton(
            onPressed: () async {
              final result = await show(context: context, builder: builder);
              onClosed?.call(result);
            },
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  ),
);

Widget question() => Builder(
  builder: (context) => MacOsXAlert(
    title: const Text('Save the note?'),
    message: const Text('It is lost otherwise.'),
    actions: [
      MacOsXButton(
        isCancel: true,
        onPressed: () => Navigator.pop(context, 'no'),
        child: const Text('Cancel'),
      ),
      MacOsXButton(
        isDefault: true,
        onPressed: () => Navigator.pop(context, 'yes'),
        child: const Text('Save'),
      ),
    ],
  ),
);

Future<void> open(WidgetTester tester) async {
  await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
  await settle(tester);
}

// The default button never stands still.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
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

  for (final (name, show) in [('a dialog', _dialog), ('a sheet', _sheet)]) {
    group(name, () {
      testWidgets('gives Return to its default button and Escape to the one '
          'that cancels, and a click beside it does nothing', (tester) async {
        final closed = <Object?>[];
        await tester.pumpWidget(
          opener(show, (_) => question(), onClosed: closed.add),
        );
        await open(tester);
        await tester.tapAt(const Offset(780, 590));
        await settle(tester);
        expect(find.text('Save'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await settle(tester);
        await open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
        expect(closed, ['yes', 'no']);
        expect(find.text('Save'), findsNothing);
      }, variant: desktop);

      testWidgets('closes with Escape when no button cancels', (tester) async {
        final closed = <Object?>[];
        await tester.pumpWidget(
          opener(
            show,
            (_) => const MacOsXDialog(
              title: Text('Look'),
              child: Text('Nothing to do'),
            ),
            onClosed: closed.add,
          ),
        );
        await open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
        expect(closed, [null]);
      }, variant: desktop);

      testWidgets('gives the focus back', (tester) async {
        await tester.pumpWidget(opener(show, (_) => question()));
        await open(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await settle(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await settle(tester);
        expect(find.text('Save'), findsOneWidget);
      }, variant: desktop);

      testWidgets('scrolls on a small screen and keeps its buttons', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 260);
        await tester.pumpWidget(
          opener(
            show,
            (_) => MacOsXDialog(
              title: const Text('Long'),
              actions: [
                MacOsXButton(onPressed: () {}, child: const Text('OK')),
              ],
              child: const SizedBox(width: 200, height: 900),
            ),
          ),
        );
        await open(tester);
        expect(tester.takeException(), isNull);
        expect(tester.getBottomLeft(find.text('OK')).dy, lessThan(260));
      }, variant: desktop);

      testWidgets(
        'is a dialog with its title as the name for a screen reader',
        (tester) async {
          final semantics = tester.ensureSemantics();
          for (final (content, title) in [
            (question(), 'Save the note?'),
            (
              const MacOsXDialog(title: Text('Look'), child: Text('Big')),
              'Look',
            ),
          ]) {
            await tester.pumpWidget(opener(show, (_) => content));
            await open(tester);
            final names = <String>[];
            bool visit(SemanticsNode node) {
              final flags = node.flagsCollection;
              if (flags.scopesRoute && flags.namesRoute) names.add(node.label);
              node.visitChildren(visit);
              return true;
            }

            visit(
              tester
                  .binding
                  .renderViews
                  .single
                  .owner!
                  .semanticsOwner!
                  .rootSemanticsNode!,
            );
            expect(names, [title]);
            await tester.pumpWidget(const SizedBox());
          }
          semantics.dispose();
        },
        variant: desktop,
      );

      testWidgets('has targets of 40 for a finger', (tester) async {
        await tester.pumpWidget(opener(show, (_) => question()));
        await tester.tap(find.text('Open'));
        await settle(tester);
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
          ),
        );
      }, variant: phone);
    });
  }

  group('a dialog', () {
    testWidgets('moves with its title bar, and can always be dragged back', (
      tester,
    ) async {
      await tester.pumpWidget(opener(_dialog, (_) => question()));
      await open(tester);
      final alert = find.byType(MacOsXAlert);
      final before = tester.getTopLeft(alert);
      expect(tester.getCenter(alert).dx, closeTo(400, 1));
      final mouse = await tester.startGesture(
        before + const Offset(40, 10),
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveBy(const Offset(30, 20));
      await tester.pump();
      expect(tester.getTopLeft(alert), before + const Offset(30, 20));
      await mouse.moveBy(const Offset(3000, 3000));
      await tester.pump();
      await mouse.up();
      await tester.pump();
      expect(tester.getTopLeft(alert).dx, lessThan(800 - 20));
      expect(tester.getTopLeft(alert).dy, lessThan(600 - 20));
    }, variant: desktop);

    testWidgets('greys the window behind it', (tester) async {
      await tester.pumpWidget(opener(_dialog, (_) => question()));
      bool isLit() => MacOsXWindowLight.of(tester.element(find.text('Open')));
      Color title() => tester
          .renderObject<RenderParagraph>(find.text('Notes'))
          .text
          .style!
          .color!;
      expect(isLit(), isTrue);
      final black = title();
      await open(tester);
      expect(isLit(), isFalse);
      expect(title(), isNot(black));
    }, variant: desktop);
  });

  group('a sheet', () {
    testWidgets('hangs from the title bar, in the middle of its window', (
      tester,
    ) async {
      await tester.pumpWidget(opener(_sheet, (_) => question()));
      await open(tester);
      final window = tester.getRect(find.byType(MacOsXWindow));
      final sheet = tester.getRect(find.byType(MacOsXSheetSurface));
      expect(sheet.top, window.top + 22);
      expect(sheet.center.dx, closeTo(window.center.dx, 1));
      expect(sheet.width, 420);
    }, variant: desktop);

    testWidgets('slides out with its contents at its foot, at an even pace', (
      tester,
    ) async {
      await tester.pumpWidget(opener(_sheet, (_) => question()));
      await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump();
      final feet = <double>[];
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 60));
        feet.add(tester.getRect(find.byType(MacOsXSheetSurface)).bottom);
      }
      final height = tester.getSize(find.byType(MacOsXSheetSurface)).height;
      for (var i = 0; i < 4; i++) {
        expect(feet[i], closeTo(52 + height * (i + 1) / 4, 2));
      }
    }, variant: desktop);

    testWidgets('is there at once with Reduce Motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(opener(_sheet, (_) => question()));
      await tester.tap(find.text('Open'), kind: PointerDeviceKind.mouse);
      await tester.pump();
      await tester.pump();
      expect(tester.getTopLeft(find.byType(MacOsXSheetSurface)).dy, 52);
      await settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      // Its button is dark for a moment first.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      await tester.pump();
      await tester.pump();
      expect(find.byType(MacOsXSheetSurface), findsNothing);
    }, variant: desktop);

    testWidgets('leaves the title of its window as it is, greys what is in the '
        'window, and keeps it from being closed', (tester) async {
      var closes = 0;
      await tester.pumpWidget(
        opener(_sheet, (_) => question(), onClose: () => closes++),
      );
      Color title() => tester
          .renderObject<RenderParagraph>(find.text('Notes'))
          .text
          .style!
          .color!;
      bool isLit() => MacOsXWindowLight.of(tester.element(find.text('Open')));
      final black = title();
      await open(tester);
      expect(title(), black);
      expect(isLit(), isFalse);
      await tester.tapAt(const Offset(40 + 15, 30 + 10));
      await settle(tester);
      expect(closes, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);
      expect(isLit(), isTrue);
      await tester.tapAt(
        const Offset(40 + 15, 30 + 10),
        kind: PointerDeviceKind.mouse,
      );
      await settle(tester);
      expect(closes, 1);
    }, variant: desktop);

    testWidgets('comes from the top of the screen without a window', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          Center(
            child: Builder(
              builder: (context) => MacOsXButton(
                onPressed: () =>
                    _sheet(context: context, builder: (_) => question()),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await open(tester);
      expect(tester.getTopLeft(find.byType(MacOsXSheetSurface)).dy, 0);
    }, variant: both);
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
                MacOsXWindow(
                  title: const Text('Notes'),
                  onClose: () {},
                  toolbar: MacOsXToolbar(
                    items: [
                      MacOsXToolbarItem(
                        label: 'Add',
                        icon: const MacOsXIcon(MacOsXIcons.add),
                        onPressed: () {},
                      ),
                    ],
                  ),
                  child: const SizedBox.expand(),
                ),
              ],
            ),
          ),
        ),
      );
      final window = tester.getRect(find.byType(MacOsXWindow));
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

    testWidgets('calls its three buttons, and the title pressed twice', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        page(
          MacOsXWindow(
            title: const Text('Notes'),
            onClose: () => calls.add('close'),
            onMinimize: () => calls.add('minimize'),
            onZoom: () => calls.add('zoom'),
            child: const SizedBox(),
          ),
        ),
      );
      for (final x in [15.0, 37.0, 59.0]) {
        await tester.tapAt(Offset(x, 10), kind: PointerDeviceKind.mouse);
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(calls, ['close', 'minimize', 'zoom']);
      await tester.tap(find.text('Notes'), kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(find.text('Notes'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(calls, ['close', 'minimize', 'zoom', 'minimize']);
    }, variant: desktop);

    group('on a desktop', () {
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

      Rect window(WidgetTester tester) =>
          tester.getRect(find.byType(MacOsXWindow));

      testWidgets('follows the mouse by its title bar', (tester) async {
        await tester.pumpWidget(page(const _Desk()));
        final mouse = await tester.startGesture(
          const Offset(300, 70),
          kind: PointerDeviceKind.mouse,
        );
        await moves(tester, mouse, const Offset(100, 60));
        await moves(tester, mouse, const Offset(100, 60));
        expect(window(tester), const Rect.fromLTWH(300, 180, 320, 240));
        await mouse.up();
      }, variant: desktop);

      testWidgets('meets the mouse again after an edge', (tester) async {
        await tester.pumpWidget(page(const _Desk()));
        final mouse = await tester.startGesture(
          const Offset(300, 70),
          kind: PointerDeviceKind.mouse,
        );
        await moves(tester, mouse, const Offset(-260, -200));
        // The app stops it at the left and the window itself at the top.
        expect(window(tester).topLeft, Offset.zero);
        await moves(tester, mouse, const Offset(300, 240));
        expect(window(tester).topLeft, const Offset(140, 100));
        await mouse.up();
      }, variant: desktop);

      testWidgets('can always be reached again', (tester) async {
        await tester.pumpWidget(page(const _Desk()));
        await tester.dragFrom(
          const Offset(300, 70),
          const Offset(3000, 3000),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        // The point that the mouse holds is still on the desktop.
        expect(window(tester).topLeft, const Offset(600, 590));
      }, variant: desktop);

      testWidgets('takes its size from its corner', (tester) async {
        await tester.pumpWidget(page(const _Desk()));
        final mouse = await tester.startGesture(
          const Offset(414, 294),
          kind: PointerDeviceKind.mouse,
        );
        await moves(tester, mouse, const Offset(80, 40));
        expect(window(tester), const Rect.fromLTWH(100, 60, 400, 280));
        await moves(tester, mouse, const Offset(-380, -300));
        expect(window(tester), const Rect.fromLTWH(100, 60, 200, 120));
        // Still smaller than it can be, and then under the mouse again.
        await moves(tester, mouse, const Offset(60, 60));
        expect(window(tester), const Rect.fromLTWH(100, 60, 200, 120));
        await moves(tester, mouse, const Offset(260, 220));
        expect(window(tester), const Rect.fromLTWH(100, 60, 340, 260));
        await mouse.up();
      }, variant: desktop);

      testWidgets('has its corner at the left when the text goes that way', (
        tester,
      ) async {
        await tester.pumpWidget(
          page(
            const Directionality(
              textDirection: TextDirection.rtl,
              child: _Desk(),
            ),
          ),
        );
        final mouse = await tester.startGesture(
          const Offset(106, 294),
          kind: PointerDeviceKind.mouse,
        );
        await moves(tester, mouse, const Offset(-40, 20));
        expect(window(tester), const Rect.fromLTRB(60, 60, 420, 320));
        await moves(tester, mouse, const Offset(400, 0));
        expect(window(tester), const Rect.fromLTRB(220, 60, 420, 320));
        await mouse.up();
      }, variant: desktop);

      testWidgets('takes its size from a finger', (tester) async {
        await tester.pumpWidget(page(const _Desk()));
        await tester.dragFrom(const Offset(390, 270), const Offset(40, 30));
        await tester.pump();
        expect(window(tester), const Rect.fromLTWH(100, 60, 360, 270));
      }, variant: const TargetPlatformVariant({TargetPlatform.android}));
    });

    testWidgets('hides and shows its tool bar with the pill', (tester) async {
      await tester.pumpWidget(opener(_sheet, (_) => question()));
      final top = tester.getTopLeft(find.text('Open')).dy;
      Future<void> pill() async {
        await tester.tapAt(
          const Offset(740 - 19, 30 + 10),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
      }

      await pill();
      expect(find.text('New'), findsNothing);
      expect(tester.getTopLeft(find.text('Open')).dy, top - 56);
      await pill();
      expect(find.text('New'), findsOneWidget);
      expect(tester.getTopLeft(find.text('Open')).dy, top);
    }, variant: desktop);

    testWidgets('has names for a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(opener(_sheet, (_) => question()));
      for (final name in ['Close', 'Minimize', 'Toolbar', 'Notes', 'New']) {
        expect(find.semantics.byLabel(name), findsOne, reason: name);
      }
      semantics.dispose();
    }, variant: desktop);
  });

  group('a tool bar', () {
    Widget bar(List<String> calls) => MacOsXToolbar(
      items: [
        for (final name in ['New', 'Delete', 'Print', 'Settings'])
          MacOsXToolbarItem(
            label: name,
            icon: const MacOsXIcon(MacOsXIcons.document),
            onPressed: () => calls.add(name),
          ),
      ],
    );

    testWidgets('puts what does not fit in a menu', (tester) async {
      final calls = <String>[];
      await tester.pumpWidget(
        page(Align(child: SizedBox(width: 160, child: bar(calls)))),
      );
      expect(find.text('Settings').hitTestable(), findsNothing);
      await tester.tap(find.byType(MacOsXMenu), kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find.text('Settings').hitTestable(),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(calls, ['Settings']);
    }, variant: desktop);

    testWidgets('is 56 high, and as high as it must be with large text', (
      tester,
    ) async {
      await tester.pumpWidget(app(SizedBox(width: 400, child: bar([]))));
      expect(tester.getSize(find.byType(MacOsXToolbar)).height, 56);
      await tester.pumpWidget(
        app(SizedBox(width: 800, child: bar([])), textScale: 2),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(MacOsXToolbar)).height,
        greaterThan(90),
      );
    }, variant: desktop);
  });

  group('segments', () {
    Widget control(int value, ValueChanged<int> change) =>
        MacOsXSegmentedControl<int>(
          segments: const [
            MacOsXSegment(
              value: 0,
              semanticLabel: 'Pictures',
              child: MacOsXIcon(MacOsXIcons.pictureView),
            ),
            MacOsXSegment(
              value: 1,
              semanticLabel: 'List',
              child: MacOsXIcon(MacOsXIcons.listView),
            ),
            MacOsXSegment(
              value: 2,
              semanticLabel: 'Columns',
              child: MacOsXIcon(MacOsXIcons.columnView),
            ),
          ],
          selected: value,
          onChanged: change,
        );

    testWidgets('are 70 by 21, and choose what is pressed', (tester) async {
      await tester.pumpWidget(
        app(
          Kept<int>(0, (value, change) => Align(child: control(value, change))),
        ),
      );
      final box = tester.getRect(find.byType(MacOsXSegmentedControl<int>));
      expect(box.size, const Size(70, 21));
      await tester.tapAt(
        box.centerRight - const Offset(8, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(valueOf<int>(tester), 2);
    }, variant: desktop);

    testWidgets('are 40 wide each for a finger', (tester) async {
      await tester.pumpWidget(
        app(
          Kept<int>(
            0,
            (value, change) => Align(child: control(value, change)),
            width: 300,
          ),
        ),
      );
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
        ),
      );
    }, variant: phone);
  });

  testWidgets('a disclosure shows and hides what is below it', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 200,
          child: MacOsXDisclosure(title: Text('More'), child: Text('Much')),
        ),
      ),
    );
    expect(find.text('Much'), findsNothing);
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Much'), findsOneWidget);
    await tester.tap(find.text('More'), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(find.text('Much'), findsNothing);
  }, variant: desktop);

  testWidgets('a note comes after a while below the pointer, and fades away', (
    tester,
  ) async {
    await tester.pumpWidget(
      page(
        Center(
          child: MacOsXTooltip(
            message: 'Saves the note',
            child: MacOsXButton(onPressed: () {}, child: const Text('Save')),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final at = tester.getCenter(find.text('Save'));
    await mouse.moveTo(at);
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.text('Saves the note'), findsNothing);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('Saves the note'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Saves the note')).dy,
      greaterThan(at.dy + 15),
    );
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 230));
    final fading = tester.widget<FadeTransition>(
      find.ancestor(
        of: find.text('Saves the note'),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fading.opacity.value, closeTo(.5, .05));
    await tester.pump(const Duration(milliseconds: 240));
    await tester.pump();
    expect(find.text('Saves the note'), findsNothing);
  }, variant: desktop);
}

// A desktop that keeps the place of its window, and no less than 0 from the left.
class _Desk extends StatefulWidget {
  const _Desk();

  @override
  State<_Desk> createState() => _DeskState();
}

class _DeskState extends State<_Desk> {
  Rect _place = const Rect.fromLTWH(100, 60, 320, 240);

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fromRect(
        rect: _place,
        child: MacOsXWindow(
          title: const Text('Notes'),
          minSize: const Size(200, 120),
          place: _place,
          onPlaceChanged: (place) => setState(
            () => _place = place.shift(
              Offset(place.left < 0 ? -place.left : 0, 0),
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ],
  );
}
