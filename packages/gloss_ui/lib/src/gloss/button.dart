/// Gloss's keys: the jade gel key for the one action a screen is for, the
/// pearl key for the others, letterpressed words for the least, and the
/// round bead for a glyph.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/corners.dart';
import 'parts/key_paint.dart';
import 'surface.dart';
import 'theme.dart';

/// A Gloss key with its text: pearl by default, a jade gel key with
/// [GlossButton.filled] for the one action a screen is for, and
/// letterpressed words with [GlossButton.text] for the least. A press sinks
/// the key 1.5 px and dims its shine; it comes back with a little give.
///
/// A null [onPressed] turns it off: the key flattens and its text greys.
///
/// ```dart
/// GlossButton.filled(child: Text('Plan the week'), onPressed: () {})
/// ```
class GlossButton extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A pearl key: any action that is not the screen's one.
  const GlossButton({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.pearl;

  /// The jade gel key: the one action a screen is for. With
  /// [isDestructiveAction] it is moulded in ruby, for a dialog's confirm.
  const GlossButton.filled({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.gel;

  /// Letterpressed words with no key: the least action, a link-like one,
  /// and a destructive one where it lives. Its text stands on the keyline;
  /// its tap target reaches round them.
  const GlossButton.text({
    required this.child,
    super.key,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
  }) : _kind = GlossKeyKind.text;

  /// The content on the key.
  final Widget child;

  /// Called on a press; null turns the key off.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether the action destroys something: ruby words, or a ruby gel key
  /// under [GlossButton.filled].
  final bool isDestructiveAction;

  /// This key's own style, over [GlossThemeData]'s part theme for its kind.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
  final GlossStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final GlossKeyKind _kind;

  /// Whether it is words alone ([GlossButton.text]): no surface, its text
  /// standing in a slot a finger can reach, so a part that lays it under
  /// words sets it closer.
  bool get isTextOnly => _kind == GlossKeyKind.text;

  /// The same as [isTextOnly].
  @Deprecated('Use isTextOnly. This was deprecated in gloss_ui 4.1.0.')
  bool get isWordsOnly => isTextOnly;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    if (_kind == GlossKeyKind.text) return _buildText(context, theme);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states, _) => glossKeyPaint(
        context,
        states,
        kind: _kind,
        label: child,
        icon: icon,
        destructive: isDestructiveAction,
        style: style,
        partStyle: _kind == GlossKeyKind.gel
            ? theme.filledButtonStyle
            : theme.buttonStyle,
      ),
    );
  }

  Widget _buildText(BuildContext context, GlossThemeData theme) {
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.textButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        final colour =
            layered.foregroundColor ??
            (disabled
                ? c.textDisabled
                : isDestructiveAction
                ? c.danger
                : c.jadeText);
        final padding =
            layered.padding(Directionality.of(context)) ?? EdgeInsets.zero;
        final large = MediaQuery.textScalerOf(context).scale(10) >= 15;
        return RawTapTargetPadding(
          minSize: glossHitSize(context, layered),
          child: ConstrainedBox(
            constraints: glossConstraints(
              layered,
              minimum: Size(0, theme.controlHeight),
            ),
            child: _Pressed(
              motion: layered.motion,
              pressed: pressed,
              builder: (depth) => GlossGlazeHighlight(
                focused: focused,
                hovered: states.contains(WidgetState.hovered),
                pressed: states.contains(WidgetState.pressed),
                // An app's corners for the light, else its capsule.
                corners: glossCornersOf(
                  theme,
                  layered,
                  RawCorner.full,
                  Directionality.of(context),
                ),
                tint: true,
                child: Padding(
                  padding: padding,
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          IconTheme.merge(
                            data: IconThemeData(
                              size: layered.iconSize ?? 20,
                              color: colour,
                            ),
                            child: icon!,
                          ),
                          const SizedBox(width: GlossSpacing.tight + 2),
                        ],
                        Flexible(
                          child: DefaultTextStyle.merge(
                            maxLines: large ? 2 : 1,
                            overflow: TextOverflow.ellipsis,
                            style: glossLetterpress(
                              theme.textTheme.label.copyWith(
                                color: Color.lerp(colour, c.text, 0.25 * depth),
                              ),
                              c.copyWith(
                                letterpress: c.letterpress.withValues(
                                  alpha: c.letterpress.a * (1 - depth),
                                ),
                              ),
                            ).merge(layered.textStyle),
                            child: RawLabel(
                              capHeightFactor: theme.typeface.capHeight,
                              child: child,
                            ),
                          ),
                        ),
                      ],
                    ),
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
      ..add(EnumProperty<GlossKeyKind>('kind', _kind))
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

/// A 0 to 1 press depth on Gloss's press spring, for a part that draws its
/// own press (letterpressed words, a row).
class _Pressed extends StatefulWidget {
  const _Pressed({
    required this.pressed,
    required this.motion,
    required this.builder,
  });

  final RawMotion? motion;

  final bool pressed;
  final Widget Function(double depth) builder;

  @override
  State<_Pressed> createState() => _PressedState();
}

class _PressedState extends State<_Pressed>
    with SingleTickerProviderStateMixin {
  late final AnimationController _depth = AnimationController.unbounded(
    vsync: this,
    value: widget.pressed ? 1 : 0,
  );

  @override
  void didUpdateWidget(_Pressed old) {
    super.didUpdateWidget(old);
    if (old.pressed != widget.pressed) {
      (widget.motion ?? GlossTheme.of(context).motion.colour).drive(
        _depth,
        widget.pressed ? 1 : 0,
        mode: RawMotionPolicy.of(context).mode,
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

enum _IconButtonKind { pearl, gel, plain }

/// A round Gloss bead holding a glyph: pearl by default, jade gel with
/// [GlossIconButton.filled], or a bare letterpressed glyph with
/// [GlossIconButton.plain] (on a bar, beside a field). [isSelected] latches a
/// pearl bead in: it stays sunk and its glyph turns jade.
///
/// ```dart
/// GlossIconButton(onPressed: () {}, icon: const Icon(LucideIcons.heart), tooltip: 'Save')
/// ```
class GlossIconButton extends StatelessWidget {
  /// Builds the style for this part from Flutter values.
  static final styleFrom = glossStyleFrom;

  /// A pearl bead.
  const GlossIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.pearl;

  /// A jade gel bead: a screen's one action, when it is a glyph.
  const GlossIconButton.filled({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : isSelected = null,
       _kind = _IconButtonKind.gel;

  /// A bare glyph letterpressed into the surface it stands on.
  const GlossIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.plain;

  /// Called on a press; null turns the bead off.
  final VoidCallback? onPressed;

  /// The glyph.
  final Widget icon;

  /// What the bead does, for a screen reader.
  final String tooltip;

  /// Whether a toggling bead is on (latched in, its glyph jade); null for a
  /// bead that does not toggle, as `IconButton.isSelected`.
  final bool? isSelected;

  /// This bead's own style, over [GlossThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize`, `depth`, `shadows`, `tapTargetSize` and `motion`.
  final GlossStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconButtonKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: isSelected ?? false,
      // A key that latches: a button that is selected while latched, as
      // Flutter's IconButton(isSelected:) reads.
      semanticSelected: isSelected,
      semanticLabel: tooltip,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final on = isSelected ?? false;
        final focus = glossGlazeOf(c, states);
        final size = glossBodySize(
          layered,
          Size.square(theme.controlHeight - 8),
        );
        final glyph = layered.iconSize ?? 20;
        if (_kind == _IconButtonKind.plain) {
          final colour =
              layered.foregroundColor ??
              (disabled
                  ? c.textDisabled
                  : on
                  ? c.jadeText
                  : c.text);
          return RawTapTargetPadding(
            minSize: glossHitSize(context, layered),
            child: SizedBox.fromSize(
              size: size,
              child: _Pressed(
                motion: layered.motion,
                pressed: pressed,
                builder: (depth) => GlossGlazeHighlight(
                  focused: states.contains(WidgetState.focused),
                  hovered: states.contains(WidgetState.hovered),
                  pressed: states.contains(WidgetState.pressed),
                  corners: glossCornersOf(
                    theme,
                    layered,
                    RawCorner.full,
                    Directionality.of(context),
                  ),
                  inside: true,
                  tint: true,
                  child: Center(
                    child: Transform.translate(
                      offset: Offset(0, depth),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          size: glyph,
                          color: colour,
                          shadows: [
                            Shadow(
                              color: c.letterpress.withValues(
                                alpha: c.letterpress.a * (1 - depth),
                              ),
                              offset: Offset(0, c.letterpressBelow ? 1 : -1),
                            ),
                          ],
                        ),
                        child: icon,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        GlossSurfaceDecoration face;
        if (disabled) {
          face = GlossSurfaceDecoration.pearlOff(c);
        } else if (_kind == _IconButtonKind.gel) {
          face = GlossSurfaceDecoration.gel(c)
              .copyWith(travel: pressed ? 1 : 0);
        } else if (on) {
          // Latched in: sunk into its seat, its glyph lit.
          face = GlossSurfaceDecoration.well(c)
              .copyWith(foreground: c.jadeText, lift: -0.7);
        } else {
          face = GlossSurfaceDecoration.pearl(c)
              .copyWith(travel: pressed ? 1 : 0);
        }
        if (layered.backgroundColor != null) {
          face = face.glazed(layered.backgroundColor!);
        }
        face = face.copyWith(
          side: layered.side,
          shape: glossMould(layered, theme),
          depth: layered.depth,
          shadows: layered.shadows,
          foreground: layered.foregroundColor,
          focus: focus,
          // An app's corners for the bead, else its circle.
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.full,
            Directionality.of(context),
          ),
        );
        return RawTapTargetPadding(
          minSize: glossHitSize(context, layered),
          child: SizedBox.fromSize(
            size: size,
            child: AnimatedGlossSurface(
              motion: layered.motion,
              decoration: face,
              child: Center(
                child: IconTheme.merge(
                  data: IconThemeData(size: glyph, color: layered.iconColor),
                  child: icon,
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
      ..add(StringProperty('tooltip', tooltip))
      ..add(EnumProperty<_IconButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}
