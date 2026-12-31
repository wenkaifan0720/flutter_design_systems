/// Snack bars: short messages at the bottom of the screen.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../elevation.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/button_small_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/snackbar_tokens.g.dart';
import '../motion.dart';
import '../states.dart';
import '../parts/styled_content.dart';
import '../strings.dart';
import '../theme.dart';
import 'icon_buttons.dart';
import '../parts/snack_host.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';

import '../glyphs.dart';

/// How long a snack bar stays.
enum ExpressiveSnackBarDuration {
  /// 4 seconds.
  short,

  /// 10 seconds.
  long,

  /// Until the user closes it.
  indefinite;

  /// The time; null for [indefinite].
  Duration? get timeout => switch (this) {
    short => const Duration(
      milliseconds: ExpressiveSnackbarHostBehavior.shortDuration,
    ),
    long => const Duration(
      milliseconds: ExpressiveSnackbarHostBehavior.longDuration,
    ),
    indefinite => null,
  };
}

/// Shows a short message at the bottom of the screen, one after the other. It
/// needs an [ExpressiveApp] or an [ExpressiveHost].
///
/// [actionLabel] and [onAction] add a button, such as "Undo".
/// [withDismissAction] adds one to close it. [actionOnNewLine] is whether the
/// button is below the message. Without a [duration] it stays for 4
/// seconds, or until it is closed when it has an action.
///
/// It returns the message: `dismiss()` closes it, and `closed` completes when it
/// is gone.
///
/// ```dart
/// showExpressiveSnackBar(context, 'Message archived', actionLabel: 'Undo', onAction: undo);
/// ```
RawToastController showExpressiveSnackBar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  bool withDismissAction = false,
  bool actionOnNewLine = false,
  ExpressiveSnackBarDuration? duration,
  ExpressiveComponentThemeData? style,
}) {
  final toaster = RawToaster.maybeOf(context);
  if (toaster == null) {
    throw FlutterError.fromParts(<DiagnosticsNode>[
      ErrorSummary(
        'showExpressiveSnackBar found no ExpressiveHost above this context.',
      ),
      ErrorDescription(
        'Snackbars show in the ExpressiveHost inside the app, above its '
        'navigator, which keeps them clear of the bars and footers under '
        'them.',
      ),
      ErrorHint(
        'Build the app on ExpressiveApp, which mounts it, or mount it in '
        "the app's builder: WidgetsApp(builder: (context, child) => "
        'ExpressiveHost(child: child!)).',
      ),
      context.describeElement('The context that showed the snackbar was'),
    ]);
  }
  final controller = toaster.show(
    RawToast(
      message: message,
      actionLabel: actionLabel,
      // An action with nothing to run still takes the snackbar down.
      onAction: actionLabel == null ? null : onAction ?? _noAction,
      duration: _held(duration, action: actionLabel != null),
      data: ExpressiveSnackData(
        style: style,
        withDismissAction: withDismissAction,
        actionOnNewLine: actionOnNewLine,
        themes: InheritedTheme.capture(from: context, to: toaster.context),
      ),
    ),
  );
  final open = expressiveSnackBars[toaster] ??= <RawToastController>[];
  open.add(controller);
  unawaited(controller.closed.then((_) => open.remove(controller)));
  return controller;
}

void _noAction() {}

/// How long a snack bar stays. With an action, it is at least 10 seconds.
Duration? _held(ExpressiveSnackBarDuration? asked, {required bool action}) {
  final held =
      asked ??
      (action
          ? ExpressiveSnackBarDuration.indefinite
          : ExpressiveSnackBarDuration.short);
  return action && held == ExpressiveSnackBarDuration.short
      ? ExpressiveSnackBarDuration.long.timeout
      : held.timeout;
}

/// Closes the snack bar that shows. The next one follows.
void hideCurrentExpressiveSnackBar(BuildContext context) {
  final toaster = RawToaster.maybeOf(context);
  final open = toaster == null ? null : expressiveSnackBars[toaster];
  if (open == null || open.isEmpty) return;
  open.removeAt(0).dismiss();
}

