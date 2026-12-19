/// Appliance's buttons: [ApplianceButton] (a moulded key; `.filled` the
/// signal-orange key for a screen's main action; `.text` a printed legend
/// with no key round it) and [ApplianceIconButton] (a square key).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'finish.dart';
import 'material.dart';
import 'shared/control_light.dart';
import 'shared/slot.dart';
import 'theme.dart';
import 'shared/corners.dart';

enum _ButtonKind { key, filled, text }

/// A button: a moulded plastic key, lit from the top. A press sinks it into
/// the panel (its legend goes down with it) and it comes back up on its
/// spring when let go.
///
/// The unnamed constructor is the ordinary key; [ApplianceButton.filled] is
/// a screen's one main action, the signal-orange key; [ApplianceButton.text]
/// is a quiet action printed on the panel, with no key round it.
/// [isDestructiveAction] prints any of them in the danger colour (and makes
/// the filled key a danger key, for the dialog that confirms a removal).
///
/// A null [onPressed] disables it: the key stands lower and its legend
/// greys. It takes the width it is given when that is tight (a column that
/// stretches its children) and its content's otherwise.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `padding`, `minimumSize`,
/// `textStyle` and `iconSize`, then its kind's theme slot
/// ([ApplianceThemeData.buttonStyle], [ApplianceThemeData.filledButtonStyle]
/// or [ApplianceThemeData.textButtonStyle]). The depth, the light and the
/// corners stay the look's.
///
/// ```dart
/// ApplianceButton.filled(onPressed: () => add(item), child: const Text('Add to basket'))
/// ```
class ApplianceButton extends StatelessWidget {
  /// An ordinary key.
  const ApplianceButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ButtonKind.key;

  /// A screen's one main action: the signal-orange key.
  const ApplianceButton.filled({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ButtonKind.filled;

  /// A quiet action: its legend printed on the panel in the signal's text colour,
  /// with no key. Its text stands on the line its neighbours start on.
  const ApplianceButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _ButtonKind.text;

  /// The legend: a [Text] in Appliance's lettering (cap-centred, up to two
  /// lines centred, then an ellipsis; its text said to a screen reader), or
  /// any widget as given, centred on the key.
  final Widget child;

  /// What a press does; null disables the button.
  final VoidCallback? onPressed;

  /// A glyph before the legend, 20 px.
  final Widget? icon;

  /// Whether the action destroys something (removes an item, deletes an
  /// address): printed in the danger colour, as `CupertinoDialogAction`
  /// names it.
  final bool isDestructiveAction;

  /// This button's style, over its kind's theme slot.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _ButtonKind _kind;

  /// An [ApplianceStyle] from single values, as Material's
  /// `ElevatedButton.styleFrom`, for [style] or a part theme: [fill] and
  /// [foreground] hold in every state, as Appliance answers a press, a
  /// hover and focus with the key's travel, depth and backlight rather than a
  /// tint; disabled, its text fades unless [disabledForeground] says
  /// otherwise. [depth] is how far the key stands out (1 raised, 0 level, -1
  /// sunken), [shadows] are cast in place of its moulded shade, [side] draws
  /// an edge at its width, [shape] moulds the key to any border; the rest
  /// are [RawStyle]'s.
  ///
  /// ```dart
  /// ApplianceButton.filled(onPressed: () {}, style: ApplianceButton.styleFrom(fill: const Color(0xFF2F6FB0), shape: const StadiumBorder()), child: const Text('Save'))
  /// ```
  static ApplianceStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
  }) => RawStyle.from(
    backgroundColor: fill,
    foregroundColor: foreground,
    iconColor: iconColor,
    disabledForegroundColor: disabledForeground,
    tones: const _ApplianceTones(),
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

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final layers = [
      style,
      switch (_kind) {
        _ButtonKind.key => theme.buttonStyle,
        _ButtonKind.filled => theme.filledButtonStyle,
        _ButtonKind.text => theme.textButtonStyle,
      },
    ];
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: applianceTextOf(child),
      excludeSemantics: applianceTextOf(child) != null,
      builder: (context, states, _) {
        final layered = RawStyleOf(layers, states);
        // In a toolbar's strip, concentric with the corners its style
        // gives it.
        final face = applianceNestedDecoration(
          context,
          ApplianceNested.key,
          layered,
          _keyFace(theme, states, _kind, isDestructiveAction),
          own: style,
          states: states,
          kind: ApplianceButton,
        );
        final text = _kind == _ButtonKind.text;
        final padding =
            layered.padding(Directionality.of(context)) ??
            (text
                ? EdgeInsets.zero
                // Above and below, room for the words' descenders: at large
                // text the key grows with its words rather than holding them
                // on its foot.
                : EdgeInsets.symmetric(
                    horizontal:
                        ApplianceSpacing.large + theme.density.paddingDelta,
                    vertical: ApplianceSpacing.tight,
                  ));
        final least =
            layered.minimumSize ??
            Size(text ? 0 : theme.controlHeight, theme.controlHeight);
        final minimum = Size(
          least.width,
          applianceGrownHeight(context, least.height),
        );
        final words = layered.text(
          theme.textTheme.label.copyWith(
            color: face.foreground,
            fontWeight: _kind == _ButtonKind.filled ? FontWeight.w600 : null,
          ),
        );
        final legend = DefaultTextStyle.merge(
          style: words,
          // A key's words are what it does: a second line, centred, reads
          // better than an ellipsis where one line can't hold them.
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          child: applianceSlot(
            child,
            words,
            (words, style) => RawCapCenter(
              capHeightFactor: theme.capHeightFactor,
              child: Text(words, style: style),
            ),
          ),
        );
        return applianceTapTarget(
          context,
          layered,
          child: ConstrainedBox(
            constraints: layered.boxOf(
              BoxConstraints(
                minWidth: minimum.width,
                minHeight: minimum.height,
              ),
            ),
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Padding(
                padding: padding,
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        // The glyph grows with the legend beside it.
                        IconTheme.merge(
                          data: IconThemeData(
                            size: MediaQuery.textScalerOf(context)
                                .scale(layered.iconSize ?? 20),
                            color: face.foreground,
                          ),
                          child: icon!,
                        ),
                        const SizedBox(width: ApplianceSpacing.small),
                      ],
                      Flexible(child: legend),
                    ],
                  ),
                ),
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
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<_ButtonKind>('kind', _kind))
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}

