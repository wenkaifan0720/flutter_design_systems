/// Clay's keys: a coral volume for the one action a screen is for, white clay
/// for the others, words alone for the least, and a round ball for a glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'shared/corners.dart';
import 'popovers.dart' show ClayTooltip;
import 'surface.dart';
import 'shared/mound.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// The three kinds of Clay key, for [ClayButtonSurface].
enum ClayButtonKind {
  /// White clay: any action that is not the screen's one.
  clay,

  /// The coral accent: the one action a screen is for.
  filled,

  /// Words with no key: the least action.
  text,
}

/// A Clay key with its text: white clay by default, the coral accent with
/// [ClayButton.filled] for the one action a screen is for, and words alone
/// with [ClayButton.text] for the least. A press squashes the key into the
/// background: it lowers, its shadow tightens and its shade deepens.
///
/// A null [onPressed] turns it off: the key settles flat on the background and
/// its text greys.
///
/// ```dart
/// ClayButton.filled(onPressed: () {}, child: const Text('Add habit'))
/// ```
class ClayButton extends StatelessWidget {
  /// A white clay key: any action that is not the screen's one.
  const ClayButton({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.clay;

  /// The coral key: the one action a screen is for. With
  /// [isDestructiveAction] it is moulded in the danger colour, for a
  /// dialog's confirm.
  const ClayButton.filled({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.filled;

  /// Words with no key: the least action, a link-like one, and a destructive
  /// one where it lives. Its text stands on the keyline; its tap target
  /// reaches round them.
  const ClayButton.text({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = ClayButtonKind.text;

  /// The text on the key.
  final Widget child;

  /// Called on a press; null turns the key off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether the action destroys something: danger words, or a danger key
  /// under [ClayButton.filled].
  final bool isDestructiveAction;

  /// This key's own style, over [ClayThemeData]'s part theme for its kind.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`
  /// and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final ClayButtonKind _kind;

  /// A [ClayStyle] from single values, as Material's
  /// `ElevatedButton.styleFrom`, for [style] or a part theme: the [fill] and
  /// [foreground] hold in every state, as Clay answers a press, a hover and
  /// focus with its relief and glow rather than a tint; disabled, the key lies
  /// flat in its fill and its text fades, unless [disabledForeground] says
  /// otherwise. [depth] scales how far the key stands from the background (0
  /// flat), [shadows] cast in place of the clay's own, and the rest are
  /// [RawStyle]'s.
  ///
  /// ```dart
  /// ClayButton.filled(onPressed: () {}, style: ClayButton.styleFrom(fill: const Color(0xFF2F9E8F), shape: const StadiumBorder()), child: const Text('Save'))
  /// ```
  static ClayStyle styleFrom({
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
    tones: const _ClayTones(),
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
    final theme = ClayTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: clayCursor([
        style,
        switch (_kind) {
          ClayButtonKind.filled => theme.filledButtonStyle,
          ClayButtonKind.text => theme.textButtonStyle,
          ClayButtonKind.clay => theme.buttonStyle,
        },
      ]),
      semanticLabel: clayTextOf(child),
      excludeSemantics: clayTextOf(child) != null,
      builder: (context, states, _) => ClayButtonSurface(
        states: states,
        kind: _kind,
        icon: icon,
        isDestructiveAction: isDestructiveAction,
        style: style,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<ClayButtonKind>('kind', _kind))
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

/// A Clay key's surface in [states], with no press handling of its own: for a
/// part whose control is ui_core's (a dialog's keys) or the app's own.
///
/// ```dart
/// const ClayButtonSurface(states: {}, kind: ClayButtonKind.filled, child: Text('Save'))
/// ```
class ClayButtonSurface extends StatelessWidget {
  /// The surface of a key of [kind] reading [child].
  const ClayButtonSurface({
    super.key,
    required this.child,
    required this.states,
    this.kind = ClayButtonKind.clay,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The text on the key.
  final Widget child;

  /// The key's states.
  final Set<WidgetState> states;

  /// Its kind.
  final ClayButtonKind kind;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether the action destroys something.
  final bool isDestructiveAction;

  /// The key's own style, over [ClayThemeData]'s part theme for its kind.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return kind == ClayButtonKind.text
        ? _words(context, theme, states)
        : _key(context, theme, states);
  }

  Widget _key(
    BuildContext context,
    ClayThemeData theme,
    Set<WidgetState> states,
  ) {
    final c = theme.colors;
    final filled = kind == ClayButtonKind.filled;
    final layered = RawStyleOf([
      style,
      filled ? theme.filledButtonStyle : theme.buttonStyle,
    ], states);
    final disabled = states.contains(WidgetState.disabled);
    final fill =
        layered.backgroundColor ??
        (filled ? (isDestructiveAction ? c.danger : c.accent) : c.clay);
    final words =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : filled
            ? c.onColor(fill)
            : isDestructiveAction
            ? c.dangerText
            : c.text);
    final radius = clayCornerRadius(theme, layered, RawCorner.medium);
    // A disabled key lies level with the ground: no float, as Material's
    // disabled keys lose their elevation.
    var face = disabled
        ? ClaySurfaceDecoration.flat(
            c,
            color: layered.backgroundColor,
            radius: radius,
          ).copyWith(shadowOpacity: 0)
        : ClaySurfaceDecoration.raised(c, color: fill, radius: radius);
    face = clayStyledDecoration(face, theme, layered, RawCorner.medium)
        .copyWith(
          press: states.contains(WidgetState.pressed) ? 1 : 0,
          lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
          focus: states.contains(WidgetState.focused) ? 1 : 0,
        );
    // Room above and below the words as well, so a key grows with large
    // text instead of its words filling it.
    final padding =
        layered.padding(Directionality.of(context)) ??
        theme.density.padding(
          const EdgeInsets.symmetric(
            horizontal: ClaySpacing.large,
            vertical: ClaySpacing.small,
          ),
          least: 4,
        );
    return clayTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: clayBox(
          layered,
          Size(
            layered.minimumSize?.width ?? theme.controlHeight,
            clayGrownHeight(
              context,
              layered.minimumSize?.height ?? theme.controlHeight,
            ),
          ),
        ),
        child: AnimatedClaySurface(
          decoration: face,
          child: Padding(
            padding: padding,
            child: _content(theme, words, layered),
          ),
        ),
      ),
    );
  }

  Widget _words(
    BuildContext context,
    ClayThemeData theme,
    Set<WidgetState> states,
  ) {
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.textButtonStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final colour =
        layered.foregroundColor ??
        (disabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.dangerText
            : c.accentText);
    final padding =
        layered.padding(Directionality.of(context)) ?? EdgeInsets.zero;
    return clayTapTarget(
      context,
      layered,
      child: ConstrainedBox(
        constraints: clayBox(
          layered,
          Size(
            layered.minimumSize?.width ?? 0,
            clayGrownHeight(
              context,
              layered.minimumSize?.height ?? theme.controlHeight,
            ),
          ),
        ),
        child: ClayPressDepth(
          pressed: states.contains(WidgetState.pressed),
          builder: (depth) => _Puff(
            states: states,
            child: Transform.translate(
              offset: Offset(0, depth),
              child: Padding(
                padding: padding,
                child: _content(
                  theme,
                  Color.lerp(colour, c.text, 0.3 * depth)!,
                  layered,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(ClayThemeData theme, Color colour, RawStyleOf layered) {
    final weight = FontWeight.w600;
    final text = theme.textTheme.label
        .copyWith(
          color: colour,
          fontWeight: weight,
          fontVariations: clayWeight(weight),
        )
        .merge(layered.textStyle);
    return Align(
      alignment: layered.alignment ?? Alignment.center,
      widthFactor: 1,
      heightFactor: 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme.merge(
              data: IconThemeData(size: layered.iconSize ?? 20, color: colour),
              child: icon!,
            ),
            const SizedBox(width: ClaySpacing.small),
          ],
          Flexible(
            child: claySlot(
              child,
              text,
              (w, s) => RawCapCenter(
                capHeightFactor: theme.capHeightFactor,
                child: Text(
                  w,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: s,
                ),
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<ClayButtonKind>('kind', kind))
      ..add(IterableProperty<WidgetState>('states', states));
  }
}

/// A 0 to 1 press depth on Clay's press spring, for a part that draws its
/// own press (words, a row).
///
/// ```dart
/// ClayPressDepth(pressed: false, builder: (depth) => Opacity(opacity: 1 - depth / 4, child: const Text('Undo')))
/// ```
class ClayPressDepth extends StatefulWidget {
  /// [builder] at the depth of [pressed].
  const ClayPressDepth({
    super.key,
    required this.pressed,
    required this.builder,
  });

  /// Whether the part is held down.
  final bool pressed;

  /// Builds the part at a press depth, 0 (up) to 1 (all the way in).
  final Widget Function(double depth) builder;

  @override
  State<ClayPressDepth> createState() => _ClayPressDepthState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('pressed', value: pressed, ifTrue: 'pressed'));
  }
}

class _ClayPressDepthState extends State<ClayPressDepth>
    with SingleTickerProviderStateMixin {
  late final AnimationController _depth = AnimationController.unbounded(
    vsync: this,
    value: widget.pressed ? 1 : 0,
  );

  @override
  void didUpdateWidget(ClayPressDepth old) {
    super.didUpdateWidget(old);
    if (old.pressed != widget.pressed) {
      final policy = RawMotionPolicy.of(context);
      _depth.springTo(
        widget.pressed ? 1 : 0,
        policy.spatial(
          dampingRatio: ClayTheme.of(context).motion.pressSpring.dampingRatio,
          stiffness: ClayTheme.of(context).motion.pressSpring.stiffness,
        ),
      );
    }
  }

  @override
  void dispose() {
    _depth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _depth,
    builder: (context, _) => widget.builder(_depth.value.clamp(0.0, 1.0)),
  );
}

/// Words with no clay of their own: under the pointer or the keys a low
/// mound of clay comes up beneath them, a little wider than they are, as a
/// row's does; focused, its rim catches the focus glow. Nothing drawn round
/// the words.
class _Puff extends StatelessWidget {
  const _Puff({required this.states, required this.child});

  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final focused = states.contains(WidgetState.focused);
    final up = !states.contains(WidgetState.disabled);
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        PositionedDirectional(
          start: -ClaySpacing.small,
          end: -ClaySpacing.small,
          top: ClaySpacing.tight,
          bottom: ClaySpacing.tight,
          child: AnimatedClaySurface(
            decoration: clayMound(
              c,
              {
                if (up && focused) WidgetState.focused,
                if (up && states.contains(WidgetState.hovered))
                  WidgetState.hovered,
              },
              radius: theme.shapeScheme.corners.medium,
            ).copyWith(focus: up && focused ? 1 : 0, focusColor: c.focus),
          ),
        ),
        child,
      ],
    );
  }
}

enum _IconKind { clay, filled, plain }

/// A round Clay ball holding a glyph: white clay by default, coral with
/// [ClayIconButton.filled], or a bare glyph with [ClayIconButton.plain] (on
/// a bar, beside a field). [isSelected] holds a toggling ball on: it warms
/// toward the accent. Its [tooltip] stands over it on a hover, a long press
/// or the focus, as `IconButton.tooltip` does, and names it to a screen
/// reader and to `find.byTooltip`.
///
/// ```dart
/// ClayIconButton(onPressed: () {}, icon: const Icon(IconData(0x41)), tooltip: 'Edit')
/// ```
class ClayIconButton extends StatelessWidget {
  /// A white clay ball.
  const ClayIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconKind.clay;

  /// A coral ball: a screen's one action, when it is a glyph.
  const ClayIconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : isSelected = null,
       _kind = _IconKind.filled;

  /// A bare glyph: on a top bar, at a field's end.
  const ClayIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconKind.plain;

  /// Called on a press; null turns the ball off.
  final VoidCallback? onPressed;

  /// The glyph.
  final Widget icon;

  /// What the ball does: shown in a [ClayTooltip] over it, and its name to
  /// a screen reader.
  final String tooltip;

  /// Whether a toggling ball is on (warmed toward the accent); null for a
  /// ball that does not toggle, as `IconButton.isSelected`.
  final bool? isSelected;

  /// This ball's own style, over [ClayThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows` and `tapTargetSize`.
  final ClayStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // The tip names the ball, once: the button takes no label of its own,
    // as Material's IconButton under its Tooltip.
    return ClayTooltip(
      message: tooltip,
      child: RawButton(
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        selected: isSelected ?? false,
        semanticSelected: isSelected,
        excludeSemantics: true,
        mouseCursor: clayCursor([style, theme.iconButtonStyle]),
        builder: (context, states, _) {
          final layered = RawStyleOf([style, theme.iconButtonStyle], states);
          // The ball's side (a style's `minimumSize` names it, as Clay's
          // always has), then the style's sizes on each axis they give.
          Size box(double side) => layered.sizeOf(Size.square(side));
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final focused = states.contains(WidgetState.focused);
          final on = isSelected ?? false;
          final side = layered.minimumSize?.height ?? theme.controlHeight - 4;
          final glyph = layered.iconSize ?? 20;
          if (_kind == _IconKind.plain) {
            final colour =
                layered.foregroundColor ??
                (disabled
                    ? c.textDisabled
                    : on
                    ? c.accentText
                    : c.text);
            return clayTapTarget(
              context,
              layered,
              child: SizedBox.fromSize(
                size: box(side),
                child: AnimatedClaySurface(
                  // A bare glyph shows its press and its focus as a small well
                  // opening under it.
                  decoration: ClaySurfaceDecoration.well(c, radius: side / 2)
                      .copyWith(
                        lightOpacity: pressed || focused ? null : 0,
                        shadeOpacity: pressed || focused ? null : 0,
                        color: pressed || focused
                            ? null
                            : c.well.withValues(alpha: 0),
                        focus: focused ? 1 : 0,
                      ),
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(size: glyph, color: colour),
                      child: icon,
                    ),
                  ),
                ),
              ),
            );
          }
          final filled = _kind == _IconKind.filled;
          final fill = layered.backgroundColor ?? (filled ? c.accent : c.clay);
          ClaySurfaceDecoration face;
          if (disabled) {
            face = ClaySurfaceDecoration.flat(
              c,
              radius: side / 2,
            ).copyWith(shadowOpacity: 0);
          } else if (on) {
            // Held on, the ball warms toward the accent (or takes its style's
            // fill): what is chosen takes colour and stands up.
            face = ClaySurfaceDecoration.raised(
              c,
              color: layered.backgroundColor ?? clayChosenFill(c),
              radius: side / 2,
            );
          } else {
            face = ClaySurfaceDecoration.raised(
              c,
              color: fill,
              radius: side / 2,
            );
          }
          face =
              clayStyledDecoration(
                face,
                theme,
                layered,
                RawCorner.medium,
                own: side / 2,
              ).copyWith(
                press: pressed ? 1 : 0,
                lift: states.contains(WidgetState.hovered) ? 0.6 : 0,
                focus: focused ? 1 : 0,
              );
          final colour =
              layered.foregroundColor ??
              (disabled
                  ? c.textDisabled
                  : on
                  ? c.onColor(layered.backgroundColor ?? clayChosenFill(c))
                  : filled
                  ? c.onColor(fill)
                  : c.text);
          return clayTapTarget(
            context,
            layered,
            child: SizedBox.fromSize(
              size: box(side),
              child: AnimatedClaySurface(
                decoration: face,
                child: Center(
                  child: IconTheme.merge(
                    data: IconThemeData(size: glyph, color: colour),
                    child: icon,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(EnumProperty<_IconKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

// Clay's rule for a style made from single colours: the clay keeps its
// colour in every state, as Clay answers a press, a hover and focus with its
// relief and rim; disabled, its words fade to 38 %.
final class _ClayTones extends RawStateTones {
  const _ClayTones();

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
