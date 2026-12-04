// Overlays ask before a person's open or close goes through:
// onOpenChangeRequested hears what asked (RawOpenChangeReason) and may
// refuse; the controller's own open and close are not asked, and with no
// callback nothing changes.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _surface = ValueKey('surface');

// Every request heard, answered by [allow].
class _Asked {
  _Asked(this.allow);

  bool Function(RawOpenChangeRequest request) allow;
  final List<RawOpenChangeRequest> heard = [];

  bool call(RawOpenChangeRequest request) {
    heard.add(request);
    return allow(request);
  }
}

bool _refuse(RawOpenChangeRequest request) => false;
bool _allow(RawOpenChangeRequest request) => true;
bool _opensOnly(RawOpenChangeRequest request) => request.open;

RawOpenChangeRequest _opening(RawOpenChangeReason reason) =>
    RawOpenChangeRequest(open: true, reason: reason);
RawOpenChangeRequest _closing(RawOpenChangeReason reason) =>
    RawOpenChangeRequest(open: false, reason: reason);

late RawPopoverInfo _info;

Widget _popover(
  _Asked asked, {
  MenuController? controller,
  RawPopoverTrigger trigger = RawPopoverTrigger.press,
}) => harness(
  Center(
    child: RawPopover(
      controller: controller,
      trigger: trigger,
      semanticLabel: 'Options',
      onOpenChangeRequested: asked.call,
      anchorBuilder: (context, anchor) => RawButton(
        expanded: anchor.isOpen,
        onPressed: trigger == RawPopoverTrigger.press ? anchor.toggle : () {},
        builder: (context, states, _) => plainFace('Open'),
      ),
      overlayBuilder: (context, info) {
        _info = info;
        return SizedBox(
          key: _surface,
          width: 120,
          child: RawButton(
            onPressed: info.close,
            builder: (context, states, _) => plainFace('Done'),
          ),
        );
      },
    ),
  ),
);

// An opener that pushes [route].
Widget _opener(Route<Object?> Function() route) => harness(
  Builder(
    builder: (context) => Align(
      alignment: Alignment.topCenter,
      child: RawButton(
        minimumSize: const Size(44, 44),
        onPressed: () => Navigator.of(context).push(route()),
        builder: (context, states, _) => const Text('open'),
      ),
    ),
  ),
);

// A panel with a close button and a button that asks its navigator to pop.
Widget _panel(VoidCallback close, {double? width, double? height}) => Container(
  key: _surface,
  width: width,
  height: height,
  color: const Color(0xFFEEEEEE),
  child: Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawButton(
          minimumSize: const Size(44, 44),
          onPressed: close,
          builder: (context, states, _) => const Text('close'),
        ),
        RawButton(
          minimumSize: const Size(44, 44),
          onPressed: () => Navigator.of(context).maybePop('kept'),
          builder: (context, states, _) => const Text('maybePop'),
        ),
      ],
    ),
  ),
);

