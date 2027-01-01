import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import '../icons/icons.dart';
import 'button.dart';
import 'common.dart';
import 'dialog.dart';
import 'field_room.dart';
import 'focus.dart';
import 'route_theme.dart';
import 'select.dart';

/// A row of a menu: an action, a line or a submenu.
///
/// {@category Overlays}
typedef PixelMenuEntry = RawMenuEntry;

/// The side of a control on which a popover, a tooltip or the card of a tour
/// is.
///
/// {@category Overlays}
typedef PixelPopoverSide = RawPopoverSide;

/// The side of the window at which a side sheet is, in the reading direction.
///
/// {@category Overlays}
typedef PixelSheetEdge = RawSheetEdge;

/// Opens and closes the popover or the menu of a button.
///
/// {@category Overlays}
typedef PixelOverlayAnchor = RawOverlayAnchor;

/// The box of a popover, around [child].
///
/// A [PixelPopover] has one already; this one is for a popover of your own.
///
/// ```dart
/// PixelPopoverWindow(
///   animation: info.animation,
///   side: info.side,
///   child: const Text('Saved to the shelf'),
/// )
/// ```
///
/// {@category Overlays}
class PixelPopoverWindow extends StatelessWidget {
  /// A box around [child].
  const PixelPopoverWindow({
    super.key,
    required this.child,
    this.animation,
    this.side = RawPopoverSide.below,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The animation that opens it, from 0 to 1; when null, it is open.
  final Animation<double>? animation;

  /// The side of the button on which it is, from [RawPopoverInfo.side].
  final PixelPopoverSide side;

  /// Its style, over [PixelThemeData.popoverStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `padding` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.popoverStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelInsetsFor(Directionality.of(context), 6, 6, 6, 6);
    final drop = look.relief(theme.relief).drop;
    // The frame's two art pixels at the sides on their own: a row that runs out
    // to them leaves the frame whole.
    final left = math.min(2, room.left);
    final right = math.min(2, room.right);
    final inside = Padding(
      padding: EdgeInsets.fromLTRB(
        left * u,
        room.top * u,
        right * u,
        (room.bottom + drop) * u,
      ),
      child: Padding(
        padding: EdgeInsets.only(
          left: (room.left - left) * u,
          right: (room.right - right) * u,
        ),
        child: child,
      ),
    );
    // Over its anchor it unrolls up from the edge facing the anchor; else
    // down from its top.
    final fromFoot = side == RawPopoverSide.above;
    Widget window(double shown, Widget child) => PixelPaint(
      painter: (canvas) {
        final h = (canvas.height * shown).round();
        if (h <= 0) return;
        canvas.window(
          colors: c,
          effects: look.relief(theme.relief),
          ramp: look.ramp(c.surface),
          edge: look.sideColor,
          corner: PixelCorners.medium,
          y: fromFoot ? canvas.height - h : 0,
          h: h,
        );
      },
      child: child,
    );
    final travel = animation;
    if (travel == null) return window(1, inside);
    // It keeps its whole size as it unrolls: the overlay places it by all
    // of it, so near the screen's foot it opens over its anchor.
    return AnimatedBuilder(
      animation: travel,
      child: inside,
      builder: (context, inside) {
        final shown = pixelOpening(3, travel.value);
        return window(
          shown,
          _Unrolled(fraction: shown, fromFoot: fromFoot, child: inside),
        );
      },
    );
  }
}

/// The visible [fraction] of [child] while it opens, from its top, or from its
/// bottom with [fromFoot].
class _Unrolled extends SingleChildRenderObjectWidget {
  const _Unrolled({
    required this.fraction,
    required this.fromFoot,
    super.child,
  });

  final double fraction;
  final bool fromFoot;

  @override
  _RenderUnrolled createRenderObject(BuildContext context) =>
      _RenderUnrolled(fraction, fromFoot, PixelGrid.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderUnrolled renderObject) {
    renderObject
      ..fraction = fraction
      ..fromFoot = fromFoot
      ..grid = PixelGrid.of(context);
  }
}

class _RenderUnrolled extends RenderProxyBox {
  _RenderUnrolled(this._fraction, this._fromFoot, this._grid);

  double _fraction;
  set fraction(double value) {
    if (value == _fraction) return;
    _fraction = value;
    markNeedsPaint();
  }

  bool _fromFoot;
  set fromFoot(bool value) {
    if (value == _fromFoot) return;
    _fromFoot = value;
    markNeedsPaint();
  }

  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsPaint();
  }

