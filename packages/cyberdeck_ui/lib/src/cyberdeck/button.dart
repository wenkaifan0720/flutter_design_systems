/// Cyberdeck's buttons: flat cut blocks. [CyberdeckButton.primary] is the
/// screen's one filled action (in the danger text colour when it confirms a loss),
/// [CyberdeckButton] an outlined one in the line text colour, [CyberdeckButton.text]
/// words in the line text colour with no block. [CyberdeckIconButton] is a square
/// block with a glyph.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';
import 'value_error.dart';

enum _Kind { outlined, primary, text }

/// A button: a block 44 high with its corners cut at 45 degrees, its label
/// in condensed capitals. Hover lifts the block's text colour, a press darkens a
/// filled one or inverts an outlined one into the focus text colour, and the block
/// drops a pixel. The keyboard's focus fills its cut corners with pips.
///
/// Each kind has its own constructor and component theme on
/// [CyberdeckThemeData], as Material's buttons do: the default constructor
/// reads [CyberdeckThemeData.buttonStyle], [CyberdeckButton.primary]
/// [CyberdeckThemeData.primaryButtonStyle], [CyberdeckButton.text]
/// [CyberdeckThemeData.textButtonStyle]. The style's `fill`, `foreground`,
/// `iconColor`, `edge`, `side`, `shape`, `borderRadius` and `corners`
/// (the cuts, corner by corner), `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`,
/// `tapTargetSize`, `depth`, `shadows`, `motion`, `overlay` and the
/// background and foreground builders are read; [styleFrom] builds one from
/// single values.
///
/// [isDestructiveAction] makes it a button that destroys: a primary one is
/// filled in the danger text colour, the others take the danger text colour for their words
/// and line.
///
/// ```dart
/// CyberdeckButton.primary(onPressed: save, child: const Text('Save book'))
/// ```
class CyberdeckButton extends StatelessWidget {
  /// An outlined button: a secondary action.
  const CyberdeckButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.outlined;

  /// A filled button: the screen's main action. With
  /// [isDestructiveAction], the danger block that confirms a loss.
  const CyberdeckButton.primary({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.primary;

  /// Words in the line text colour with no block: the least of a screen's actions.
  const CyberdeckButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.onLongPress,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
    this.statesController,
  }) : _kind = _Kind.text;

