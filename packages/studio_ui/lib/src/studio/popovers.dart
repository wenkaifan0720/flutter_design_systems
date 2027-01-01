/// Popovers, hover cards, tooltips, side sheets and action sheets.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'button.dart';
import 'overlays.dart';
import 'parts/field_room.dart';
import 'route_theme.dart';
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
        child: RawScrollingBody(
          childMayScroll: true,
          minChildHeight: studioFieldRoom(context),
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.all(StudioSpacing.regular),
          child: // The panel is a plate: a key on it sits in a socket.
          StudioGroundScope(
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

/// A small panel that opens below a button. [builder] makes the button, which calls `toggle`. The focus moves into the
/// panel; Escape or a press outside closes it.
///
/// ```dart
/// StudioPopover(builder: (context, toggle, open) => StudioButton(Text('Speed'), onPressed: toggle), content: (context, close) => speedControls)
/// ```
class StudioPopover extends StatelessWidget {
  /// A popover that opens from the button of [builder].
  const StudioPopover({
    super.key,
    required this.builder,
    required this.content,
    this.width = 320,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button, with a function to open and close the panel and whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content, with a function to close the panel.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The largest width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the panel stands at the end of the button instead of its start.
  final bool alignEnd;

  /// Its style, over [StudioComponentThemes.popover].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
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
    properties
      ..add(DoubleProperty('width', width))
      ..add(FlagProperty('alignEnd', value: alignEnd, ifTrue: 'align end'));
  }
}

/// A small panel that opens while the pointer rests on [child]. Phones have no pointer, so what it shows should be
/// found elsewhere too, or open it with [controller].
///
/// ```dart
/// StudioHoverCard(content: (context) => hostDetails, child: StudioLink(Text('Noor Haddad'), onPressed: openHost))
/// ```
class StudioHoverCard extends StatelessWidget {
  /// A hover card for [child].
  const StudioHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 300,
    this.style,
    this.controller,
  });

  /// The widget the pointer rests on.
  final Widget child;

  /// Builds the content.
  final WidgetBuilder content;

  /// The largest width.
  final double width;

  /// Its style, over [StudioComponentThemes.popover].
  ///
  /// Doesn't use `alignment`, `iconSize`, `mouseCursor`, `backgroundBuilder` and `foregroundBuilder`.
  final StudioStyle? style;

  /// Opens and closes the card from outside, as on a tap; null opens it only for the pointer.
  final MenuController? controller;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: StudioTheme.of(context).motion.overlay.dampingRatio,
      stiffness: StudioTheme.of(context).motion.overlay.stiffness,
    ),
    controller: controller,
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

/// A tooltip: a short text above [child] when the pointer rests on it for half a second, when it gets the keyboard
/// focus, or on a long press. Escape hides it. A screen reader reads [message].
///
/// ```dart
/// StudioTooltip(message: 'Skip back 15 seconds', child: skipBackKey)
/// ```
class StudioTooltip extends StatelessWidget {
  /// A tooltip for [child] with [message].
  const StudioTooltip({
    super.key,
    required this.message,
    required this.child,
    this.content,
    this.style,
  });

  /// The text, which a screen reader reads too.
  final String message;

  /// A widget to show in place of [message], as a text with a keyboard shortcut. A screen reader still reads [message].
  final Widget? content;

  /// The widget it explains.
  final Widget child;

  /// Its style, over [StudioComponentThemes.tooltip].
  ///
  /// Doesn't use `iconColor`, `sideColor`, `depth`, `alignment`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    // A toast's key stands over the app's navigator, with no overlay to show a
    // readout in: a screen reader alone hears the message.
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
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
      builder: (context, positionDelegate) => RawTooltipSemantics(
        child: RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: content == null,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              child: FadeTransition(
                opacity: animation,
                child: ConstrainedBox(
                  constraints: layered.within(
                    const BoxConstraints(maxWidth: 240),
                  ),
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

/// Shows a panel at the side of the page and completes with the value it is closed with. It stands at the end, or at
/// the start with [fromStart], and has [title] and a button to close it.
///
/// A press outside, Escape and dragging it away close it too.
///
/// [style] doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `alignment`, `iconSize`, `mouseCursor`,
/// `backgroundBuilder` and `foregroundBuilder`.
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
  final dressed = studioRouteTheme(context);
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
      builder: (context, sheet) => dressed(
        _SidePanel(title: title, sheet: sheet, builder: builder, style: style),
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
      decoration: RawBoxDecoration(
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

/// An action of [showStudioActionSheet].
@immutable
class StudioSheetAction<T> {
  /// An action with [label] that gives [value].
  const StudioSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// The value that choosing it gives.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it destroys something; its label is then in the danger colour.
  final bool isDestructiveAction;
}

/// Asks the user to choose one of [actions], from the bottom of the screen, with a button to cancel. In a window that
/// is at least [dialogFrom] wide it stands in the middle.
///
/// Completes with the value of the chosen action, or null.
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
  double? dialogFrom = 600,
}) => showStudioBottomSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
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
