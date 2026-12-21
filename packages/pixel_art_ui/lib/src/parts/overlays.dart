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
import 'focus.dart';
import 'select.dart';

/// A menu's row, divider or submenu: its label, its press, its shortcut,
/// its check.
///
/// {@category Overlays}
typedef PixelMenuEntry = RawMenuEntry;

/// The side of its control a popover, a tip or a tour's card takes.
///
/// {@category Overlays}
typedef PixelPopoverSide = RawPopoverSide;

/// The screen's edge a side sheet stands at, in reading order.
///
/// {@category Overlays}
typedef PixelSheetEdge = RawSheetEdge;

/// A popover's or a menu's control's handle on it: open, close, toggle,
/// isOpen.
///
/// {@category Overlays}
typedef PixelOverlayAnchor = RawOverlayAnchor;

/// A popover's window: the surface, framed, its light from the top,
/// unrolling in three steps with [animation] (at once without one) from
/// the edge facing its anchor ([side]), [child] 6 art pixels in. It takes
/// its whole size from the first step, so its anchor's overlay picks the
/// side with room for all of it. A date picker's calendar stands on one,
/// and a popover of an app's own.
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
  /// A window round [child].
  const PixelPopoverWindow({
    super.key,
    required this.child,
    this.animation,
    this.side = RawPopoverSide.below,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its travel, 0 to 1; null, open.
  final Animation<double>? animation;

  /// The side of its anchor it stands on ([RawPopoverInfo.side]): over its
  /// anchor, it unrolls up from its foot.
  final PixelPopoverSide side;

  /// Overrides, over [PixelThemeData.popoverStyle]: the window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its frame
  /// (`sideColor`) and the room inside it (`padding`, whole art pixels).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `padding` and `slots`.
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
    final drop = theme.effects.light ? 2 : 0;
    final inside = Padding(
      padding: EdgeInsets.fromLTRB(
        room.left * u,
        room.top * u,
        room.right * u,
        (room.bottom + drop) * u,
      ),
      child: child,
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
          effects: theme.effects,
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
        final shown = const PixelSteps(3)
            .transform(travel.value.clamp(0.0, 1.0));
        return window(
          shown,
          _Unrolled(fraction: shown, fromFoot: fromFoot, child: inside),
        );
      },
    );
  }
}

/// [child] at its whole size, painted and reached only in the [fraction] of
/// it shown, cut on a whole art pixel as its window is: its top part, at
/// its top or, [fromFoot], at its foot.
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

/// A tip over [child]: a small plate in the text colour, its words in the
/// page colour, shown after a pointer rests on [child] half a second, on a
/// long press, and at once on the keyboard's focus. The plate is flat: a tip
/// never stands up from the page.
///
/// ```dart
/// PixelTooltip(message: 'Add to the shelf', child: PixelIconButton(...))
/// ```
///
/// {@category Overlays}
class PixelTooltip extends StatelessWidget {
  /// A tip reading [message], or showing [richMessage].
  const PixelTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// What it says; a screen reader hears it with [child].
  final String? message;

  /// What it shows in place of [message]: a [Text.rich], say. A screen reader
  /// hears [message] when it is given.
  final Widget? richMessage;

  /// The control it explains.
  final Widget child;

  /// Overrides, over [PixelThemeData.tooltipStyle]: the plate
  /// (`backgroundColor`), its words (`foregroundColor`, `textStyle`) and the
  /// room inside it (`padding`, whole art pixels, 3 of its own).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `textStyle`, `padding`
  /// and `slots`.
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
    return MergeSemantics(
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
          semanticsTooltip: message ?? '',
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => AnimatedBuilder(
            animation: animation,
            builder: (context, child) => PixelReveal(
              fraction: const PixelSteps(2)
                  .transform(animation.value.clamp(0.0, 1.0)),
              child: child,
            ),
            child: PixelPaint(
              painter: (canvas) => canvas.shape(
                PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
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
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }
}

/// A popover: [builder] draws the control that opens it (call the anchor's
/// [RawOverlayAnchor.toggle]), [content] what it holds, in a
/// [PixelPopoverWindow] [width] art pixels wide, under the control or over
/// it where there is no room. Escape, a press outside or [content]'s close
/// shuts it, and the focus goes back to the control.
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
  /// A popover opened from [builder]'s control.
  const PixelPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 150,
    this.style,
  });

