import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'dialog.dart';
import 'field_room.dart';
import 'menu.dart';
import 'route_theme.dart';

/// A short text over [child], shown when the pointer stays on it for half a
/// second, when it has the keyboard focus and after a long press. A screen
/// reader reads [message] with [child].
///
/// ```dart
/// HologramTooltip(
///   message: 'Start a timer',
///   child: HologramIconButton(
///     icon: const Icon(LucideIcons.play),
///     semanticLabel: 'Start a timer',
///     onPressed: start,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class HologramTooltip extends StatelessWidget {
  /// A tooltip with a [message], or with a [richMessage].
  const HologramTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The text, which a screen reader reads with [child].
  final String? message;

  /// A widget to show instead of [message], such as a [Text.rich]. With a
  /// [message] too, a screen reader reads that.
  final Widget? richMessage;

  /// The widget it is about.
  final Widget child;

  /// Its style, over [HologramThemeData.tooltipStyle].
  ///
  /// Uses `sideColor` for the light, and `foregroundColor` and `textStyle` for
  /// the text.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.tooltipStyle], const {});
    final shown = richMessage ?? Text(message!);
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: const RawPopoverPlacement(
          side: RawPopoverSide.above,
          align: RawPopoverAlign.center,
          gap: 6,
          matchAnchorWidth: false,
          maxWidth: 260,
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
              child: HologramSurface(
                kind: HologramSurfaceKind.float,
                color: look.sideColor,
                effects: look.effects,
                radius: hologramCorner(theme, 8),
                build: animation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: DefaultTextStyle(
                    style: theme.textTheme.caption
                        .copyWith(color: look.foregroundColor ?? c.ink)
                        .merge(look.textStyle),
                    child: shown,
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

RawPopoverPlacement _cardPlacement(
  double width, [
  RawPopoverAlign align = RawPopoverAlign.start,
]) => RawPopoverPlacement(
  align: align,
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: width,
  preferredExtent: 240,
);

// A popover's or a hover card's panel: words in the body ink, scrolling
// past the room the window has.
class _OverlayCard extends StatelessWidget {
  const _OverlayCard({
    required this.info,
    required this.width,
    required this.style,
    required this.child,
  });

  final RawPopoverInfo info;
  final double width;
  final RawStyle? style;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.popoverStyle], const {});
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        color: look.sideColor,
        effects: look.effects,
        radius: hologramRadiusOf(look, theme.panelRadius),
        build: info.animation,
        buildDown: info.side == RawPopoverSide.below,
        child: SingleChildScrollView(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.all(16),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: theme.colors.ink),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A panel that opens beside a button, for a note or a short form. It is below
/// the button, or above it when there is no room.
///
/// The button of [builder] opens it with the `toggle` of its anchor. Escape, a
/// press outside or the `close` of [content] closes it, and the focus returns
/// to the button.
///
/// ```dart
/// HologramPopover(
///   semanticLabel: 'Filter',
///   builder: (context, anchor) => HologramButton(onPressed: anchor.toggle, child: const Text('Filter')),
///   content: (context, close) => const Text('Billable work only.'),
/// )
/// ```
///
/// {@category Overlays}
class HologramPopover extends StatelessWidget {
  /// A popover that opens from the button of [builder].
  const HologramPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.width = 300,
    this.style,
  });

  /// Builds the button that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what is in it. Call `close` to close it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its label for a screen reader.
  final String? semanticLabel;

  /// How it is aligned with the button: with its start, its centre or its end.
  /// [RawPopoverAlign.end] suits a button at the end of a page.
  final RawPopoverAlign align;

  /// Its greatest width. In a narrow window it is narrower.
  final double width;

  /// Its style, over [HologramThemeData.popoverStyle].
  ///
  /// Uses `sideColor`, `padding` and `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawPopover(
      motion: theme.motion.materialize,
      semanticLabel: semanticLabel,
      placement: _cardPlacement(width, align),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => _OverlayCard(
        info: info,
        width: width,
        style: style,
        child: content(context, info.close),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A panel with more about [child], such as a person's details beside their
/// name. It opens when the pointer stays on [child], when [child] has the
/// keyboard focus and after a long press.
///
/// It doesn't take the focus, so buttons belong in a [HologramPopover].
///
/// {@category Overlays}
class HologramHoverCard extends StatelessWidget {
  /// A panel that opens for [child].
  const HologramHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 280,
    this.style,
  });

  /// Builds what is in the panel.
  final WidgetBuilder card;

  /// The widget it is about.
  final Widget child;

  /// Its greatest width.
  final double width;

  /// Its style, as in [HologramPopover.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawPopover(
      motion: theme.motion.materialize,
      trigger: RawPopoverTrigger.hover,
      focusOnOpen: false,
      placement: _cardPlacement(width),
      anchorBuilder: (context, anchor) => child,
      overlayBuilder: (context, info) => _OverlayCard(
        info: info,
        width: width,
        style: style,
        child: Builder(builder: card),
      ),
    );
  }
}

