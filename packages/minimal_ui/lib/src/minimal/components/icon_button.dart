import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/bar_actions.dart';
import '../helpers/face.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'button.dart';
import 'pressable.dart';

/// A [MinimalIconButton]'s register: `outline` the bar's bordered square,
/// `ghost` the bare glyph a row or a sheet header carries, `secondary` a
/// quiet filled square, and `primary` the accent square the one primary act
/// wears, as a primary [MinimalButton] does — the bar's `+`.
enum MinimalIconButtonVariant {
  /// The bar's bordered square.
  outline,

  /// The bare glyph.
  ghost,

  /// A square button with a neutral fill.
  secondary,

  /// The accent square of the one primary act, as a primary button's surface.
  primary,
}

/// Minimal's square icon control: a 32 px square (28 or 40 by [size])
/// holding an 18 px Lucide glyph — the top bar's actions, a row's overflow,
/// a sheet's close. The hit area pads out to the minimum tap target.
///
/// The default [variant] is ghost, or outline in a [MinimalAppBar].
/// Supply a [semanticLabel] so screen readers announce the button's action.
///
/// [selected] makes it an on/off control (a favourite star, a pin): on is
/// said in colour, as every Minimal choice is (the glyph goes from the muted
/// colour to the full one in every register, and a square's hairline turns to
/// the text colour), and a screen reader hears a button, selected when on, as
/// Flutter's `IconButton(isSelected:)` says it; null is a plain action, its
/// glyph in the text colour.
///
/// [style] dresses one, `components.iconButton` every one: fill,
/// foreground, edge or side, overlay, shape (else `shapes.small`),
/// minimumSize (the square's side) and iconSize, resolved with
/// [WidgetState.selected] when on. `density` moves the square's side;
/// `t.borderWidth` is the outline's border.
///
/// ```dart
/// MinimalAppBar(title: 'Today', actions: [MinimalIconButton(Icon(LucideIcons.search), semanticLabel: 'Search', onPressed: search)])
/// ```
class MinimalIconButton extends StatelessWidget {
  /// A button showing [icon], called [semanticLabel].
  const MinimalIconButton(
    this.icon, {
    super.key,
    this.onPressed,
    this.variant,
    this.semanticLabel,
    this.size = MinimalButtonSize.medium,
    this.selected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its glyph.
  final Widget icon;

  /// What the control does, in words: announced, never printed.
  final String? semanticLabel;

  /// Its press; null disables it.
  final VoidCallback? onPressed;

  /// The register; null derives it: `outline` in a top bar's actions,
  /// `ghost` anywhere else.
  final MinimalIconButtonVariant? variant;

  /// Its square, as a [MinimalButton]'s height: 28 ([MinimalButtonSize.small],
  /// for a dense row or a pill), 32 (the default) or 40.
  final MinimalButtonSize size;

  /// Whether an on/off control is on; null for a plain action.
  final bool? selected;

  /// This control's style, over `components.iconButton`.
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `iconSize`, `depth`,
  /// `shadows` and `tapTargetSize`.
  final MinimalStyle? style;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final variant =
        this.variant ??
        (MinimalBarActions.contains(context)
            ? MinimalIconButtonVariant.outline
            : MinimalIconButtonVariant.ghost);
    final on = selected ?? false;
    // Off, a toggle's glyph is muted in any register (the rest stay muted);
    // a plain action's glyph is the ink.
    final glyphInk = selected == false ? t.mutedForeground : t.foreground;
    final (tone, toneInk, border) = switch (variant) {
      // On is said in ink: the glyph goes from the muted ink to the full
      // one, and a bordered square's hairline turns to the ink. No tint.
      MinimalIconButtonVariant.outline => (
        t.background,
        glyphInk,
        on ? t.foreground : t.border,
      ),
      MinimalIconButtonVariant.ghost => (
        null,
        on ? t.foreground : t.mutedForeground,
        null,
      ),
      MinimalIconButtonVariant.secondary => (
        t.muted,
        glyphInk,
        on ? t.foreground : null,
      ),
      // The act to take wears the accent, as a primary button does; on,
      // it keeps it (it is already the loudest register).
      MinimalIconButtonVariant.primary => (
        t.primary,
        t.primaryForeground,
        null,
      ),
    };
    // Out of use, a filled square takes the muted fill and the ink, as a
    // button out of use does, and fades as one.
    final out = onPressed == null;
    final bg = out && tone != null ? t.muted : tone;
    final fg = out ? t.foreground : toneInk;
    final square = t.density.height(switch (size) {
      MinimalButtonSize.small => MinimalChromeMetrics.controlSm,
      MinimalButtonSize.medium => MinimalChromeMetrics.barControl,
      MinimalButtonSize.large => MinimalChromeMetrics.controlLg,
    });
    final layers = <MinimalStyle?>[style, t.components.iconButton];
    final rest = RawStyleOf(layers, const {});
    return MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      // A control with no action is disabled.
      enabled: onPressed != null,
      semanticLabel: semanticLabel,
      selected: selected,
      style: rest.press,
      shape: rest.outline(t, RawCorner.small),
      backgroundColor: rest.backgroundColor ?? bg,
      foregroundColor: rest.foregroundColor ?? fg,
      builder: (context, states) {
        final so = RawStyleOf(layers, states);
        // A style's `minimumSize`, `fixedSize` and `maximumSize` size the
        // square; the press round it keeps the tap floor.
        final face = so.boxSize(Size.square(square));
        // The face lerps to each state: on, off, a style's own states.
        return MinimalAnimatedBox(
          width: face.width,
          height: face.height,
          // A letter for a glyph (B for bold) sits in the middle, as an
          // icon does, rather than at the square's top start.
          alignment: Alignment.center,
          decoration: minimalFrame(
            so.outline(t, RawCorner.small),
            fill: so.backgroundColor ?? bg ?? const Color(0x00000000),
            side: so.borderSide(border, t.borderWidth),
            shadows: so.lift(t, null),
          ),
          foregroundColor: so.foregroundColor ?? fg,
          // A letter wears the ink as an icon does, so on and off show.
          builder: (context, ink) => DefaultTextStyle.merge(
            style: TextStyle(color: ink ?? fg),
            child: minimalGlyph(
              icon,
              size:
                  so.iconSize ??
                  switch (size) {
                    MinimalButtonSize.small => MinimalIconSize.i16,
                    MinimalButtonSize.medium => MinimalIconSize.i18,
                    MinimalButtonSize.large => MinimalIconSize.i20,
                  },
              color: ink ?? fg,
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
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        EnumProperty<MinimalIconButtonVariant>(
          'variant',
          variant,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<MinimalButtonSize>(
          'size',
          size,
          defaultValue: MinimalButtonSize.medium,
        ),
      )
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}
