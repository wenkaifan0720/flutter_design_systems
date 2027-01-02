import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'pane.dart';
import 'unroll.dart';

/// A small pane that opens beside a control and stays until the user presses
/// beside it.
///
/// ```dart
/// Win95Popover(
///   semanticLabel: 'Sharing details',
///   builder: (context, anchor) => Win95Button(
///     onPressed: anchor.toggle,
///     child: const Text('Sharing details'),
///   ),
///   content: (context, close) =>
///       const Text('Only invited people can read this file.'),
/// )
/// ```
///
/// For commands use a [Win95Menu], for a hint a [Win95Tooltip].
///
/// {@category Windows}
class Win95Popover extends StatelessWidget {
  /// A pane for the control that [builder] makes.
  const Win95Popover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.alignEnd = false,
    this.width = 240,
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

  @override
  Widget build(BuildContext context) => Win95Pane(
    semanticLabel: semanticLabel,
    side: side,
    alignEnd: alignEnd,
    width: width,
    style: style,
    builder: builder,
    content: content,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<RawPopoverSide>(
          'side',
          side,
          defaultValue: RawPopoverSide.below,
        ),
      )
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}

/// More about a name or a link, which opens while the mouse rests on it. The
/// mouse can go into it.
///
/// ```dart
/// Win95HoverCard(
///   card: (context) => const Text('Design lead in Toronto.'),
///   child: Win95Link(onPressed: open, child: const Text('Mara Chen')),
/// )
/// ```
///
/// A finger doesn't open it, so what it says has to be somewhere else too.
///
/// {@category Status}
class Win95HoverCard extends StatelessWidget {
  /// Shows [card] about [child].
  const Win95HoverCard({
    super.key,
    required this.card,
    this.width = 200,
    this.style,
    required this.child,
  });

  /// Builds what is in it.
  final WidgetBuilder card;

  /// How wide it is at most, in pixels.
  final int width;

  /// Its style, over [Win95ThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final Win95Style? style;

  /// What it is about.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Win95Theme.of(context);
    final c = theme.colors;
    final grid = Win95Grid.of(context);
    final wide = grid.size(width * win95TimesOf(context, theme.textTheme.body));
    final look = Win95StyleOf([style, theme.tooltipStyle], const {});
    return RawPopover(
      motion: win95MotionOf(context),
      closeMotion: RawMotion.none,
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: RawPopoverPlacement(
        align: RawPopoverAlign.start,
        gap: grid.size(2),
        matchAnchorWidth: false,
        maxWidth: wide,
      ),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => Win95Unroll(
        animation: info.animation,
        from: () => win95EdgeAt(info.side),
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
                look.backgroundColor ?? c.tooltip,
              )
              ..outline(0, 0, canvas.width, canvas.height, c.onTooltip),
            child: SingleChildScrollView(
              padding: EdgeInsets.all(grid.size(7)),
              child: DefaultTextStyle(
                style: look
                    .text(theme.textTheme.body)
                    .copyWith(color: look.foregroundColor ?? c.onTooltip),
                child: Builder(builder: card),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('width', width))
      ..add(
        DiagnosticsProperty<Win95Style>('style', style, defaultValue: null),
      );
  }
}
