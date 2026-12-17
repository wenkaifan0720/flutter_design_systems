/// Lacquer's buttons: a lacquer plate strung with brass twice (its border and a
/// line 3 px inside), the primary (polished brass in dark mode, red lacquer
/// strung with brass in light mode), a destructive oxblood plate strung in brass,
/// text in brass,
/// and the icon button. Square-cornered: steps are for large surfaces.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'fonts.dart';
import 'button_look.dart';
import 'corners.dart';
import 'plate.dart';
import 'states.dart';
import 'theme.dart';
import 'ground.dart';
import 'merge.dart';

/// A button. [LacquerButton] is a lacquer plate strung with brass twice;
/// [LacquerButton.primary], one to a screen, is polished brass with a
/// lacquer line inlaid in dark mode and the palette's lacquer (red in Laque
/// noire) strung with brass in light mode; [LacquerButton.text] brass text.
/// [isDestructiveAction] turns a primary to oxblood (in light mode deeper than the
/// lacquer of a main action) and the others' text to the palette's
/// danger; their borders, inlays and focus lines stay brass.
///
/// A hover lifts the lacquer, a press sinks it a pixel; keyboard focus
/// raises two slim inlaid lines at its ends; when off it goes matte.
///
/// ```dart
/// LacquerButton.primary(onPressed: save, child: const Text('Save book'))
/// ```
class LacquerButton extends StatelessWidget {
  /// A lacquer button.
  const LacquerButton({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.lacquer;

  /// The primary button: the screen's main action.
  const LacquerButton.primary({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.primary;

  /// Brass text: a quiet action.
  const LacquerButton.text({
    super.key,
    required this.onPressed,
    this.onLongPress,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel,
  }) : _kind = LacquerButtonKind.text;

  final LacquerButtonKind _kind;

  /// What a press does; null, the button is off.
  final VoidCallback? onPressed;

  /// What a long press does.
  final VoidCallback? onLongPress;

  /// Its text (a [Text] is set in tracked capitals).
  final Widget child;

  /// A glyph before the text.
  final Widget? icon;

  /// Whether it destroys something: vermilion.
  final bool isDestructiveAction;

  /// Overrides, over the theme's button style.
  ///
  /// Its `shape` (as given), else `borderRadius`, else `corners` (each
  /// corner's step in the theme's scale) is its outline; `side` its border.
  ///
  /// Also `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final LacquerStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The name a screen reader says, when not its text.
  final String? semanticLabel;

  LacquerStyle? _themed(LacquerThemeData t) => switch (_kind) {
    LacquerButtonKind.lacquer => t.buttonStyle,
    LacquerButtonKind.primary => t.primaryButtonStyle,
    LacquerButtonKind.text => t.textButtonStyle,
  };

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      onLongPress: onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final layered = RawStyleOf([style, _themed(theme)], states);
          final dir = Directionality.of(context);
          final off = states.contains(WidgetState.disabled);
          final c = theme.colors;
          final look = lacquerButtonLook(
            theme,
            _kind,
            off: off,
            danger: isDestructiveAction,
          );
          final ink = layered.foregroundColor ?? look.ink;
          final shape = lacquerShape(
            theme,
            _kind == LacquerButtonKind.text
                ? RawCorner.extraSmall
                : RawCorner.small,
            corners: layered.corners,
            shape: layered.shape,
            borderRadius: layered.borderRadius,
          );
          final plate = LacquerPlate(
            shape: shape,
            colors: c,
            fill: layered.backgroundColor ?? look.fill,
            brass: look.brass && layered.backgroundColor == null ? 1 : 0,
            flush: true,
            edge: layered.sideColor ?? look.edge,
            side: lacquerStateSide(layered, theme),
            stroke: theme.stroke,
            inlayInset: LacquerTheme.of(context).metrics.inlayInset,
            inlay: look.inlay,
            overlay: _kind == LacquerButtonKind.text
                ? ink.withValues(alpha: 0.06 * v.hover)
                : lacquerPlateOverlay(
                    v,
                    look.brass ? c.onMetal : ink,
                    metal: c.metal,
                    brass: look.brass ? 1 : 0,
                    sheen: theme.ornament.polish,
                    fill: look.fill,
                    // By day a press polishes the main action's lacquer
                    // well toward brass, as far as the theme's polish goes.
                    polish:
                        _kind == LacquerButtonKind.primary &&
                            c.brightness != Brightness.dark &&
                            !isDestructiveAction &&
                            !off &&
                            look.fill != null &&
                            theme.ornament.polish > 0
                        ? 0.6 * theme.ornament.polish
                        : null,
                  ),
            lines: look.lines,
            linesT: v.focus,
            linesInset: _kind == LacquerButtonKind.text ? 3 : 8,
            trim: _kind == LacquerButtonKind.text
                ? null
                : LacquerMerge.resolve(context, kind: LacquerButton) ==
                      LacquerMerge.separate
                ? theme.trim
                : LacquerGroundScope.trimOf(context, theme.trim),
            trimColor: off
                ? look.edge
                : look.brass
                ? c.inlayOnMetal
                : look.inlay.a > 0
                ? look.inlay
                : (layered.sideColor ?? look.edge),
          );
          final padding =
              layered.padding(dir) ??
              EdgeInsets.symmetric(
                horizontal:
                    (_kind == LacquerButtonKind.text ? 12 : 22) +
                    theme.density.paddingDelta,
                // Room above and below the words once they outgrow the
                // button's height (a large text size, a second line); at
                // 1x the height holds them with more.
                vertical: LacquerSpacing.small,
              );
          final textStyle = theme.textTheme.button
              .copyWith(color: ink)
              .merge(layered.textStyle);
          return RawTapTargetPadding(
            child: ConstrainedBox(
              constraints: lacquerConstraints(
                layered,
                minHeight: lacquerGrownHeight(
                  context,
                  theme.metrics.controlHeight,
                ),
                minWidth: _kind == LacquerButtonKind.text ? 48 : 72,
              ),
              child: Transform.translate(
                offset: Offset(0, v.press),
                child: CustomPaint(
                  painter: LacquerPlatePainter(plate, dir),
                  child: Padding(
                    padding: padding,
                    child: Opacity(
                      opacity: _kind == LacquerButtonKind.text
                          ? 1 - 0.3 * v.press
                          : 1,
                      child: LacquerLabel(
                        icon: icon,
                        iconSize: layered.iconSize ?? 17,
                        style: textStyle,
                        maxLines: 2,
                        child: lacquerCaps(child),
                      ),
                    ),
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
      ..add(EnumProperty<LacquerButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      );
  }
}

/// A glyph and text, centred on the text's capitals: what a Lacquer
/// button, chip or tab holds. The text keeps to [maxLines] lines, then end
/// in an ellipsis.
class LacquerLabel extends StatelessWidget {
  /// A label.
  const LacquerLabel({
    super.key,
    required this.child,
    required this.style,
    this.icon,
    this.iconSize = 17,
    this.gap = LacquerSpacing.small,
    this.maxLines = 1,
  });

  /// The text.
  final Widget child;

  /// Their style; the glyph takes its colour.
  final TextStyle style;

  /// A glyph before the text.
  final Widget? icon;

  /// The glyph's size before text scaling.
  final double iconSize;

  /// The space between glyph and text.
  final double gap;

  /// The most lines the text takes: one for a chip or a tab, two for a
  /// button, whose text wraps at a large text size rather than end cut
  /// short.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final words = DefaultTextStyle(
      style: style,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
      child: RawCapCenter(
        capHeightFactor: lacquerCapHeightFactor,
        child: child,
      ),
    );
    return IconTheme.merge(
      data: IconThemeData(
        color: style.color,
        size: MediaQuery.textScalerOf(context).scale(iconSize),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[icon!, SizedBox(width: gap)],
          Flexible(child: words),
        ],
      ),
    );
  }
}

/// A glyph you press: the bars' actions, a row's more. Lacquer under a
/// hover, sunk under a press, two inlaid lines at its sides under keyboard
/// focus. [semanticLabel] names it.
///
/// ```dart
/// LacquerIconButton(icon: const Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)
/// ```
class LacquerIconButton extends StatelessWidget {
  /// An icon button.
  const LacquerIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.selected = false,
  });

  /// The glyph.
  final Widget icon;

  /// Its name to a screen reader.
  final String semanticLabel;

  /// What a press does; null, off.
  final VoidCallback? onPressed;

  /// Overrides, over the theme's icon button style.
  ///
  /// Its `shape` (as given), else `borderRadius`, else `corners` (each
  /// corner's step in the theme's scale) is its outline; `side` its border.
  ///
  /// Also `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
  final LacquerStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether it is on (a toggled tool): its glyph in brass, and a screen
  /// reader hears it selected.
  final bool selected;

  /// Its side.
  static const double size = 40;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: selected,
      // On, a toggle button: a button that is selected, as Flutter's
      // IconButton(isSelected:) reads; off, a plain button.
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel,
      excludeSemantics: true,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) {
          final c = theme.colors;
          final layered = RawStyleOf([style, theme.iconButtonStyle], states);
          final off = states.contains(WidgetState.disabled);
          final ink =
              layered.foregroundColor ??
              (off ? c.textDisabled : (selected ? c.accent : c.text));
          final box = lacquerSizeOf(
            layered,
            Size.square(layered.minimumSize?.shortestSide ?? size),
          );
          return RawTapTargetPadding(
            child: SizedBox.fromSize(
              size: box,
              child: Transform.translate(
                offset: Offset(0, v.press),
                child: CustomPaint(
                  painter: LacquerPlatePainter(
                    LacquerPlate(
                      shape: lacquerShape(
                        theme,
                        RawCorner.small,
                        corners: layered.corners,
                        shape: layered.shape,
                        borderRadius: layered.borderRadius,
                      ),
                      colors: c,
                      fill: layered.backgroundColor,
                      edge: layered.sideColor ?? const Color(0x00000000),
                      side: lacquerStateSide(layered, theme),
                      overlay: lacquerPlateOverlay(
                        v,
                        c.text,
                        metal: c.metal,
                        sheen: theme.ornament.polish,
                      ),
                      lines: c.accent,
                      linesT: v.focus,
                      linesInset: 4,
                      stroke: theme.stroke,
                    ),
                    Directionality.of(context),
                  ),
                  child: Center(
                    // A letter for a glyph ("B") takes the glyph's ink too.
                    child: DefaultTextStyle.merge(
                      style: TextStyle(color: ink),
                      child: IconTheme.merge(
                        data: IconThemeData(
                          color: ink,
                          size: layered.iconSize ?? 20,
                        ),
                        child: icon,
                      ),
                    ),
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
    properties.add(StringProperty('semanticLabel', semanticLabel));
  }
}
