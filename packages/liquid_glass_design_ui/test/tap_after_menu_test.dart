import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A tap beside what is open closes it and goes no further. The next one counts, also while the glass is on its way back.
void main() {
  SceneBinding.instance;

  final rows = [
    GlassMenuItem(label: 'Name', onSelected: () {}),
    GlassMenuItem(label: 'Date', onSelected: () {}),
  ];
  GlassBarItem icon(String name) => GlassBarItem(
    icon: const SizedBox.square(dimension: 24),
    semanticLabel: name,
    onPressed: () {},
  );
  final many = GlassButtonGroup(
    items: [for (var i = 0; i < 12; i++) icon('Button $i')],
  );
  const words = SizedBox(width: 90, height: 44);

  for (final (name, part) in [
    (
      'a menu',
      Center(
        child: GlassMenu(items: rows, semanticLabel: 'More', child: words),
      ),
    ),
    (
      "the menu of a bar's buttons that don't fit, along the bottom",
      Align(
        alignment: Alignment.bottomCenter,
        child: GlassToolbar(children: [many]),
      ),
    ),
    (
      "the menu of a bar's buttons that don't fit, along the top",
      Align(
        alignment: Alignment.topCenter,
        child: GlassNavigationBar(trailing: [many]),
      ),
    ),
    (
      'a menu picker',
      Center(
        child: GlassMenuPicker<String>(
          value: 'Name',
          options: const ['Name', 'Date'],
          onChanged: (_) {},
          semanticLabel: 'More',
        ),
      ),
    ),
    ('a popover', const Center(child: _Popover())),
    (
      'a context menu',
      Center(
        child: GlassContextMenu(
          items: rows,
          child: Semantics(label: 'More', child: words),
        ),
      ),
    ),
  ]) {
    for (final (kind, wait) in [
      (PointerDeviceKind.touch, 40),
      (PointerDeviceKind.touch, 120),
      (PointerDeviceKind.touch, 300),
      (PointerDeviceKind.mouse, 120),
    ]) {
      testWidgets('$name: by ${kind.name}, a tap $wait ms after the one that '
          'closes it counts', (t) async {
        const size = Size(402, 874);
        t.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        var taps = 0;
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: TapRegionSurface(
                child: GlassScope(
                  child: Overlay(
                    initialEntries: [
                      OverlayEntry(
                        builder: (_) => Stack(
                          fit: StackFit.expand,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => taps++,
                            ),
                            part,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final more = t.getCenter(
          find.bySemanticsLabel(RegExp('^More')).hitTestable().first,
        );
        name == 'a context menu'
            ? await t.longPressAt(more)
            : await t.tapAt(more, kind: kind);
        await t.pumpAndSettle();
        // Beside all of them.
        const beside = Offset(20, 250);
        await t.tapAt(beside, kind: kind);
        expect(taps, 0, reason: 'the first only closes it');
        for (var ms = 0; ms < wait; ms += 20) {
          await t.pump(const Duration(milliseconds: 20));
        }
        await t.tapAt(beside, kind: kind);
        expect(taps, 1);
        await t.pumpAndSettle();
        await t.tapAt(beside, kind: kind);
        expect(taps, 2, reason: 'closed');
      });
    }
  }
}

class _Popover extends StatefulWidget {
  const _Popover();

  @override
  State<_Popover> createState() => _PopoverState();
}

class _PopoverState extends State<_Popover> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: _open,
    onOpenChanged: (open) => setState(() => _open = open),
    content: (_) => const SizedBox(width: 200, height: 120),
    child: GestureDetector(
      onTap: () => setState(() => _open = true),
      child: Semantics(
        label: 'More',
        child: const ColoredBox(
          color: Color(0xFF888888),
          child: SizedBox(width: 90, height: 44),
        ),
      ),
    ),
  );
}