  // The height shown: the rows its window is drawn in.
  double get _shown {
    if (_fraction >= 1) return size.height;
    final rows = (_grid.round(size.height) * _fraction.clamp(0.0, 1.0)).round();
    return math.min(rows * _grid.unit, size.height);
  }

  // Where the part shown stands.
  Offset get _shift => Offset(0, _fromFoot ? size.height - _shown : 0);

  Rect get _shownRect => _shift & Size(size.width, _shown);

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = child;
    final shown = _shown;
    if (box == null || shown <= 0) {
      layer = null;
      return;
    }
    if (shown >= size.height) {
      layer = null;
      context.paintChild(box, offset);
      return;
    }
    final shift = _shift;
    layer = context.pushClipRect(
      needsCompositing,
      offset,
      _shownRect,
      (context, offset) => context.paintChild(box, offset + shift),
      oldLayer: layer as ClipRectLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final box = child;
    if (box == null || !_shownRect.contains(position)) return false;
    return result.addWithPaintOffset(
      offset: _shift,
      position: position,
      hitTest: (result, position) => box.hitTest(result, position: position),
    );
  }

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    final shift = _shift;
    transform.translateByDouble(shift.dx, shift.dy, 0, 1);
  }
}

/// A short text about a control, shown when the pointer stays on it, on a long
/// press or when it gets the keyboard's focus.
///
/// Don't put anything important in it: not everybody gets to see it.
///
/// ```dart
/// PixelTooltip(
///   message: 'Add to the shelf',
///   child: PixelIconButton(
///     icon: const PixelIcon(PixelIcons.add),
///     semanticLabel: 'Add to the shelf',
///     onPressed: add,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PixelTooltip extends StatelessWidget {
  /// A tooltip for [child], with [message] or [richMessage].
  const PixelTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The text. A screen reader reads it with [child].
  final String? message;

  /// Shown instead of [message], such as a [Text.rich]. A screen reader reads
  /// [message] when you give both.
  final Widget? richMessage;

  /// The control.
  final Widget child;

  /// Its style, over [PixelThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `textStyle`, `padding` and
  /// `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.tooltipStyle], const {});
    final direction = Directionality.of(context);
    final room =
        look.artPadding(grid, direction) ??
        pixelInsetsFor(direction, 3, 3, 3, 3);
    final plate = look.backgroundColor ?? c.text;
    final words = look.words(c.background);
    final shown = richMessage ?? Text(message!);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: RawPopoverPlacement(
          side: RawPopoverSide.above,
          align: RawPopoverAlign.center,
          gap: grid.art(2),
          matchAnchorWidth: false,
          maxWidth: grid.art(120),
          preferredExtent: 48,
        ),
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: richMessage == null,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              excluding: message != null,
              child: AnimatedBuilder(
                animation: animation,
                builder: (context, child) => PixelReveal(
                  fraction: pixelOpening(2, animation.value),
                  child: child,
                ),
                child: PixelPaint(
                  painter: (canvas) => canvas.shape(
                    PixelShape.box(
                      canvas.width,
                      canvas.height,
                      PixelCorners.small,
                    ),
                    plate,
                  ),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left * u,
                      room.top * u,
                      room.right * u,
                      room.bottom * u,
                    ),
                    child: pixelLabel(
                      shown,
                      style: look.text(theme.textTheme.caption),
                      color: words,
                      maxLines: null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }
}

/// A panel with a few controls or some text beside [builder]'s button.
///
/// Escape or a press outside closes it, and the focus goes back to the button.
///
/// ```dart
/// PixelPopover(
///   semanticLabel: 'Sort',
///   builder: (context, anchor) => PixelButton(onPressed: anchor.toggle, child: const Text('Sort')),
///   content: (context, close) => const Text('By title, then author.'),
/// )
/// ```
///
/// {@category Overlays}
class PixelPopover extends StatelessWidget {
  /// A popover for the button that [builder] builds.
  const PixelPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 150,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The width in art pixels; less in a narrow window.
  final int width;

  /// Which side of the button it is aligned with. Use the end for a button at
  /// the end of a page.
  final RawPopoverAlign align;

  /// Its style, as [PixelPopoverWindow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawPopover(
      motion: theme.motion.travel(3),
      semanticLabel: semanticLabel,
      placement: _overlayPlacement(PixelGrid.of(context), width, align),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => _OverlayCard(
        animation: info.animation,
        side: info.side,
        maxHeight: info.maxSize.height,
        width: width,
        style: style,
        child: content(context, info.close),
      ),
    );
  }
}