/// A snack bar for a place on a page.
///
/// To show one at the bottom of the screen use [showExpressiveSnackBar].
class ExpressiveSnackBar extends StatelessWidget {
  /// A snack bar with [message].
  const ExpressiveSnackBar(
    this.message, {
    this.actionLabel,
    this.onAction,
    this.withDismissAction = false,
    this.onDismiss,
    this.actionOnNewLine = false,
    this.content,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.snackBarTheme].
  final ExpressiveComponentThemeData? style;

  /// The message.
  final Widget message;

  /// A widget in place of the message. It has to be a text.
  final Widget? content;

  /// The label of the button; null for none.
  final Widget? actionLabel;

  /// Called when the button is pressed.
  final VoidCallback? onAction;

  /// Whether it has a button to close it.
  final bool withDismissAction;

  /// Called when the button to close it is pressed.
  final VoidCallback? onDismiss;

  /// Whether the button is below the message.
  final bool actionOnNewLine;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    const states = <WidgetState>{};
    final resolved = theme.snackBarTheme.layeredUnder(style);
    final container = ExpressiveComponentThemeData.resolve(
      resolved.backgroundColor,
      states,
      colors.role(ExpressiveSnackbarTokens.containerColor),
    );
    Color inked(Color fallback) => ExpressiveComponentThemeData.resolve(
      resolved.foregroundColor,
      states,
      fallback,
    );
    final ink = inked(
      colors.role(ExpressiveSnackbarTokens.supportingTextColor),
    );
    final textStyle = theme.type
        .of(ExpressiveSnackbarTokens.supportingTextFont)
        .merge(resolved.textStyle?.resolve(states))
        .copyWith(color: ink);
    final label = actionLabel;
    final action = label == null
        ? null
        : _SnackbarAction(
            label: label,
            color: colors.role(ExpressiveSnackbarTokens.actionLabelTextColor),
            onTap: onAction,
          );
    final dismiss = withDismissAction
        ? IconTheme.merge(
            data: IconThemeData(
              color: inked(colors.role(ExpressiveSnackbarTokens.iconColor)),
            ),
            child: ExpressiveIconButton(
              const ExpressiveGlyph(RawGlyph.close),
              style: ExpressiveComponentThemeData(
                shape: WidgetStatePropertyAll(theme.shapes.none),
              ).layeredUnder(theme.iconButtonTheme),
              onPressed: onDismiss,
              semanticLabel: ExpressiveLocalizations.of(context).toastDismiss,
              tooltip: ExpressiveLocalizations.of(context).toastDismiss,
            ),
          )
        : null;
    return ExpressiveSurface(
      style: style,
      componentStyle: theme.snackBarTheme,
      shape: theme.shapes.of(ExpressiveSnackbarTokens.containerShape),
      color: container,
      contentColor: ink,
      shadowElevation: ExpressiveSnackbarTokens.containerElevation,
      child: DefaultTextStyle.merge(
        style: textStyle,
        child: _SnackbarLayout(
          actionOnNewLine: actionOnNewLine && action != null,
          density: theme.density,
          customPadding: resolved.padding?.resolve(states) != null,
          lineHeight: _lineHeight(context, textStyle),
          textDirection: Directionality.of(context),
          text: content ?? expressiveTextChild(message, style: textStyle),
          action: action,
          dismiss: dismiss,
        ),
      ),
    );
  }

  /// The height of one line.
  static double _lineHeight(BuildContext context, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: ' ', style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      textHeightBehavior: DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('message', message))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onAction', onAction))
      ..add(
        FlagProperty(
          'withDismissAction',
          value: withDismissAction,
          ifTrue: 'withDismissAction',
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDismiss', onDismiss))
      ..add(
        FlagProperty(
          'actionOnNewLine',
          value: actionOnNewLine,
          ifTrue: 'actionOnNewLine',
        ),
      );
  }
}

/// The button of a snack bar.
class _SnackbarAction extends StatelessWidget {
  const _SnackbarAction({
    required this.label,
    required this.color,
    required this.onTap,
  });

