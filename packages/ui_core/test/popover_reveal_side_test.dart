// A surface that grows as it opens (a SizeTransition, an Align's height
// factor) takes the side its whole extent needs from its first frame and
// keeps it through the reveal, both ways: it never opens on the side its
// first, small frames fit, grows past the window's foot and jumps late.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _anchorKey = ValueKey('anchor');
const _surfaceKey = ValueKey('surface');

late RawPopoverInfo _info;

enum _Reveal {
  // A SizeTransition on its own 300 ms controller, from its top edge.
  sizeTransition,
  // An Align whose height factor follows the popover's own animation.
  heightFactor,
}

class _Grow extends StatefulWidget {
  const _Grow({required this.child});

  final Widget child;

  @override
  State<_Grow> createState() => _GrowState();
}

class _GrowState extends State<_Grow> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizeTransition(
    sizeFactor: _controller,
    alignment: Alignment.topLeft,
    // Sized to its child across, not to the overlay's width.
    fixedCrossAxisSizeFactor: 1,
    child: widget.child,
  );
}

// A phone 390 x 844 and an anchor 200 x 44 at y 540: 248 below, 528 above.
// The surface is 300 x 300 and does not shrink.
Future<void> _pumpAnchor(
  WidgetTester tester, {
  required _Reveal reveal,
  RawPopoverFit fit = RawPopoverFit.whole,
  bool capped = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    harness(
      Padding(
        padding: const EdgeInsets.only(top: 540),
        child: Align(
          alignment: Alignment.topLeft,
          child: RawPopover(
            placement: RawPopoverPlacement(matchAnchorWidth: false, fit: fit),
            semanticLabel: 'Card',
            anchorBuilder: (context, anchor) => RawButton(
              onPressed: anchor.toggle,
              builder: (context, states, _) =>
                  const SizedBox(key: _anchorKey, width: 200, height: 44),
            ),
            overlayBuilder: (context, info) {
              _info = info;
              const card = SizedBox(width: 300, height: 300);
              final Widget surface = switch (reveal) {
                _Reveal.sizeTransition => const _Grow(child: card),
                _Reveal.heightFactor => AnimatedBuilder(
                  animation: info.animation,
                  builder: (context, child) => ClipRect(
                    child: Align(
                      alignment: Alignment.topLeft,
                      heightFactor: info.animation.value.clamp(0, 1),
                      widthFactor: 1,
                      child: child,
                    ),
                  ),
                  child: card,
                ),
              };
              // A look's panel that caps itself at the room it is given and
              // scrolls past it.
              return capped
                  ? ConstrainedBox(
                      key: _surfaceKey,
                      constraints: BoxConstraints(
                        maxHeight: info.maxSize.height,
                      ),
                      child: SingleChildScrollView(child: surface),
                    )
                  : KeyedSubtree(key: _surfaceKey, child: surface);
            },
          ),
        ),
      ),
    ),
  );
}

// The side and the surface's rectangle at each 16 ms frame while it shows,
// for [frames] frames or until it is gone.
Future<List<(RawPopoverSide, Rect)>> _frames(
  WidgetTester tester, {
  int frames = 30,
}) async {
  final seen = <(RawPopoverSide, Rect)>[];
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 16));
    final surface = find.byKey(_surfaceKey);
    if (surface.evaluate().isEmpty) break;
    seen.add((_info.side, tester.getRect(surface)));
  }
  return seen;
}

// Above its anchor, 4 px over it, on every frame.
void _expectAboveThroughout(List<(RawPopoverSide, Rect)> seen) {
  expect(seen, isNotEmpty);
  for (final (i, (side, rect)) in seen.indexed) {
    expect(side, RawPopoverSide.above, reason: 'frame $i: $rect');
    expect(rect.bottom, 536, reason: 'frame $i: $rect');
    expect(rect.top, greaterThanOrEqualTo(236), reason: 'frame $i: $rect');
  }
}

void main() {
  for (final capped in [false, true]) {
    final label = capped ? ', capped at its room,' : '';
    testWidgets('a 300 px surface$label grown by a SizeTransition at the '
        "window's foot opens above from its first frame and stays", (
      tester,
    ) async {
      await _pumpAnchor(tester, reveal: _Reveal.sizeTransition, capped: capped);
      await tester.tap(find.byKey(_anchorKey));
      final seen = await _frames(tester, frames: 24);
      _expectAboveThroughout(seen);
      await tester.pumpAndSettle();
      expect(_info.side, RawPopoverSide.above);
      expect(
        tester.getRect(find.byKey(_surfaceKey)),
        const Rect.fromLTWH(8, 236, 300, 300),
      );
    });
  }

  testWidgets("a surface revealed by its height factor keeps its side as it "
      'opens and as it closes', (tester) async {
    await _pumpAnchor(tester, reveal: _Reveal.heightFactor);
    await tester.tap(find.byKey(_anchorKey));
    _expectAboveThroughout(await _frames(tester));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(_surfaceKey)).top, 236);

    await tester.tap(find.byKey(_anchorKey));
    final closing = await _frames(tester, frames: 60);
    _expectAboveThroughout(closing);
    await tester.pumpAndSettle();
    expect(find.byKey(_surfaceKey), findsNothing);
  });

  testWidgets('a list grown by a SizeTransition keeps its rule: 200 below '
      'holds it, so it stays below, shrunk to the room', (tester) async {
    await _pumpAnchor(
      tester,
      reveal: _Reveal.sizeTransition,
      fit: RawPopoverFit.scroll,
      capped: true,
    );
    await tester.tap(find.byKey(_anchorKey));
    final seen = await _frames(tester, frames: 24);
    expect(seen, isNotEmpty);
    for (final (i, (side, rect)) in seen.indexed) {
      expect(side, RawPopoverSide.below, reason: 'frame $i: $rect');
      expect(rect.top, 588, reason: 'frame $i: $rect');
      expect(rect.bottom, lessThanOrEqualTo(836), reason: 'frame $i: $rect');
    }
    await tester.pumpAndSettle();
  });
}
