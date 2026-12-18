// Corners inside corners share their centres: the ink in its part (so the
// clear margin too), a selected place in its rail, a
// row in its card, a segment or tab in its track, a lit menu row in its
// plate. Measured from the laid-out boxes and from what the material's
// program is given, at several widths and text sizes; and from the pixels of
// the rail's selected place (example/test/concentric_pixels_test.dart).
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/item.dart';
import 'package:polariscope_ui/src/material/selection.dart';
import 'package:polariscope_ui/src/material/surface.dart';

import 'support.dart';

const _places = [
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.sun),
    label: 'Today',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.sun),
    label: 'Tasks',
  ),
  PolariscopeDestination(
    icon: PolariscopeIcon(PolariscopeIcons.sun),
    label: 'Time',
  ),
];

final _root = GlobalKey();

Widget _kit(double width) => SizedBox(
  width: width,
  child: SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PolariscopeButton.primary(
          onPressed: () {},
          child: const Text('Add entry'),
        ),
        const SizedBox(height: 12),
        PolariscopeIconButton(
          icon: const PolariscopeIcon(PolariscopeIcons.plus),
          semanticLabel: 'New',
          onPressed: () {},
        ),
        PolariscopeCheckbox(value: true, onChanged: (_) {}),
        const SizedBox(height: 12),
        SizedBox(
          height: 260,
          child: PolariscopeNavigationRail(
            extended: true,
            destinations: _places,
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 260,
          child: PolariscopeNavigationRail(
            destinations: _places,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
          ),
        ),
        const SizedBox(height: 12),
        PolariscopeNavigationBar(
          destinations: _places,
          selectedIndex: 2,
          onDestinationSelected: (_) {},
        ),
        const SizedBox(height: 12),
        PolariscopeSegmentedButton<int>(
          options: const [
            PolariscopeToggleOption(value: 0, label: 'Daily'),
            PolariscopeToggleOption(value: 1, label: 'Weekdays'),
            PolariscopeToggleOption(value: 2, label: 'Custom'),
          ],
          value: 1,
          onChanged: (_) {},
        ),
        const SizedBox(height: 12),
        PolariscopeTabBar(
          tabs: const [
            PolariscopeTab(label: 'Today'),
            PolariscopeTab(label: 'Week'),
            PolariscopeTab(label: 'Reports'),
          ],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        const SizedBox(height: 12),
        PolariscopeChip(label: 'Billable', selected: true, onSelected: (_) {}),
        const SizedBox(height: 12),
        PolariscopeListGroup(
          children: [
            PolariscopeListTile(title: const Text('Open studio'), onTap: () {}),
            PolariscopeListTile(
              title: const Text('Field guide'),
              selected: true,
              onTap: () {},
            ),
            PolariscopeListTile(title: const Text('Atlas'), onTap: () {}),
          ],
        ),
      ],
    ),
  ),
);

Rect _rect(RenderBox b, [Rect? local]) => MatrixUtils.transformRect(
  b.getTransformTo(null),
  local ?? Offset.zero & b.size,
);

RenderPolariscopeSurface? _holder(RenderObject o) {
  var node = o.parent;
  while (node != null && node is! RenderPolariscopeSurface) {
    node = node.parent;
  }
  return node as RenderPolariscopeSurface?;
}

/// The gap from [outer]'s outline in to [inner]'s nearest side.
double _gap(Rect inner, Rect outer) => math.min(
  math.min(inner.left - outer.left, inner.top - outer.top),
  math.min(outer.right - inner.right, outer.bottom - inner.bottom),
);

/// Checks every nested face, nested box and ink on screen; returns how many
/// followed an outer corner.
int _check(WidgetTester tester, String at) {
  var followed = 0;
  final surfaces = tester
      .renderObjectList<RenderPolariscopeSurface>(
        find.byType(PolariscopeSurface),
      )
      .toList();
  for (final s in surfaces) {
    final u = s.debugUniforms;
    final r = u[2];
    // The ink: its corners are the part's less the measured gap between
    // the part's outline and the ink's box.
    if (s.mould.print != null && s.mould.shape == MouldShape.part) {
      final gx = u[0] / 2 - u[86];
      final gy = u[1] / 2 - u[87];
      expect(gx, closeTo(gy, 1e-3), reason: '$at: ink inset even');
      expect(
        u[91],
        closeTo(math.max(0, r - gx), 1e-3),
        reason: '$at: ink radius ${u[91]} in a part of $r at $gx',
      );
    }
    if (!s.mould.nested) continue;
    final h = _holder(s);
    if (h == null) continue;
    final outer = h.debugUniforms[2];
    final g = _gap(_rect(s), _rect(h));
    if (g >= outer) continue;
    followed++;
    expect(
      r,
      closeTo(math.min(outer - g, s.size.shortestSide / 2), 1e-3),
      reason: '$at: nested face $r in a holder of $outer at $g',
    );
  }
  for (final b in tester.renderObjectList<RenderNestedBox>(
    find.byType(NestedBox),
  )) {
    final h = _holder(b);
    if (h == null) continue;
    final rr = b.nestedRRect;
    final outer = h.debugUniforms[2];
    final g = _gap(_rect(b, rr.outerRect), _rect(h));
    if (g >= outer) continue;
    followed++;
    expect(
      rr.tlRadiusX,
      closeTo(math.min(outer - g, rr.outerRect.shortestSide / 2), 1e-3),
      reason: '$at: nested box ${rr.tlRadiusX} in a holder of $outer at $g',
    );
  }
  return followed;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double textScale = 1,
  bool day = false,
}) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: host(child, textScale: textScale, day: day),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  for (final width in [320.0, 560.0, 900.0]) {
    for (final scale in [1.0, 1.5, 2.0]) {
      testWidgets('nested corners share their centres at $width, x$scale', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(1000, 2400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(tester, _kit(width), textScale: scale);
        // The rails, the bar, the segment, the tab, the chip's and the row's
        // faces follow their holders.
        expect(_check(tester, '$width x$scale'), greaterThanOrEqualTo(7));
      });
    }
  }

  testWidgets('a lit menu row bends its plate\'s own bands', (tester) async {
    tester.view
      ..physicalSize = const Size(800, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      PolariscopeMenu(
        entries: [
          PolariscopeMenuEntry(label: 'Duplicate', onPressed: () {}),
          PolariscopeMenuEntry(label: 'Archive', onPressed: () {}),
        ],
        builder: (context, anchor) => PolariscopeButton(
          onPressed: anchor.toggle,
          child: const Text('More'),
        ),
      ),
    );
    await tester.tap(find.text('More'));
    await tester.pump(const Duration(milliseconds: 400));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Archive')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The hovered row draws no plastic of its own, so no second shape stands
    // in the plate's corner: the plate carries its load.
    final rows = tester
        .renderObjectList<RenderPolariscopeSurface>(
          find.descendant(
            of: find.byType(MouldedItem),
            matching: find.byType(PolariscopeSurface),
          ),
        )
        .where((s) => s.mould.clear && _holder(s) != null)
        .toList();
    expect(rows, hasLength(2));
    expect(rows.where((s) => s.drawn), isEmpty);
    final plate = _holder(rows.last)!;
    final at = plate.globalToLocal(tester.getCenter(find.text('Archive')));
    expect(plate.carried, hasLength(1));
    expect((plate.carried.single.position - at).distance, lessThan(2));
    _check(tester, 'menu');
  });
}