  final Widget label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    return ExpressivePressable(
      componentStyle: theme.buttonTheme.layeredUnder(theme.textButtonTheme),
      // The snackbar has a 4 dp corner. The inset action has square corners.
      shapes: ExpressivePressShapes.all(theme.shapes.none),
      motion: ExpressiveButtonBehavior.pressMotion,
      color: expressiveTransparent,
      contentColor: color,
      onPressed: onTap,
      child: ExpressiveStyledContent(
        minimumSize: const Size(
          ExpressiveButtonBehavior.minWidth,
          ExpressiveButtonSmallTokens.containerHeight,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: ExpressiveAlertDialogBehavior.actionHorizontalPadding,
          vertical: ExpressiveButtonBehavior.verticalPadding,
        ),
        textStyle: theme.type.of(ExpressiveTypeKey.labelLarge),
        child: expressiveTextChild(label),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Layout: LegacyOneRowSnackbar and LegacyNewLineButtonSnackbar.

enum _Slot { text, action, dismiss }

class _SnackbarLayout
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _SnackbarLayout({
    required this.actionOnNewLine,
    required this.lineHeight,
    required this.textDirection,
    required this.text,
    required this.density,
    required this.customPadding,
    this.action,
    this.dismiss,
  });

  final bool actionOnNewLine;
  final ExpressiveDensity density;
  final bool customPadding;
  final double lineHeight;
  final TextDirection textDirection;
  final Widget text;
  final Widget? action;
  final Widget? dismiss;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.text => text,
    _Slot.action => action,
    _Slot.dismiss => dismiss,
  };

  @override
  _RenderSnackbar createRenderObject(BuildContext context) => _RenderSnackbar(
    actionOnNewLine: actionOnNewLine,
    density: density,
    customPadding: customPadding,
    lineHeight: lineHeight,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderSnackbar renderObject) {
    renderObject
      ..actionOnNewLine = actionOnNewLine
      ..density = density
      ..customPadding = customPadding
      ..lineHeight = lineHeight
      ..textDirection = textDirection;
  }
}

class _RenderSnackbar extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderSnackbar({
    required this._actionOnNewLine,
    required this._density,
    required this._customPadding,
    required this._lineHeight,
    required this._textDirection,
  });

  ExpressiveDensity _density;
  set density(ExpressiveDensity value) {
    if (value == _density) return;
    _density = value;
    markNeedsLayout();
  }

  bool _customPadding;
  set customPadding(bool value) {
    if (value == _customPadding) return;
    _customPadding = value;
    markNeedsLayout();
  }

  double get _start => _customPadding
      ? 0
      : _density
            .padding(
              const EdgeInsets.all(
                ExpressiveSnackbarBehavior.horizontalSpacing,
              ),
            )
            .left;
  double get _end => _customPadding
      ? 0
      : _density
            .padding(
              const EdgeInsets.all(
                ExpressiveSnackbarBehavior.horizontalSpacingButtonSide,
              ),
            )
            .right;
  double _height(double token) => _density.height(token);

  bool _actionOnNewLine;
  set actionOnNewLine(bool value) {
    if (value == _actionOnNewLine) return;
    _actionOnNewLine = value;
    markNeedsLayout();
  }