// A row of a context menu: the menu's row, with a submenu's chevron or the
// shortcut at its end.
Widget _entryRow(
  BuildContext context,
  RawMenuEntry entry,
  Set<WidgetState> states, {
  required bool reserveLeading,
  RawStyle? style,
}) => HologramMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? false,
  leading: entry.leading ?? (reserveLeading ? const SizedBox() : null),
  trailing: entry.children != null
      ? HologramTheme.glyph(context, RawGlyph.chevronEnd)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// A menu for [child] that opens with a right click, a long press, the menu key
/// or Shift+F10.
///
/// An entry can have an icon, a shortcut and a submenu, and one that destroys
/// something is in the danger colour.
///
/// {@category Overlays}
class HologramContextMenu extends StatelessWidget {
  /// A menu for [child].
  const HologramContextMenu({
    super.key,
    required this.entries,
    required this.child,
    this.semanticLabel,
    this.style,
  });

  /// The entries, dividers and submenus.
  final List<RawMenuEntry> entries;

  /// The widget that opens it.
  final Widget child;

  /// Its label for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HologramThemeData.menuStyle], as in [HologramMenu.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawContextMenu(
      motion: theme.motion.materialize,
      menuChildren: entries,
      semanticLabel: semanticLabel,
      itemBuilder: (context, entry, level, states) => _entryRow(
        context,
        entry,
        states,
        // A glyph on one row gives every row its room: the labels line up.
        reserveLeading: entries.any((e) => e.leading != null),
        style: style,
      ),
      surfaceBuilder: (context, info, items) => HologramPanel(
        animation: info.animation,
        buildDown: info.side == RawPopoverSide.below,
        style: style,
        child: MenuColumn(maxHeight: info.maxSize.height, items: items),
      ),
      dividerBuilder: (context) => const MenuRule(),
      child: MouseRegion(cursor: SystemMouseCursors.contextMenu, child: child),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

// Keeps a sheet's light to the screen's side of its open edge: the bloom
// round its other sides shows, the side it is pinned to runs past the
// window.
class _OpenEdgeClip extends CustomClipper<Rect> {
  const _OpenEdgeClip(this.edge);

  /// The side that is at the edge of the window; null for none.
  final AxisDirection? edge;

  @override
  Rect getClip(Size size) {
    const far = 1e4;
    return switch (edge) {
      null => Rect.fromLTRB(-far, -far, size.width + far, size.height + far),
      AxisDirection.down => Rect.fromLTRB(
        -far,
        -far,
        size.width + far,
        size.height,
      ),
      AxisDirection.left => Rect.fromLTRB(
        0,
        -far,
        size.width + far,
        size.height + far,
      ),
      AxisDirection.right => Rect.fromLTRB(
        -far,
        -far,
        size.width,
        size.height + far,
      ),
      AxisDirection.up => Rect.fromLTRB(
        -far,
        0,
        size.width + far,
        size.height + far,
      ),
    };
  }

  @override
  bool shouldReclip(_OpenEdgeClip old) => old.edge != edge;
}

// A sheet's panel of light, its [edge] side running past the window; whole
// without one.
class _SheetLight extends StatelessWidget {
  const _SheetLight({
    required this.edge,
    required this.look,
    required this.child,
    this.animation,
  });