/// A key's surface in [states].
/// The pale lamp-light a filled key's border glows with when it has the focus.
const Color _litRim = Color(0xFFFFE8BD);

ApplianceSurfaceDecoration _keyFace(
  ApplianceThemeData theme,
  Set<WidgetState> states,
  _ButtonKind kind,
  bool destructive,
) {
  final c = theme.colors;
  final disabled = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final focus = c.focus.withValues(alpha: applianceControlLight(states));
  // Disabled, the key stands level and matte and its legend takes the
  // disabled print, so it reads unavailable beside a live key in either
  // mode.
  final disabledInk = c.textDisabled;
  final legend = disabled
      ? disabledInk
      : destructive
      ? c.danger
      : c.text;
  switch (kind) {
    case _ButtonKind.text:
      return ApplianceSurfaceDecoration(
        top: c.surface.withValues(alpha: 0),
        bottom: c.surface.withValues(alpha: 0),
        radius: BorderRadius.circular(theme.radiusSmallKey),
        travel: pressed ? 0.7 : 0,
        foreground: disabled
            ? disabledInk
            : destructive
            ? c.danger
            : pressed
            ? c.text
            : c.signalText,
        focus: focus,
      );
    case _ButtonKind.key:
      if (disabled) {
        return ApplianceSurfaceDecoration.key(
          c,
          radius: theme.radiusKey,
        ).asDisabled(c).copyWith(foreground: legend, focus: focus);
      }
      return (pressed
              ? ApplianceSurfaceDecoration.keyDown(c, radius: theme.radiusKey)
              : ApplianceSurfaceDecoration.key(c, radius: theme.radiusKey))
          .copyWith(foreground: legend, focus: focus);
    case _ButtonKind.filled:
      if (disabled) {
        return ApplianceSurfaceDecoration.key(
          c,
          radius: theme.radiusKey,
        ).asDisabled(c).copyWith(foreground: legend, focus: focus);
      }
      final top = destructive ? c.danger : c.signalTop;
      final bottom = destructive
          ? Color.lerp(c.danger, c.shade, 0.15)!
          : c.signalBottom;
      final words = destructive ? c.onDanger : c.onSignal;
      // Focused, the lit key's rim glows a pale lamp-light from inside, as
      // another key's rim lights: the signal's own colour would not show on
      // it, and a line under the words would read as a link.
      return ApplianceSurfaceDecoration(
        top: pressed ? Color.lerp(bottom, c.shade, 0.08)! : top,
        bottom: pressed ? Color.lerp(top, c.shade, 0.04)! : bottom,
        lift: pressed ? -0.5 : 1,
        travel: pressed ? 1 : 0,
        radius: BorderRadius.circular(theme.radiusKey),
        foreground: words,
        focus: _litRim.withValues(alpha: applianceControlLight(states)),
      );
  }
}

/// An icon button.
///
/// A square key holding one glyph: a top bar's way back, a toolbar's
/// action. [selected] latches it down (a toggle: a favourite, a list view)
/// and lights its lamp.
///
/// A null [onPressed] disables it. [semanticLabel] says what it does, as a
/// tooltip would.
///
/// ```dart
/// ApplianceIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: openSearch)
/// ```
class ApplianceIconButton extends StatelessWidget {
  /// A key with [icon].
  const ApplianceIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.selected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The glyph, 20 px.
  final Widget icon;

  /// What it does, for a screen reader.
  final String semanticLabel;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// Whether a toggle key is latched down; null for an ordinary key.
  final bool? selected;