/// Shows more about [child] while the pointer is on it or it has the keyboard's
/// focus, such as a card about a person.
///
/// Nothing in it can get the focus, so put buttons in a [PixelPopover] or on a
/// page.
///
/// ```dart
/// PixelHoverCard(
///   card: (context) => const Text('Ada keeps the shelf.'),
///   child: const Text('@ada'),
/// )
/// ```
///
/// {@category Overlays}
class PixelHoverCard extends StatelessWidget {
  /// A card for [child].
  const PixelHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 140,
    this.style,
  });

  /// Builds the content of the card.
  final WidgetBuilder card;

  /// The widget that the card is about.
  final Widget child;

  /// The width of the card, in art pixels.
  final int width;

  /// Its style, as [PixelPopoverWindow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawPopover(
      motion: theme.motion.travel(3),
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: _overlayPlacement(PixelGrid.of(context), width),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => _OverlayCard(
        animation: info.animation,
        side: info.side,
        maxHeight: info.maxSize.height,
        width: width,
        style: style,
        child: Builder(builder: card),
      ),
    );
  }
}

RawPopoverPlacement _overlayPlacement(
  PixelGrid grid,
  int width, [
  RawPopoverAlign align = RawPopoverAlign.start,
]) => RawPopoverPlacement(
  align: align,
  gap: grid.art(2),
  margin: grid.art(4),
  matchAnchorWidth: false,
  maxWidth: grid.art(width),
  preferredExtent: grid.art(120),
);

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.animation,
    required this.side,
    required this.maxHeight,
    required this.width,
    required this.style,
    required this.child,
  });

  final Animation<double> animation;
  final PixelPopoverSide side;
  final double maxHeight;
  final int width;
  final PixelStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: grid.art(width),
        maxHeight: maxHeight,
      ),
      child: PixelPopoverWindow(
        animation: animation,
        side: side,
        style: style,
        child: RawScrollingBody(
          minChildHeight: pixelFieldRoom(context),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: theme.colors.text),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A menu for [child] that opens with a right click, a long press, or Shift+F10
/// or the menu key.
///
/// Not everybody finds it, so put its actions in another place too.
///
/// ```dart
/// PixelContextMenu(
///   entries: [
///     PixelMenuEntry(label: 'Open', onPressed: open),
///     PixelMenuEntry(label: 'Rename', shortcut: 'F2', onPressed: rename),
///     PixelMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///   ],
///   child: bookTile,
/// )
/// ```
///
/// {@category Overlays}
class PixelContextMenu extends StatelessWidget {
  /// A menu with [entries] for [child].
  const PixelContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The rows, lines and submenus, in order.
  final List<RawMenuEntry> entries;

  /// The widget that the menu is for.
  final Widget child;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.menuStyle], as [PixelMenuWindow.style] and
  /// [PixelMenuRow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawContextMenu(
      motion: theme.motion.travel(3),
      menuChildren: entries,
      semanticLabel: semanticLabel,
      itemBuilder: (context, entry, level, states) => pixelMenuEntryRow(
        context,
        entry,
        states,
        // A glyph on one row gives every row its room: the labels line up.
        reserveLeading: entries.any((e) => e.leading != null),
        style: style,
      ),
      surfaceBuilder: (context, info, items) => PixelMenuWindow(
        animation: info.animation,
        style: style,
        child: _MenuColumn(maxHeight: info.maxSize.height, items: items),
      ),
      dividerBuilder: pixelMenuDivider,
      child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
    );
  }
}

