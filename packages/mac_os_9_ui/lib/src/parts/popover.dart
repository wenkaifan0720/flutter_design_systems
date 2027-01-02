import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'balloon.dart';
import 'common.dart';
import 'defaults.dart';
import 'pane.dart';

/// A small pane that opens beside a control and stays until the user presses
/// beside it.
///
/// ```dart
/// MacOs9Popover(
///   semanticLabel: 'Sharing details',
///   builder: (context, anchor) => MacOs9Button(
///     onPressed: anchor.toggle,
///     child: const Text('Sharing details'),
///   ),
///   content: (context, close) =>
///       const Text('Only invited people can read this file.'),
/// )
/// ```
///
/// For commands use a [MacOs9Menu], for a hint a [MacOs9Tooltip].
///
/// {@category Windows}
class MacOs9Popover extends StatelessWidget {
  /// A pane for the control that [builder] makes.
  const MacOs9Popover({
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

  /// Builds what stands in the pane. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name of the pane, for screen readers.
  final String? semanticLabel;

  /// The side of the control where it opens. It opens on the other one when
  /// there is no room.
  final RawPopoverSide side;

  /// Whether it ends where the control ends, instead of beginning with it.
  final bool alignEnd;

  /// How wide it is at most, in pixels of the design.
  final int width;

  /// Its style, over [MacOs9ThemeData.popoverStyle].
  final MacOs9Style? style;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final grid = MacOs9Grid.of(context);
    final wide = grid.size(
      width * macOs9TimesOf(context, theme.textTheme.body),
    );
    return RawPopover(
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        side: side,
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: grid.size(3),
        matchAnchorWidth: false,
        maxWidth: wide,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => MacOs9Defaults(
        isDialog: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.min(wide, info.maxSize.width),
            maxHeight: info.maxSize.height,
          ),
          child: MacOs9Pane(
            layers: [style, theme.popoverStyle],
            child: content(context, info.close),
          ),
        ),
      ),
    );
  }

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
      ..add(IntProperty('width', width, defaultValue: 240));
  }
}

/// A balloon with more about a name or a link, which opens while the mouse
/// rests on it. The mouse can go into the balloon.
///
/// ```dart
/// MacOs9HoverCard(
///   card: (context) => const Text('Design lead in Toronto.'),
///   child: MacOs9Link(onPressed: open, child: const Text('Mara Chen')),
/// )
/// ```
///
/// Fingers don't open it, so what it tells must stand somewhere else too.
///
/// {@category Status}
class MacOs9HoverCard extends StatelessWidget {
  /// Shows [card] about [child].
  const MacOs9HoverCard({
    super.key,
    required this.card,
    this.width = 200,
    this.style,
    required this.child,
  });

  /// Builds what stands in the balloon.
  final WidgetBuilder card;

  /// How wide that is at most, in pixels of the design.
  final int width;

  /// Its style, over [MacOs9ThemeData.tooltipStyle].
  final MacOs9Style? style;

  /// What it is about.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = MacOs9Theme.of(context);
    final wide = width * macOs9TimesOf(context, theme.textTheme.caption);
    MacOs9BalloonSide sideOf(BuildContext context, Rect target, Size size) =>
        MacOs9BalloonSide.of(
          context,
          target,
          size,
          width: wide + 2 * MacOs9Balloon.edge + 12,
        );
    return RawPopover(
      motion: RawMotion.none,
      closeMotion: RawMotion.none,
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: const RawPopoverPlacement(
        gap: 0,
        margin: 0,
        matchAnchorWidth: false,
        maxWidth: double.infinity,
      ),
      positionDelegate: (place) => sideOf(
        context,
        place.anchorRect,
        place.overlaySize,
      ).place(context, place.anchorRect, place.surfaceSize, place.overlaySize),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) {
        final overlay = Overlay.of(context).context.findRenderObject();
        return ConstrainedBox(
          constraints: BoxConstraints.loose(info.maxSize),
          child: MacOs9Balloon(
            side: sideOf(
              context,
              info.anchorRect,
              overlay is RenderBox ? overlay.size : MediaQuery.sizeOf(context),
            ),
            width: wide,
            layers: [style, theme.tooltipStyle],
            child: SingleChildScrollView(child: Builder(builder: card)),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('width', width, defaultValue: 200));
  }
}