  double _lineHeight;
  set lineHeight(double value) {
    if (value == _lineHeight) return;
    _lineHeight = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _text => childForSlot(_Slot.text)!;
  RenderBox? get _action => childForSlot(_Slot.action);
  RenderBox? get _dismiss => childForSlot(_Slot.dismiss);

  /// The widgets in the order in which they are painted.
  @override
  Iterable<RenderBox> get children => <RenderBox>[
    ?childForSlot(_Slot.text),
    ?_action,
    ?_dismiss,
  ];

  double get _textPadding => _customPadding
      ? 0
      : _density
            .padding(
              const EdgeInsets.all(ExpressiveSnackbarBehavior.verticalPadding),
            )
            .top;

  /// The first and the last line of the text, from its top.
  (double, double) _baselines(RenderBox text) {
    final first =
        text.getDistanceToBaseline(TextBaseline.alphabetic) ?? text.size.height;
    return (first, first + math.max(0, text.size.height - _lineHeight));
  }

  bool _isOneLine(RenderBox text) => text.size.height < _lineHeight * 1.5;

  void _place(RenderBox child, double x, double y) {
    final data = child.parentData! as BoxParentData;
    data.offset = Offset(
      _textDirection == TextDirection.rtl
          ? size.width - x - child.size.width
          : x,
      y,
    );
  }

  @override
  void performLayout() {
    if ((_actionOnNewLine || constraints.maxWidth < 200) && _action != null) {
      _layoutNewLine();
    } else {
      _layoutOneRow();
    }
  }

  /// Lays out the text and the buttons in one row.
  void _layoutOneRow() {
    final action = _action;
    final dismiss = _dismiss;
    final text = _text;
    final start = _start;
    final end = dismiss == null ? _end : 0.0;
    final innerMax = math.max(0.0, constraints.maxWidth - start - end);
    // At most the container's 600dp; a parent that sizes the bar wider (a
    // column that stretches it) gets a container that wide, its action at
    // the end of it.
    final containerWidth = math.max(
      math.min(innerMax, ExpressiveSnackbarBehavior.containerMaxWidth),
      math.min(innerMax, constraints.minWidth - start - end),
    );
    final loose = BoxConstraints(maxWidth: innerMax);
    action?.layout(loose, parentUsesSize: true);
    dismiss?.layout(loose, parentUsesSize: true);
    final actionWidth = action?.size.width ?? 0;
    final actionHeight = action?.size.height ?? 0;
    final dismissWidth = dismiss?.size.width ?? 0;
    final dismissHeight = dismiss?.size.height ?? 0;
    final extra = dismissWidth == 0
        ? ExpressiveSnackbarBehavior.textEndExtraSpacing
        : 0;
    final textMaxWidth = math.max(
      0.0,
      containerWidth - actionWidth - dismissWidth - extra,
    );
    text.layout(BoxConstraints(maxWidth: textMaxWidth), parentUsesSize: true);
    // Compose pads the text's box above and below.
    final textBoxHeight = text.size.height + _textPadding + _textPadding;
    final (first, _) = _baselines(text);
    final firstBaseline = first + _textPadding;

    final double containerHeight;
    final double textY;
    final double actionY;
    if (_isOneLine(text)) {
      // Compose's max(48, the buttons); the padded text too, so a line of
      // large text keeps its 6dp above and below.
      containerHeight = math.max(
        _height(ExpressiveSnackbarTokens.singleLineContainerHeight),
        math.max(math.max(actionHeight, dismissHeight), textBoxHeight),
      );
      textY = (containerHeight - textBoxHeight) / 2;
      final actionBaseline = action?.getDistanceToBaseline(
        TextBaseline.alphabetic,
      );
      actionY = actionBaseline == null
          ? 0
          : textY + firstBaseline - actionBaseline;
    } else {
      textY = ExpressiveSnackbarBehavior.heightToFirstLine - firstBaseline;
      containerHeight = math.max(
        _height(ExpressiveSnackbarTokens.twoLinesContainerHeight),
        textY + textBoxHeight,
      );
      actionY = (containerHeight - actionHeight) / 2;
    }
    final dismissY = (containerHeight - dismissHeight) / 2;
    size = constraints.constrain(
      Size(start + containerWidth + end, containerHeight),
    );
    final dismissX = start + containerWidth - dismissWidth;
    final actionX = dismissX - actionWidth;
    _place(text, start, textY + _textPadding);
    if (action != null) _place(action, actionX, actionY);
    if (dismiss != null) _place(dismiss, dismissX, dismissY);
  }

  /// Lays out the buttons below the text.
  void _layoutNewLine() {
    final action = _action!;
    final dismiss = _dismiss;
    final text = _text;
    final start = _start;
    final width = math.max(
      math.min(
        constraints.maxWidth,
        ExpressiveSnackbarBehavior.containerMaxWidth,
      ),
      constraints.minWidth,
    );
    final textEnd = _end;
    text.layout(
      BoxConstraints(maxWidth: math.max(0.0, width - start - textEnd)),
      parentUsesSize: true,
    );
    // paddingFromBaseline(top = HeightToFirstLine, bottom =
    // LongButtonVerticalOffset).
    final (first, last) = _baselines(text);
    final textTop = math.max(
      0.0,
      ExpressiveSnackbarBehavior.heightToFirstLine - first,
    );
    final textBottom = math.max(
      0.0,
      ExpressiveSnackbarBehavior.longButtonVerticalOffset -
          (text.size.height - last),
    );
    final rowEnd = dismiss == null ? _end : 0.0;
    final loose = BoxConstraints(maxWidth: math.max(0.0, width - start));
    action.layout(loose, parentUsesSize: true);
    dismiss?.layout(loose, parentUsesSize: true);
    final rowWidth = action.size.width + (dismiss?.size.width ?? 0);
    final stacked = dismiss != null && rowWidth > width - start - rowEnd;
    final rowHeight = stacked
        ? action.size.height + dismiss.size.height
        : math.max(action.size.height, dismiss?.size.height ?? 0);
    final rowTop = textTop + text.size.height + textBottom;
    size = constraints.constrain(
      Size(
        width,
        rowTop + rowHeight + ExpressiveSnackbarBehavior.separateButtonExtraY,
      ),
    );
    _place(text, start, textTop);
    final actionX = width - rowEnd - (stacked ? action.size.width : rowWidth);
    _place(action, actionX, rowTop);
    if (dismiss != null) {
      _place(
        dismiss,
        stacked
            ? width - rowEnd - dismiss.size.width
            : actionX + action.size.width,
        stacked ? rowTop + action.size.height : rowTop,
      );
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) {
    final end = _dismiss == null ? _end : 0.0;
    final content =
        _text.getMaxIntrinsicWidth(height) +
        (_action?.getMaxIntrinsicWidth(height) ?? 0) +
        (_dismiss?.getMaxIntrinsicWidth(height) ??
            ExpressiveSnackbarBehavior.textEndExtraSpacing);
    return _start +
        math.min(content, ExpressiveSnackbarBehavior.containerMaxWidth) +
        end;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(ExpressiveSnackbarTokens.singleLineContainerHeight);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(ExpressiveSnackbarTokens.singleLineContainerHeight);

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      math.max(
        math.min(
          constraints.maxWidth,
          ExpressiveSnackbarBehavior.containerMaxWidth,
        ),
        constraints.minWidth,
      ),
      _height(ExpressiveSnackbarTokens.singleLineContainerHeight),
    ),
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      final data = child.parentData! as BoxParentData;
      context.paintChild(child, offset + data.offset);
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children.toList().reversed) {
      final data = child.parentData! as BoxParentData;
      final hit = result.addWithPaintOffset(
        offset: data.offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }

  /// It takes every tap on it.
  @override
  bool hitTestSelf(Offset position) => true;
}

// ---------------------------------------------------------------------------
// The host's transition: FadeInFadeOutWithScale.

/// Shows and hides a snack bar with an animation, for a place of your own.
///
/// [showExpressiveSnackBar] does it by itself.
class ExpressiveSnackBarTransition extends StatefulWidget {
  /// Shows [child] while [visible].
  const ExpressiveSnackBarTransition({
    required this.child,
    this.visible = true,
    this.onExited,
    super.key,
  });

  /// Whether it is shown.
  final bool visible;

  /// Called when it has gone.
  final VoidCallback? onExited;

  /// The snack bar.
  final Widget child;

  @override
  State<ExpressiveSnackBarTransition> createState() =>
      _ExpressiveSnackBarTransitionState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('visible', visible, defaultValue: true))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onExited', onExited));
  }
}

class _ExpressiveSnackBarTransitionState
    extends State<ExpressiveSnackBarTransition>
    with TickerProviderStateMixin {
  late final AnimationController _opacity = AnimationController.unbounded(
    vsync: this,
  );
  late final AnimationController _scale = AnimationController.unbounded(
    vsync: this,
    value: ExpressiveSnackbarHostBehavior.hiddenScale,
  );

  @override
  void initState() {
    super.initState();
    // Compose starts the springs from a LaunchedEffect, after the frame
    // that composes the snackbar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _animate(widget.visible);
    });
  }

  @override
  void didUpdateWidget(ExpressiveSnackBarTransition oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible != oldWidget.visible) _animate(widget.visible);
  }

  /// When the animation is over.
  static Tolerance _tolerance(SpringDescription spring) {
    const distance = 0.01;
    return Tolerance(
      distance: distance,
      velocity: math.sqrt(spring.stiffness / spring.mass) * distance,
    );
  }

  void _animate(bool visible) {
    final motion = ExpressiveMotion.of(context);
    final scale = motion.spring(ExpressiveSnackbarHostBehavior.scaleMotion);
    final opacity = motion.spring(ExpressiveSnackbarHostBehavior.opacityMotion);
    _scale.springTo(
      visible ? 1 : ExpressiveSnackbarHostBehavior.hiddenScale,
      scale,
      tolerance: _tolerance(scale),
    );
    _opacity
        .springTo(visible ? 1 : 0, opacity, tolerance: _tolerance(opacity))
        .orCancel
        .then((_) {
          if (mounted && !widget.visible) widget.onExited?.call();
        }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _opacity.dispose();
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: Listenable.merge(<Listenable>[_opacity, _scale]),
    builder: (context, child) => Opacity(
      opacity: _opacity.value.clamp(0.0, 1.0),
      child: Transform.scale(scale: _scale.value, child: child),
    ),
    child: widget.child,
  );
}
