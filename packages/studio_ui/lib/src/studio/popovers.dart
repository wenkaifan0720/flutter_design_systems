/// Studio's anchored and edge overlays: [StudioPopover] (a panel that a key
/// opens), [StudioHoverCard] (a panel the pointer opens), [StudioTooltip]
/// (a small dark readout naming a thing), [showStudioSideSheet] (a panel
/// slid in from the side) and [showStudioActionSheet] (a bank of keys from
/// the bottom).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'button.dart';
import 'overlays.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'words.dart';

// A raised panel with a shadow under it, for whatever an overlay holds.
Widget _panel(
  BuildContext context,
  double width,
  StudioStyle? style,
  Widget child,
) {
  final theme = StudioTheme.of(context);
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  final layered = RawStyleOf([style, theme.components.popover], const {});
  final outer = studioOuterCorners(
    theme,
    layered,
    theme.radiusPanel,
    Directionality.of(context),
  );
  final face = layered.on(
    c.panelDecoration.copyWith(radius: theme.radiusPanel, brushed: true),
  );
  return ConstrainedBox(
    constraints: layered.within(BoxConstraints(maxWidth: width)),
    child: DecoratedBox(
      decoration: studioShadowed(
        radii: outer,
        own: BorderRadius.circular(theme.radiusPanel),
        shadows: [
          BoxShadow(
            color: c.shadow.withValues(alpha: night ? 0.55 : 0.24),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: StudioSurface(
        decoration: face,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(StudioSpacing.regular),
          // The panel is a plate: a key on it sits in a socket.
          child: StudioGroundScope(
            ground: StudioGround.plate,
            child: DefaultTextStyle.merge(
              style: layered.text(
                theme.textTheme.body.copyWith(color: c.legend),
              ),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A panel that a key opens: [builder] draws the opener (given `toggle`
/// and whether it is `open`), and [content] stands in a raised panel under
/// it, with the keyboard inside it; Escape or a press outside closes it.
///
/// Built on ui_core's RawPopover.
///
/// Reads [style]'s `fill` and `padding`, then
/// [StudioComponentThemes.popover].
///
/// ```dart
/// StudioPopover(builder: (context, toggle, open) => StudioButton(Text('Speed'), onPressed: toggle), content: (context, close) => speedControls)
/// ```
class StudioPopover extends StatelessWidget {
  /// A popover opened by [builder]'s key.
  const StudioPopover({
    super.key,
    required this.builder,
    required this.content,
    this.width = 320,
    this.semanticLabel,
    this.style,
  });

  /// The opener.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What the panel holds; `close` puts it away.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// Its widest.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its style, over [StudioComponentThemes.popover].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
      gap: StudioSpacing.small,
      margin: StudioSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) =>
        builder(context, anchor.toggle, anchor.isOpen),
    overlayBuilder: (context, info) => FadeTransition(
      opacity: info.animation,
      child: _panel(context, width, style, content(context, info.close)),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A panel the pointer opens: rest on [child] and [content] shows in a
/// raised panel beside it; move away and it goes. It adds to the pointer's
/// view only; what it shows must be reachable another way.
///
/// Built on ui_core's RawPopover.
///
/// ```dart
/// StudioHoverCard(content: (context) => hostDetails, child: StudioLink(Text('Noor Haddad'), onPressed: openHost))
/// ```
class StudioHoverCard extends StatelessWidget {
  /// A hover card over [child].
  const StudioHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 300,
    this.style,
  });

  /// What the pointer rests on.
  final Widget child;

  /// What the panel holds.
  final WidgetBuilder content;

  /// Its widest.
  final double width;

  /// Its style, over [StudioComponentThemes.popover].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: const RawPopoverPlacement(
      gap: StudioSpacing.small,
      margin: StudioSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => FadeTransition(
      opacity: info.animation,
      child: ExcludeSemantics(
        child: _panel(context, width, style, Builder(builder: content)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// A thing's name in a small dark readout over it, shown after the pointer
/// rests on it for half a second, at once while it has the keyboard, or
/// after a long press of a finger. The pointer may move onto the readout and
/// it stays; Escape hides it; one shows at a time. A screen reader hears
/// [message] as the thing's tooltip.
///
/// Built on Flutter's RawTooltip, with ui_core's RawTooltipFocusTrigger (it
/// shows on the keyboard's focus) and RawTooltipPlacement (above the thing,
/// below where there is no space); Studio paints the readout, fading it in
/// and out with the tooltip.
///
/// Reads [style]'s `fill`, `foreground` and `textStyle`, its outline (`side`, `shape`, `borderRadius`,
/// `corners`), `padding`, sizes, `iconSize` and `shadows`, then [StudioComponentThemes.tooltip].
///
/// ```dart
/// StudioTooltip(message: 'Skip back 15 seconds', child: skipBackKey)
/// ```
class StudioTooltip extends StatelessWidget {
  /// [child] named [message].
  const StudioTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// What it says, and what a screen reader hears.
  final String message;

  /// What the tip shows in [message]'s place: a [Text] in the tip's lettering, or any widget (a shortcut's keys, a
  /// glyph beside text). A screen reader still hears [message].
  final Widget? content;

  /// What it names.
  final Widget child;

  /// Its style, over [StudioComponentThemes.tooltip].
  ///
  /// `depth` doesn't apply: a tip is a flat readout floating over the panel, with no relief to stand in.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `shadows`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.tooltip], const {});
    final outer = studioOuterCorners(
      theme,
      layered,
      theme.radiusSmall,
      Directionality.of(context),
    );
    return RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        margin: StudioSpacing.small,
        preferredExtent: 48,
        matchAnchorWidth: false,
      ),
      builder: (context, positionDelegate) => MergeSemantics(
        // One node for the control and its tip, as the published tooltip
        // made: a screen reader hears the tip with the control. RawTooltip's
        // own tooltip semantics do not merge, and went to the node above.
        child: RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => FadeTransition(
            opacity: animation,
            child: ConstrainedBox(
              constraints: layered.within(const BoxConstraints(maxWidth: 240)),
              child: DecoratedBox(
                decoration: studioShadowed(
                  color: layered.backgroundColor ?? c.readout,
                  radii: outer,
                  own: BorderRadius.circular(theme.radiusSmall),
                  side: layered.side,
                  shadows:
                      layered.shadows ??
                      [
                        BoxShadow(
                          color: c.shadow.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: StudioSpacing.small,
                        vertical: 6,
                      ),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: layered.foregroundColor ?? c.onReadout,
                      size: layered.iconSize ?? StudioIconSizes.small,
                    ),
                    child: StudioSlotText(
                      content ?? Text(message),
                      style: layered.text(
                        theme.textTheme.caption.copyWith(
                          color: layered.foregroundColor ?? c.onReadout,
                        ),
                      ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<Widget>('content', content, defaultValue: null),
      );
  }
}

/// Slides a panel in from the end (or the start, with [fromStart]) over a
/// dimmed page: its [title] engraved at its top beside a close key, what
/// [builder] makes under it. A press on the dimmed page, Escape or a drag
/// back closes it.
///
/// Built on ui_core's RawSideSheetRoute.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `textStyle`, `depth` and
/// `shadows`.
///
/// ```dart
/// showStudioSideSheet<void>(context: context, title: 'Filters', builder: (context) => filters)
/// ```
Future<T?> showStudioSideSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  double width = 380,
  bool fromStart = false,
  StudioStyle? style,
}) {
  final theme = StudioTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      motion: RawMotion.spring(
        dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
        stiffness: StudioTheme.of(context).motion.overlay.stiffness * 0.8,
      ),
      edge: fromStart ? RawSheetEdge.start : RawSheetEdge.end,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: title,
      builder: (context, sheet) => StudioTheme(
        data: theme,
        child: _SidePanel(
          title: title,
          sheet: sheet,
          builder: builder,
          style: style,
        ),
      ),
    ),
  );
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.title,
    required this.sheet,
    required this.builder,
    this.style,
  });

  final String title;
  final RawSideSheetDetails sheet;
  final WidgetBuilder builder;
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final pad = MediaQuery.paddingOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.components.sideSheet], const {});
    final night = c.brightness == Brightness.dark;
    final body =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(StudioSpacing.large);
    return DecoratedBox(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: c.shadow.withValues(alpha: night ? 0.6 : 0.3),
            blurRadius: 24,
          ),
        ],
      ),
      child: StudioSurface(
        decoration: layered.on(
          c.panelDecoration.copyWith(radius: 0, brushed: true),
        ),
        child: Padding(
          padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
          // The sheet is a plate: a key on it sits in a socket.
          child: StudioGroundScope(
            ground: StudioGround.plate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 64,
                  child: Padding(
                    // The title and the close key stand on the body's
                    // keylines: the words where its content starts, the key's
                    // face where it ends.
                    padding: EdgeInsets.only(
                      left: body.left,
                      right: body.right,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: layered.text(
                                theme.textTheme.title.copyWith(color: c.legend),
                              ),
                            ),
                          ),
                        ),
                        StudioIconButton(
                          icon: const StudioGlyph(RawGlyph.close),
                          tooltip: words.closeButtonLabel,
                          onPressed: sheet.close,
                        ),
                      ],
                    ),
                  ),
                ),
                const StudioGroove(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: body,
                    child: DefaultTextStyle.merge(
                      style: theme.textTheme.body.copyWith(color: c.legend),
                      child: Builder(builder: builder),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One key of an action sheet.
@immutable
class StudioSheetAction<T> {
  /// An action [label]led, giving [value].
  const StudioSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its legend.
  final Widget label;

  /// What choosing it gives.
  final T value;

  /// A glyph before its legend.
  final Widget? icon;

  /// Whether it destroys something: its legend in red.
  final bool isDestructiveAction;
}

/// Asks which of a few actions to take: a sheet up from the bottom with
/// [title] (and [message]), the [actions] as a column of full-width keys,
/// and a cancel key apart under them. Gives the chosen action's value, or
/// null.
///
/// ```dart
/// showStudioActionSheet<String>(context: context, title: 'This take', actions: const [StudioSheetAction(label: Text('Keep'), value: 'keep'), StudioSheetAction(label: Text('Discard'), value: 'discard', isDestructiveAction: true)])
/// ```
Future<T?> showStudioActionSheet<T>({
  required BuildContext context,
  required String title,
  required List<StudioSheetAction<T>> actions,
  String? message,
  String cancelLabel = 'Cancel',
}) => showStudioBottomSheet<T>(
  context: context,
  title: title,
  builder: (context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (message != null) ...[
          Text(
            message,
            style: theme.textTheme.secondary.copyWith(color: c.legendMuted),
          ),
          const SizedBox(height: StudioSpacing.regular),
        ],
        for (final (i, a) in actions.indexed) ...[
          if (i > 0) const SizedBox(height: StudioSpacing.small),
          SizedBox(
            height: theme.controlHeight + 4,
            child: StudioButton(
              StudioSlotText(a.label),
              icon: a.icon,
              isDestructiveAction: a.isDestructiveAction,
              onPressed: () => Navigator.of(context).pop(a.value),
            ),
          ),
        ],
        const SizedBox(height: StudioSpacing.large),
        SizedBox(
          height: theme.controlHeight + 4,
          child: StudioButton.text(
            Text(
              cancelLabel == 'Cancel'
                  ? StudioLocalizations.of(context).cancelLabel
                  : cancelLabel,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  },
);
