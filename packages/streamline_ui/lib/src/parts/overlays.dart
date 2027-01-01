import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart';
import 'field_room.dart';
import 'menus.dart';
import 'rim_scroll.dart';
import 'route_theme.dart';

/// The surface of a tooltip, a popover or a card. It slides a little toward
/// what it belongs to as it opens.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.child,
    this.animation,
    this.above = false,
    this.radius,
    this.rim = 3,
    this.padding = const EdgeInsets.all(18),
    this.small = false,
    this.look,
  });

  /// The component's own style, whose corners and padding come first.
  final RawStyleOf? look;

  final Widget child;
  final Animation<double>? animation;
  final bool above;
  final double? radius;
  final double rim;
  final EdgeInsetsGeometry padding;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    Widget plate = StreamlinePaint(
      painter: _PlatePainter(
        m,
        (look == null ? null : radiusOf(look!, Directionality.of(context))) ??
            radius ??
            theme.shapes.menu,
        rim,
      ),
      child: StreamlineSeat(
        child: Padding(
          padding: m
              .rimRoom(rim)
              .add(look?.padding(Directionality.of(context)) ?? padding),
          child: DefaultTextStyle.merge(
            style: (small ? theme.textTheme.small : theme.textTheme.body)
                .copyWith(color: c.ink),
            child: child,
          ),
        ),
      ),
    );
    final a = animation;
    if (a != null && !rawReduceMotionOf(context)) {
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: Offset(0, above ? 0.03 : -0.03), end: Offset.zero),
        ),
        child: plate,
      );
    }
    return plate;
  }
}

/// A surface in the style made from [layers], which [build] gets for its
/// corners and padding.
Widget _dressedPlate(
  BuildContext context,
  List<StreamlineStyle?> layers,
  Widget Function(BuildContext context, RawStyleOf look) build,
) => dressed(
  context,
  layers,
  (context) => build(context, RawStyleOf(layers, const {})),
  ground: DressedGround.plate,
);

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.m, this.radius, this.rim);

  final Metal m;
  final double radius;
  final double rim;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), rim);

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.m != m || old.radius != radius || old.rim != rim;
}