Future<void> _tapOpen(WidgetTester tester) async {
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  group('RawPopover', () {
    testWidgets('a press on the anchor asks to open; refused, it stays shut', (
      tester,
    ) async {
      final asked = _Asked(_refuse);
      await tester.pumpWidget(_popover(asked));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(asked.heard, [_opening(RawOpenChangeReason.anchor)]);
      expect(find.byKey(_surface), findsNothing);
      asked.allow = _allow;
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(asked.heard.last, _closing(RawOpenChangeReason.anchor));
      expect(find.byKey(_surface), findsNothing);
    });

    testWidgets('Escape, a press outside, Back and its own close each ask, '
        'with what asked; refused, it stays open', (tester) async {
      final asked = _Asked(_opensOnly);
      final told = <bool>[];
      await tester.pumpWidget(_popover(asked));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await _escape(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      await _back(tester);
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      _info.closeFor(RawOpenChangeReason.itemPress);
      await tester.pumpAndSettle();
      expect(asked.heard, [
        _opening(RawOpenChangeReason.anchor),
        _closing(RawOpenChangeReason.escape),
        _closing(RawOpenChangeReason.outsidePress),
        _closing(RawOpenChangeReason.back),
        _closing(RawOpenChangeReason.close),
        _closing(RawOpenChangeReason.itemPress),
      ]);
      expect(find.byKey(_surface), findsOneWidget, reason: 'all refused');
      expect(told, isEmpty);
      asked.allow = _allow;
      await _escape(tester);
      expect(find.byKey(_surface), findsNothing);
    });

    testWidgets("its controller's own open and close are not asked", (
      tester,
    ) async {
      final asked = _Asked(_refuse);
      final controller = MenuController();
      await tester.pumpWidget(_popover(asked, controller: controller));
      controller.open();
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsNothing);
      expect(asked.heard, isEmpty);
    });

    testWidgets(
      'a hover card asks with hover as the pointer rests and leaves',
      (tester) async {
        final asked = _Asked(_allow);
        await tester.pumpWidget(
          _popover(asked, trigger: RawPopoverTrigger.hover),
        );
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Open')));
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pumpAndSettle();
        expect(asked.heard, [_opening(RawOpenChangeReason.hover)]);
        expect(find.byKey(_surface), findsOneWidget);
        asked.allow = _refuse;
        await mouse.moveTo(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.pumpAndSettle();
        expect(asked.heard.last, _closing(RawOpenChangeReason.hover));
        expect(find.byKey(_surface), findsOneWidget, reason: 'refused');
      },
    );
  });

  group('routes', () {
    testWidgets('a modal route asks for Escape, a barrier tap, Back, its '
        'close and a maybePop; refused, it stays; allowed, the pop keeps its '
        'result', (tester) async {
      final asked = _Asked(_refuse);
      String? result;
      await tester.pumpWidget(
        harness(
          Builder(
            builder: (context) => Align(
              alignment: Alignment.topCenter,
              child: RawButton(
                minimumSize: const Size(44, 44),
                onPressed: () async {
                  result = await Navigator.of(context).push(
                    RawModalRoute<String>(
                      onOpenChangeRequested: asked.call,
                      builder: (context, d) => Center(
                        child: _panel(d.close, width: 200, height: 120),
                      ),
                    ),
                  );
                },
                builder: (context, states, _) => const Text('open'),
              ),
            ),
          ),
        ),
      );
      await _tapOpen(tester);
      await _escape(tester);
      await tester.tapAt(const Offset(5, 590));
      await tester.pumpAndSettle();
      await _back(tester);
      await tester.tap(find.text('close'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('maybePop'));
      await tester.pumpAndSettle();
      expect(asked.heard, [
        _closing(RawOpenChangeReason.escape),
        _closing(RawOpenChangeReason.outsidePress),
        _closing(RawOpenChangeReason.back),
        _closing(RawOpenChangeReason.close),
        _closing(RawOpenChangeReason.back),
      ]);
      expect(find.byKey(_surface), findsOneWidget, reason: 'all refused');
      asked.allow = _allow;
      await tester.tap(find.text('maybePop'));
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsNothing);
      expect(result, 'kept');
    });

    testWidgets('a PopScope that refuses answers first: the route asks '
        'nothing', (tester) async {
      final asked = _Asked(_allow);
      await tester.pumpWidget(
        _opener(
          () => RawModalDialogRoute<void>(
            onOpenChangeRequested: asked.call,
            builder: (context, d) => PopScope<void>(
              canPop: false,
              child: Center(child: _panel(d.close, width: 200)),
            ),
          ),
        ),
      );
      await _tapOpen(tester);
      await _back(tester);
      await _escape(tester);
      expect(asked.heard, isEmpty);
      expect(find.byKey(_surface), findsOneWidget);
    });

    testWidgets('a dialog asks; allowed, Escape closes it', (tester) async {
      final asked = _Asked(_allow);
      await tester.pumpWidget(
        _opener(
          () => RawModalDialogRoute<void>(
            onOpenChangeRequested: asked.call,
            builder: (context, d) => Center(child: _panel(d.close, width: 200)),
          ),
        ),
      );
      await _tapOpen(tester);
      await _escape(tester);
      expect(asked.heard, [_closing(RawOpenChangeReason.escape)]);
      expect(find.byKey(_surface), findsNothing);
    });

    testWidgets(
      'a bottom sheet asks with drag; refused, it springs back open',
      (tester) async {
        final asked = _Asked(_refuse);
        await tester.pumpWidget(
          _opener(
            () => RawBottomSheetRoute<void>(
              snapSizes: const [0.5],
              onOpenChangeRequested: asked.call,
              builder: (context, d) => _panel(d.close),
            ),
          ),
        );
        await _tapOpen(tester);
        final top = tester.getRect(find.byKey(_surface)).top;
        final from =
            tester.getRect(find.byKey(_surface)).topCenter + const Offset(0, 2);
        final drag = await tester.startGesture(from);
        for (var i = 1; i <= 10; i++) {
          await drag.moveTo(from + Offset(0, 25.0 * i));
          await tester.pump(const Duration(milliseconds: 100));
        }
        await drag.up();
        await tester.pumpAndSettle();
        expect(asked.heard, [_closing(RawOpenChangeReason.drag)]);
        expect(tester.getRect(find.byKey(_surface)).top, top, reason: 'back');
        await tester.tapAt(const Offset(5, 100));
        await tester.pumpAndSettle();
        await tester.tap(find.text('close'));
        await tester.pumpAndSettle();
        expect(asked.heard.skip(1), [
          _closing(RawOpenChangeReason.outsidePress),
          _closing(RawOpenChangeReason.close),
        ]);
        asked.allow = _allow;
        await _escape(tester);
        expect(find.byKey(_surface), findsNothing);
      },
    );

    testWidgets('a side sheet asks with drag; refused, it settles open', (
      tester,
    ) async {
      final asked = _Asked(_refuse);
      await tester.pumpWidget(
        _opener(
          () => RawSideSheetRoute<void>(
            onOpenChangeRequested: asked.call,
            builder: (context, sheet) => _panel(sheet.close),
          ),
        ),
      );
      await _tapOpen(tester);
      final left = tester.getRect(find.byKey(_surface)).left;
      await tester.drag(find.byKey(_surface), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(asked.heard, [_closing(RawOpenChangeReason.drag)]);
      expect(tester.getRect(find.byKey(_surface)).left, left);
      await tester.tapAt(const Offset(5, 300));
      await tester.pumpAndSettle();
      expect(asked.heard.last, _closing(RawOpenChangeReason.outsidePress));
      asked.allow = _allow;
      await tester.drag(find.byKey(_surface), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsNothing);
    });

    testWidgets('a full-screen sheet asks for Escape and Back', (tester) async {
      final asked = _Asked(_refuse);
      await tester.pumpWidget(
        _opener(
          () => RawSheetRoute<void>(
            onOpenChangeRequested: asked.call,
            builder: (context) =>
                _panel(() => Navigator.of(context).maybePop()),
          ),
        ),
      );
      await _tapOpen(tester);
      await _escape(tester);
      await _back(tester);
      expect(asked.heard, [
        _closing(RawOpenChangeReason.escape),
        _closing(RawOpenChangeReason.back),
      ]);
      expect(find.byKey(_surface), findsOneWidget);
    });

    testWidgets('with no callback a route pops as before', (tester) async {
      await tester.pumpWidget(
        _opener(
          () => RawModalRoute<void>(
            builder: (context, d) => Center(child: _panel(d.close)),
          ),
        ),
      );
      await _tapOpen(tester);
      await tester.tapAt(const Offset(5, 590));
      await tester.pumpAndSettle();
      expect(find.byKey(_surface), findsNothing);
    });
  });

  group('menus', () {
    final ran = <String>[];
    List<RawMenuEntry> entries() => [
      RawMenuEntry(label: 'Copy', onPressed: () => ran.add('copy')),
      RawMenuEntry(
        label: 'Share',
        children: [
          RawMenuEntry(label: 'Mail', onPressed: () => ran.add('mail')),
        ],
      ),
    ];

    testWidgets('a context menu asks to open at a right click and to close '
        'as a row is chosen; refused, the row still runs', (tester) async {
      ran.clear();
      final asked = _Asked(_refuse);
      await tester.pumpWidget(
        harness(
          Center(
            child: RawContextMenu(
              menuChildren: entries(),
              onOpenChangeRequested: asked.call,
              itemBuilder: (context, entry, level, states) =>
                  SizedBox(width: 160, height: 44, child: Text(entry.label)),
              surfaceBuilder: (context, info, items) => ColoredBox(
                key: _surface,
                color: const Color(0xFFEEEEEE),
                child: Column(mainAxisSize: MainAxisSize.min, children: items),
              ),
              child: const SizedBox(width: 300, height: 200),
            ),
          ),
        ),
      );
      final middle = tester.getCenter(find.byType(RawContextMenu));
      await tester.tapAt(middle, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(asked.heard, [_opening(RawOpenChangeReason.anchor)]);
      expect(find.byKey(_surface), findsNothing);
      asked.allow = _opensOnly;
      await tester.tapAt(middle, buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(asked.heard.last, _closing(RawOpenChangeReason.itemPress));
      expect(ran, ['copy']);
      expect(find.byKey(_surface), findsOneWidget, reason: 'refused');
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mail'));
      await tester.pumpAndSettle();
      expect(asked.heard.last, _closing(RawOpenChangeReason.itemPress));
      expect(ran, ['copy', 'mail']);
      asked.allow = _allow;
      await tester.tapAt(middle);
      await tester.pumpAndSettle();
      expect(asked.heard.last, _closing(RawOpenChangeReason.outsidePress));
      expect(find.byKey(_surface), findsNothing);
    });

    testWidgets("a split button's toggle and rows ask", (tester) async {
      ran.clear();
      final asked = _Asked(_opensOnly);
      await tester.pumpWidget(
        harness(
          Center(
            child: RawSplitButton(
              label: 'Save',
              onPressed: () {},
              actions: [
                RawSplitAction(
                  label: 'Save as',
                  onPressed: () => ran.add('as'),
                ),
              ],
              onOpenChangeRequested: asked.call,
              buttonBuilder: (context, d) =>
                  SizedBox(width: 60, height: 40, child: Text(d.part.name)),
              itemBuilder: (context, action, states) =>
                  SizedBox(width: 120, height: 40, child: Text(action.label)),
              surfaceBuilder: (context, info, items) => Column(
                key: _surface,
                mainAxisSize: MainAxisSize.min,
                children: items,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('toggle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save as'));
      await tester.pumpAndSettle();
      expect(asked.heard, [
        _opening(RawOpenChangeReason.anchor),
        _closing(RawOpenChangeReason.itemPress),
      ]);
      expect(ran, ['as']);
      expect(find.byKey(_surface), findsOneWidget);
    });
  });
}