  final AxisDirection? edge;
  final RawStyleOf look;
  final Animation<double>? animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final radius = hologramRadiusOf(
      look,
      hologramRounder(theme.panelRadius, 6),
    );
    // As far as its corners go there, with whole brackets too.
    final past = (look.effects ?? theme.effects).outline < 1
        ? hologramBracket(Size.infinite, radius)
        : radius + 2;
    return ClipRect(
      clipper: _OpenEdgeClip(edge),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: edge == AxisDirection.left ? -past : 0,
            right: edge == AxisDirection.right ? -past : 0,
            top: 0,
            bottom: edge == AxisDirection.down ? -past : 0,
            child: HologramSurface(
              kind: edge == null
                  ? HologramSurfaceKind.float
                  : HologramSurfaceKind.sheet,
              color: look.sideColor,
              effects: look.effects,
              radius: radius,
              build: animation,
              child: const SizedBox.expand(),
            ),
          ),
          // Round them at the bottom of the window too, so that they keep their
          // state as its width changes.
          AnimatedBuilder(
            animation: animation ?? kAlwaysCompleteAnimation,
            builder: (context, child) =>
                hologramOnceBuilt(animation?.value ?? 1, child!),
            child: child,
          ),
        ],
      ),
    );
  }
}

// The grip at a bottom sheet's top: a short bar of light, brighter under a
// pointer or the keyboard's focus.
class _Grip extends StatelessWidget {
  const _Grip({this.effects});

  final HologramEffects? effects;

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) => SizedBox(
      width: 48,
      height: 24,
      child: Center(
        child: SizedBox(
          width: 36,
          height: 4,
          child: HologramSurface(
            kind: HologramSurfaceKind.track,
            states: states,
            effects: effects,
            radius: 2,
          ),
        ),
      ),
    ),
  );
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
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final heading = title;
    final close = onClose;
    return Row(
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle(
                    style: theme.textTheme.title
                        .copyWith(color: look.foregroundColor ?? c.ink)
                        .merge(look.textStyle),
                    child: heading,
                  ),
                ),
        ),
        if (close != null) ...[
          const SizedBox(width: 12),
          HologramIconButton(
            icon: HologramTheme.glyph(context, RawGlyph.close),
            semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
            onPressed: close,
          ),
        ],
      ],
    );
  }
}

/// A panel that comes up from the bottom of the window, with a [title], a close
/// button, and buttons in its [footer]. Show it with [showHologramBottomSheet].
///
/// It has a handle to drag it by. As a dialog in the middle of a wide window it
/// has none.
///
/// {@category Overlays}
class HologramSheet extends StatelessWidget {
  /// A sheet with [child] in it.
  const HologramSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.animation,
    this.style,
  });

  /// What is in it.
  final Widget child;

  /// Its title, a heading.
  final Widget? title;

  /// The buttons at its bottom, at the end.
  final List<Widget> footer;

  /// Called when its close button is pressed; null shows no close button.
  final VoidCallback? onClose;

  /// The scroll controller of its content; a drag down at the top of the
  /// content then moves the sheet.
  final ScrollController? scrollController;

  /// The animation in which its light builds up, as a dialog in the middle of a
  /// wide window. At the bottom the whole sheet moves, and this has no effect.
  final Animation<double>? animation;

  /// Its style, over [HologramThemeData.sheetStyle].
  ///
  /// Uses `sideColor`, `padding` and `borderRadius`, and `foregroundColor` and
  /// `textStyle` for the title.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.sheetStyle], const {});
    final room =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(20, 0, 20, 20);
    final heading = title != null || onClose != null;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return _SheetLight(
      edge: dialog ? null : AxisDirection.down,
      look: look,
      animation: dialog ? animation : null,
      child: SafeArea(
        top: false,
        child: RawScrollingBody(
          padding: room,
          controller: scrollController,
          minChildHeight: hologramFieldRoom(context),
          top: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (dialog)
                SizedBox(height: room.bottom)
              else
                Center(child: _Grip(effects: look.effects)),
              if (heading)
                _PanelHeading(title: title, onClose: onClose, look: look),
            ],
          ),
          bottom: footer.isEmpty
              ? null
              : Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 10,
                    runSpacing: 10,
                    children: footer,
                  ),
                ),
          child: Padding(
            padding: EdgeInsets.only(top: heading ? 10 : 0),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(color: theme.colors.ink),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [HologramSheet] with the content of [builder], over a darker page.
///
/// A drag down, a tap outside it, Escape or its close button closes it.
/// [snapSizes] are the heights where a drag can leave it, as fractions of the
/// window's height. In a window at least [dialogFrom] wide it is a dialog in
/// the middle; null keeps it at the bottom.
///
/// {@category Overlays}
Future<T?> showHologramBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double maxWidth = 640,
  double? dialogFrom = 600,
}) => _pushSheet<T>(
  context,
  dialogFrom: dialogFrom,
  barrierDismissible: barrierDismissible,
  semanticLabel: semanticLabel,
  snapSizes: snapSizes,
  maxWidth: maxWidth,
  panel: (context, details) => HologramSheet(
    title: title,
    footer: footer,
    onClose: details.close,
    scrollController: details.scrollController,
    animation: details.animation,
    child: Builder(builder: builder),
  ),
);

