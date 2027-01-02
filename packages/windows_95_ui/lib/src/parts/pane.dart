import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'defaults.dart';
import 'unroll.dart';

/// What a [Win95Popover] opens, and the control that opens it.
class Win95Pane extends StatelessWidget {
  /// A pane beside what [builder] builds.
  const Win95Pane({
    super.key,
    required this.builder,
    required this.content,
    required this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.alignEnd = false,
    this.width = 240,
    this.scrolls = true,
    this.style,
  });

  /// Builds the control, which opens the pane with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what is in the pane. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name of the pane for a screen reader.
  final String? semanticLabel;

  /// The side of the control where it opens; the other one when there is no
  /// room.
  final RawPopoverSide side;

  /// Whether it ends where the control ends, instead of beginning with it.
  final bool alignEnd;

  /// How wide it is at most, in pixels.
  final int width;

  /// Its style, over [Win95ThemeData.popoverStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding` and `textStyle`.
  final Win95Style? style;

  /// Whether the whole of it scrolls where there is too little room; false for
  /// content with a list of its own, which gets shorter.
  final bool scrolls;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final wide = grid.size(width * win95TimesOf(context, theme.textTheme.body));
    final look = Win95StyleOf([style, theme.popoverStyle], const {});
    final side = Win95Theme.isTouched(context) ? 14 : 8;
    final room =
        look.pixelPadding(grid, Directionality.of(context)) ??
        (left: side, top: side, right: side, bottom: side);
    return RawPopover(
      motion: win95MotionOf(context),
      closeMotion: RawMotion.none,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        side: this.side,
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: grid.size(2),
        matchAnchorWidth: false,
        maxWidth: wide,
      ),
      anchorBuilder: (context, anchor) =>
          Win95Opened(isOpen: anchor.isOpen, child: builder(context, anchor)),
      overlayBuilder: (context, info) => Win95Unroll(
        animation: info.animation,
        from: () => switch (info.side) {
          RawPopoverSide.start || RawPopoverSide.end => Alignment.topCenter,
          final side => win95EdgeAt(side),
        },
        child: Win95Defaults(
          isDialog: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.min(wide, info.maxSize.width),
              maxHeight: info.maxSize.height,
            ),
            child: Win95Paint(
              painter: (canvas) => canvas
                ..rect(
                  0,
                  0,
                  canvas.width,
                  canvas.height,
                  look.backgroundColor ?? c.face,
                )
                ..edge(Win95Edge.window, c),
              child: _inside(
                EdgeInsets.fromLTRB(
                  grid.size(room.left),
                  grid.size(room.top),
                  grid.size(room.right),
                  grid.size(room.bottom),
                ),
                DefaultTextStyle(
                  style: look
                      .text(theme.textTheme.body)
                      .copyWith(color: look.foregroundColor ?? c.text),
                  child: content(context, info.close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inside(EdgeInsets padding, Widget child) => scrolls
      ? SingleChildScrollView(padding: padding, child: child)
      : Padding(padding: padding, child: child);
}