/// A menu of actions that opens from a button.
///
/// [builder] builds the button and opens the menu with `anchor.toggle`. The
/// arrow keys move between the rows, and Escape closes it.
///
/// ```dart
/// PixelMenu(
///   semanticLabel: 'Book',
///   entries: [
///     PixelMenuEntry(label: 'Rename', shortcut: 'F2', onPressed: rename),
///     const PixelMenuEntry.divider(),
///     PixelMenuEntry(label: 'Delete', isDestructiveAction: true, onPressed: delete),
///   ],
///   builder: (context, anchor) => PixelIconButton(
///     icon: const PixelIcon(PixelIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class PixelMenu extends StatelessWidget {
  /// A menu with [entries].
  const PixelMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The rows and lines, in order. They can't have submenus; for those take a
  /// [PixelContextMenu] or a [PixelMenuBar].
  final List<RawMenuEntry> entries;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Which side of the button it is aligned with. Use the end for a button at
  /// the end of a page.
  final RawPopoverAlign align;

  /// Its style, over [PixelThemeData.menuStyle], as [PixelMenuWindow.style] and
  /// [PixelMenuRow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A PixelMenu opens no submenus: give them to a PixelContextMenu or a '
      'PixelMenuBar.',
    );
    final theme = PixelTheme.of(context);
    // A glyph on one row gives every row its room: the labels line up.
    final reserveLeading = entries.any((entry) => entry.leading != null);
    return RawPopover(
      motion: theme.motion.travel(3),
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: _overlayPlacement(PixelGrid.of(context), 180, align),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => PixelMenuWindow(
        animation: info.animation,
        style: style,
        child: _MenuColumn(
          maxHeight: info.maxSize.height,
          items: [
            for (final entry in entries)
              if (entry.divider)
                pixelMenuDivider(context)
              else
                RawButton(
                  onPressed: switch (entry.onPressed) {
                    final run? => () {
                      info.closeFor(RawOpenChangeReason.itemPress);
                      run();
                    },
                    null => null,
                  },
                  checked: entry.checked,
                  semanticLabel: entry.label,
                  excludeSemantics: true,
                  builder: (context, states, _) => pixelMenuEntryRow(
                    context,
                    entry,
                    states,
                    reserveLeading: reserveLeading,
                    style: style,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The row of [entry] in a menu.
///
/// With [reserveLeading] a row without an icon leaves space for one, so that
/// all labels start at the same place.
///
/// {@category Overlays}
Widget pixelMenuEntryRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states, {
  bool reserveLeading = false,
  PixelStyle? style,
}) {
  final theme = PixelTheme.of(context);
  final c = theme.colors;
  final shortcut = entry.shortcut;
  final sub = entry.children != null;
  return PixelMenuRow(
    label: entry.labelWidget ?? Text(entry.label),
    states: {
      ...states,
      if (entry.onPressed == null && !sub) WidgetState.disabled,
    },
    chosen: entry.checked ?? false,
    leading:
        entry.leading ??
        (reserveLeading
            ? SizedBox(width: PixelGrid.of(context).art(PixelIcons.add.width))
            : null),
    isDestructiveAction: entry.isDestructiveAction,
    trailing: sub
        ? PixelIcon(PixelIcons.chevronEnd, color: c.textMuted)
        : shortcut == null
        ? null
        // A shortcut keeps 8 art pixels from its label, so in the widest
        // row the two still read apart.
        : Padding(
            padding: EdgeInsetsDirectional.only(
              start: PixelGrid.of(context).art(4),
            ),
            child: pixelLabel(
              Text(shortcut),
              style: theme.textTheme.caption,
              color: c.textMuted,
            ),
          ),
    style: style,
  );
}

/// The line between two groups in a menu.
///
/// {@category Overlays}
Widget pixelMenuDivider(BuildContext context) {
  final c = PixelTheme.of(context).colors;
  return PixelPaint(
    minSize: (0, 7),
    painter: (canvas) {
      for (var x = 4; x < canvas.width - 4; x += 2) {
        canvas.rect(x, 3, 1, 1, c.textFaint);
      }
    },
    child: const SizedBox.shrink(),
  );
}

class _MenuColumn extends StatelessWidget {
  const _MenuColumn({required this.maxHeight, required this.items});

  final double maxHeight;
  final List<Widget> items;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: grid.art(80),
        maxWidth: grid.art(180),
        maxHeight: maxHeight,
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: grid.art(3)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: items,
          ),
        ),
      ),
    );
  }
}

/// The panel of a sheet at the bottom of the window, with a [title], [child]
/// and the buttons in [footer].
///
/// Show it with [showPixelBottomSheet]. The content scrolls when it is too
/// long.
///
/// {@category Overlays}
class PixelSheet extends StatelessWidget {
  /// A sheet with [child].
  const PixelSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title, usually a [Text].
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The controller for scrolling [child]. With that of the route, a drag at
  /// the top of the content moves the sheet.
  final ScrollController? scrollController;