Future<T?> _pushSheet<T>(
  BuildContext context, {
  required Widget Function(BuildContext, RawBottomSheetDetails) panel,
  required bool barrierDismissible,
  required String? semanticLabel,
  required double maxWidth,
  required double? dialogFrom,
  List<double>? snapSizes,
}) {
  final theme = HologramTheme.of(context);
  final dressed = hologramRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      constraints: BoxConstraints(maxWidth: maxWidth),
      dialogFrom: dialogFrom,
      motion: theme.motion.travel,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) => HologramScrim(
            animation: animation,
            theme: HologramTheme.of(context),
          ),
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

/// A panel at a side of the window, with a [title], a close button, and buttons
/// in its [footer]. Show it with [showHologramSideSheet].
///
/// {@category Overlays}
class HologramSideSheet extends StatelessWidget {
  /// A side sheet with [child] in it.
  const HologramSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// What is in it.
  final Widget child;

  /// Its title, a heading.
  final Widget? title;

  /// The buttons at its bottom, at the end.
  final List<Widget> footer;

  /// Called when its close button is pressed; null shows no close button.
  final VoidCallback? onClose;

  /// The side of the window where it is.
  final RawSheetEdge edge;

  /// Its style, as in [HologramSheet.style].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.sheetStyle], const {});
    final direction = Directionality.of(context);
    final atLeft =
        (edge == RawSheetEdge.start) == (direction == TextDirection.ltr);
    return _SheetLight(
      edge: atLeft ? AxisDirection.left : AxisDirection.right,
      look: look,
      child: SafeArea(
        child: Padding(
          padding: look.padding(direction) ?? const EdgeInsets.all(20),
          child: RawScrollingBody(
            minChildHeight: hologramFieldRoom(context),
            expand: true,
            top: title != null || onClose != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _PanelHeading(title: title, onClose: onClose, look: look),
                      const SizedBox(height: 12),
                    ],
                  )
                : null,
            bottom: footer.isEmpty
                ? null
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 10,
                        children: footer,
                      ),
                    ],
                  ),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(color: theme.colors.ink),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [HologramSideSheet] with the content of [builder] at the [edge] of
/// the window, over a darker page. It is [width] wide.
///
/// A drag towards that edge, a tap outside it, Escape or its close button
/// closes it.
///
/// {@category Overlays}
Future<T?> showHologramSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  String? semanticLabel,
  List<Widget> footer = const [],
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
}) {
  final theme = HologramTheme.of(context);
  final dressed = hologramRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: theme.motion.travel,
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) => dressed(
        Builder(
          builder: (context) => HologramScrim(
            animation: animation,
            theme: HologramTheme.of(context),
          ),
        ),
      ),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        HologramSideSheet(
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

/// An action in a [HologramActionSheet].
///
/// {@category Overlays}
@immutable
class HologramSheetAction {
  /// An action with a [label].
  const HologramSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.semanticLabel,
  });

  /// The label: a [Text] or any widget.
  final Widget label;

  /// Called when it is pressed; [showHologramActionSheet] closes the sheet
  /// first.
  final VoidCallback onPressed;

  /// Whether the action destroys something; it is then in the danger colour.
  final bool isDestructiveAction;

  /// An icon before the label.
  final Widget? icon;

  /// A label for a screen reader to read instead of [label].
  final String? semanticLabel;
}