  /// The control that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What it holds; close shuts it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its width, in art pixels; a narrow screen takes it in.
  final int width;

  /// Overrides, as [PixelPopoverWindow.style].
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    return RawPopover(
      motion: theme.motion.travel(3),
      semanticLabel: semanticLabel,
      placement: _overlayPlacement(PixelGrid.of(context), width),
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

/// A card that shows while a pointer rests on [child] (or the keyboard's
/// focus is on it, or a finger holds it): a person's card over their name,
/// a book's blurb over its title. It takes no focus; what it says is a
/// glance, so what needs a press belongs on a page or a popover.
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
  /// A card over [child].
  const PixelHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 140,
    this.style,
  });

  /// What the card shows.
  final WidgetBuilder card;

  /// What it is about.
  final Widget child;

  /// Its width, in art pixels.
  final int width;

  /// Overrides, as [PixelPopoverWindow.style].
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

RawPopoverPlacement _overlayPlacement(PixelGrid grid, int width) =>
    RawPopoverPlacement(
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
        child: SingleChildScrollView(
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: theme.colors.text),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A menu of [entries] that opens over [child] where a person asks for it:
/// a right click or a long press at the pointer, Shift+F10 or the Menu key
/// at the focus. Its rows are the select's (a lit band, the cursor's two
/// bars at its ends), a shortcut at a row's end, a submenu's arrow, a
/// destructive row in the danger colour.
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
  /// A menu over [child].
  const PixelContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// Its rows, dividers and submenus.
  final List<RawMenuEntry> entries;

  /// The region that opens it.
  final Widget child;

  /// What a screen reader calls the region.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.menuStyle], as [PixelMenuWindow.style]
  /// and [PixelMenuRow.style].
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

/// A menu that opens from a key: [builder] draws the key (call the anchor's
/// [RawOverlayAnchor.toggle]), and [entries] stand in a [PixelMenuWindow]
/// under it, or over it where there is no room. Its rows are the context
/// menu's: a lit band between the cursor's two bars, a shortcut at a row's
/// end, a destructive row in the danger colour. The arrows move the lit
/// row; Enter or a press closes the menu, then runs the row. Escape closes
/// it, and the focus goes back to the key.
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
  /// A menu of [entries] opened from [builder]'s key.
  const PixelMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.style,
  });

  /// Its rows and dividers. A submenu opens from a [PixelContextMenu] or a
  /// [PixelMenuBar], not from here.
  final List<RawMenuEntry> entries;

  /// The key that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What a screen reader calls the menu.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.menuStyle], as [PixelMenuWindow.style]
  /// and [PixelMenuRow.style].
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
      placement: _overlayPlacement(PixelGrid.of(context), 180),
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

/// A row for [entry] in a menu, a context menu or a menu bar's menu: its
/// label, its leading glyph, a check when it is checked, its shortcut or a
/// submenu's arrow at its end. With [reserveLeading], a row with no glyph
/// keeps a glyph's room, so the labels of a menu where some rows have one
/// line up.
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

/// A menu's divider: a dotted line across it, with 3 art pixels of room
/// above and under it.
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

/// A bottom sheet's panel: the surface rising from the screen's foot, its
/// top corners stepped, a grip to drag it by, [title] with a close key,
/// [child] scrolling under it and [footer]'s buttons at its end, the same
/// room on every side. [showPixelBottomSheet] puts one on the screen.
///
/// {@category Overlays}
class PixelSheet extends StatelessWidget {
  /// A panel holding [child].
  const PixelSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its title: usually a [Text].
  final Widget? title;

  /// Its buttons, the main one last.
  final List<Widget> footer;

  /// The close key's press; null, no close key.
  final VoidCallback? onClose;

  /// The scroll controller of [child]'s scroll view, which a sheet's drag
  /// hands over to.
  final ScrollController? scrollController;

