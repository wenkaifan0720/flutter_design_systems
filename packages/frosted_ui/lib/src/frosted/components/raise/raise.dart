import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show RenderMergeSemantics, SemanticsConfiguration, SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/soft_routes.dart';
import '../../parts/styled.dart';
import '../../theme.dart';
import '../glass.dart';
import '../host.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';
import '../sheet.dart';
import '../toast.dart';
import '../../parts/words.dart';

/// Raises [builder]'s dialog (a [FrostedDialog], or any card of the
/// page's) over the whole app, as `showDialog` does: centred over the scrim,
/// the caller's themes riding along; a tap on the scrim (when
/// [barrierDismissible]), the system back or Escape dismisses it, and focus
/// returns to what opened it. Completes with the value the dialog pops
/// with: null when dismissed. Grows in on ui_core's dialog spring (a cut
/// under Reduce Motion) while the page under it dims and softens, as
/// [FrostedDialog.show]'s does.
///
/// ```dart
/// final ok = await showFrostedDialog<bool>(context, builder: (context) => FrostedDialog(title: Text('Delete this note?'), confirmLabel: Text('Delete'), cancelLabel: Text('Cancel'), isDestructiveAction: true, onConfirm: () => Navigator.pop(context, true), onCancel: () => Navigator.pop(context, false)));
/// ```
Future<T?> showFrostedDialog<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) => frostedRaiseCard(
  context,
  builder: builder,
  barrierDismissible: barrierDismissible,
);