/// A sheet with a few [actions], and a button to cancel. Show it with
/// [showHologramActionSheet].
///
/// {@category Overlays}
class HologramActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const HologramActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.animation,
    this.style,
  });

  /// The actions.
  final List<HologramSheetAction> actions;

  /// Called when the button to cancel is pressed.
  final VoidCallback onCancel;

  /// What it is about, a heading.
  final Widget? title;

  /// The text below the title.
  final Widget? message;

  /// The label of the button to cancel; null uses "Cancel" in the reader's
  /// language.
  final Widget? cancelLabel;

  /// The animation in which its light builds up, as a dialog in the middle of a
  /// wide window. At the bottom the whole sheet moves, and this has no effect.
  final Animation<double>? animation;

  /// Its style, over [HologramThemeData.actionSheetStyle].
  ///
  /// Uses `sideColor` and `borderRadius`, and `foregroundColor` and `textStyle`
  /// for the title. The actions take it too, over
  /// [HologramThemeData.menuStyle].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.actionSheetStyle], const {});
    final heading = title;
    final says = message;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return SafeArea(
      top: false,
      // Its own margin, or the home bar's room where that is more; round a dialog
      // the route leaves the room.
      minimum: EdgeInsets.all(dialog ? 0 : 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        // More actions than fit scroll under the title.
        child: HologramSurface(
          kind: HologramSurfaceKind.float,
          color: look.sideColor,
          effects: look.effects,
          radius: hologramRadiusOf(look, hologramRounder(theme.panelRadius, 2)),
          // Never null at the bottom, so that the actions keep their state as the
          // window's width changes.
          build: dialog ? animation : kAlwaysCompleteAnimation,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: RawScrollingBody(
              minChildHeight: hologramFieldRoom(context),
              top: heading == null && says == null
                  ? null
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (heading != null)
                                Semantics(
                                  header: true,
                                  child: DefaultTextStyle(
                                    style: theme.textTheme.label
                                        .copyWith(
                                          color: look.foregroundColor ?? c.ink,
                                        )
                                        .merge(look.textStyle),
                                    child: heading,
                                  ),
                                ),
                              if (says != null) ...[
                                if (heading != null) const SizedBox(height: 4),
                                DefaultTextStyle(
                                  style: theme.textTheme.caption.copyWith(
                                    color: c.inkMuted,
                                  ),
                                  child: says,
                                ),
                              ],
                            ],
                          ),
                        ),
                        const MenuRule(),
                      ],
                    ),
              // On the panel: a key of light alone lets the page through.
              bottom: Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                child: HologramButton(
                  onPressed: onCancel,
                  child:
                      cancelLabel ??
                      Text(
                        RawWidgetsLocalizations.of(context).cancelButtonLabel,
                      ),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final action in actions)
                    RawButton(
                      onPressed: action.onPressed,
                      semanticLabel: action.semanticLabel,
                      builder: (context, states, _) => HologramMenuRow(
                        label: action.label,
                        states: states,
                        leading: action.icon,
                        isDestructiveAction: action.isDestructiveAction,
                        style: style,
                      ),
                    ),
                ],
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
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Shows a [HologramActionSheet] with [actions] at the bottom of the window, or
/// in the middle of a window at least [dialogFrom] wide.
///
/// An action closes it and is then called. Cancel, a tap outside it or Escape
/// closes it.
///
/// {@category Overlays}
Future<void> showHologramActionSheet({
  required BuildContext context,
  required List<HologramSheetAction> actions,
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
  maxWidth: 464,
  panel: (sheetContext, details) => _handsDrags(
    details,
    HologramActionSheet(
      title: title,
      message: message,
      cancelLabel: cancelLabel,
      animation: details.animation,
      onCancel: () => Navigator.of(sheetContext).pop(),
      actions: [
        for (final a in actions)
          HologramSheetAction(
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

/// A step of a [HologramTour].
///
/// {@category Overlays}
@immutable
class HologramTourStep {
  /// A step with a [title], about the widget of [target].
  const HologramTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it is about; null puts the step in the middle of the
  /// window.
  final GlobalKey? target;

  /// Its title.
  final Widget title;

  /// The text below the title.
  final Widget? body;

  /// Its label for a screen reader.
  final String? semanticLabel;

  /// The side of the widget where the step is; it takes the other side when
  /// there is no room.
  final RawPopoverSide side;

  /// Whether the widget can be used during the step.
  final bool targetInteractive;
}

/// Shows a new user a page in [steps]: the page is darker except for one widget
/// at a time, with a title, a text and buttons to skip, go back and go on
/// beside it.
///
/// Your page keeps the [step], and [onStepChanged] tells the next one, or null
/// when the tour ends.
///
/// {@category Overlays}
class HologramTour extends StatelessWidget {
  /// A tour of [child] in [steps].
  const HologramTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
    this.style,
  });

  /// The steps.
  final List<HologramTourStep> steps;

  /// The index of the step to show; null for none.
  final int? step;

  /// Called with the step to show next, or null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// The page.
  final Widget child;

  /// Called when the button of the last step is pressed.
  final VoidCallback? onFinish;

  /// Called when the tour is skipped.
  final VoidCallback? onSkip;

  /// Its style, over [HologramThemeData.tourStyle].
  ///
  /// Uses `sideColor` for the light of the panel and of the frame round the
  /// widget, and `foregroundColor` and `textStyle` for the title.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.tourStyle], const {});
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              align: RawPopoverAlign.start,
              gap: 14,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 320,
            ),
            padding: const EdgeInsets.all(6),
            // Round a button it runs along its corners.
            radius: hologramRounder(theme.controlRadius, 6, own: 10),
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: theme.motion.materialize,
      barrierBuilder: (context, hole, radius) =>
          _TourScrim(hole: hole, radius: radius, theme: theme, look: look),
      cardBuilder: (context, details) => HologramTheme(
        data: theme,
        child: _TourCard(
          step: steps[details.step],
          details: details,
          look: look,
        ),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step, defaultValue: null));
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.details,
    required this.look,
  });

  final HologramTourStep step;
  final RawTourDetails details;
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final body = step.body;
    final back = details.back;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: HologramSurface(
        kind: HologramSurfaceKind.float,
        color: look.sideColor,
        effects: look.effects,
        radius: theme.panelRadius,
        build: details.animation,
        buildDown: details.side != RawPopoverSide.above,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // In a short window the words scroll; the keys stay in view.
              Flexible(
                child: SingleChildScrollView(
                  // Each step starts at its top.
                  key: ValueKey(details.step),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        details.stepLabel,
                        style: theme.textTheme.caption.copyWith(
                          color: c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Semantics(
                        header: true,
                        child: DefaultTextStyle(
                          style: theme.textTheme.title
                              .copyWith(color: look.foregroundColor ?? c.ink)
                              .merge(look.textStyle),
                          child: step.title,
                        ),
                      ),
                      if (body != null) ...[
                        const SizedBox(height: 6),
                        DefaultTextStyle(
                          style: theme.textTheme.body.copyWith(
                            color: c.inkMuted,
                          ),
                          child: body,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (!details.isLast)
                    HologramButton.text(
                      onPressed: details.skip,
                      child: Text(words.tourSkipButtonLabel),
                    ),
                  if (back != null)
                    HologramButton(
                      key: const ValueKey('back'),
                      onPressed: back,
                      child: Text(words.backButtonTooltip),
                    ),
                  HologramButton.primary(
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
      ),
    );
  }
}

// The page behind a tour: the scrim everywhere but the spotlight, and a
// frame of light round the spotlight.
class _TourScrim extends StatelessWidget {
  const _TourScrim({
    required this.hole,
    required this.radius,
    required this.theme,
    required this.look,
  });

  final Rect? hole;
  final double radius;
  final HologramThemeData theme;
  final RawStyleOf look;

  @override
  Widget build(BuildContext context) {
    final spot = hole;
    final dim = theme.colors.room.withValues(alpha: theme.isDark ? 0.72 : 0.6);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _HolePainter(hole: spot, radius: radius, color: dim),
          ),
        ),
        if (spot != null)
          Positioned.fromRect(
            rect: spot,
            child: IgnorePointer(
              child: HologramSurface(
                kind: HologramSurfaceKind.box,
                color: look.sideColor,
                effects: look.effects,
                radius: math.max(radius, 0),
                light: HologramLight.of(
                  HologramSurfaceKind.box,
                  const {},
                  colors: theme.colors,
                  effects: look.effects ?? theme.effects,
                ).copyWith(fill: 0.0, edge: 0.9, bloom: 0.6),
                child: const SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}

class _HolePainter extends CustomPainter {
  const _HolePainter({
    required this.hole,
    required this.radius,
    required this.color,
  });

  final Rect? hole;
  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final spot = hole;
    if (spot != null) {
      path
        ..addRRect(RRect.fromRectAndRadius(spot, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HolePainter old) =>
      old.hole != hole || old.radius != radius || old.color != color;
}