/// A short note about [child]. It shows after the pointer rests on [child] for
/// half a second, while [child] has the keyboard focus, and on a long press.
///
/// ```dart
/// StreamlineTooltip(
///   message: 'Refresh times',
///   child: StreamlineIconButton(
///     icon: const StreamlineIcon(StreamlineIcons.refresh),
///     semanticLabel: 'Refresh',
///     onPressed: refresh,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class StreamlineTooltip extends StatelessWidget {
  /// A tooltip with [message] or [richMessage] for [child].
  const StreamlineTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
    this.style,
  }) : assert(message != null || richMessage != null);

  /// The note as plain text.
  final String? message;

  /// The note as a widget, for styled text.
  final Widget? richMessage;

  /// What the note is about.
  final Widget child;

  /// Its style, over [StreamlineThemeData.tooltipStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawTooltipSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        matchAnchorWidth: false,
        maxWidth: 280,
        preferredExtent: 48,
      ),
      builder: (context, positionDelegate) => RawTooltip(
        semanticsTooltip: message,
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: positionDelegate,
        ignorePointer: richMessage == null,
        tooltipBuilder: (context, animation) => ExcludeSemantics(
          excluding: message != null,
          child: _dressedPlate(
            context,
            [style, StreamlineTheme.of(context).tooltipStyle],
            (context, look) => _Plate(
              look: look,
              animation: animation,
              above: true,
              radius: 9,
              rim: 2,
              small: true,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              child: DefaultTextStyle.merge(
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                child: richMessage ?? Text(message!),
              ),
            ),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

const RawPopoverPlacement _placement = RawPopoverPlacement(
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A small surface that a button opens beside itself, for details, a short form
/// or a choice that needs space. Escape, a press outside and `close` close it.
/// The focus moves into it as it opens and back as it closes.
///
/// ```dart
/// StreamlinePopover(
///   semanticLabel: 'Fare rules',
///   builder: (context, anchor) => StreamlineButton(
///     onPressed: anchor.toggle,
///     child: const Text('Rules'),
///   ),
///   content: (context, close) => const Text('Changes are free until noon.'),
/// )
/// ```
///
/// {@category Overlays}
class StreamlinePopover extends StatelessWidget {
  /// A popover with [content], opened by what [builder] builds.
  const StreamlinePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 320,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// Builds the button; call `anchor.toggle` to open and close the popover.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds the content; call `close` to close the popover.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The largest width.
  final double width;

  /// The edge of the button that the popover lines up with. Use the end for a
  /// button at the end of a page.
  final RawPopoverAlign align;

  /// Its style, over [StreamlineThemeData.popoverStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius`,
  /// `padding` and its effects ([StreamlineFinishStyle.asStyle],
  /// [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: align,
      gap: _placement.gap,
      margin: _placement.margin,
      matchAnchorWidth: _placement.matchAnchorWidth,
      maxWidth: _placement.maxWidth,
      preferredExtent: _placement.preferredExtent,
    ),
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _dressedPlate(
        context,
        [style, StreamlineTheme.of(context).popoverStyle],
        (part, look) => _Plate(
          look: look,
          animation: info.animation,
          above: info.side == RawPopoverSide.above,
          child: RawScrollingBody(
            minChildHeight: streamlineFieldRoom(context),
            child: AppContent.inked(part, look, content(context, info.close)),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('width', width))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.start,
        ),
      );
  }
}

/// A preview of what [child] names, as a person or a place, shown while the
/// pointer rests on it. A finger can't open it, so show nothing there that
/// isn't somewhere else too.
///
/// ```dart
/// StreamlineHoverCard(
///   card: (context) => const Text('Lisbon Santa Apolónia, platform 4'),
///   child: const Text('Santa Apolónia'),
/// )
/// ```
///
/// {@category Overlays}
class StreamlineHoverCard extends StatelessWidget {
  /// A card built by [card] for [child].
  const StreamlineHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 300,
    this.style,
  });

  /// Builds the content of the card.
  final WidgetBuilder card;

  /// What the card is about.
  final Widget child;

  /// The largest width.
  final double width;

  /// Its style, over [StreamlineThemeData.popoverStyle]. Uses the same as
  /// [StreamlinePopover.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _dressedPlate(
        context,
        [style, StreamlineTheme.of(context).popoverStyle],
        (part, look) => _Plate(
          look: look,
          animation: info.animation,
          above: info.side == RawPopoverSide.above,
          child: SingleChildScrollView(
            child: AppContent.inked(part, look, Builder(builder: card)),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// The handle at the top of a sheet, to drag it. A light under it shows the
/// keyboard focus.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) => SizedBox(
      height: 28,
      child: Center(
        child: SizedBox(
          width: 52,
          height: 12,
          child: MetalPart(
            states: states,
            reactive: false,
            paint: (c, s, v) {
              final m = Metal.of(context);
              final r = stadium(Offset.zero & s);
              if (v.focus > 0) m.footLamp(c, r, v.focus);
              final face = m.seat(c, r, depth: 0.7);
              if (v.focus > 0) m.rimLamp(c, r.inflate(1.5), face, v.focus);
              c.rrect(face, m.chromePaint(face.outerRect));
            },
          ),
        ),
      ),
    ),
  );
}

/// The heading of a sheet, with a close button at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.onClose});

  final Widget? title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final heading = title;
    final close = onClose;
    return Row(
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.title.copyWith(
                      color: theme.colors.ink,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    child: heading,
                  ),
                ),
        ),
        if (close != null) ...[
          const Gap(8),
          StreamlineIconButton(
            flat: true,
            small: true,
            icon: const StreamlineIcon(StreamlineIcons.close),
            semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
            onPressed: close,
          ),
        ],
      ],
    );
  }
}

Widget _sheetBody(
  BuildContext context, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> footer,
  ScrollController? scrollController,
  bool grip = false,
  bool expand = false,
}) {
  final theme = StreamlineTheme.of(context);
  return RawScrollingBody(
    controller: scrollController,
    expand: expand,
    minChildHeight: streamlineFieldRoom(context),
    top: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (grip) const _Grip() else const SizedBox(height: 20),
        if (title != null || onClose != null)
          _Heading(title: title, onClose: onClose),
      ],
    ),
    bottom: footer.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: 20),
            child: OverflowBar(
              spacing: 12,
              overflowSpacing: 12,
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              overflowDirection: VerticalDirection.up,
              children: AppContent.all(footer),
            ),
          ),
    child: Padding(
      padding: EdgeInsets.only(top: title != null || onClose != null ? 10 : 0),
      child: DefaultTextStyle.merge(
        style: theme.textTheme.body.copyWith(color: theme.colors.ink),
        child: child,
      ),
    ),
  );
}

