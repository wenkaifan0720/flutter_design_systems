/// Cyberdeck's buttons: flat cut blocks. [CyberdeckButton.primary] is the
/// screen's one filled action (in the danger ink when it confirms a loss),
/// [CyberdeckButton] an outlined one in the line ink, [CyberdeckButton.text]
/// words in the line ink with no block. [CyberdeckIconButton] is a square
/// block with a glyph.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cut.dart';
import 'label.dart';
import 'theme.dart';

enum _Kind { outlined, primary, text }

/// A button: a block 44 high with its corners cut at 45 degrees, its label
/// in condensed capitals. Hover lifts the block's ink, a press darkens a
/// filled one or inverts an outlined one into the focus ink, and the block
/// drops a pixel. The keyboard's focus fills its cut corners with pips.
///
/// Each kind has its own constructor and component theme on
/// [CyberdeckThemeData], as Material's buttons do: the default constructor
/// reads [CyberdeckThemeData.buttonStyle], [CyberdeckButton.primary]
/// [CyberdeckThemeData.primaryButtonStyle], [CyberdeckButton.text]
/// [CyberdeckThemeData.textButtonStyle]. The style's `fill`, `foreground`,
/// `edge`, `shape` (the cuts, corner by corner), `padding`, `minimumSize`,
/// `textStyle` and `iconSize` slots are read.
///
/// [isDestructiveAction] makes it a button that destroys: a primary one is
/// filled in the danger ink, the others take the danger ink for their words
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

  /// Words in the line ink with no block: the least of a screen's actions.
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
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      statesController: statesController,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, _themed(theme)], states);
        final face = cyberdeckButtonFace(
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
        );
        final height = layered.minimumSize?.height ?? theme.controlHeight;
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
            layered.fill ??
            (isOutlined && !disabled && !pressed
                ? (states.contains(WidgetState.hovered)
                      ? cyberdeckOver(c.surface, face.edge, 0.14)
                      : c.surface)
                : face.fill);
        final resolvedEdge = layered.edge ?? face.edge;
        final resolvedFg = layered.foreground ?? face.foreground;
        final railInset = math.max(defaultCut + 7.0, 16.0);
        final railInk = isPrimary
            ? cyberdeckRailColor(c, destructive: isDestructiveAction)
            : (isOutlined
                  ? resolvedEdge.withValues(alpha: 0.65)
                  : c.ground.withValues(alpha: 0));
        final pressDrop = isPrimary || isOutlined ? 3.5 : 1.0;

        Widget block = ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: height,
            minWidth: layered.minimumSize?.width ?? 64,
          ),
          child: CyberdeckFace(
            border: border,
            fill: resolvedFill,
            edge: disabled && !isPrimary && isOutlined
                ? c.ground.withValues(alpha: 0)
                : (disabled && isPrimary
                      ? c.ground.withValues(alpha: 0)
                      : resolvedEdge),
            width: disabled ? 0 : face.width,
            foreground: resolvedFg,
            duration: CyberdeckMotion.of(context, CyberdeckMotion.state),
            builder: (context, fg) {
              Widget inner = Padding(
                padding: padding,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: CyberdeckLabel(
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
                    color: c.inkFaint,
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
        );

        block = AnimatedSlide(
          offset: Offset(0, pressed ? pressDrop / height : 0),
          duration: CyberdeckMotion.of(context, CyberdeckMotion.state),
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
          minSize: const Size.square(40),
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
/// filled in the fill ink until pressed again. Reads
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

  /// Whether it is outlined in the line ink, as [CyberdeckButton] is.
  final bool outlined;

  /// Overrides for this button, over [CyberdeckThemeData.iconButtonStyle].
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
        var face = cyberdeckButtonFace(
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
            foreground: onFill ? c.onFill : c.ink,
          );
        }
        final (:border, :defaultCut) = cyberdeckCut(
          theme,
          RawCorner.medium,
          corners: layered.corners,
          shape: layered.shape,
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        return RawTapTargetPadding(
          minSize: const Size.square(40),
          child: CyberdeckPips(
            shown: states.contains(WidgetState.focused),
            color: onFill ? cyberdeckFocusOnFace(c, c.fill) : c.focus,
            border: border,
            spec: CyberdeckPipSpec.cut(defaultCut),
            child: SizedBox.square(
              dimension: side,
              child: CyberdeckFace(
                border: border,
                fill: layered.fill ?? face.fill,
                edge: layered.edge ?? face.edge,
                width: face.width,
                foreground: layered.foreground ?? face.foreground,
                duration: CyberdeckMotion.of(context, CyberdeckMotion.state),
                builder: (context, fg) {
                  Widget inner = Center(
                    child: IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 20,
                        color: fg,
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
                        color: layered.edge ?? face.edge,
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