  /// Its style, over [PixelThemeData.sheetStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final direction = Directionality.of(context);
    final look = PixelStyleOf([style, theme.sheetStyle], const {});
    final room =
        look.artPadding(grid, direction) ??
        pixelInsetsFor(direction, 8, 8, 8, 8);
    final heading = title;
    final close = onClose;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return ClipRect(
      child: PixelPaint(
        // The frame's foot runs past the screen's, and round a dialog it is
        // whole.
        painter: (canvas) => canvas.window(
          colors: c,
          effects: look.relief(theme.relief),
          ramp: look.ramp(c.surface),
          edge: look.sideColor,
          corner: PixelCorners.large,
          raised: false,
          h: canvas.height + (dialog ? 0 : 6),
        ),
        child: SafeArea(
          top: false,
          child: RawScrollingBody(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              0,
              room.right * u,
              room.bottom * u,
            ),
            controller: scrollController,
            minChildHeight: pixelFieldRoom(context),
            top: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (dialog)
                  SizedBox(height: room.bottom * u)
                else
                  const _Grip(),
                if (heading != null || close != null)
                  _PanelHeading(title: heading, onClose: close, look: look),
              ],
            ),
            bottom: footer.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const PixelGapY(8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: grid.art(4),
                        runSpacing: grid.art(3),
                        children: footer,
                      ),
                    ],
                  ),
            child: Padding(
              padding: EdgeInsets.only(
                top: grid.art(heading != null || close != null ? 4 : 0),
              ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.text),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// The grip at a sheet's top: two rows of pixels, lit when a pointer is on it
// or the keyboard's focus.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    return RawBottomSheetDragHandle(
      builder: (context, states) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.focused);
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            child: PixelPaint(
              minSize: (24, 12),
              painter: (canvas) {
                final x = (canvas.width - 16) ~/ 2;
                final y = (canvas.height - 2) ~/ 2;
                canvas
                  ..rect(x, y, 16, 1, lit ? c.focus : c.surface.edge)
                  ..rect(x, y + 1, 16, 1, lit ? c.focus : c.surface.shade);
              },
              child: const SizedBox(width: 40, height: 24),
            ),
          ),
        );
      },
    );
  }
}

// A panel's title row: the title, and the close key at its end.
class _PanelHeading extends StatelessWidget {
  const _PanelHeading({
    required this.title,
    required this.onClose,
    required this.look,
  });

  final Widget? title;
  final VoidCallback? onClose;
  final PixelStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final heading = title;
    final close = onClose;
    final titleStyle = look.text(theme.textTheme.title);
    // The close key's middle on the title's first line: whichever is the
    // shorter stands down by half the difference.
    final key = pixelKeyFace(context, theme);
    final line = pixelLineArt(context, titleStyle);
    final grid = PixelGrid.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: EdgeInsets.only(
                    top: grid.art(math.max(0, (key - line) ~/ 2)),
                  ),
                  child: Semantics(
                    header: true,
                    child: pixelLabel(
                      heading,
                      style: titleStyle,
                      color: look.words(c.text),
                      maxLines: null,
                    ),
                  ),
                ),
        ),
        if (close != null) ...[
          const PixelGapX(4),
          Padding(
            padding: EdgeInsets.only(
              top: grid.art(math.max(0, (line - key) ~/ 2)),
            ),
            child: PixelIconButton(
              icon: PixelIcon(PixelIcons.close, color: c.textMuted),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .closeButtonLabel,
              onPressed: close,
              flat: true,
            ),
          ),
        ],
      ],
    );
  }
}

/// Opens a sheet at the bottom of the window, with the content of [builder].
///
/// A drag down, Escape, back and its close button close it, and so does a press
/// outside unless [barrierDismissible] is false.
///
/// It is up to [maxWidth] art pixels wide. From a window width of [dialogFrom]
/// it is a dialog in the middle; null keeps it at the bottom.
///
/// ```dart
/// showPixelBottomSheet<void>(
///   context: context,
///   title: const Text('Share the shelf'),
///   builder: (context) => const Text('Anyone with the link can read it.'),
/// )
/// ```
///
/// {@category Overlays}
Future<T?> showPixelBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  List<double>? snapSizes,
  int maxWidth = 320,
  double? dialogFrom = 600,
}) => _pushSheet<T>(
  context,
  dialogFrom: dialogFrom,
  barrierDismissible: barrierDismissible,
  semanticLabel: semanticLabel,
  snapSizes: snapSizes,
  maxWidth: maxWidth,
  panel: (context, details) => PixelSheet(
    title: title,
    footer: footer,
    onClose: details.close,
    scrollController: details.scrollController,
    child: Builder(builder: builder),
  ),
);

