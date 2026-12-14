import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'dialog.dart';
import 'menu.dart';

/// A tip over a control: a small plate of light with a line of words,
/// shown after a pointer rests on [child] half a second, on a long press,
/// and at once on the keyboard's focus. It builds from its foot as any
/// light does.
///
/// ```dart
/// HologramTooltip(message: 'Start a timer', child: HologramIconButton(...))
/// ```
///
/// {@category Overlays}
class HologramTooltip extends StatelessWidget {
  /// A tip reading [message], or showing [richMessage].
  const HologramTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// What it says; a screen reader hears it with [child].
  final String? message;

  /// What it shows in place of [message]: a [Text.rich], say. A screen
  /// reader hears [message] when it is given.
  final Widget? richMessage;

  /// The control it explains.
  final Widget child;

  /// Its style over [HologramThemeData.tooltipStyle]: `sideColor` (the
  /// light), `foregroundColor` and `textStyle` (the words).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.tooltipStyle], const {});
    final shown = richMessage ?? Text(message!);
    return MergeSemantics(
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
          semanticsTooltip: message ?? '',
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => HologramSurface(
            kind: HologramSurfaceKind.float,
            color: look.sideColor,
            radius: 8,
            build: animation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: DefaultTextStyle(
                style: theme.textTheme.caption
                    .copyWith(color: look.foregroundColor ?? c.ink)
                    .merge(look.textStyle),
                child: shown,
              ),
            ),
          ),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );
  }
}

RawPopoverPlacement _cardPlacement(double width) => RawPopoverPlacement(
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

/// A popover: [builder] draws the control that opens it (call the
/// anchor's `toggle`), [content] what it holds, in a panel of light
/// [width] wide under the control, or over it where there is no room.
/// Escape, a press outside or [content]'s close shuts it, and the focus
/// goes back to the control.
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
  /// A popover opened from [builder]'s control.
  const HologramPopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 300,
    this.style,
  });

  /// The control that opens it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// What it holds; close shuts it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its widest; a narrow window takes it in.
  final double width;

  /// Its style over [HologramThemeData.popoverStyle]: `sideColor`,
  /// `padding`, `borderRadius`.
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return RawPopover(
      motion: theme.motion.materialize,
      semanticLabel: semanticLabel,
      placement: _cardPlacement(width),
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

/// A card that shows while a pointer rests on [child] (or the keyboard's
/// focus is on it, or a finger holds it): a person's card over their name,
/// a project's figures over its title. It takes no focus; what needs a
/// press belongs on a page or a popover.
///
/// {@category Overlays}
class HologramHoverCard extends StatelessWidget {
  /// A card over [child].
  const HologramHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 280,
    this.style,
  });

  /// What the card shows.
  final WidgetBuilder card;

  /// What it is about.
  final Widget child;

  /// Its widest.
  final double width;

  /// Its style, as [HologramPopover.style].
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