/// Draws the surface of a sheet, whose chrome edge goes on past the [edges] of
/// the screen.
class _SheetPainter extends CustomPainter {
  _SheetPainter(this.m, this.radius, this.edges, {this.endsAtFoot = false});

  final Metal m;
  final double radius;
  final EdgeInsets edges;

  /// Whether nothing is drawn below the sheet, where it stands on a bar.
  final bool endsAtFoot;

  @override
  void paint(Canvas c, Size s) {
    final panel = Rect.fromLTRB(
      -edges.left,
      -edges.top,
      s.width + edges.right,
      s.height + edges.bottom,
    );
    if (endsAtFoot) {
      c.clipRect(Rect.fromLTRB(-_far, -_far, s.width + _far, s.height));
    }
    m.panel(c, rr(panel, radius), 3);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.m != m ||
      old.radius != radius ||
      old.edges != edges ||
      old.endsAtFoot != endsAtFoot;

  // Past any shadow.
  static const double _far = 1000;
}

/// A bottom sheet, which comes up from the bottom of the screen and has a
/// handle at its top. In a wide window it stands in the middle, without the
/// handle. Show one with [showStreamlineBottomSheet].
///
/// {@category Overlays}
class StreamlineSheet extends StatelessWidget {
  /// A sheet with [child].
  const StreamlineSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
    this.style,
  }) : _own = false;

  // The plate of another part, in that part's style: [child] is its words.
  const StreamlineSheet._own({required this.child})
    : title = null,
      footer = const [],
      onClose = null,
      scrollController = null,
      style = null,
      _own = true;

  final bool _own;

  /// The content of the sheet.
  final Widget child;

  /// Its heading.
  final Widget? title;

  /// Buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called by the close button beside the heading; null shows no close button.
  final VoidCallback? onClose;

  /// The scroll controller of the content, from a sheet that can be dragged.
  final ScrollController? scrollController;

  /// Its style, over [StreamlineThemeData.sheetStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle`, `borderRadius` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => _own
      ? _build(context)
      : dressed(
          context,
          [style, StreamlineTheme.of(context).sheetStyle],
          _build,
          ground: DressedGround.plate,
        );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final r = m.theme.shapes.dialog;
    final dialog = RawBottomSheetRoute.isDialogOf(context);
    return StreamlinePaint(
      painter: _SheetPainter(
        m,
        r,
        EdgeInsets.only(bottom: dialog ? 0 : r),
        endsAtFoot: !dialog,
      ),
      child: StreamlineSeat(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
          child: SafeArea(
            top: false,
            // The last key as far from the foot as the content from the
            // sides.
            minimum: const EdgeInsets.only(bottom: 22),
            child: _sheetBody(
              context,
              child: _own ? child : AppContent(child: child),
              title: title,
              onClose: onClose,
              footer: footer,
              scrollController: scrollController,
              grip: !dialog,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [StreamlineSheet] with what [builder] builds, over a darkened page.
/// Dragging it down, a press outside or Escape closes it. In a window at least
/// [dialogFrom] wide it stands in the middle, as a dialog; with null it is
/// always at the bottom.
///
/// {@category Overlays}
Future<T?> showStreamlineBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double maxWidth = 640,
  double? dialogFrom = 600,
}) {
  final theme = StreamlineTheme.of(context);
  final dressed = streamlineRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      // Clear of a phone's status bar, and over its navigation bar.
      useSafeArea: true,
      coversNavigationBar: true,
      dialogFrom: dialogFrom,
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => dressed(
        Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: StreamlineSheet(
              title: title,
              footer: footer,
              onClose: details.close,
              scrollController: details.scrollController,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A side sheet, which slides in from the end of the screen, or from its start.
/// Show one with [showStreamlineSideSheet].
///
/// {@category Overlays}
class StreamlineSideSheet extends StatelessWidget {
  /// A side sheet with [child].
  const StreamlineSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
    this.style,
  });

  /// The content of the sheet.
  final Widget child;

  /// Its heading.
  final Widget? title;

  /// Buttons at the bottom, the main one last.
  final List<Widget> footer;

  /// Called by the close button beside the heading; null shows no close button.
  final VoidCallback? onClose;

  /// The edge it slides in from.
  final RawSheetEdge edge;

  /// Its style, over [StreamlineThemeData.sheetStyle]. Uses the same as
  /// [StreamlineSheet.style].
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).sheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final r = m.theme.shapes.dialog;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final atLeft = (edge == RawSheetEdge.start) == ltr;
    return StreamlinePaint(
      painter: _SheetPainter(
        m,
        r,
        EdgeInsets.only(
          left: atLeft ? r : 0,
          right: atLeft ? 0 : r,
          top: r,
          bottom: r,
        ),
      ),
      child: StreamlineSeat(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 24),
            child: _sheetBody(
              context,
              child: AppContent(child: child),
              title: title,
              onClose: onClose,
              footer: footer,
              expand: true,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty('edge', edge));
  }
}

/// Shows a [StreamlineSideSheet] with what [builder] builds, over a darkened
/// page. It slides in from [edge].
///
/// {@category Overlays}
Future<T?> showStreamlineSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
}) {
  final theme = StreamlineTheme.of(context);
  final dressed = streamlineRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => dressed(
        StreamlineSideSheet(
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

/// One choice of a [StreamlineActionSheet].
///
/// {@category Overlays}
@immutable
class StreamlineSheetAction {
  /// A choice with [label] that calls [onPressed].
  const StreamlineSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final String label;

  /// Called when it is chosen.
  final VoidCallback onPressed;

  /// An icon before the text.
  final Widget? icon;

  /// Whether it destroys something. It is then a red button below the others.
  final bool isDestructiveAction;
}

/// A sheet with choices about one thing, from the bottom of the screen, and a
/// button to cancel. Show one with [showStreamlineActionSheet].
///
/// {@category Overlays}
class StreamlineActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const StreamlineActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The choices, in order; those that destroy something come last.
  final List<StreamlineSheetAction> actions;

  /// Called by the button to cancel; close the sheet here.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More about it, below the title.
  final Widget? message;

  /// The text of the button to cancel; null says it in the user's language.
  final Widget? cancelLabel;

  /// Its style, over [StreamlineThemeData.actionSheetStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).actionSheetStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final head = title;
    final more = message;
    final plain = [
      for (final a in actions)
        if (!a.isDestructiveAction) a,
    ];
    final stops = [
      for (final a in actions)
        if (a.isDestructiveAction) a,
    ];
    return StreamlineSheet._own(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null || more != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
              child: Column(
                children: [
                  if (head != null)
                    Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.label.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                        child: head,
                      ),
                    ),
                  if (more != null) ...[
                    const Gap(4),
                    DefaultTextStyle.merge(
                      style: theme.textTheme.small.copyWith(color: c.inkSoft),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      child: more,
                    ),
                  ],
                ],
              ),
            ),
          for (final a in plain) _SheetRow(action: a),
          for (final a in stops) ...[
            const Gap(10),
            StreamlineButton(
              isDestructiveAction: true,
              icon: a.icon,
              onPressed: a.onPressed,
              child: Text(a.label),
            ),
          ],
          const Gap(14),
          StreamlineButton(
            onPressed: onCancel,
            child: cancelLabel ?? Text(words.cancelButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// A choice in an action sheet. A light behind it shows the pointer and the
/// keyboard focus.
class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.action});

  final StreamlineSheetAction action;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: action.onPressed,
    builder: (context, states, _) {
      final m = Metal.of(context);
      final theme = m.theme;
      final c = theme.colors;
      final lit =
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.hovered);
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: MetalPart(
          states: states.difference({WidgetState.focused, WidgetState.hovered}),
          reactive: false,
          on: lit ? 1 : 0,
          onDuration: const Duration(milliseconds: 80),
          offDuration: const Duration(milliseconds: 150),
          onCurve: Curves.easeOut,
          travel: (v) => v.press,
          paint: (cv, s, v) =>
              m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v, lamp: v.on),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: IconTheme.merge(
              data: IconThemeData(color: c.ink, size: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (action.icon != null) ...[action.icon!, const Gap(10)],
                  Flexible(
                    child: Text(
                      action.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body.copyWith(color: c.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows a [StreamlineActionSheet] with [actions] at the bottom of the screen,
/// or in the middle of a window at least [dialogFrom] wide. The action the user
/// chose is called when the sheet has closed.
///
/// {@category Overlays}
Future<void> showStreamlineActionSheet({
  required BuildContext context,
  required List<StreamlineSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  double? dialogFrom = 600,
}) async {
  final theme = StreamlineTheme.of(context);
  final dressed = streamlineRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<StreamlineSheetAction>(
        RawBottomSheetRoute<StreamlineSheetAction>(
          // Clear of a phone's status bar, and over its navigation bar.
          useSafeArea: true,
          coversNavigationBar: true,
          dialogFrom: dialogFrom,
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => dressed(
            Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: StreamlineActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  actions: [
                    for (final a in actions)
                      StreamlineSheetAction(
                        a.label,
                        icon: a.icon,
                        isDestructiveAction: a.isDestructiveAction,
                        onPressed: () => Navigator.of(context).pop(a),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed();
}

/// A command in a [StreamlineCommandPalette].
///
/// {@category Overlays}
@immutable
class StreamlineCommand {
  /// A command with [label] that calls [onPressed].
  const StreamlineCommand({
    required this.label,
    this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// Its text, which the search finds.
  final String label;

  /// Called when chosen; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the text.
  final Widget? icon;

  /// The heading it is listed under.
  final String? group;

  /// Other words the search finds it by.
  final List<String> keywords;

  /// A keyboard shortcut after the text.
  final String? shortcut;

  RawCommand _raw() => RawCommand(
    label: label,
    leading: icon,
    onPressed: onPressed,
    group: group,
    keywords: keywords,
    shortcut: shortcut,
    enabled: onPressed != null,
  );
}

/// A search field over a list of commands. The arrow keys move through them and
/// Enter runs the one with the light behind it. Show one over the page with
/// [showStreamlineCommandPalette].
///
/// {@category Overlays}
class StreamlineCommandPalette extends StatelessWidget {
  /// A palette with [commands].
  const StreamlineCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
    this.style,
  });

  /// The commands, in order.
  final List<StreamlineCommand> commands;

  /// Shown while the search field is empty; null says "Search" in the user's
  /// language.
  final String? hintText;

  /// Called with the command the user chose.
  final ValueChanged<StreamlineCommand>? onSelected;

  /// Its style, over [StreamlineThemeData.commandPaletteStyle]. Uses
  /// `backgroundColor`, `foregroundColor`, `textStyle`, `borderRadius` and its
  /// effects ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(
    context,
    [style, StreamlineTheme.of(context).commandPaletteStyle],
    _build,
    ground: DressedGround.plate,
  );

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final raws = [for (final command in commands) command._raw()];
    final chosen = onSelected;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: _Plate(
        look: RawStyleOf([style, theme.commandPaletteStyle], const {}),
        radius: theme.shapes.card,
        padding: const EdgeInsets.all(12),
        child: RawCommandPalette(
          focusedByKeysOnly: true,
          commands: raws,
          autofocus: true,
          maxHeight: 360,
          onSelected: chosen == null
              ? null
              : (r) => chosen(commands[raws.indexOf(r)]),
          // A list longer than its room shades the edge it goes on past.
          layoutBuilder: (context, field, list) => RawScrollingBody(
            // A row at least; with less, the field scrolls away with the list.
            minChildHeight: MediaQuery.textScalerOf(context).scale(32) + 16,
            childMayScroll: true,
            top: field,
            child: RimScroll(
              clip: false,
              rowExtent: menuRowHeight,
              child: list,
            ),
          ),
          fieldBuilder: (context, field) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: AppContent(
              child: StreamlineSearchField(
                controller: field.controller,
                focusNode: field.focusNode,
                hintText:
                    hintText ??
                    RawWidgetsLocalizations.of(context).searchFieldLabel,
                onEditingComplete: field.submit,
              ),
            ),
          ),
          groupBuilder: (context, group) => Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
            child: legendOf(context, Text(group), m.engraved(size: 11)),
          ),
          itemBuilder: (context, command, states) => StreamlineMenuItem(
            label: command.label,
            states: states,
            highlighted:
                states.contains(WidgetState.selected) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused),
            icon: command.leading,
            shortcut: command.shortcut,
          ),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              RawWidgetsLocalizations.of(context).noResultsLabel,
              style: theme.textTheme.body.copyWith(color: c.inkSoft),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('commands', commands.length));
  }
}

/// Shows a [StreamlineCommandPalette] with [commands] near the top of the page.
/// The command the user chose runs when the palette has closed.
///
/// {@category Overlays}
Future<void> showStreamlineCommandPalette(
  BuildContext context, {
  required List<StreamlineCommand> commands,
  String? hintText,
}) async {
  final theme = StreamlineTheme.of(context);
  final reduce = rawReduceMotionOf(context);
  final dressed = streamlineRouteTheme(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<StreamlineCommand>(
        RawModalDialogRoute<StreamlineCommand>(
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) {
            Widget palette = StreamlineCommandPalette(
              commands: commands,
              hintText: hintText,
              onSelected: (c) => Navigator.of(context).pop(c),
            );
            if (!reduce) {
              palette = SlideTransition(
                position: details.animation.drive(
                  Tween(begin: const Offset(0, -0.04), end: Offset.zero),
                ),
                child: palette,
              );
            }
            return dressed(
              RawAboveKeyboard(
                child: SafeArea(
                  child: RawSteadyAlign(
                    alignment: const Alignment(0, -0.6),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: palette,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
  chosen?.onPressed?.call();
}

/// A step of a [StreamlineTour]: a card beside [target], or in the middle of
/// the page when that is null.
///
/// {@category Overlays}
@immutable
class StreamlineTourStep {
  /// A step with [title].
  const StreamlineTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the widget it is about; null puts the card in the middle of the
  /// page.
  final GlobalKey? target;

  /// The title of the card.
  final Widget title;

  /// The text of the card.
  final Widget? body;

  /// The name of the step for a screen reader.
  final String? semanticLabel;

  /// The side of the target the card stands on.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// A guided tour of [child]. Each step darkens the page except for one widget
/// and shows a card beside it, with buttons to go back, go on or skip the rest.
///
/// ```dart
/// StreamlineTour(
///   steps: [
///     StreamlineTourStep(target: searchKey, title: const Text('Find a train')),
///     StreamlineTourStep(target: ticketsKey, title: const Text('Your tickets')),
///   ],
///   step: step,
///   onStepChanged: (s) => setState(() => step = s),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class StreamlineTour extends StatelessWidget {
  /// A tour with [steps] over [child], at [step].
  const StreamlineTour({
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
  final List<StreamlineTourStep> steps;

  /// The index of the current step; null closes the tour.
  final int? step;

  /// Called with the step to go to, or with null to close the tour.
  final ValueChanged<int?> onStepChanged;

  /// The page the tour is about.
  final Widget child;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the rest.
  final VoidCallback? onSkip;

  /// Its style, over [StreamlineThemeData.tourStyle]. Uses `backgroundColor`,
  /// `foregroundColor`, `textStyle`, `borderRadius`, `padding` and its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            padding: const EdgeInsets.all(6),
            radius: theme.shapes.field,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: const RawMotion.spring(dampingRatio: 1, stiffness: 1400),
      barrierBuilder: (context, hole, radius) => StreamlinePaint(
        size: Size.infinite,
        painter: _Scrim(theme.colors.scrim, hole, radius),
      ),
      cardBuilder: (context, details) => StreamlineTheme(
        data: theme,
        child: _dressedPlate(
          context,
          [style, theme.tourStyle],
          (_, look) => _TourCard(
            step: steps[details.step],
            details: details,
            look: look,
          ),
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
      ..add(IntProperty('step', step));
  }
}

class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h != null) {
      path
        ..addRRect(RRect.fromRectAndRadius(h, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    required this.step,
    required this.details,
    required this.look,
  });

  final RawStyleOf look;

  final StreamlineTourStep step;
  final RawTourDetails details;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final body = step.body;
    final back = details.back;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: _Plate(
        look: look,
        animation: details.animation,
        above: details.side == RawPopoverSide.above,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            legendOf(context, Text(details.stepLabel), m.engraved(size: 11)),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: theme.textTheme.title.copyWith(color: c.ink),
                maxLines: 3,
                child: step.title,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.inkSoft),
                maxLines: 8,
                child: body,
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!details.isLast)
                  StreamlineButton.text(
                    onPressed: details.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                if (back != null)
                  StreamlineButton(
                    key: const ValueKey('back'),
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                StreamlineButton.primary(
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
