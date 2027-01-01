import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/face.dart';
import '../../parts/field_room.dart';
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

/// Shows a [FrostedDialog] or a card of your own over the whole app, as
/// `showDialog` does, and completes with its result, or null when it is
/// dismissed.
///
/// A press outside (when [barrierDismissible]), Escape or the back button
/// dismisses it, and the focus goes back. Under Reduce Motion it opens at once.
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

/// As [showFrostedDialog], with [margin] as the space round the dialog; null is
/// 24, above an on-screen keyboard. For Frosted's own pickers.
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
      builder: (dialogContext) {
        final card = SafeArea(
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
        );
        return themes.wrap(
          RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: margin == null ? RawAboveKeyboard(child: card) : card,
          ),
        );
      },
    ),
  );
}

/// Opens a [FrostedMenu] with [items] below the control at [context], as
/// `showMenu` does, and completes with the selected value, or null when it is
/// dismissed. It is the same as [FrostedMenu.show].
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

/// Shows a [message] over the page for a few seconds, as
/// `ScaffoldMessenger.showSnackBar` does. It is the same as
/// [FrostedToast.show].
///
/// [tone] is what it means, which gives it its colour and its icon. [icon] is
/// shown in place of that icon.
///
/// ```dart
/// showFrostedSnackBar(context, Text('Saved to Drafts'), actionLabel: Text('Undo'), onAction: undo);
/// ```
RawToastController? showFrostedSnackBar(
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

/// An action of a [FrostedActionSheet].
class FrostedActionSheetAction<T> {
  /// An action with a [label].
  const FrostedActionSheetAction(
    this.label, {
    this.value,
    this.onPressed,
    this.isDestructiveAction = false,
    this.key,
  });

  /// The label.
  final Widget label;

  /// The result of the sheet when it is pressed.
  final T? value;

  /// Called when it is pressed, after the sheet has closed.
  final VoidCallback? onPressed;

  /// Whether it loses something, as "Delete", which makes it red.
  final bool isDestructiveAction;

  /// The key of its row.
  final Key? key;
}

/// A list of actions as on iOS, below a [title] and a [message], with a
/// separate button to cancel.
///
/// A press closes the sheet and then runs the action. Show it with
/// [showFrostedActionSheet].
///
/// ```dart
/// showFrostedActionSheet<void>(context, builder: (context) => FrostedActionSheet(title: Text('This photo'), actions: [FrostedActionSheetAction(Text('Share'), onPressed: share), FrostedActionSheetAction(Text('Delete'), isDestructiveAction: true, onPressed: delete)]))
/// ```
class FrostedActionSheet<T> extends StatelessWidget {
  /// A list of [actions].
  const FrostedActionSheet({
    required this.actions,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
    super.key,
  });

  /// What the actions are for.
  final Widget? title;

  /// A sentence below the title.
  final Widget? message;

  /// The actions.
  final List<FrostedActionSheetAction<T>> actions;

  /// The label of the button to cancel; null uses "Cancel" in the reader's
  /// language.
  final Widget? cancelLabel;

  /// Its style, over [FrostedComponentThemes.actionSheet], for its surface, its
  /// size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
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
        // Its own margin, or the home bar's room where that is more.
        minimum: const EdgeInsets.all(FrostedSpacing.s8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: FrostedChromeMetrics.sheetWideWidth,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: FrostedSpacing.s8,
            children: [
              // More acts than fit scroll under the title.
              Flexible(
                child: card(
                  RawScrollingBody(
                    minChildHeight: frostedFieldRoom(context),
                    top: head.isEmpty
                        ? null
                        : DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border(bottom: rule),
                            ),
                            child: Padding(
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
                          ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, act) in actions.indexed)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: i == 0 ? null : Border(top: rule),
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

/// Shows the [FrostedActionSheet] of [builder] over the whole app, as
/// `showCupertinoModalPopup` does, and completes with the value of the pressed
/// action, or null when it is dismissed or cancelled.
///
/// On a phone it is at the bottom, and on a desktop in the middle.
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
      // Its glass forms. Faded, it is a grey plate until it is fully there.
      transitionBuilder: (context, animation, _, child) =>
          wide ? frostedForming(animation, child) : child,
      pageBuilder: (sheetContext, animation, _) => themes.wrap(
        RawRoutePresentationScope(
          presentation: RawRoutePresentation.sheet,
          // However many acts, it ends under a phone's status bar.
          child: SafeArea(
            left: false,
            right: false,
            bottom: false,
            child: Align(
              alignment: wide ? Alignment.center : Alignment.bottomCenter,
              // It rises by its own height. By the screen's, it is out of
              // sight for most of the way.
              child: wide
                  ? Builder(builder: builder)
                  : _RiseFromBelow(
                      animation: animation,
                      curve: style.curve ?? Curves.easeOutCubic,
                      reverseCurve: style.reverseCurve ?? Curves.easeInCubic,
                      child: Builder(builder: builder),
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A short text above its [child], or below it where there is no space.
///
/// It shows while the pointer is over the child, after a long press, and with
/// the keyboard focus. Escape hides it. A screen reader reads the [message]
/// with the child, or only once when it is the same as the child's own name.
///
/// ```dart
/// FrostedTooltip(message: 'Copy link', child: FrostedIconButton(Icon(FrostedGlyphs.share), semanticLabel: 'Copy link', onPressed: copy))
/// ```
class FrostedTooltip extends StatelessWidget {
  /// A [message] for [child].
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

  /// What it is about.
  final Widget child;

  /// How long the pointer has to be over the child.
  final Duration waitDuration;

  /// How long it stays after a long press.
  final Duration showDuration;

  /// Its style, over [FrostedComponentThemes.tooltip].
  ///
  /// ```dart
  /// FrostedTooltip(
  ///   message: 'Copy the link',
  ///   style: const FrostedStyle(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xFF26215C)),
  ///   ),
  ///   child: copyButton,
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`, `sideColor` and `iconSize`.
  final FrostedStyle? style;

  /// Above the child, or below it when there is less than 48 of space.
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
    return RawTooltipSemantics(
      child: RawTooltipPlacement(
        placement: _placement,
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          hoverDelay: waitDuration,
          touchDelay: showDuration,
          positionDelegate: positionDelegate,
          ignorePointer: true,
          tooltipBuilder: (context, animation) => RawTooltipContent(
            animation: animation,
            child: ExcludeSemantics(
              child: _TooltipBubble(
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
            ),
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

/// The background and the text, which fade with [presence].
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

  /// The size from a style; null is at most 240 wide.
  final BoxConstraints? constraints;

  /// The border from a style.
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
          final shape? => RawShapeDecoration(
            shape: side == null ? shape : shape.copyWith(side: side),
            color: slab,
            shadows: shadows,
          ),
          null => RawBoxDecoration(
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