  /// A style from single values, as `ButtonStyle.styleFrom` builds one: a
  /// [fill] that steps as Cyberdeck's blocks do ([CyberdeckStateTones]: a
  /// hover lifts it toward white, a press sinks it toward black, focus is
  /// the corner pips and tints nothing), the [foreground] as given, and
  /// [disabledFill] and [disabledForeground] when disabled (else the
  /// colours at 38 %). Every other value holds for every state; a value
  /// left null falls through to the button's theme slot and then to
  /// Cyberdeck's own.
  ///
  /// ```dart
  /// CyberdeckButton.primary(style: CyberdeckButton.styleFrom(fill: const Color(0xFF0A7D4F), foreground: const Color(0xFFFFFFFF)), onPressed: save, child: const Text('Save'))
  /// ```
  static CyberdeckStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    Color? disabledFill,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    List<BoxShadow>? shadows,
    double? depth,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    Size? tapTargetSize,
    RawMotion? motion,
  }) => RawStyle.from(
    backgroundColor: fill,
    foregroundColor: foreground,
    iconColor: iconColor,
    sideColor: edge,
    disabledBackgroundColor: disabledFill,
    disabledForegroundColor: disabledForeground,
    tones: const CyberdeckStateTones(),
    side: side,
    shape: shape,
    borderRadius: borderRadius,
    corners: corners,
    padding: padding,
    minimumSize: minimumSize,
    maximumSize: maximumSize,
    fixedSize: fixedSize,
    alignment: alignment,
    textStyle: textStyle,
    iconSize: iconSize,
    enabledMouseCursor: enabledMouseCursor,
    disabledMouseCursor: disabledMouseCursor,
    depth: depth,
    shadows: shadows,
    tapTargetSize: tapTargetSize,
    motion: motion,
  );

  final _Kind _kind;

  /// Called when the button is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Called when the button is held.
  final VoidCallback? onLongPress;

  /// The label: usually a `Text`, set in capitals.
  final Widget child;

  /// A glyph before the label.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// Overrides for this button, over its component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The button's focus node.
  final FocusNode? focusNode;

  /// Whether the button takes focus when it first appears.
  final bool autofocus;

  /// What a screen reader says, when the label is not enough.
  final String? semanticLabel;

  /// The button's states, to read them, or to hold one on (a hover, a
  /// press, a focus) as a state sheet does.
  final WidgetStatesController? statesController;

  CyberdeckStyle? _themed(CyberdeckThemeData theme) => switch (_kind) {
    _Kind.outlined => theme.buttonStyle,
    _Kind.primary => theme.primaryButtonStyle,
    _Kind.text => theme.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    return RawButton(
      mouseCursor: cyberdeckCursor([style, _themed(theme)]),
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      // The value button of a part in error (a file upload's) says so.
      isError: CyberdeckValueError.of(context),
      statesController: statesController,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, _themed(theme)], states);
        final face = cyberdeckButtonColors(
          theme,
          states,
          primary: _kind == _Kind.primary,
          text: _kind == _Kind.text,
          destructive: isDestructiveAction,
        );
        final dir = Directionality.of(context);
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final height = cyberdeckGrownHeight(
          context,
          layered.minimumSize?.height ?? theme.controlHeight,
        );
        final padding =
            layered.padding(dir) ??
            EdgeInsets.symmetric(
              horizontal:
                  (_kind == _Kind.text ? 12 : 18) + theme.density.paddingDelta,
            );
        final pressed = states.contains(WidgetState.pressed);
        final disabled = states.contains(WidgetState.disabled);
        final isPrimary = _kind == _Kind.primary;
        final isOutlined = _kind == _Kind.outlined;
        final c = theme.colors;
        final resolvedFill =
            layered.backgroundColor ??
            cyberdeckStateFill(
              layered,
              states,
              rest: isOutlined
                  ? c.surface
                  : isPrimary
                  ? (isDestructiveAction ? c.danger : c.fill)
                  : c.background.withValues(alpha: 0),
              stated: isOutlined && !disabled && !pressed
                  ? (states.contains(WidgetState.hovered)
                        ? cyberdeckOver(c.surface, face.edge, 0.14)
                        : c.surface)
                  : face.fill,
            );
        final resolvedEdge = cyberdeckStateEdge(layered, face.edge);
        final resolvedFg = layered.foregroundColor ?? face.foreground;
        final railInset = math.max(defaultCut + 7.0, 16.0);
        final railInk = isPrimary
            ? cyberdeckRailColor(c, destructive: isDestructiveAction)
            : (isOutlined
                  ? resolvedEdge.withValues(alpha: 0.65)
                  : c.background.withValues(alpha: 0));
        final pressDrop = isPrimary || isOutlined ? 3.5 : 1.0;

        Widget block = cyberdeckSized(
          layered,
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height,
              minWidth: layered.minimumSize?.width ?? 64,
            ),
            child: CyberdeckSurface(
              style: layered,
              border: border,
              fill: resolvedFill,
              edge: disabled && !isPrimary && isOutlined
                  ? c.background.withValues(alpha: 0)
                  : (disabled && isPrimary
                        ? c.background.withValues(alpha: 0)
                        : resolvedEdge),
              width:
                  disabled &&
                      !(_kind == _Kind.text &&
                          (layered.side != null || layered.sideColor != null))
                  ? 0
                  : layered.side?.width ??
                        (disabled ? theme.stroke : face.width),
              foreground: resolvedFg,
              duration: RawMotion.durationOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              curve: RawMotion.curveOf(
                CyberdeckMotion.of(context, own: layered.motion).state,
              ),
              builder: (context, fg) {
                Widget inner = Padding(
                  padding: padding,
                  child: Align(
                    alignment: layered.alignment ?? Alignment.center,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: CyberdeckLabel(
                      iconColor: layered.iconColor,
                      color: fg,
                      style: theme.textTheme.label.merge(layered.textStyle),
                      icon: icon,
                      iconSize: layered.iconSize ?? 18,
                      child: child,
                    ),
                  ),
                );
                if (disabled && (isPrimary || isOutlined)) {
                  inner = CustomPaint(
                    foregroundPainter: CyberdeckDashedBevelPainter(
                      border: border,
                      color: cyberdeckStateEdge(layered, c.textFaint),
                      strokeWidth: layered.side?.style == BorderStyle.none
                          ? 0
                          : layered.side?.width ?? 1,
                      direction: dir,
                    ),
                    child: inner,
                  );
                } else if (isPrimary) {
                  inner = CustomPaint(
                    foregroundPainter: CyberdeckSideNotchesPainter(
                      color: fg,
                      depth: 3.5,
                      height: 8,
                      inset: 1.5,
                    ),
                    child: inner,
                  );
                } else if (isOutlined) {
                  inner = CustomPaint(
                    foregroundPainter: CyberdeckSideNotchesPainter(
                      color: pressed ? fg : resolvedEdge,
                      depth: 3,
                      height: 6,
                      inset: 1.5,
                    ),
                    child: inner,
                  );
                  if (!pressed && theme.effects.frameBrackets) {
                    inner = CustomPaint(
                      foregroundPainter: CyberdeckCornerClampsPainter(
                        border: border,
                        color: resolvedEdge,
                        direction: dir,
                        strokeWidth: 2.5,
                        wing: 5,
                        inset: 1,
                      ),
                      child: inner,
                    );
                  }
                }
                return inner;
              },
            ),
          ),
        );

        block = AnimatedSlide(
          offset: Offset(0, pressed ? pressDrop / height : 0),
          duration: RawMotion.durationOf(
            CyberdeckMotion.of(context, own: layered.motion).state,
          ),
          curve: RawMotion.curveOf(
            CyberdeckMotion.of(context, own: layered.motion).state,
          ),
          child: block,
        );

        if (!disabled &&
            theme.effects.frameBrackets &&
            (isPrimary || isOutlined)) {
          block = CustomPaint(
            painter: CyberdeckSteppedRailPainter(
              color: railInk,
              inset: railInset,
              gap: 1.0,
              thickness: 2.5,
            ),
            child: block,
          );
        }

        return RawTapTargetPadding(
          minSize: layered.tapTargetSize ?? theme.tapTargets.touch,
          child: CyberdeckPips(
            shown: states.contains(WidgetState.focused),
            color: c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: block,
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

/// A square block with a glyph: a top bar's back and its actions. Quiet at
/// rest, washed on hover, inverted on a press; with [isSelected] it stays
/// filled in the fill text colour until pressed again. Reads
/// [CyberdeckThemeData.iconButtonStyle].
///
/// ```dart
/// CyberdeckIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: openSearch)
/// ```
class CyberdeckIconButton extends StatelessWidget {
  /// A square block with [icon].
  const CyberdeckIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isSelected,
    this.outlined = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
  });

  /// The glyph.
  final Widget icon;

  /// What the button does, for a screen reader.
  final String semanticLabel;

  /// Called when it is pressed; null turns it off.
  final VoidCallback? onPressed;

  /// Whether it is latched on; null for a button that does not latch.
  final bool? isSelected;

  /// Whether it is outlined in the line text colour, as [CyberdeckButton] is.
  final bool outlined;

  /// Overrides for this button, over [CyberdeckThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final CyberdeckStyle? style;

  /// The button's focus node.
  final FocusNode? focusNode;

  /// Whether it takes focus when it first appears.
  final bool autofocus;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    return RawButton(
      mouseCursor: cyberdeckCursor([style, theme.iconButtonStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticSelected: isSelected,
      excludeSemantics: true,
      selected: isSelected ?? false,
      statesController: statesController,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final selected = states.contains(WidgetState.selected);
        var face = cyberdeckButtonColors(
          theme,
          states,
          text: !outlined && !selected,
          selected: selected,
        );
        // On a chosen row's fill (its action) a plain key takes the ink on
        // the fill, as the row's words do.
        final onFill = CyberdeckOnFill.of(context);
        if (!outlined && !selected && !states.contains(WidgetState.disabled)) {
          face = (
            fill: onFill
                ? (states.contains(WidgetState.pressed)
                      ? c.onFill.withValues(alpha: 0.18)
                      : states.contains(WidgetState.hovered)
                      ? c.onFill.withValues(alpha: 0.09)
                      : face.fill)
                : face.fill,
            edge: face.edge,
            width: 0,
            foreground: onFill ? c.onFill : c.text,
          );
        }
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
          borderRadius: layered.borderRadius,
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        final fixed = layered.fixedSize;
        final most = layered.maximumSize;
        double sized(double? given, double? limit) => math.min(
          given != null && given.isFinite ? given : side,
          limit ?? double.infinity,
        );
        return RawTapTargetPadding(
          minSize: layered.tapTargetSize ?? theme.tapTargets.touch,
          child: CyberdeckPips(
            shown: states.contains(WidgetState.focused),
            color: onFill ? cyberdeckFocusColorOn(c, c.fill) : c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: SizedBox(
              width: sized(fixed?.width, most?.width),
              height: sized(fixed?.height, most?.height),
              child: CyberdeckSurface(
                style: layered,
                border: border,
                fill:
                    layered.backgroundColor ??
                    cyberdeckStateFill(
                      layered,
                      states,
                      rest: outlined
                          ? c.surface
                          : c.background.withValues(alpha: 0),
                      stated: face.fill,
                    ),
                edge: cyberdeckStateEdge(layered, face.edge),
                width: layered.side?.width ?? face.width,
                foreground: layered.foregroundColor ?? face.foreground,
                duration: RawMotion.durationOf(
                  CyberdeckMotion.of(context, own: layered.motion).state,
                ),
                curve: RawMotion.curveOf(
                  CyberdeckMotion.of(context, own: layered.motion).state,
                ),
                builder: (context, fg) {
                  Widget inner = Align(
                    alignment: layered.alignment ?? Alignment.center,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 20,
                        color: layered.iconColor ?? fg,
                      ),
                      child: icon,
                    ),
                  );
                  if (outlined &&
                      !selected &&
                      !states.contains(WidgetState.disabled) &&
                      !states.contains(WidgetState.pressed)) {
                    inner = CustomPaint(
                      foregroundPainter: CyberdeckCornerClampsPainter(
                        border: border,
                        color: layered.sideColor ?? face.edge,
                        direction: Directionality.of(context),
                        strokeWidth: 2,
                        wing: 3,
                        inset: 1,
                      ),
                      child: inner,
                    );
                  }
                  return inner;
                },
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

/// Cyberdeck's state tones for a style from single values
/// ([CyberdeckButton.styleFrom], `RawStyle.from`): a block's fill lifts
/// toward white on a hover and sinks toward black on a press, by more on a
/// dark fill than a light one, as Cyberdeck's own blocks do; focus is the
/// corner pips, so it tints nothing; the text colour is as given. Disabled, both
/// fade to 38 %. No overlay goes over the surface.
///
/// ```dart
/// RawStyle.from(backgroundColor: const Color(0xFF00E5FF), tones: const CyberdeckStateTones())
/// ```
class CyberdeckStateTones extends RawStateTones {
  /// Cyberdeck's tones.
  const CyberdeckStateTones();

  static Color _faded(Color color, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? color.withValues(alpha: color.a * 0.38)
      : color;

  @override
  Color fill(Color base, Set<WidgetState> states) {
    if (states.contains(WidgetState.disabled)) return _faded(base, states);
    final light = base.computeLuminance() > 0.25;
    if (states.contains(WidgetState.pressed)) {
      return cyberdeckMix(base, const Color(0xFF000000), light ? 0.10 : 0.18);
    }
    if (states.contains(WidgetState.hovered)) {
      return cyberdeckMix(base, const Color(0xFFFFFFFF), light ? 0.10 : 0.08);
    }
    return base;
  }

  @override
  Color foreground(Color base, Set<WidgetState> states) => _faded(base, states);

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}