Future<T?> _pushSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext, RawBottomSheetDetails) panel,
  required bool barrierDismissible,
  required String? semanticLabel,
  required int maxWidth,
  required double? dialogFrom,
  List<double>? snapSizes,
}) {
  final theme = PixelTheme.of(context);
  final widest = PixelGrid.of(context).art(maxWidth);
  final dressed = pixelRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      constraints: BoxConstraints(maxWidth: widest),
      dialogFrom: dialogFrom,
      // In a wide window it opens as a dialog does.
      transitionBuilder: (context, animation, _, child) =>
          dressed(PixelUnroll(animation: animation, child: child)),
      motion: theme.motion.travel(4),
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) =>
              PixelScrim(animation: animation, theme: PixelTheme.of(context)),
        ),
      ),
      semanticLabel: semanticLabel,
      // Shorter than one of [snapSizes], the panel stays as high as its
      // content, and a press over it is a press on the scrim.
      builder: (context, details) => dressed(
        GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: barrierDismissible ? details.close : null,
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 1,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: barrierDismissible ? () {} : null,
              child: panel(context, details),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The panel of a sheet at the side of the window, with a [title], [child] and
/// the buttons in [footer].
///
/// Show it with [showPixelSideSheet].
///
/// {@category Overlays}
class PixelSideSheet extends StatelessWidget {
  /// A sheet with [child].
  const PixelSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// The content.
  final Widget child;

  /// The title, usually a [Text].
  final Widget? title;

  /// The buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called when the close button is pressed; null shows no button.
  final VoidCallback? onClose;

  /// The side of the window, in the reading direction.
  final RawSheetEdge edge;

  /// Its style, as [PixelSheet.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final direction = Directionality.of(context);
    final look = PixelStyleOf([style, theme.sheetStyle], const {});
    final room =
        look.artPadding(grid, direction) ??
        pixelInsetsFor(direction, 8, 8, 8, 8);
    // At the screen's left, the frame's left side runs past it; at its right,
    // the right side.
    final atLeft =
        (edge == RawSheetEdge.start) == (direction == TextDirection.ltr);
    return ClipRect(
      child: PixelPaint(
        painter: (canvas) => canvas.window(
          colors: c,
          effects: look.relief(theme.relief),
          ramp: look.ramp(c.surface),
          edge: look.sideColor,
          corner: PixelCorners.large,
          raised: false,
          x: atLeft ? -6 : 0,
          w: canvas.width + 6,
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              room.top * u,
              room.right * u,
              room.bottom * u,
            ),
            child: RawScrollingBody(
              minChildHeight: pixelFieldRoom(context),
              expand: true,
              top: title != null || onClose != null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PanelHeading(
                          title: title,
                          onClose: onClose,
                          look: look,
                        ),
                        const PixelGapY(6),
                      ],
                    )
                  : null,
              bottom: footer.isEmpty
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const PixelGapY(8),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: grid.art(4),
                          runSpacing: grid.art(3),
                          children: footer,
                        ),
                      ],
                    ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.text),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a sheet at the side of the window, with the content of [builder].
///
/// It is [width] art pixels wide, or less in a narrow window. A drag to its
/// side, Escape, back and its close button close it, and so does a press
/// outside unless [barrierDismissible] is false.
///
/// {@category Overlays}
Future<T?> showPixelSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  int width = 180,
  bool barrierDismissible = true,
}) {
  final theme = PixelTheme.of(context);
  final dressed = pixelRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: theme.motion.travel(4),
      edge: edge,
      width: PixelGrid.of(context).art(width),
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) =>
              PixelScrim(animation: animation, theme: PixelTheme.of(context)),
        ),
      ),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        PixelSideSheet(
          title: title,
          footer: footer,
          edge: edge,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// An action of a [PixelActionSheet].
///
/// {@category Overlays}
@immutable
class PixelSheetAction {
  /// An action with [label].
  const PixelSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.semanticLabel,
  });

  /// The label, usually a [Text].
  final Widget label;

  /// Called when it is chosen, after [showPixelActionSheet] has closed the
  /// sheet.
  final VoidCallback onPressed;

  /// Whether the action destroys something. Its text then has the danger
  /// colour.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? icon;

  /// The name for a screen reader, when [label] isn't a text.
  final String? semanticLabel;
}