/// [showFrostedDialog] with [margin] for the room round the card (24 at every
/// side), asked where the window is known. Plumbing of the pickers.
Future<T?> frostedRaiseCard<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  EdgeInsets Function(BuildContext context)? margin,
}) {
  final t = context.frostedTheme;
  final navigator = FrostedHost.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    FrostedSoftDialogRoute<T>(
      soften: frostedOpaqueAt(context) ? 0 : t.materials.soften,
      barrierDismissible: barrierDismissible,
      barrierLabel: RawWidgetsLocalizations.of(context).scrimLabel,
      barrierColor: t.materials.scrim,
      builder: (dialogContext) => themes.wrap(
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: SafeArea(
            child: Center(
              child: Builder(
                builder: (context) => Padding(
                  padding:
                      margin?.call(context) ??
                      const EdgeInsets.all(FrostedChromeMetrics.dialogEdge),
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Opens a [FrostedMenu] of [items] under the control [context] belongs to
/// ([anchor] widens the box it drops from), as `showMenu` does, and
/// completes with the chosen value: null when dismissed (a tap outside,
/// the system back, Escape). The same as [FrostedMenu.show].
///
/// ```dart
/// Builder(builder: (anchor) => FrostedIconButton(Icon(FrostedGlyphs.more), semanticLabel: 'More', onPressed: () async { final v = await showFrostedMenu<String>(anchor, items: const [FrostedMenuItem('rename', Text('Rename')), FrostedMenuItem('delete', Text('Delete'))]); }))
/// ```
Future<T?> showFrostedMenu<T>(
  BuildContext context, {
  required List<FrostedMenuItem<T>> items,
  BuildContext? anchor,
  String? title,
  String? label,
}) => FrostedMenu.show<T>(
  context,
  items: items,
  anchor: anchor,
  title: title,
  semanticLabel: label,
);

/// Shows [message] as a [FrostedSnackBar] over the page for a few seconds,
/// replacing one still showing, as `ScaffoldMessenger.showSnackBar` does.
/// The same as [FrostedToast.show].
///
/// ```dart
/// showFrostedSnackBar(context, Text('Saved to Drafts'), actionLabel: Text('Undo'), onAction: undo);
/// ```
void showFrostedSnackBar(
  BuildContext context,
  Widget message, {
  Widget? title,
  FrostedTone tone = FrostedTone.success,
  Widget? icon,
  Widget? actionLabel,
  VoidCallback? onAction,
}) => FrostedToast.show(
  context,
  message,
  title: title,
  tone: tone,
  icon: icon,
  actionLabel: actionLabel,
  onAction: onAction,
);

/// One act of a [FrostedActionSheet]: its [label], what it does
/// ([onPressed], after the sheet closes with [value]), and whether it is a
/// loss ([isDestructiveAction], set in the over text colour).
class FrostedActionSheetAction<T> {
  /// An act named [label].
  const FrostedActionSheetAction(
    this.label, {
    this.value,
    this.onPressed,
    this.isDestructiveAction = false,
    this.key,
  });

  /// The act's words.
  final Widget label;

  /// What the sheet's route pops with when it is chosen.
  final T? value;

  /// What it does, once the sheet has closed.
  final VoidCallback? onPressed;

  /// Whether it is a loss (Delete).
  final bool isDestructiveAction;

  /// A key for its row.
  final Key? key;
}

/// A short list of acts for one thing, as iOS raises one: a glass card
/// with a quiet [title] and [message] over the acts, each a row 56 tall
/// with its word centred, a hairline between each two, a loss in the over
/// text colour; under it, apart, the cancel on its own card in the text colour, semibold.
/// A press closes the sheet (popping its route with the act's value), then
/// runs the act. [showFrostedActionSheet] raises it.
///
/// ```dart
/// showFrostedActionSheet<void>(context, builder: (context) => FrostedActionSheet(title: Text('This photo'), actions: [FrostedActionSheetAction(Text('Share'), onPressed: share), FrostedActionSheetAction(Text('Delete'), isDestructiveAction: true, onPressed: delete)]))
/// ```
class FrostedActionSheet<T> extends StatelessWidget {
  /// A sheet of [actions].
  const FrostedActionSheet({
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
    super.key,
  });

  /// What the acts are for.
  final Widget? title;

  /// One sentence under the title.
  final Widget? message;

  /// The acts, in order.
  final List<FrostedActionSheetAction<T>> actions;

  /// The cancel's word; null says the localized Cancel.
  final Widget? cancelLabel;

  /// This part's style, over the theme's `components.actionSheet`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.actionSheet],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final radius = BorderRadius.circular(
      t.corner(RawCorner.extraLarge, FrostedCorners.r22),
    );
    final rule = BorderSide(
      color: t.colorScheme.border,
      width: FrostedStrokes.hairline,
    );
    Widget card(Widget child) => FrostedGlass(
      material: FrostedMaterial.slab,
      radius: radius,
      edge: t.glass.sheetEdge,
      sheen: t.glass.rim,
      shadows: t.shadows.sheet,
      clipChild: true,
      child: child,
    );
    Widget row(
      Widget label,
      TextStyle style,
      VoidCallback onPressed, {
      Key? key,
    }) => FrostedPressable(
      key: key,
      onPressed: onPressed,
      semanticLabel: frostedPlainText(label),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: FrostedSpacing.s16,
              vertical: FrostedSpacing.s12,
            ),
            child: frostedText(
              context,
              label,
              style,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
    void choose(FrostedActionSheetAction<T> act) {
      Navigator.of(context).pop(act.value);
      act.onPressed?.call();
    }

    final head = [
      if (title case final title?)
        Semantics(
          header: true,
          child: frostedText(
            context,
            title,
            t.textTheme.labelMedium.semibold.c(t.colorScheme.textSecondary),
            textAlign: TextAlign.center,
          ),
        ),
      if (message case final message?)
        frostedText(
          context,
          message,
          t.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
    ];
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: frostedPlainText(title),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(FrostedSpacing.s8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: FrostedChromeMetrics.sheetWideWidth,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: FrostedSpacing.s8,
              children: [
                card(
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (head.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            FrostedSpacing.s16,
                            FrostedSpacing.s14,
                            FrostedSpacing.s16,
                            FrostedSpacing.s14,
                          ),
                          child: Column(
                            spacing: FrostedSpacing.s4,
                            children: head,
                          ),
                        ),
                      for (final (i, act) in actions.indexed)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: i == 0 && head.isEmpty
                                ? null
                                : Border(top: rule),
                          ),
                          child: row(
                            act.label,
                            act.isDestructiveAction
                                ? t.textTheme.bodyLarge.c(t.colorScheme.over)
                                : t.textTheme.bodyLarge.c(
                                    t.colorScheme.textPrimary,
                                  ),
                            () => choose(act),
                            key: act.key,
                          ),
                        ),
                    ],
                  ),
                ),
                card(
                  row(
                    cancelLabel ??
                        Text(
                          RawWidgetsLocalizations.of(context).cancelButtonLabel,
                        ),
                    t.textTheme.bodyLarge.semibold.c(t.colorScheme.textPrimary),
                    () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(IterableProperty<FrostedActionSheetAction<T>>('actions', actions))
      ..add(
        DiagnosticsProperty<Widget>(
          'cancelLabel',
          cancelLabel,
          defaultValue: null,
        ),
      );
  }
}

/// Raises [builder]'s [FrostedActionSheet] over the whole app, as
/// `showCupertinoModalPopup` does: off the bottom edge over the scrim (on
/// a phone; at desktop width it stands centred), dismissed by a tap on the
/// scrim, the system back or Escape, focus returning to what opened it.
/// Completes with the chosen act's value: null when dismissed or cancelled.
///
/// ```dart
/// final pick = await showFrostedActionSheet<String>(context, builder: (context) => FrostedActionSheet<String>(actions: const [FrostedActionSheetAction(Text('Camera'), value: 'camera'), FrostedActionSheetAction(Text('Library'), value: 'library')]));
/// ```
Future<T?> showFrostedActionSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  final t = context.frostedTheme;
  final navigator = FrostedHost.navigatorOf(context);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final style = FrostedSheet.motionOf(context);
  final wide = FrostedBreakpoints.isWide(context);
  return navigator.push(
    RawDialogRoute<T>(
      barrierDismissible: true,
      barrierLabel: RawWidgetsLocalizations.of(context).scrimLabel,
      barrierColor: t.colorScheme.overlay,
      transitionDuration: style.duration ?? Duration.zero,
      transitionBuilder: (context, animation, _, child) {
        if (wide) return FadeTransition(opacity: animation, child: child);
        return _RiseFromBelow(
          animation: animation,
          curve: style.curve ?? Curves.easeOutCubic,
          reverseCurve: style.reverseCurve ?? Curves.easeInCubic,
          child: child,
        );
      },
      pageBuilder: (sheetContext, _, _) => themes.wrap(
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          child: Align(
            alignment: wide ? Alignment.center : Alignment.bottomCenter,
            child: Builder(builder: builder),
          ),
        ),
      ),
    ),
  );
}

/// A few words about [child], raised over it: the toast's text colour slab, 8
/// round, the [message] in the inverse caption, standing 8 over the child
/// (under it when there is no space above). Flutter's [RawTooltip] runs it,
/// with ui_core's [RawTooltipFocusTrigger] and [RawTooltipPlacement]: it shows
/// while a pointer rests on the child (and on the tip itself), after a long
/// press (for a moment past the lift), and while the keyboard's focus is on
/// it; Escape hides it; one shows at a time. A screen reader hears [message]
/// as the child's tooltip. Where [message] says the child's own label again
/// (an icon button's `semanticLabel`), the tooltip leaves the semantics and
/// the label is heard once, as Material's `IconButton` says its tooltip
/// once.
///
/// ```dart
/// FrostedTooltip(message: 'Copy link', child: FrostedIconButton(Icon(FrostedGlyphs.share), semanticLabel: 'Copy link', onPressed: copy))
/// ```
class FrostedTooltip extends StatelessWidget {
  /// [message] over [child].
  const FrostedTooltip({
    required this.message,
    required this.child,
    this.waitDuration = const Duration(milliseconds: 500),
    this.showDuration = const Duration(milliseconds: 1500),
    this.style,
    super.key,
  });

  /// The text.
  final String message;

  /// What they are about.
  final Widget child;

  /// How long a resting pointer waits before it shows.
  final Duration waitDuration;

  /// How long it stays after a long press lifts.
  final Duration showDuration;

  /// This tooltip's own style, over `FrostedThemeData.components.tooltip`:
  /// its fill, the text's colour and style, its shape
  /// ([FrostedCorners.medium] by default) and its padding.
  ///
  /// ```dart
  /// FrostedTooltip(
  ///   message: 'Copy the link',
  ///   style: const FrostedStyle(
  ///     fill: WidgetStatePropertyAll(Color(0xFF26215C)),
  ///   ),
  ///   child: copyButton,
  /// )
  /// ```
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final FrostedStyle? style;

  /// Above the child, centred on it, 8 from it; below it when there are 48
  /// or fewer above.
  static const RawPopoverPlacement _placement = RawPopoverPlacement(
    side: RawPopoverSide.above,
    align: RawPopoverAlign.center,
    gap: 8,
    preferredExtent: 48,
    matchAnchorWidth: false,
  );

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final bubble = FrostedStyleLayers(
      style,
      t.components.tooltip,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = bubble.surface(
      FrostedCorners.medium,
      FrostedStyleLayers.stockMedium,
      8,
    );
    // One node, the tooltip on its control, as the published look read; a
    // tooltip that repeats the control's label leaves it.
    return _SaidOnce(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: waitDuration,
          touchDelay: showDuration,
          positionDelegate: positionDelegate,
          tooltipBuilder: (context, animation) => _TooltipBubble(
            presence: animation,
            message: message,
            slab: bubble.fill ?? t.colorScheme.surfaceInverse,
            style: bubble.resolveTextStyle(
              t.textTheme.labelMedium.c(t.colorScheme.textInverse),
            ),
            shadows: bubble.lift(t.shadows.menu),
            shape: cut,
            radius: corner,
            padding: bubble.padding,
            constraints: bubble.sizeConstraints,
            side: bubble.side,
          ),
          // It shows on the keyboard's focus as well.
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
        DiagnosticsProperty<Duration>(
          'waitDuration',
          waitDuration,
          defaultValue: const Duration(milliseconds: 500),
        ),
      )
      ..add(
        DiagnosticsProperty<Duration>(
          'showDuration',
          showDuration,
          defaultValue: const Duration(milliseconds: 1500),
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// Merges a tooltip's control and its text into one node, as
/// [MergeSemantics] does, and drops the tooltip when it says the merged label
/// again: "Back" heard once, not "Back, Back".
class _SaidOnce extends SingleChildRenderObjectWidget {
  const _SaidOnce({required super.child});

  @override
  RenderMergeSemantics createRenderObject(BuildContext context) =>
      _RenderSaidOnce();
}

class _RenderSaidOnce extends RenderMergeSemantics {
  @override
  void assembleSemanticsNode(
    SemanticsNode node,
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final tooltip = config.tooltip.trim();
    super.assembleSemanticsNode(
      node,
      tooltip.isNotEmpty && tooltip == _label(config, children)
          ? (config.copy()..tooltip = '')
          : config,
      children,
    );
  }

  /// The label the node is heard with: its own and those of the nodes merged
  /// into it (a control that stands a node of its own keeps its label there).
  static String _label(
    SemanticsConfiguration config,
    Iterable<SemanticsNode> children,
  ) {
    final words = <String>[config.label.trim()];
    bool visit(SemanticsNode node) {
      words.add(node.label.trim());
      node.visitChildren(visit);
      return true;
    }

    children.forEach(visit);
    return words.where((w) => w.isNotEmpty).join('\n');
  }
}

/// The tip's paint: the text colour slab and its text, fading with [presence].
class _TooltipBubble extends StatelessWidget {
  const _TooltipBubble({
    required this.presence,
    required this.message,
    required this.slab,
    required this.style,
    required this.shadows,
    required this.shape,
    required this.radius,
    required this.padding,
    required this.constraints,
    required this.side,
  });

  final Animation<double> presence;
  final String message;
  final Color slab;
  final TextStyle style;
  final List<BoxShadow> shadows;
  final OutlinedBorder? shape;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// A style's size; 240 wide at most by default.
  final BoxConstraints? constraints;

  /// A style's side, drawn on the bubble's outline.
  final BorderSide? side;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: presence,
    builder: (context, child) =>
        Opacity(opacity: presence.value.clamp(0.0, 1.0), child: child),
    child: ConstrainedBox(
      constraints: constraints ?? const BoxConstraints(maxWidth: 240),
      child: DecoratedBox(
        decoration: switch (shape) {
          final shape? => ShapeDecoration(
            shape: side == null ? shape : shape.copyWith(side: side),
            color: slab,
            shadows: shadows,
          ),
          null => BoxDecoration(
            color: slab,
            borderRadius: BorderRadius.circular(radius),
            border: side == null ? null : Border.fromBorderSide(side!),
            boxShadow: shadows,
          ),
        },
        child: Padding(
          padding:
              padding ??
              const EdgeInsets.symmetric(
                horizontal: FrostedSpacing.s10,
                vertical: FrostedSpacing.s6,
              ),
          child: Text(message, style: style),
        ),
      ),
    ),
  );
}

// A sheet rising from the screen's foot along its curves; it owns its curved
// animation, and disposes of it with the route.
class _RiseFromBelow extends StatefulWidget {
  const _RiseFromBelow({
    required this.animation,
    required this.curve,
    required this.reverseCurve,
    required this.child,
  });

  final Animation<double> animation;
  final Curve curve;
  final Curve reverseCurve;
  final Widget child;

  @override
  State<_RiseFromBelow> createState() => _RiseFromBelowState();
}

class _RiseFromBelowState extends State<_RiseFromBelow> {
  static final _rise = Tween(begin: const Offset(0, 1), end: Offset.zero);
  late CurvedAnimation _curved = _curve();

  CurvedAnimation _curve() => CurvedAnimation(
    parent: widget.animation,
    curve: widget.curve,
    reverseCurve: widget.reverseCurve,
  );

  @override
  void didUpdateWidget(_RiseFromBelow old) {
    super.didUpdateWidget(old);
    if (old.animation != widget.animation ||
        old.curve != widget.curve ||
        old.reverseCurve != widget.reverseCurve) {
      _curved.dispose();
      _curved = _curve();
    }
  }

  @override
  void dispose() {
    _curved.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      SlideTransition(position: _rise.animate(_curved), child: widget.child);
}