  /// Overrides, over [PixelThemeData.sheetStyle]: the panel
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`; `sideColor` its
  /// frame), the title (`foregroundColor`, `textStyle`) and the room inside
  /// it (`padding`, 8 art pixels of its own).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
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
    return ClipRect(
      child: PixelPaint(
        // The frame's foot runs past the screen's.
        painter: (canvas) => canvas.window(
          colors: c,
          effects: theme.effects,
          ramp: look.ramp(c.surface),
          edge: look.sideColor,
          corner: PixelCorners.large,
          raised: false,
          h: canvas.height + 6,
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              room.left * u,
              0,
              room.right * u,
              room.bottom * u,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Grip(),
                if (heading != null || close != null)
                  _PanelHeading(title: heading, onClose: close, look: look),
                Flexible(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.only(
                      top: grid.art(heading != null || close != null ? 4 : 0),
                    ),
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(color: c.text),
                      child: child,
                    ),
                  ),
                ),
                if (footer.isNotEmpty) ...[
                  const PixelGapY(8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: grid.art(4),
                    runSpacing: grid.art(3),
                    children: footer,
                  ),
                ],
              ],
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
    final key = math.max(18, pixelLineArt(context, theme.textTheme.label) + 6);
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

/// Shows a [PixelSheet] holding [builder]'s content over a dithered scrim,
/// rising in four frames (at once under Reduce Motion). A drag on its grip
/// or its content moves it, and down far enough closes it; so do Escape,
/// back, its close key and a press on the scrim unless
/// [barrierDismissible] is false. On a wide screen it stands in the middle,
/// [maxWidth] art pixels at most.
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
}) => _pushSheet<T>(
  context,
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
  List<double>? snapSizes,
}) {
  final theme = PixelTheme.of(context);
  final widest = PixelGrid.of(context).art(maxWidth);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: theme.motion.travel(4),
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          PixelScrim(animation: animation, theme: theme),
      semanticLabel: semanticLabel,
      // The sheet's page is the screen's width at the panel's height: a press
      // in it beside the panel is a press on the scrim.
      builder: (context, details) => PixelTheme(
        data: theme,
        child: GestureDetector(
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
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: widest),
                child: panel(context, details),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A side sheet's panel: the surface standing the screen's full height at
/// [edge], its corners stepped on the side facing the page, [title] with a
/// close key, [child] scrolling under it, [footer]'s buttons at its foot.
/// [showPixelSideSheet] puts one on the screen.
///
/// {@category Overlays}
class PixelSideSheet extends StatelessWidget {
  /// A panel holding [child].
  const PixelSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// What it holds.
  final Widget child;

  /// Its title: usually a [Text].
  final Widget? title;

  /// Its buttons, the main one last.
  final List<Widget> footer;

  /// The close key's press; null, no close key.
  final VoidCallback? onClose;

  /// The screen's edge it stands at, in reading order.
  final RawSheetEdge edge;

  /// Overrides, as [PixelSheet.style].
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
          effects: theme.effects,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null || onClose != null) ...[
                  _PanelHeading(title: title, onClose: onClose, look: look),
                  const PixelGapY(6),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(color: c.text),
                      child: child,
                    ),
                  ),
                ),
                if (footer.isNotEmpty) ...[
                  const PixelGapY(8),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: grid.art(4),
                    runSpacing: grid.art(3),
                    children: footer,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [PixelSideSheet] holding [builder]'s content at [edge] over a
/// dithered scrim, sliding in four frames (at once under Reduce Motion),
/// [width] art pixels wide (less on a narrow screen). A drag toward its
/// edge, Escape, back, its close key and a press on the scrim close it.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: theme.motion.travel(4),
      edge: edge,
      width: PixelGrid.of(context).art(width),
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          PixelScrim(animation: animation, theme: theme),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => PixelTheme(
        data: theme,
        child: PixelSideSheet(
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

/// One of a [PixelActionSheet]'s commands.
///
/// {@category Overlays}
@immutable
class PixelSheetAction {
  /// A command reading [label].
  const PixelSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.semanticLabel,
  });

  /// What it says: usually a [Text].
  final Widget label;

  /// What it does; the sheet closes first.
  final VoidCallback onPressed;

  /// Whether it destroys something: its words take the danger colour.
  final bool isDestructiveAction;

  /// A glyph before its label.
  final Widget? icon;

  /// What a screen reader calls it, when [label] is not text.
  final String? semanticLabel;
}

/// A command menu at the screen's foot: [title] and [message] over a
/// window of [actions], one row each (the select's rows: a lit band, the
/// cursor's two bars), and a Cancel key of its own under the window.
/// [showPixelActionSheet] puts one on the screen.
///
/// {@category Overlays}
class PixelActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const PixelActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// Its commands.
  final List<PixelSheetAction> actions;

  /// The Cancel key's press.
  final VoidCallback onCancel;

  /// What it is about.
  final Widget? title;

  /// More about it.
  final Widget? message;

  /// The Cancel key's words; null, the localized Cancel.
  final Widget? cancelLabel;

  /// Overrides, over [PixelThemeData.actionSheetStyle]: the window
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`; `sideColor` its
  /// frame) and the title (`foregroundColor`, `textStyle`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.actionSheetStyle], const {});
    final heading = title;
    final says = message;
    final drop = theme.effects.light ? 2 : 0;
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.all(grid.art(6)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: grid.art(200)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PixelPaint(
                painter: (canvas) => canvas.window(
                  colors: c,
                  effects: theme.effects,
                  ramp: look.ramp(c.surface),
                  edge: look.sideColor,
                  corner: PixelCorners.medium,
                ),
                child: Padding(
                  padding: EdgeInsets.only(
                    top: grid.art(3),
                    bottom: grid.art(3 + drop),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (heading != null || says != null) ...[
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            grid.art(6),
                            grid.art(2),
                            grid.art(6),
                            0,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (heading != null)
                                Semantics(
                                  header: true,
                                  child: pixelLabel(
                                    heading,
                                    style: look.text(theme.textTheme.label),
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
                      for (final action in actions)
                        _ActionRow(action: action, style: style),
                    ],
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

/// Shows a [PixelActionSheet] of [actions] at the screen's foot over a
/// dithered scrim. A command closes it before it runs; Cancel, Escape,
/// back and a press on the scrim close it running nothing.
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
}) => _pushSheet<void>(
  context,
  barrierDismissible: true,
  semanticLabel: semanticLabel,
  maxWidth: 200,
  panel: (sheetContext, details) => PixelActionSheet(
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
);

/// One stop of a [PixelTour]: the part it points at ([target]'s widget),
/// what its card says, and the side the card takes. A stop with no target
/// (a welcome, a last word) puts its card in the middle of the screen.
///
/// {@category Overlays}
@immutable
class PixelTourStep {
  /// A stop at [target]'s widget; with no [target], a card in the middle of
  /// the screen.
  const PixelTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it points at; null, none: the card stands in the
  /// middle of the dithered screen.
  final GlobalKey? target;

  /// The card's title.
  final Widget title;

  /// The card's words.
  final Widget? body;

  /// What a screen reader calls the step; null, its title's text.
  final String? semanticLabel;

  /// The side of the target the card takes, the other where there is no
  /// room.
  final RawPopoverSide side;

  /// Whether a press reaches the target through the spotlight.
  final bool targetInteractive;
}

/// A guided walk over a screen: each step dithers the screen but for a
/// spotlight round its target, framed by a line in the ink, and puts a card
/// beside it with the step's count, title and words, and Skip, Back and
/// Next keys. A step with no target dithers the whole screen and puts its
/// card in the middle. Drive [step]: null while no tour runs, 0 to start;
/// [onStepChanged] hears every move (null as it ends).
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
  /// A tour of [steps] over [child].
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

  /// Its stops, in order.
  final List<PixelTourStep> steps;

  /// The step showing; null, none.
  final int? step;

  /// Hears each move the card or a key asks; null as it ends.
  final ValueChanged<int?> onStepChanged;

  /// The screen it walks over.
  final Widget child;

  /// Heard when the last step's Done is pressed.
  final VoidCallback? onFinish;

  /// Heard when Skip or Escape ends it.
  final VoidCallback? onSkip;

  /// Overrides for the card, over [PixelThemeData.tourStyle], as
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
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                PixelButton.primary(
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