  /// This key's style, over [ApplianceThemeData.iconButtonStyle].
  ///
  /// `padding` doesn't apply: the glyph stands centred in a square key the
  /// style sizes.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final ApplianceStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// An [ApplianceStyle] from single values, as Material's
  /// `ElevatedButton.styleFrom`, for [style] or a part theme: [fill] and
  /// [foreground] hold in every state, as Appliance answers a press, a
  /// hover and focus with the key's travel, depth and backlight rather than a
  /// tint; disabled, its text fades unless [disabledForeground] says
  /// otherwise. [depth] is how far the key stands out (1 raised, 0 level, -1
  /// sunken), [shadows] are cast in place of its moulded shade, [side] draws
  /// an edge at its width, [shape] moulds the key to any border; the rest
  /// are [RawStyle]'s.
  ///
  /// ```dart
  /// ApplianceIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: () {}, style: ApplianceIconButton.styleFrom(shape: const CircleBorder()))
  /// ```
  static ApplianceStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    RawCorners? corners,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    double? depth,
    List<BoxShadow>? shadows,
    Size? tapTargetSize,
    RawMotion? motion,
  }) => RawStyle.from(
    backgroundColor: fill,
    foregroundColor: foreground,
    iconColor: iconColor,
    disabledForegroundColor: disabledForeground,
    tones: const _ApplianceTones(),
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

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      // A key that latches: a button that is selected while latched, as
      // Flutter's IconButton(isSelected:) reads.
      semanticSelected: selected,
      excludeSemantics: true,
      selected: selected ?? false,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final latched = selected ?? false;
        var face = _keyFace(
          theme,
          {...states, if (latched) WidgetState.pressed},
          _ButtonKind.key,
          false,
        );
        // In a toolbar's strip, concentric with the corners its style
        // gives it.
        face = applianceNestedDecoration(
          context,
          ApplianceNested.key,
          layered,
          face,
          own: style,
          states: states,
          kind: ApplianceIconButton,
        );
        final side = layered.squareOf(
          layered.minimumSize?.height ?? theme.controlHeight,
        );
        return applianceTapTarget(
          context,
          layered,
          child: SizedBox.square(
            dimension: side,
            child: AnimatedApplianceSurface(
              decoration: face,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 20,
                      color: face.foreground,
                    ),
                    child: icon,
                  ),
                  if (selected != null)
                    _latchLamp(
                      context,
                      lit: latched,
                      side: side,
                      glyph: layered.iconSize ?? 20,
                      face: face,
                    ),
                ],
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
        DiagnosticsProperty<bool>('selected', selected, defaultValue: null),
      );
  }
}

/// How round a key's top end corner is: its shape's, else its surface's.
double _endCornerRadius(
  ApplianceSurfaceDecoration decoration,
  double side,
  TextDirection dir,
) {
  if (decoration.circle) return side / 2;
  final BorderRadius radius = switch (decoration.shape) {
    CircleBorder() || StadiumBorder() => BorderRadius.circular(side / 2),
    RoundedRectangleBorder(:final borderRadius) => borderRadius.resolve(dir),
    _ => (decoration.borderRadius ?? decoration.radius).resolve(dir),
  };
  return dir == TextDirection.rtl ? radius.topLeft.x : radius.topRight.x;
}

/// A latching key's lamp. A round or square lamp stands in the key's top end
/// corner, beside the glyph. A pill or a bar is too long for that corner,
/// and a corner rounded past the lamp leaves it outside the surface: then it
/// lies centred over the glyph in the band above it, a third of the band
/// high (at most the lamp's size), as clear of the glyph as of the border.
Widget _latchLamp(
  BuildContext context, {
  required bool lit,
  required double side,
  required double glyph,
  required ApplianceSurfaceDecoration face,
}) {
  final lamp = ApplianceTheme.of(context).lamp;
  final size = lamp.size - 2;
  final box = applianceLampBox(lamp.form, size);
  const inset = ApplianceSpacing.small - 2;
  if (box.width <= box.height) {
    // How far the lamp's outermost point stands in from the key's top and
    // end edges, and how far the corner's rounding reaches in.
    final reach = lamp.form == ApplianceLampForm.square
        ? inset
        : inset + size / 2 * (1 - math.sqrt1_2);
    final r = math.min(
      side / 2,
      _endCornerRadius(face, side, Directionality.of(context)),
    );
    final into = r - reach;
    if (into <= 0 || into * math.sqrt2 <= r - ApplianceSpacing.nudge) {
      return PositionedDirectional(
        top: inset,
        end: inset,
        child: ApplianceLamp(lit: lit, size: size),
      );
    }
  }
  final band = (side - glyph) / 2;
  final height = math.min(size, band / 3);
  return Positioned(
    top: (band - height) / 2,
    child: ApplianceLamp(lit: lit, size: height),
  );
}

// Appliance's answer to a state is the key's travel, depth and backlight:
// an app's fill and foreground hold in every state; disabled, the words fade.
final class _ApplianceTones extends RawStateTones {
  const _ApplianceTones();

  @override
  Color fill(Color base, Set<WidgetState> states) => base;

  @override
  Color foreground(Color base, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? base.withValues(alpha: base.a * 0.38)
      : base;

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}
