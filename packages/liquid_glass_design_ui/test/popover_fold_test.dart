import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// What points at something on a screen that folds stands in the same half as that, held like a book and half open on a table, as the menu of an
// iPhone's Photos does.
void main() {
  const book = Size(951, 669), table = Size(669, 951);
  const upright = Rect.fromLTWH(455.5, 0, 40, 669),
      level = Rect.fromLTWH(0, 455.5, 669, 40);

  Future<void> show(
    WidgetTester t,
    Offset at,
    Widget Function(Widget button) part, {
    required bool booked,
    bool folds = true,
  }) async {
    final size = booked ? book : table;
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: const EdgeInsets.only(top: 24),
          viewPadding: const EdgeInsets.only(top: 24),
          displayFeatures: [
            if (folds)
              DisplayFeature(
                bounds: booked ? upright : level,
                type: DisplayFeatureType.fold,
                state: DisplayFeatureState.postureHalfOpened,
              ),
          ],
        ),
        child: GlassApp(
          home: Stack(
            children: [
              Positioned.fromRect(
                rect: Rect.fromCenter(center: at, width: 60, height: 40),
                child: part(const Center(child: Text('Here'))),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  const lines = [
    'A first line, as wide as it gets',
    'A second',
    'A third',
    'A fourth',
    'A fifth and last',
  ];

  final parts =
      <
        String,
        (Widget Function(Widget button), Future<void> Function(WidgetTester t))
      >{
        'a popover': (
          (button) => _Popover(
            content: const SizedBox(
              width: 280,
              height: 180,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('A first line, as wide as it gets'),
                  Text('A fifth and last'),
                ],
              ),
            ),
            child: button,
          ),
          (t) => t.tap(find.text('Here')),
        ),
        'a menu': (
          (button) => GlassMenu(
            items: [
              for (final l in lines) GlassMenuItem(label: l, onPressed: () {}),
            ],
            child: button,
          ),
          (t) => t.tap(find.text('Here')),
        ),
        'a context menu': (
          (button) => GlassContextMenu(
            items: [
              for (final l in lines) GlassMenuItem(label: l, onPressed: () {}),
            ],
            child: ColoredBox(color: const Color(0xFFDDDDDD), child: button),
          ),
          (t) => t.longPress(find.text('Here')),
        ),
      };

  for (final MapEntry(key: name, value: (part, open)) in parts.entries) {
    for (final (where, booked, at, half) in const [
      (
        'left of the fold of a book',
        true,
        Offset(415, 320),
        Rect.fromLTRB(0, 0, 455.5, 669),
      ),
      (
        'right of it',
        true,
        Offset(535, 320),
        Rect.fromLTRB(495.5, 0, 951, 669),
      ),
      (
        'over the fold on a table',
        false,
        Offset(330, 420),
        Rect.fromLTRB(0, 0, 669, 455.5),
      ),
      ('under it', false, Offset(330, 530), Rect.fromLTRB(0, 495.5, 669, 951)),
    ]) {
      testWidgets(
        '$name stands $where',
        (t) async {
          await show(t, at, part, booked: booked);
          await open(t);
          await t.pumpAndSettle();
          final words = t
              .getRect(find.text(lines.first).last)
              .expandToInclude(t.getRect(find.text(lines.last).last));
          expect(half.expandToInclude(words), half, reason: '$words');
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.iOS,
          TargetPlatform.android,
        }),
      );
    }
  }
}

class _Popover extends StatefulWidget {
  const _Popover({required this.content, required this.child});

  final Widget content, child;

  @override
  State<_Popover> createState() => _PopoverState();
}

class _PopoverState extends State<_Popover> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => GlassPopover(
    open: _open,
    onOpenChanged: (open) => setState(() => _open = open),
    content: (_) => widget.content,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _open = true),
      child: widget.child,
    ),
  );
}