/// A menu of [entries] that opens over [child] where a person asks for it:
/// a right click or a long press at the pointer, Shift+F10 or the Menu key
/// at the focus. Its rows are the menu's: lit under a pointer or the
/// arrows, a shortcut or a submenu's chevron at a row's end, a destructive
/// row in the danger light.
///
/// {@category Overlays}
class HologramContextMenu extends StatelessWidget {
  /// A menu over [child].
  const HologramContextMenu({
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

  /// Its style over [HologramThemeData.menuStyle], as [HologramMenu.style].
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

  final AxisDirection edge;

  @override
  Rect getClip(Size size) {
    const far = 1e4;
    return switch (edge) {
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

// A sheet's panel of light, its [edge] side running past the window.
class _SheetLight extends StatelessWidget {
  const _SheetLight({
    required this.edge,
    required this.look,
    required this.child,
    this.animation,
  });

  final AxisDirection edge;
  final RawStyleOf look;
  final Animation<double>? animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final radius = hologramRadiusOf(look, theme.panelRadius + 6);
    final past = radius + 2;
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
              kind: HologramSurfaceKind.sheet,
              color: look.sideColor,
              radius: radius,
              build: animation,
              child: const SizedBox.expand(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

// The grip at a bottom sheet's top: a short bar of light, brighter under a
// pointer or the keyboard's focus.
class _Grip extends StatelessWidget {
  const _Grip();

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

/// A panel that rises from the foot of the window over a dimmed page: a
/// grip to drag it, a [title] with a close key, what it holds, and keys in
/// its [footer]. Open it with [showHologramBottomSheet].
///
/// {@category Overlays}
class HologramSheet extends StatelessWidget {
  /// A sheet of [child].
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

  /// What it holds.
  final Widget child;

  /// Its title, a heading.
  final Widget? title;

  /// Its keys, at the end of its foot.
  final List<Widget> footer;

  /// Closes it: the close key's press; null shows no close key.
  final VoidCallback? onClose;

  /// The scroll of what it holds, which a drag hands on to.
  final ScrollController? scrollController;

  /// Its build, as it rises: the light builds from its foot.
  final Animation<double>? animation;

  /// Its style over [HologramThemeData.sheetStyle]: `sideColor`,
  /// `padding`, `borderRadius`, `foregroundColor` and `textStyle` (the
  /// title).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final look = RawStyleOf([style, theme.sheetStyle], const {});
    final room =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.fromLTRB(20, 0, 20, 20);
    final heading = title != null || onClose != null;
    return _SheetLight(
      edge: AxisDirection.down,
      look: look,
      animation: animation,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: room,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: _Grip()),
              if (heading)
                _PanelHeading(title: title, onClose: onClose, look: look),
              Flexible(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: EdgeInsets.only(top: heading ? 10 : 0),
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.body.copyWith(
                      color: theme.colors.ink,
                    ),
                    child: child,
                  ),
                ),
              ),
              if (footer.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: footer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a [HologramSheet] of [builder]'s content from the foot of the
/// window, over the dialog's scrim. A drag down, a tap on the scrim,
/// Escape or the close key shuts it; [snapSizes] give it heights to rest
/// at, as fractions of the window.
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
}) => _pushSheet<T>(
  context,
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
  List<double>? snapSizes,
}) {
  final theme = HologramTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      motion: theme.motion.travel,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          HologramScrim(animation: animation, theme: theme),
      semanticLabel: semanticLabel,
      // The sheet's page is the window's width at the panel's height: a
      // press in it beside the panel is a press on the scrim.
      builder: (context, details) => HologramTheme(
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
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: panel(context, details),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A panel along the side of the window over a dimmed page: a [title] with
/// a close key, what it holds, and keys in its [footer]. Open it with
/// [showHologramSideSheet].
///
/// {@category Overlays}
class HologramSideSheet extends StatelessWidget {
  /// A side sheet of [child].
  const HologramSideSheet({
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

  /// Its title, a heading.
  final Widget? title;

  /// Its keys, at the end of its foot.
  final List<Widget> footer;

  /// Closes it; null shows no close key.
  final VoidCallback? onClose;

  /// The side it stands at: the end of the reading direction by default.
  final RawSheetEdge edge;

  /// Its style, as [HologramSheet.style].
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (title != null || onClose != null) ...[
                _PanelHeading(title: title, onClose: onClose, look: look),
                const SizedBox(height: 12),
              ],
              Expanded(
                child: SingleChildScrollView(
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.body.copyWith(
                      color: theme.colors.ink,
                    ),
                    child: child,
                  ),
                ),
              ),
              if (footer.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 10,
                  children: footer,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a [HologramSideSheet] of [builder]'s content at the window's
/// [edge], [width] wide, over the dialog's scrim. A drag toward its edge,
/// a tap on the scrim, Escape or the close key shuts it.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: theme.motion.travel,
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierBuilder: (context, animation) =>
          HologramScrim(animation: animation, theme: theme),
      semanticLabel: semanticLabel,
      builder: (context, sheet) => HologramTheme(
        data: theme,
        child: HologramSideSheet(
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

/// One choice of a [HologramActionSheet].
///
/// {@category Overlays}
@immutable
class HologramSheetAction {
  /// A choice reading [label] that does [onPressed].
  const HologramSheetAction(
    this.label, {
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.semanticLabel,
  });

  /// Its words.
  final Widget label;

  /// What it does.
  final VoidCallback onPressed;

  /// Whether it destroys something: its words in the danger light.
  final bool isDestructiveAction;

  /// A glyph before its words.
  final Widget? icon;

  /// What a screen reader says in place of [label].
  final String? semanticLabel;
}

/// A phone's choice of what to do with something: a panel of [actions]
/// over a Cancel key, from the foot of the window, as iOS's action sheet
/// and Material's modal bottom sheet of actions. Open it with
/// [showHologramActionSheet].
///
/// {@category Overlays}
class HologramActionSheet extends StatelessWidget {
  /// A sheet of [actions].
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

  /// The choices.
  final List<HologramSheetAction> actions;

  /// The Cancel key's press.
  final VoidCallback onCancel;

  /// What it is about, a heading.
  final Widget? title;

  /// More on it, under the title.
  final Widget? message;

  /// The Cancel key's words: the localized Cancel by default.
  final Widget? cancelLabel;

  /// Its build, as it rises.
  final Animation<double>? animation;

  /// Its style over [HologramThemeData.actionSheetStyle]: `sideColor`,
  /// `foregroundColor` and `textStyle` (the title).
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final look = RawStyleOf([style, theme.actionSheetStyle], const {});
    final heading = title;
    final says = message;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HologramSurface(
                kind: HologramSurfaceKind.float,
                color: look.sideColor,
                radius: hologramRadiusOf(look, theme.panelRadius + 2),
                build: animation,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (heading != null || says != null) ...[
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
              const SizedBox(height: 10),
              HologramButton(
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// Opens a [HologramActionSheet] of [actions] from the foot of the window.
/// A choice closes it, then runs; Cancel, a tap on the scrim or Escape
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
}) => _pushSheet<void>(
  context,
  barrierDismissible: true,
  semanticLabel: semanticLabel,
  maxWidth: 464,
  panel: (sheetContext, details) => HologramActionSheet(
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
);

/// A step of a [HologramTour]: what it shows and where.
///
/// {@category Overlays}
@immutable
class HologramTourStep {
  /// A step titled [title] about [target].
  const HologramTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of what it is about; null centres the card on the window.
  final GlobalKey? target;

  /// Its title.
  final Widget title;

  /// Its words.
  final Widget? body;

  /// What a screen reader says for the step.
  final String? semanticLabel;

  /// The side of the target the card stands at.
  final RawPopoverSide side;

  /// Whether the target takes presses while it is lit.
  final bool targetInteractive;
}

/// A first walk through an app: the page dimmed but for the part a step is
/// about, lit by a frame of light, and a card beside it with the step's
/// words and keys to go on, back or skip. Built on ui_core's `RawTour`.
///
/// {@category Overlays}
class HologramTour extends StatelessWidget {
  /// A tour of [steps] over [child]; [step] the one shown, null for none.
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

  /// The step shown; null when the tour is not on.
  final int? step;

  /// Called with the step to show, or null to end the tour.
  final ValueChanged<int?> onStepChanged;

  /// The page the tour walks.
  final Widget child;

  /// Called when the last step's Done is pressed.
  final VoidCallback? onFinish;

  /// Called when Skip is pressed.
  final VoidCallback? onSkip;

  /// Its style over [HologramThemeData.tourStyle]: `sideColor` (the card's
  /// light and the frame's), `foregroundColor` and `textStyle` (the title).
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
            radius: 12,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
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
        radius: theme.panelRadius,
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
                      onPressed: back,
                      child: Text(words.backButtonTooltip),
                    ),
                  HologramButton.primary(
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
    final dim = theme.colors.room.withValues(alpha: theme.isNight ? 0.72 : 0.6);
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
                radius: math.max(radius, 0),
                light: HologramLight.of(
                  HologramSurfaceKind.box,
                  const {},
                  colors: theme.colors,
                  effects: theme.effects,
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
