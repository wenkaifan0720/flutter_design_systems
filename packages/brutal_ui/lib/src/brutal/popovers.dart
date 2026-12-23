/// Brutal's anchored and edge surfaces: a popover, a hover card and a
/// on the foundation's anchored overlay, a tooltip on its tooltip; a side
/// sheet on its side sheet route; and an action sheet on the look's bottom
/// sheet.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'lists.dart';
import 'overlays.dart';
import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/on_ink.dart';
import 'shared/slot.dart';

/// A raised ruled box: the popover's and the hover card's. Reads [style]'s
/// `fill`, `edge`, `foreground`, `padding` and `textStyle`, then
/// [BrutalThemeData.popoverStyle]'s.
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
      child: Padding(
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

/// A raised box of anything, dropped from what [builder] draws when it
/// calls `toggle`: focus moves into it and Tab stays there; Escape or a
/// press outside closes it, and focus goes back.
///
/// Its box reads [style]'s `fill`, `edge`, `foreground`, `padding` and
/// `textStyle`, then [BrutalThemeData.popoverStyle]'s.
///
/// ```dart
/// BrutalPopover(builder: (context, toggle, open) => BrutalButton(onPressed: toggle, child: const Text('Share')), content: (context, close) => BrutalButton(onPressed: close, child: const Text('Copy the link')))
/// ```
class BrutalPopover extends StatelessWidget {
  /// A popover over [content], opened from [builder]'s anchor.
  const BrutalPopover({
    super.key,
    required this.builder,
    required this.content,
    this.width = 320,
    this.semanticLabel,
    this.style,
  });

  /// The anchor; `toggle` opens and closes it, `open` says whether it is.
  final Widget Function(BuildContext context, VoidCallback toggle, bool open)
  builder;

  /// What it holds; `close` closes it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// The widest it goes.
  final double width;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its box's style, over [BrutalThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
    semanticLabel: semanticLabel,
    placement: const RawPopoverPlacement(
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

/// A raised box shown while the pointer rests on [child] (or the keyboard
/// is on it, or after a long press): a preview of a person or a place.
/// Focus stays on [child]; what it shows must also be reachable another
/// way, as a screen reader never opens it.
///
/// Its box reads [style] as [BrutalPopover]'s does, then
/// [BrutalThemeData.popoverStyle]'s.
///
/// ```dart
/// BrutalHoverCard(content: (context) => const Text('A warehouse on the river, 400 standing'), child: BrutalLink(Text('The Shed'), onPressed: open))
/// ```
class BrutalHoverCard extends StatelessWidget {
  /// A hover card of [content] on [child].
  const BrutalHoverCard({
    super.key,
    required this.child,
    required this.content,
    this.width = 300,
    this.style,
  });

  /// The anchor.
  final Widget child;

  /// What it shows.
  final WidgetBuilder content;

  /// The widest it goes.
  final double width;

  /// Its box's style, over [BrutalThemeData.popoverStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: RawMotion.spring(
      dampingRatio: BrutalTheme.of(context).motion.overlaySpring.dampingRatio,
      stiffness: BrutalTheme.of(context).motion.overlaySpring.stiffness,
    ),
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A short label on a text-coloured slab over [child] (below it where there is no
/// space above), on Flutter's [RawTooltip]: it shows after a pointer rests
/// on [child] half a second, at once when the keys bring the focus there,
/// or after a long press. The pointer may move onto it, Escape hides it,
/// and it goes as the pointer or the focus leaves. A screen reader hears
/// [message] as [child]'s tooltip.
///
/// Reads [style]'s `fill` (the slab), `foreground`, `padding` and
/// `textStyle`, then [BrutalThemeData.tooltipStyle]'s.
///
/// ```dart
/// BrutalTooltip(message: 'Doors open at 19:30', child: const Text('19:30'))
/// ```
class BrutalTooltip extends StatelessWidget {
  /// [child] explained by [message].
  const BrutalTooltip({
    super.key,
    required this.message,
    required this.child,
    this.style,
  });

  /// The label.
  final String message;

  /// What it explains.
  final Widget child;

  /// Its style, over [BrutalThemeData.tooltipStyle].
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tooltipStyle], const {});
    return MergeSemantics(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: const Duration(milliseconds: 500),
          positionDelegate: positionDelegate,
          animationStyle: _TipFade.life,
          tooltipBuilder: (context, animation) => _TipFade(
            showing: animation,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: layered.boxOf(const BoxConstraints(maxWidth: 240)),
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

/// A tip's fade on ui_core's effects spring, following [RawTooltip]'s
/// animation: in as it starts forward, out as it starts back.
class _TipFade extends StatefulWidget {
  const _TipFade({required this.showing, required this.child});

  /// How long the [RawTooltip] keeps a hidden tip in the overlay: longer
  /// than the spring takes to fade it out (about 230 ms).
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

/// Opens a panel the full height of the screen from its end edge (start,
/// with [fromStart]) under the look's scrim: a title row with a square
/// close cell, a rule, then [builder]'s content, scrolling. A drag toward
/// the edge, Escape or a press on the scrim closes it.
///
/// Its panel reads [style]'s `fill`, `edge`, `foreground`, `padding` (round
/// the content) and `textStyle` (the title), then
/// [BrutalThemeData.sideSheetStyle]'s.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `borderRadius`, `corners`, `padding`, `textStyle`, `depth`,
/// `shadows`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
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
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: fromStart ? RawSheetEdge.start : RawSheetEdge.end,
      width: width,
      barrierColor: theme.colors.scrim,
      barrierLabel: words.modalBarrierDismissLabel,
      semanticLabel: title,
      builder: (context, sheet) => BrutalTheme(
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
                          child: CustomPaint(
                            foregroundPainter: brutalCellMark(
                              states,
                              focus: ink,
                              ink: ink,
                            ),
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

/// One choice in an action sheet.
@immutable
class BrutalSheetAction<T> {
  /// A choice reading [label] that answers [value].
  const BrutalSheetAction({
    required this.label,
    required this.value,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// What it says.
  final Widget label;

  /// What the sheet answers when it is chosen.
  final T value;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it destroys: drawn in the danger colour.
  final bool isDestructiveAction;
}

/// Asks for one of [actions] from a sheet at the foot of the screen (a
/// framed box from 600 wide): [message] over the choices, stacked on rules
/// in one box, and a cancel button under them ([cancelLabel]; null says the
/// reader's word, [RawWidgetsLocalizations.cancelButtonLabel]). Answers the
/// chosen action's value, or null when cancelled.
///
/// Its rows read [style]'s `fill` (the box), `edge` (its rules),
/// `foreground` (in each row's states), `padding`, `minimumSize` (a row's
/// height), `textStyle` and `iconSize`, then
/// [BrutalThemeData.actionSheetStyle]'s; the sheet round them is a
/// [BrutalSheet] with the [title] and a close cell.
///
/// [style] reads only `fill`, `foreground`, `iconColor`, `edge`, `side`,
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
}) => showBrutalSheet<T>(
  context: context,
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
                          child: CustomPaint(
                            foregroundPainter: brutalCellMark(
                              states,
                              focus: ink,
                              ink: ink,
                            ),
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

/// One step of a [BrutalTour]: the part it points at and what its card says.
@immutable
class BrutalTourStep {
  /// A step pointing at [target]; with none its card stands in the middle of
  /// the screen (a welcome, a last word).
  const BrutalTourStep({
    this.target,
    required this.title,
    required this.body,
    this.media,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The key of the part the step points at; null: no part.
  final GlobalKey? target;

  /// What the step is about: its card's title, and the name a screen reader
  /// hears with the step's place ("Search, Step 1 of 3").
  final String title;

  /// What the card says.
  final String body;

  /// A picture over the title; null: none.
  final Widget? media;

  /// The side of the target the card stands on; it flips to the other side
  /// when that one lacks room.
  final RawPopoverSide side;

  /// Whether the target takes pointers through the spotlight.
  final bool targetInteractive;
}

/// A tour: walks a person through a screen a step at a time, each part it points at cut out of the dim
/// in a square spotlight ruled round like every box, and the popover's
/// raised box beside it with the step's place, its title and words, and Skip,
/// Back and Next as Brutal's text button, button and filled button.
///
/// [step] is the step shown, null for none: the page holds it, as a tab
/// bar's index. Next moves on and finishes on the last step ([onFinish]),
/// Back returns a step, Skip or Escape ends the tour early ([onSkip]); each
/// calls [onStepChanged] with the step to show, null when it ends. The
/// target is scrolled into view and followed through scrolls and resizes;
/// the card stands beside it on [BrutalTourStep.side], flipping when that
/// side lacks room, mirrored right to left. Focus moves into the card on
/// Next, Tab stays inside it, and returns to where it was when the tour
/// ends; each step is announced with its title and its place, and the
/// screen behind is hidden from a screen reader.
///
/// ```dart
/// BrutalTour(steps: [BrutalTourStep(target: searchKey, title: 'Search', body: 'Find any task by its words.')], step: step, onStepChanged: (s) => setState(() => step = s), child: page)
/// ```
class BrutalTour extends StatelessWidget {
  /// A tour of [child] through [steps], at [step].
  const BrutalTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<BrutalTourStep> steps;

  /// The step shown; null: no tour.
  final int? step;

  /// Called with the step to show next; null when the tour ends.
  final ValueChanged<int?> onStepChanged;

  /// Called when Done ends the tour on its last step.
  final VoidCallback? onFinish;

  /// Called when Skip or Escape ends the tour early.
  final VoidCallback? onSkip;

  /// The screen the tour walks.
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
      cardBuilder: (context, tour) =>
          _TourCard(step: steps[tour.step], tour: tour),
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