/// A sheet with actions, one below the other, and a Cancel button.
///
/// Show it with [showPixelActionSheet].
///
/// {@category Overlays}
class PixelActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const PixelActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions, in order.
  final List<PixelSheetAction> actions;

  /// Called when Cancel is pressed.
  final VoidCallback onCancel;

  /// The title.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// The label of the Cancel button; "Cancel" in the app's language when null.
  final Widget? cancelLabel;

  /// Its style, over [PixelThemeData.actionSheetStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`
  /// and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.actionSheetStyle], const {});
    final heading = title;
    final says = message;
    final drop = look.relief(theme.relief).drop;
    return SafeArea(
      top: false,
      // Its own margin, or the home bar's room where that is more; round a dialog
      // the route leaves the room.
      minimum: EdgeInsets.all(
        RawBottomSheetRoute.isDialogOf(context) ? 0 : grid.art(6),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: grid.art(200)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // More commands than fit scroll under the title.
            Flexible(
              child: PixelPaint(
                painter: (canvas) => canvas.window(
                  colors: c,
                  effects: look.relief(theme.relief),
                  ramp: look.ramp(c.surface),
                  edge: look.sideColor,
                  corner: PixelCorners.medium,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: grid.art(3),
                    bottom: grid.art(3 + drop),
                  ),
                  child: RawScrollingBody(
                    minChildHeight: pixelFieldRoom(context),
                    top: heading == null && says == null
                        ? null
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Padding(
                                padding: EdgeInsets.fromLTRB(
                                  grid.art(6),
                                  grid.art(2),
                                  grid.art(6),
                                  0,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (heading != null)
                                      Semantics(
                                        header: true,
                                        child: pixelLabel(
                                          heading,
                                          style: look.text(
                                            theme.textTheme.label,
                                          ),
                                          color: look.words(c.text),
                                          maxLines: null,
                                        ),
                                      ),
                                    if (says != null) ...[
                                      if (heading != null) const PixelGapY(2),
                                      pixelLabel(
                                        says,
                                        style: theme.textTheme.caption,
                                        color: c.textMuted,
                                        maxLines: null,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              pixelMenuDivider(context),
                            ],
                          ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final action in actions)
                          _ActionRow(action: action, style: style),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const PixelGapY(4),
            PixelButton(
              onPressed: onCancel,
              child:
                  cancelLabel ??
                  Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.action, required this.style});

  final PixelSheetAction action;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: action.onPressed,
    semanticLabel: action.semanticLabel,
    builder: (context, states, _) => PixelMenuRow(
      label: action.label,
      states: states,
      leading: action.icon,
      isDestructiveAction: action.isDestructiveAction,
      maxLines: null,
      style: style,
    ),
  );
}

/// Opens a [PixelActionSheet] at the bottom of the window, or in the middle
/// from a window width of [dialogFrom].
///
/// It closes before the chosen action is called. Cancel, Escape, back and a
/// press outside close it without an action.
///
/// ```dart
/// showPixelActionSheet(
///   context: context,
///   title: const Text('The Hobbit'),
///   actions: [
///     PixelSheetAction(const Text('Lend it'), onPressed: lend),
///     PixelSheetAction(const Text('Remove it'), isDestructiveAction: true, onPressed: remove),
///   ],
/// )
/// ```
///
/// {@category Overlays}
Future<void> showPixelActionSheet({
  required BuildContext context,
  required List<PixelSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
}) => _pushSheet<void>(
  context,
  dialogFrom: dialogFrom,
  barrierDismissible: true,
  semanticLabel: semanticLabel,
  maxWidth: 200,
  panel: (sheetContext, details) => _handsDrags(
    details,
    PixelActionSheet(
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      onCancel: () => Navigator.of(sheetContext).pop(),
      actions: [
        for (final a in actions)
          PixelSheetAction(
            a.label,
            isDestructiveAction: a.isDestructiveAction,
            icon: a.icon,
            semanticLabel: a.semanticLabel,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              a.onPressed();
            },
          ),
      ],
    ),
  ),
);

// What scrolls in [child] hands a drag at its top to the sheet.
Widget _handsDrags(RawBottomSheetDetails details, Widget child) =>
    PrimaryScrollController(
      controller: details.scrollController,
      automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
      child: child,
    );

/// A step of a [PixelTour].
///
/// Without a [target], such as for a welcome, its card is in the middle of the
/// window.
///
/// {@category Overlays}
@immutable
class PixelTourStep {
  /// A step about [target].
  const PixelTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget that the step is about; when null, the card is in
  /// the middle.
  final GlobalKey? target;

  /// The title of the card.
  final Widget title;

  /// The text of the card.
  final Widget? body;

  /// The name for a screen reader; the text of [title] when null.
  final String? semanticLabel;

  /// The side of the target on which the card is, where it has space.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// Shows the user around a page: one widget after another is highlighted, with
/// a card that explains it.
///
/// Set [step] to 0 to start and change it in [onStepChanged].
///
/// ```dart
/// PixelTour(
///   steps: [PixelTourStep(target: searchKey, title: const Text('Find a book'))],
///   step: step,
///   onStepChanged: (next) => setState(() => step = next),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class PixelTour extends StatelessWidget {
  /// A tour with [steps] over [child].
  const PixelTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
    this.style,
  });

  /// The steps, in order.
  final List<PixelTourStep> steps;

  /// The index of the current step; null when the tour isn't running.
  final int? step;

  /// Called with the index of the next step, and with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// The page.
  final Widget child;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest or presses Escape.
  final VoidCallback? onSkip;

  /// The style of the card, over [PixelThemeData.tourStyle], as
  /// [PixelPopoverWindow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              // Its start at the target's, as a popover's is.
              align: RawPopoverAlign.start,
              gap: grid.art(6),
              margin: grid.art(4),
              matchAnchorWidth: false,
              maxWidth: grid.art(150),
            ),
            padding: EdgeInsets.all(grid.art(3)),
            radius: 0,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      // In three frames, as a popover: no blend between them.
      motion: RawMotion.timed(
        duration: theme.motion.frames(3),
        curve: const PixelSteps(3),
        exact: true,
      ),
      barrierBuilder: (context, hole, radius) =>
          _TourScrim(hole: hole, theme: theme),
      cardBuilder: (context, details) => PixelTheme(
        data: theme,
        child: _TourCard(
          step: steps[details.step],
          details: details,
          style: style ?? theme.tourStyle,
        ),
      ),
      child: child,
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.details,
    required this.style,
  });

  final PixelTourStep step;
  final RawTourDetails details;
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final look = PixelStyleOf([style], const {});
    final body = step.body;
    final back = details.back;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: grid.art(150)),
      child: PixelPopoverWindow(
        animation: details.animation,
        side: details.side ?? RawPopoverSide.below,
        style: style,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // In a short window the words scroll, the keys stay in view.
            Flexible(
              child: SingleChildScrollView(
                // Each step starts at its top.
                key: ValueKey(details.step),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    pixelLabel(
                      Text(details.stepLabel),
                      style: theme.textTheme.caption,
                      color: c.textMuted,
                    ),
                    const PixelGapY(2),
                    Semantics(
                      header: true,
                      child: pixelLabel(
                        step.title,
                        style: look.text(theme.textTheme.title),
                        color: look.words(c.text),
                        maxLines: null,
                      ),
                    ),
                    if (body != null) ...[
                      const PixelGapY(3),
                      pixelLabel(
                        body,
                        style: theme.textTheme.body,
                        color: c.textMuted,
                        maxLines: null,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const PixelGapY(6),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: grid.art(3),
              runSpacing: grid.art(3),
              children: [
                if (!details.isLast)
                  PixelButton.text(
                    onPressed: details.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                if (back != null)
                  PixelButton(
                    key: const ValueKey('back'),
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                PixelButton.primary(
                  // Keyed, so that it keeps the focus as Back comes before it.
                  key: const ValueKey('next'),
                  autofocus: true,
                  onPressed: details.next,
                  child: Text(
                    details.isLast
                        ? words.doneButtonLabel
                        : words.tourNextButtonLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// The screen behind a tour: the dialog's dither everywhere but the
// spotlight, and the focus colour's corner brackets round the spotlight.
class _TourScrim extends StatelessWidget {
  const _TourScrim({required this.hole, required this.theme});

  final Rect? hole;
  final PixelThemeData theme;

  @override
  Widget build(BuildContext context) {
    final u = PixelGrid.of(context).unit;
    final c = theme.colors;
    return PixelPaint(
      painter: (canvas) {
        final w = canvas.width, h = canvas.height;
        final spot = hole;
        if (spot == null) {
          canvas.dither(0, 0, w, h, c.shadow, 8);
          return;
        }
        final l = (spot.left / u).floor().clamp(0, w);
        final t = (spot.top / u).floor().clamp(0, h);
        final r = (spot.right / u).ceil().clamp(l, w);
        final b = (spot.bottom / u).ceil().clamp(t, h);
        canvas
          ..dither(0, 0, w, t, c.shadow, 8)
          ..dither(0, b, w, h - b, c.shadow, 8)
          ..dither(0, t, l, b - t, c.shadow, 8)
          ..dither(r, t, w - r, b - t, c.shadow, 8);
        // A line in the ink round the hole: a frame, not focus's brackets,
        // which the card's own key may show at the same time.
        canvas
          ..rect(l - 1, t - 1, r - l + 2, 1, c.edge)
          ..rect(l - 1, b, r - l + 2, 1, c.edge)
          ..rect(l - 1, t, 1, b - t, c.edge)
          ..rect(r, t, 1, b - t, c.edge);
      },
      child: const SizedBox.expand(),
    );
  }
}
