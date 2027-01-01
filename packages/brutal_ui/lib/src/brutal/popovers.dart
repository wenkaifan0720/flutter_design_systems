/// [BrutalPopover], [BrutalHoverCard], [BrutalTooltip], [showBrutalSideSheet],
/// [showBrutalActionSheet] and [BrutalTour].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'lists.dart';
import 'overlays.dart';
import 'route_theme.dart';
import 'shared/field_room.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/on_ink.dart';
import 'shared/slot.dart';

/// The box of a popover or a hover card, with the style of
/// [BrutalThemeData.popoverStyle].
Widget _box(
  BuildContext context,
  double width,
  BrutalStyle? style,
  Widget child,
) {
  final theme = BrutalTheme.of(context);
  final c = theme.colors;
  final layered = RawStyleOf([style, theme.popoverStyle], const {});
  final face = layered.on(
    BrutalSurfaceDecoration(
      fill: c.surface,
      border: theme.ruleColor,
      foreground: c.foreground,
      shadow: theme.shadowColor,
    ),
  );
  return ConstrainedBox(
    constraints: layered.boxOf(BoxConstraints(maxWidth: width)),
    child: BrutalSurface(
      decoration: face,
      clipBehavior: Clip.antiAlias,
      child: RawScrollingBody(
        childMayScroll: true,
        minChildHeight: brutalFieldRoom(context),
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.all(BrutalSpacing.regular),
        child: DefaultTextStyle.merge(
          style: layered.text(
            theme.textTheme.body.copyWith(color: face.foreground),
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// A box with any content that opens from a button. [builder] builds the
/// button, with a function that opens and closes the box.
///
/// The keyboard focus goes into the box and stays there. Escape or a tap
/// outside closes it, and the focus goes back.
///
/// ```dart
/// BrutalPopover(builder: (context, toggle, open) => BrutalButton(onPressed: toggle, child: const Text('Share')), content: (context, close) => BrutalButton(onPressed: close, child: const Text('Copy the link')))
/// ```
class BrutalPopover extends StatelessWidget {
  /// A box with [content] that opens from the button of [builder].
  const BrutalPopover({
    super.key,
    required this.builder,
    required this.content,
    this.width = 320,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// Builds the button, with a function that opens and closes the box and
  /// whether it is open.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// Builds the content, with a function that closes the box.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The greatest width.
  final double width;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether the box lines up with the end of the button instead of its start.
  final bool alignEnd;

  /// The style of the box, over [BrutalThemeData.popoverStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `foregroundColor`, `padding` and
  /// `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: BrutalSpacing.small,
      margin: BrutalSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) =>
        builder(context, anchor.toggle, anchor.isOpen),
    overlayBuilder: (context, info) => brutalOnPage(
      context,
      (context) => FadeTransition(
        opacity: info.animation,
        child: _box(context, width, style, content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, VoidCallback close)
        >.has('content', content),
      )
      ..add(DoubleProperty('width', width))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A box that is shown while the pointer is over [child], while it has the
/// keyboard focus, or after a long press, such as a preview of a person.
///
/// A screen reader never opens it, so its content must be found in another
/// place too. To open it with a tap, call `open` of the [controller].
///
/// ```dart
/// BrutalHoverCard(content: (context) => const Text('A warehouse on the river, 400 standing'), child: BrutalLink(Text('The Shed'), onPressed: open))
/// ```
class BrutalHoverCard extends StatelessWidget {
  /// A box with [content] for [child].
  const BrutalHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 300,
    this.controller,
    this.style,
  });

  /// What the box is about.
  final Widget child;

  /// Builds the content.
  final WidgetBuilder content;

  /// The greatest width.
  final double width;

  /// Opens and closes the box from outside, as with a tap on a phone; null uses
  /// one of its own.
  final MenuController? controller;

  /// The style of the box, over [BrutalThemeData.popoverStyle], as that of a
  /// [BrutalPopover].
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
    controller: controller,
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: const RawPopoverPlacement(
      gap: BrutalSpacing.small,
      margin: BrutalSpacing.small,
      matchAnchorWidth: false,
    ),
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => brutalOnPage(
      context,
      (context) => FadeTransition(
        opacity: info.animation,
        child: ExcludeSemantics(
          child: _box(context, width, style, Builder(builder: content)),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<WidgetBuilder>.has('content', content))
      ..add(DoubleProperty('width', width))
      ..add(
        DiagnosticsProperty<MenuController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A short text above [child], or below it when there is no room above.
///
/// It is shown when the pointer has been over [child] for half a second, when
/// [child] gets the keyboard focus, or after a long press. Escape hides it. A
/// screen reader reads it with [child].
///
/// ```dart
/// BrutalTooltip(message: 'Doors open at 19:30', child: const Text('19:30'))
/// ```
class BrutalTooltip extends StatelessWidget {
  /// A tooltip for [child].
  const BrutalTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
  });

  /// The text.
  final String message;

  /// What the text explains.
  final Widget child;

  /// Its style, over [BrutalThemeData.tooltipStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    // A toast's key stands over the app's navigator, with no overlay to show a
    // slab in: a screen reader alone hears the message.
    if (Overlay.maybeOf(context) == null) {
      return RawTooltipSemantics(
        child: Semantics(tooltip: message, child: child),
      );
    }
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          ignorePointer: true,
          animationStyle: _TipFade.life,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: _TipFade(
              showing: animation,
              child: ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: layered.boxOf(
                    const BoxConstraints(maxWidth: 240),
                  ),
                  child: ColoredBox(
                    color: layered.backgroundColor ?? c.foreground,
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          const EdgeInsets.symmetric(
                            horizontal: BrutalSpacing.small,
                            vertical: 6,
                          ),
                      child: Text(
                        message,
                        style: layered.text(
                          theme.textTheme.caption.copyWith(
                            color:
                                layered.foregroundColor ??
                                c.onColor(
                                  layered.backgroundColor ?? c.foreground,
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

  // Above the child and centred on it, 6 from it, a gutter in from the
  // screen's edges; below it where two lines of a tip do not fit above.
  static const RawPopoverPlacement _placement = RawPopoverPlacement(
    side: RawPopoverSide.above,
    align: RawPopoverAlign.center,
    gap: 6,
    margin: BrutalSpacing.small,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('message', message))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Lets the tooltip appear and go gradually.
class _TipFade extends StatefulWidget {
  const _TipFade({required this.showing, required this.child});

  /// How long a hidden tooltip stays there: longer than it takes to go, about
  /// 230 ms.
  static const AnimationStyle life = AnimationStyle(
    duration: Duration(milliseconds: 150),
    reverseDuration: Duration(milliseconds: 300),
  );

  final Animation<double> showing;
  final Widget child;

  @override
  State<_TipFade> createState() => _TipFadeState();
}

class _TipFadeState extends State<_TipFade>
    with SingleTickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController(vsync: this);
  bool? _shown;

  @override
  void initState() {
    super.initState();
    widget.showing.addStatusListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow(widget.showing.status);
  }

  @override
  void didUpdateWidget(_TipFade old) {
    super.didUpdateWidget(old);
    if (old.showing != widget.showing) {
      old.showing.removeStatusListener(_follow);
      widget.showing.addStatusListener(_follow);
      _follow(widget.showing.status);
    }
  }

  @override
  void dispose() {
    widget.showing.removeStatusListener(_follow);
    _opacity.dispose();
    super.dispose();
  }

  void _follow(AnimationStatus status) {
    final shown = status.isForwardOrCompleted;
    if (shown == _shown) return;
    _shown = shown;
    _opacity.springTo(
      shown ? 1 : 0,
      RawMotionPolicy.of(context).effects(dampingRatio: 1, stiffness: 1600),
    );
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

/// Opens a sheet at the end of the screen, or at the start with [fromStart], as
/// high as the screen: a [title] with a close button, a line, and the content
/// of [builder], which scrolls.
///
/// A drag towards the edge, Escape or a tap outside closes it.
///
/// [style] stands over [BrutalThemeData.sideSheetStyle]. It uses only
/// `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `textStyle` for the title,
/// `depth`, `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
///
/// ```dart
/// showBrutalSideSheet<void>(context: context, title: 'Filters', builder: (context) => filters)
/// ```
Future<T?> showBrutalSideSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  double width = 380,
  bool fromStart = false,
  BrutalStyle? style,
}) {
  final theme = BrutalTheme.of(context);
  final words = RawWidgetsLocalizations.of(context);
  final dressed = brutalRouteTheme(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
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
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final pad = MediaQuery.paddingOf(context);
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.sideSheetStyle], const {});
    final edge = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final ink0 = layered.foregroundColor ?? c.foreground;
    final rule = BorderSide(color: edge, width: theme.borderWidth);
    final onEnd = sheet.side == AxisDirection.right
        ? Directionality.of(context) == TextDirection.ltr
        : Directionality.of(context) == TextDirection.rtl;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: layered.backgroundColor ?? c.surface,
        border: BorderDirectional(
          start: onEnd ? rule : BorderSide.none,
          end: onEnd ? BorderSide.none : rule,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 56,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: BrutalSpacing.large,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: layered.text(
                              theme.textTheme.title.copyWith(color: ink0),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  BrutalRule(vertical: true, color: edge),
                  SizedBox(
                    width: 56,
                    child: RawButton(
                      onPressed: sheet.close,
                      semanticLabel: words.closeButtonLabel,
                      builder: (context, states, _) {
                        final lit = states.contains(WidgetState.pressed);
                        final ink = lit ? c.paper : ink0;
                        return AnimatedBrutalSurface(
                          motion: BrutalTheme.of(context).motion.color,
                          decoration: layered.form(
                            BrutalSurfaceDecoration(
                              fill: lit
                                  ? c.foreground
                                  : c.foreground.withValues(alpha: 0),
                              border: c.foreground.withValues(alpha: 0),
                              foreground: ink,
                              borderWidth: 0,
                            ),
                          ),
                          child: BrutalCellMark(
                            states,
                            focus: ink,
                            ink: ink,
                            child: Center(
                              child: brutalGlyph(
                                context,
                                RawGlyph.close,
                                size: 24,
                                color: ink,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            BrutalRule(color: edge),
            Expanded(
              child: SingleChildScrollView(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(BrutalSpacing.large),
                child: DefaultTextStyle.merge(
                  style: theme.textTheme.body.copyWith(color: ink0),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A choice of [showBrutalActionSheet].
@immutable
class BrutalSheetAction<T> {
  /// A choice with a [label] and its [value].
  const BrutalSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final Widget label;

  /// What the sheet returns when this is chosen.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether the choice destroys something. Its text then has the danger
  /// colour.
  final bool isDestructiveAction;
}

/// Asks the user to choose one of [actions], in a sheet at the bottom of a
/// phone or in the middle of a window of [dialogFrom] or wider. It returns the
/// value of the choice, or null when the user cancels.
///
/// [message] stands above the choices and a cancel button below them
/// ([cancelLabel]; null uses "Cancel" in the user's language).
///
/// [style] is for the rows, over [BrutalThemeData.actionSheetStyle]. It uses
/// only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`, `textStyle`,
/// `iconSize`, `mouseCursor`, `depth`, `shadows`, `motion`, `backgroundBuilder`
/// and `foregroundBuilder`.
///
/// ```dart
/// final pick = await showBrutalActionSheet<String>(context: context, title: 'This ticket', actions: [BrutalSheetAction(label: Text('Transfer'), value: 'transfer')]);
/// ```
Future<T?> showBrutalActionSheet<T>({
  required BuildContext context,
  required String title,
  required List<BrutalSheetAction<T>> actions,
  String? message,
  String? cancelLabel,
  BrutalStyle? style,
  double? dialogFrom = 600,
}) => showBrutalSheet<T>(
  context: context,
  dialogFrom: dialogFrom,
  builder: (context) => BrutalSheet(
    title: Text(title),
    onClose: () => Navigator.of(context).maybePop(),
    child: Builder(
      builder: (context) {
        final theme = BrutalTheme.of(context);
        final c = theme.colors;
        final layers = [style, theme.actionSheetStyle];
        final box = RawStyleOf(layers, const {});
        final edge = box.side?.color ?? box.sideColor ?? theme.ruleColor;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message != null) ...[
              Text(message, style: theme.textTheme.secondary),
              const SizedBox(height: BrutalSpacing.regular),
            ],
            BrutalSurface(
              decoration: box.form(
                BrutalSurfaceDecoration(
                  fill: box.backgroundColor ?? c.surface,
                  border: edge,
                  foreground: c.foreground,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (i, a) in actions.indexed) ...[
                    if (i > 0) BrutalRule(color: edge),
                    RawButton(
                      mouseCursor: brutalCursor(layers),
                      onPressed: () => Navigator.of(context).pop(a.value),
                      semanticLabel: brutalTextOf(a.label),
                      builder: (context, states, _) {
                        final layered = RawStyleOf(layers, states);
                        final lit = states.contains(WidgetState.pressed);
                        final tone = a.isDestructiveAction
                            ? c.danger
                            : c.foreground;
                        final ink =
                            layered.foregroundColor ??
                            (lit ? c.onColor(tone) : tone);
                        return AnimatedBrutalSurface(
                          motion: BrutalTheme.of(context).motion.color,
                          decoration: layered.form(
                            BrutalSurfaceDecoration(
                              fill: lit ? tone : tone.withValues(alpha: 0),
                              border: tone.withValues(alpha: 0),
                              foreground: ink,
                              borderWidth: 0,
                            ),
                          ),
                          child: BrutalCellMark(
                            states,
                            focus: ink,
                            ink: ink,
                            child: SizedBox(
                              height:
                                  layered.minimumSize?.height ??
                                  theme.controlHeight + 8,
                              child: Padding(
                                padding:
                                    layered.padding(
                                      Directionality.of(context),
                                    ) ??
                                    const EdgeInsets.symmetric(
                                      horizontal: BrutalSpacing.regular,
                                    ),
                                child: Row(
                                  children: [
                                    if (a.icon != null) ...[
                                      BrutalGlyphSlot(
                                        a.icon!,
                                        size: layered.iconSize ?? 20,
                                        color: ink,
                                      ),
                                      const SizedBox(
                                        width: BrutalSpacing.medium,
                                      ),
                                    ],
                                    Expanded(
                                      child: brutalSlot(
                                        a.label,
                                        layered.text(
                                          theme.textTheme.label.copyWith(
                                            color: ink,
                                          ),
                                        ),
                                        (w, s) => Text(w, style: s),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: BrutalSpacing.regular),
            BrutalButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                cancelLabel ??
                    RawWidgetsLocalizations.of(context).cancelButtonLabel,
              ),
            ),
          ],
        );
      },
    ),
  ),
);

// ---------------------------------------------------------------------------
// Tour
// ---------------------------------------------------------------------------

/// A step of a [BrutalTour].
@immutable
class BrutalTourStep {
  /// A step about [target]. Without one the box stands in the middle of the
  /// screen, as for a welcome.
  const BrutalTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of what the step is about; null for none.
  final GlobalKey? target;

  /// The title, which a screen reader reads with the number of the step.
  final String title;

  /// The text.
  final String body;

  /// A picture above the title.
  final Widget? media;

  /// The side of the target where the box stands. It changes when there is no
  /// room.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// A tour that explains a page step by step. The rest of the page gets darker,
/// and a box beside each target has a title, a text and the buttons Skip, Back
/// and Next.
///
/// Your app holds the current [step], and null shows no tour. [onStepChanged]
/// is called with the next one, [onFinish] after the last, and [onSkip] when
/// the user skips the tour or presses Escape.
///
/// The page scrolls to each target. The keyboard focus stays in the box until
/// the tour ends.
///
/// ```dart
/// BrutalTour(steps: [BrutalTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class BrutalTour extends StatelessWidget {
  /// A tour of [child].
  const BrutalTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in their order.
  final List<BrutalTourStep> steps;

  /// The index of the step shown; null for no tour.
  final int? step;

  /// Called with the index of the next step, or with null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when the user finishes the last step.
  final VoidCallback? onFinish;

  /// Called when the user skips the tour or presses Escape.
  final VoidCallback? onSkip;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.title,
            placement: RawPopoverPlacement(
              side: s.side,
              gap: BrutalSpacing.small,
              margin: BrutalSpacing.small,
            ),
            padding: const EdgeInsets.all(BrutalSpacing.small),
            radius: 0,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      motion: RawMotion.spring(
        dampingRatio: theme.motion.overlaySpring.dampingRatio,
        stiffness: theme.motion.overlaySpring.stiffness,
      ),
      barrierBuilder: (context, hole, radius) => Stack(
        fit: StackFit.expand,
        children: [
          RawTourBarrier(hole: hole, radius: radius, color: c.scrim),
          // The spotlight ruled round, as every box is.
          if (hole != null)
            Positioned.fromRect(
              rect: hole,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: theme.ruleColor,
                    width: theme.borderWidth,
                  ),
                ),
              ),
            ),
        ],
      ),
      cardBuilder: (context, tour) => FadeTransition(
        opacity: tour.animation,
        child: _TourCard(step: steps[tour.step], tour: tour),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalTourStep>('steps', steps))
      ..add(IntProperty('step', step, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onStepChanged',
          onStepChanged,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onFinish', onFinish))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onSkip', onSkip));
  }
}

// The widest a tour's card stands.
const double _tourWidth = 320;

// A step's card: the popover's raised box, its rule and hard shadow, holding
// the step's place, its title and words, and its buttons.
class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.tour});

  final BrutalTourStep step;
  final RawTourDetails tour;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In a short window the words scroll, the buttons stay in view.
        Flexible(
          child: SingleChildScrollView(
            // Each step starts at its top.
            key: ValueKey(tour.step),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tour.stepLabel,
                  style: theme.textTheme.caption.copyWith(color: c.textMuted),
                ),
                const SizedBox(height: BrutalSpacing.tight),
                if (step.media case final media?) ...[
                  media,
                  const SizedBox(height: BrutalSpacing.small),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    step.title,
                    style: theme.textTheme.title.copyWith(color: c.foreground),
                  ),
                ),
                const SizedBox(height: BrutalSpacing.tight),
                Text(
                  step.body,
                  style: theme.textTheme.body.copyWith(color: c.foreground),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: BrutalSpacing.regular),
        // Skip (not on the last step), Back (from the second), and Next or
        // Done, which takes the first focus. Keyed, so the focus stays on
        // Next as Back appears before it.
        Wrap(
          alignment: WrapAlignment.end,
          spacing: BrutalSpacing.small,
          runSpacing: BrutalSpacing.small,
          children: [
            if (!tour.isLast)
              BrutalButton.text(
                key: const ValueKey('skip'),
                onPressed: tour.skip,
                child: Text(words.tourSkipButtonLabel),
              ),
            if (tour.back case final back?)
              BrutalButton(
                key: const ValueKey('back'),
                onPressed: back,
                child: Text(words.backButtonTooltip),
              ),
            BrutalButton.filled(
              key: const ValueKey('next'),
              autofocus: true,
              onPressed: tour.next,
              child: Text(
                tour.isLast ? words.doneButtonLabel : words.tourNextButtonLabel,
              ),
            ),
          ],
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth < _tourWidth ? box.maxWidth : _tourWidth;
        return _box(context, width, null, content);
      },
    );
  }
}
