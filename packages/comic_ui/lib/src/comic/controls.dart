// Routine controls share Comic's ink, lettering and conventional corner scale.
// Speech balloons belong to messages, not to actions or editing surfaces.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'glyphs.dart';
import 'parts/in_field.dart';
import 'parts/track.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'parts/lettered.dart';
import 'parts/lettering.dart';

import 'parts/field_icon.dart';
import 'parts/geometry.dart';
import 'parts/reach.dart';
import 'layout.dart';
import 'press.dart';
import 'theme.dart';
import 'parts/field_error.dart';
import 'parts/value_error.dart';
import 'localizations.dart';
import 'editing.dart';
import 'tell.dart';
import 'parts/cap_label.dart';
import 'parts/list_open.dart';
import 'parts/menu_open.dart';
import 'parts/style_guard.dart';
import 'parts/take_key.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/corners.dart';
import 'parts/content.dart';
import 'parts/glyph_box.dart';
import 'parts/glyph.dart';

// The ink on a button's own face. On a lamp panel or a chosen row the theme's text takes that fill's letters, which the
// dark theme's face does not carry; a button with a [fill] of its own keeps them.
Color _faceInk(BuildContext context, ComicColors c, Color? fill) => !c.dark
    ? c.onPaper
    : fill == null && ComicLettered.of(context)
    ? c.darkModeLine
    : c.text;

// Marks retain a four-pixel reading gutter within the caller's outline, two in a field.
// Their hit target grows with the face.
double _markExtent(
  double base,
  double glyph,
  OutlinedBorder? shape,
  BorderSide rim,
  TextDirection direction, {
  bool vertical = false,
  double clearance = 4,
}) {
  final dimensions = shape?.dimensions.resolve(direction) ?? EdgeInsets.zero;
  final body = shape is CircleBorder || shape is StadiumBorder
      ? (glyph + 2 * clearance) * math.sqrt2
      : glyph + 2 * clearance + 2 * comicCornerInset(shape, direction);
  // The face a shape needs is taken up to a whole, even size: inside an even target (the floor, 40) it then has as much
  // room on either side, so it stands on whole pixels with its centre on the target's, beside a bar's title.
  final needed =
      body +
      (vertical ? dimensions.vertical : dimensions.horizontal) +
      2 * rim.width +
      .5;
  return math.max(base, 2 * (needed / 2 - 1e-6).ceilToDouble());
}

/// The size of a [ComicButton].
enum ComicButtonSize {
  /// Smaller text, in a button as high as [medium].
  small,

  /// The usual size.
  medium,

  /// A higher button, with the text of [medium].
  large,
}

/// A button with an outline.
///
/// Use [ComicButton.filled] for the main one of a page, and [ComicButton.text]
/// for the least important ones. With [isDestructiveAction] each has the colour
/// of danger.
///
/// ```dart
/// ComicButton.filled(icon: Icon(ComicGlyphs.plus), onPressed: () {}, child: Text('New plan'))
/// ```
class ComicButton extends StatelessWidget {
  /// A button with an outline, with [child] as its label.
  const ComicButton({
    super.key,
    required this.child,
    this.onPressed,
    this.icon,
    this.leading,
    this.size = ComicButtonSize.medium,
    this.busy = false,
    this.showBusy,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isDestructiveAction = false,
  }) : _variant = _ButtonVariant.outlined;

  /// A button in the main colour, for the one main action of a page.
  const ComicButton.filled({
    super.key,
    required this.child,
    this.onPressed,
    this.icon,
    this.leading,
    this.size = ComicButtonSize.medium,
    this.busy = false,
    this.showBusy,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isDestructiveAction = false,
  }) : _variant = _ButtonVariant.filled;

  /// A button without a box, for the least important actions.
  const ComicButton.text({
    super.key,
    required this.child,
    this.onPressed,
    this.icon,
    this.leading,
    this.size = ComicButtonSize.medium,
    this.busy = false,
    this.showBusy,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    this.isDestructiveAction = false,
  }) : _variant = _ButtonVariant.text;

  final _ButtonVariant _variant;

  /// The label. A [Text] is written in capitals.
  final Widget child;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onPressed;

  /// An icon before the text; null for none.
  final Widget? icon;

  /// A widget before the label, in place of [icon].
  final Widget? leading;

  /// The size.
  final ComicButtonSize size;

  /// Whether its action is running: it shows a spinner and can't be pressed.
  final bool busy;

  /// Whether the spinner shows; as [busy] when null. Set it to show the spinner
  /// later than [busy].
  final bool? showBusy;

  /// Whether the button fills the width it is given.
  final bool expand;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// {@template comic.style}
  /// Its style, over the theme's for this component.
  /// {@endtemplate}
  ///
  /// Also uses `iconColor`, `overlayColor`, `alignment`, `iconSize` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// Makes a [ComicStyle] for [style] or the theme from single values, which
  /// are the same in every state.
  ///
  /// For a value that changes with the state, build a [ComicStyle] with a
  /// `WidgetStateProperty`.
  static ComicStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? edge,
    BorderSide? side,
    OutlinedBorder? shape,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    TextStyle? textStyle,
    double? iconSize,
  }) {
    WidgetStateProperty<T?>? all<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll<T?>(value);
    return ComicStyle(
      backgroundColor: all(fill),
      foregroundColor: all(foreground),
      sideColor: all(edge),
      side: all(side),
      shape: all(shape),
      padding: all(padding),
      minimumSize: all(minimumSize),
      textStyle: all(textStyle),
      iconSize: all(iconSize),
    );
  }

  /// Whether the action destroys something, such as deleting. It then has the
  /// colour of danger.
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => switch (_variant) {
    _ButtonVariant.filled => _Filled(
      child,
      style: style,
      icon: icon,
      leading: leading,
      onPressed: onPressed,
      busy: busy,
      size: size,
      expand: expand,
      showBusy: showBusy,
      focusNode: focusNode,
      autofocus: autofocus,
      isDestructiveAction: isDestructiveAction,
    ),
    _ButtonVariant.outlined when !isDestructiveAction => _Outlined(
      child,
      style: style,
      icon: icon,
      leading: leading,
      onPressed: onPressed,
      busy: busy,
      size: size,
      expand: expand,
      showBusy: showBusy,
      focusNode: focusNode,
      autofocus: autofocus,
    ),
    _ButtonVariant.outlined || _ButtonVariant.text => _Action(
      label: child,
      onPressed: onPressed,
      icon: icon,
      style: style,
      leading: leading,
      busy: busy,
      showBusy: showBusy,
      expand: expand,
      focusNode: focusNode,
      autofocus: autofocus,
      size: size,
      isDestructiveAction: isDestructiveAction,
      boxed: _variant == _ButtonVariant.outlined,
    ),
  };

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<ComicButtonSize>(
          'size',
          size,
          defaultValue: ComicButtonSize.medium,
        ),
      )
      ..add(
        FlagProperty('busy', value: busy, ifTrue: 'busy', defaultValue: false),
      )
      ..add(DiagnosticsProperty<bool>('showBusy', showBusy, defaultValue: null))
      ..add(
        FlagProperty(
          'expand',
          value: expand,
          ifTrue: 'expand',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
          defaultValue: false,
        ),
      );
  }
}

enum _ButtonVariant { outlined, filled, text }

// [ComicButton.filled]: the primary action, in the primary colour with Comic's inked outline (the danger tone when
// destructive). Its face and label align with the outlined and text buttons of the same size.
class _Filled extends StatelessWidget {
  const _Filled(
    this.label, {
    this.style,
    this.icon,
    this.leading,
    this.onPressed,
    required this.busy,
    required this.size,
    required this.expand,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
    required this.isDestructiveAction,
  });

  /// Whether its action is running: it shows a spinner and can't be pressed.
  final bool busy;

  /// Whether to fill the available width.
  final bool expand;

  /// Whether the spinner shows; as [busy] when null.
  final bool? showBusy;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  final ComicButtonSize size;
  final Widget label;
  final Widget? icon;
  final Widget? leading;
  final VoidCallback? onPressed;
  final bool isDestructiveAction;
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final small = size == ComicButtonSize.small;
    final layers = [style, t.components.filledButtonStyle];
    final look = comicStyleOf(layers, const {});
    final drawn = ComicPressable(
      look: look,
      onPressed: onPressed,
      semanticLabel: comicTextOf(label),
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      outline: comicPartShapes(t, look, RawCorner.small),
      overlay: look.overlayColor,
      // The pointer's tint is in the letters' ink: the text's own would not show on the fill.
      tintColor:
          look.foregroundColor ?? (isDestructiveAction ? c.card : c.onPrimary),
      plate: true,
      builder: (context, states) {
        final look = comicStyleOf(layers, states);
        final ink =
            look.foregroundColor ??
            (isDestructiveAction ? c.card : c.onPrimary);
        final text = comicDisplayFor(
          (comicTextOf(label) ?? ''),
          small ? t.type.buttonSmall : t.type.button,
          locale: Localizations.maybeLocaleOf(context),
        ).merge(look.textStyle).copyWith(color: ink);
        final minimum = look.minimumSize;
        // A field's height at every density (ComicTrack.fieldHeight): a button beside a field or a select stands as
        // tall as it (compact had buttons at 40 beside fields at 44).
        final height = size == ComicButtonSize.large
            ? math.max(ComicTrack.fieldHeight(context), t.density.height(56))
            : ComicTrack.fieldHeight(context);
        final padding =
            look.padding(Directionality.of(context)) ??
            t.density.padding(
              EdgeInsets.symmetric(
                horizontal: ComicSpace.gap,
                // In a field its text needs no space above it.
                vertical: ComicInField.isRound(context) ? 0 : ComicSpace.near,
              ),
            );
        final rim = comicFilledBorderSide(t, look, c.darkModeLine);
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) {
            final content = ConstrainedBox(
              constraints: _inField(
                context,
                comicSizeBox(
                  look,
                  Size(minimum?.width ?? 0, minimum?.height ?? height),
                ),
              ),
              child: Padding(
                padding: padding.add(shape?.dimensions ?? EdgeInsets.zero),
                child: Align(
                  alignment: look.alignment ?? Alignment.center,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ComicFitRow(
                    fill: leading == null && icon == null && !(showBusy ?? busy)
                        ? 0
                        : 1,
                    gap: 8,
                    shrink: true,
                    children: [
                      if (showBusy ?? busy)
                        ComicCircularProgressIndicator(
                          size: look.iconSize ?? 20,
                          color: look.iconColor ?? ink,
                        )
                      else if (leading != null)
                        ExcludeSemantics(child: leading!)
                      else if (icon != null)
                        ComicGlyphBox(
                          icon!,
                          size: look.iconSize ?? (small ? 17 : 20),
                          color: look.iconColor ?? ink,
                        ),
                      ComicCapLabel(
                        child: comicText(
                          label,
                          text,
                          capitals: true,
                          textScaler: comicLetteringScaler(context, text),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
            return ComicStateDecoration(
              decoration: ShapeDecoration(
                color:
                    look.backgroundColor ??
                    (isDestructiveAction ? c.tones.danger : c.primary),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              child: content,
            );
          },
        );
      },
    );
    return ComicButtonWidthLimit(
      child: expand ? SizedBox(width: double.infinity, child: drawn) : drawn,
    );
  }
}

// [ComicButton]: a plain button, a square box in the lettering. It hugs its word unless a stretching column widens it,
// and a long word wraps inside it.
class _Outlined extends StatelessWidget {
  const _Outlined(
    this.label, {
    this.style,
    this.onPressed,
    this.icon,
    this.leading,
    required this.busy,
    required this.size,
    required this.expand,
    this.showBusy,
    this.focusNode,
    this.autofocus = false,
  });

  /// Whether its action is running: it shows a spinner and can't be pressed.
  final bool busy;

  /// Whether to fill the available width.
  final bool expand;

  /// Whether the spinner shows; as [busy] when null.
  final bool? showBusy;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  final ComicButtonSize size;

  /// {@macro comic.label}
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  final Widget? leading;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// Its style, over [ComicComponentThemes.buttonStyle].
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final small = size == ComicButtonSize.small;
    final layers = [style, t.components.buttonStyle];
    final look = comicStyleOf(layers, const {});
    final drawn = ComicPressable(
      look: look,
      onPressed: onPressed,
      semanticLabel: comicTextOf(label),
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      outline: comicPartShapes(t, look, RawCorner.small),
      overlay: look.overlayColor,
      plate: true,
      builder: (context, states) {
        final look = comicStyleOf(layers, states);
        // Disabled: the words and the rim in the disabled ink, flat, as a
        // disabled filled button's words are; with no print and its own ink
        // it would read as a key held down.
        final off = !states.enabled;
        final ink =
            look.foregroundColor ??
            (off
                ? comicDisabledInk(c)
                : _faceInk(context, c, look.backgroundColor));
        final text = comicDisplayFor(
          (comicTextOf(label) ?? ''),
          small ? t.type.buttonSmall : t.type.button,
          locale: Localizations.maybeLocaleOf(context),
        ).merge(look.textStyle).copyWith(color: ink);
        final minimum = look.minimumSize;
        // A field's height at every density (ComicTrack.fieldHeight): a button beside a field or a select stands as
        // tall as it (compact had buttons at 40 beside fields at 44).
        final height = size == ComicButtonSize.large
            ? math.max(ComicTrack.fieldHeight(context), t.density.height(56))
            : ComicTrack.fieldHeight(context);
        final padding =
            look.padding(Directionality.of(context)) ??
            t.density.padding(
              EdgeInsets.symmetric(
                horizontal: ComicSpace.gap,
                // In a field its text needs no space above it.
                vertical: ComicInField.isRound(context) ? 0 : ComicSpace.near,
              ),
            );
        final given = comicBorderSide(t, look, c.darkModeLine);
        final rim = off && look.side == null && look.sideColor == null
            ? given.copyWith(color: comicDisabledInk(c))
            : given;
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) {
            // A button keeps to a measure (200 on a phone, 320 on a desk), never narrower than its widest word: its
            // words wrap between words, at any text size, never inside one.
            final glyph = (showBusy ?? busy) || leading != null || icon != null
                ? (look.iconSize ?? 20) + 8
                : 0.0;
            final measure = math.max(
              t.desk ? 320.0 : 200.0,
              comicWidestWord(
                    upperCaseFor(
                      (comicTextOf(label) ?? ''),
                      Localizations.maybeLocaleOf(context),
                    ),
                    text,
                    textScaler: comicLetteringScaler(context, text),
                  ) +
                  glyph +
                  padding.horizontal +
                  (shape?.dimensions.horizontal ?? 0) +
                  1,
            );
            final content = ConstrainedBox(
              constraints: _inField(
                context,
                look.fixedSize == null && look.maximumSize == null
                    ? BoxConstraints(
                        minWidth: minimum?.width ?? 0,
                        minHeight: minimum?.height ?? height,
                        maxWidth: expand ? double.infinity : measure,
                      )
                    : comicSizeBox(
                        look,
                        Size(minimum?.width ?? 0, minimum?.height ?? height),
                      ),
              ),
              child: Padding(
                padding: padding.add(shape?.dimensions ?? EdgeInsets.zero),
                child: Align(
                  alignment: look.alignment ?? Alignment.center,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ComicFitRow(
                    fill:
                        (leading == null && icon == null && !(showBusy ?? busy))
                        ? 0
                        : 1,
                    gap: 8,
                    shrink: true,
                    children: [
                      if (showBusy ?? busy)
                        ComicCircularProgressIndicator(
                          size: look.iconSize ?? 20,
                          color: look.iconColor ?? ink,
                        )
                      else if (leading != null)
                        ExcludeSemantics(child: leading!)
                      else if (icon != null)
                        ComicGlyphBox(
                          icon!,
                          size: look.iconSize ?? (small ? 17 : 20),
                          color: look.iconColor ?? ink,
                        ),
                      ComicCapLabel(
                        child: comicText(
                          label,
                          text,
                          capitals: true,
                          textScaler: comicLetteringScaler(context, text),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
            return ComicStateDecoration(
              decoration: ShapeDecoration(
                color: look.backgroundColor ?? (c.dark ? c.card : c.control),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              child: content,
            );
          },
        );
      },
    );
    return ComicButtonWidthLimit(
      child: expand ? SizedBox(width: double.infinity, child: drawn) : drawn,
    );
  }
}

/// A square button with an icon. Give it a [semanticLabel].
///
/// ```dart
/// ComicIconButton(Icon(ComicGlyphs.bell), semanticLabel: 'Alerts', onPressed: () {})
/// ```
class ComicIconButton extends StatelessWidget {
  /// A button with [icon].
  const ComicIconButton(
    this.icon, {
    super.key,
    this.style,
    required this.semanticLabel,
    this.onPressed,
    this.size = 40,
    this.focusNode,
    this.isSelected = false,
    this.badge,
    this.badgeLabel,
    this.dot = false,
    this.autofocus = false,
    this.targetAlignment = AlignmentDirectional.center,
  });

  /// The icon.
  final Widget icon;

  /// The name for a screen reader.
  final String semanticLabel;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// Its width and height.
  final double size;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it is on, for a button that switches something on and off.
  final bool isSelected;

  /// Whether it has a dot at its corner, such as for something new.
  final bool dot;

  /// A number at its corner; one above 99 is shown as "99+".
  final int? badge;

  /// What a screen reader reads for the [badge] or the [dot].
  final String? badgeLabel;

  /// Its style, over [ComicComponentThemes.iconButtonStyle].
  ///
  /// Doesn't use `padding`: set `fixedSize` or `minimumSize` for its size. Also
  /// uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// Where the button is in its tap target, when that is larger; in the middle
  /// by default.
  final AlignmentGeometry targetAlignment;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.iconButtonStyle];
    final base = comicStyleOf(layers, const {});
    return comicOwnSize(
      child: ComicPressable(
        look: base,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        selected: isSelected ? true : null,
        tintColor: isSelected ? c.onCaption : null,
        value: badgeLabel,
        outline: comicPartShapes(t, base, RawCorner.small),
        overlay: base.overlayColor,
        sink: onPressed == null,
        targetAlignment: ComicInField.isAtEnd(context)
            ? AlignmentDirectional.centerEnd
            : targetAlignment,
        builder: (context, states) {
          final look = comicStyleOf(layers, states);
          final fill = look.backgroundColor;
          // A disabled key is drawn flat in the disabled ink, its rim and its
          // glyph, as a disabled filled button's words are: with no print and
          // its own ink it would read as a key held down.
          final off = !states.enabled;
          final given =
              fill != null && fill.a == 1 && fill != c.card && fill != c.control
              ? comicFilledBorderSide(t, look, c.darkModeLine)
              : comicBorderSide(t, look, c.darkModeLine);
          final rim = off && look.side == null && look.sideColor == null
              ? given.copyWith(color: comicDisabledInk(c))
              : given;
          final side = ComicInField.heightOf(context, t.density.height(size));
          final (glyph, clearance) = ComicInField.isRound(context)
              ? (look.iconSize ?? 18.0, 2.0)
              : (look.iconSize ?? 20.0, 4.0);
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.small),
            builder: (context, shape) => comicOwnSize(
              width: _markExtent(
                comicSideOf(look, side, vertical: false),
                glyph,
                shape,
                rim,
                Directionality.of(context),
                vertical: false,
                clearance: clearance,
              ),
              height: _markExtent(
                comicSideOf(look, side, vertical: true),
                glyph,
                shape,
                rim,
                Directionality.of(context),
                vertical: true,
                clearance: clearance,
              ),
              // An inked face stands on its print and sinks onto it (law 4); a disabled one has none, nor has a
              // bare glyph styled without a rim (a field's reveal, a chip's close).
              child: _onPrint(
                onPressed != null &&
                    rim.style != BorderStyle.none &&
                    rim.width > 0,
                states.pressed,
                shape,
                ComicStateDecoration(
                  decoration: ShapeDecoration(
                    color:
                        look.backgroundColor ??
                        (isSelected
                            ? c.caption
                            : c.dark
                            ? c.card
                            : c.control),
                    shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                      side: rim,
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Center(
                        child: Padding(
                          padding: shape?.dimensions ?? EdgeInsets.zero,
                          child: ComicGlyphBox(
                            icon,
                            size: glyph,
                            color:
                                look.iconColor ??
                                look.foregroundColor ??
                                (off
                                    ? comicDisabledInk(c)
                                    : isSelected
                                    ? c.onCaption
                                    : _faceInk(
                                        context,
                                        c,
                                        look.backgroundColor,
                                      )),
                          ),
                        ),
                      ),
                      if (badge != null || dot)
                        PositionedDirectional(
                          top: -6,
                          end: -6,
                          child: ExcludeSemantics(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 1,
                              ),
                              decoration: ShapeDecoration(
                                color: c.caption,
                                shape:
                                    (badge == null
                                            ? t.shapes.full
                                            : t.shapes.capsule)
                                        .copyWith(
                                          side: BorderSide(
                                            color: c.darkModeLine,
                                          ),
                                        ),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 8,
                                minHeight: 8,
                              ),
                              child: badge == null
                                  ? null
                                  : Text(
                                      badge! > 99
                                          ? '${RawWidgetsLocalizations.of(context).formatDecimal(99)}+'
                                          : RawWidgetsLocalizations.of(context)
                                                .formatDecimal(badge!),
                                      style: ComicTheme.of(context).type.label
                                          .merge(look.textStyle)
                                          .copyWith(color: c.onCaption),
                                    ),
                            ),
                          ),
                        ),
                    ],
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
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'isSelected',
          value: isSelected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(FlagProperty('dot', value: dot, ifTrue: 'dot', defaultValue: false))
      ..add(IntProperty('badge', badge, defaultValue: null))
      ..add(StringProperty('badgeLabel', badgeLabel, defaultValue: null))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'targetAlignment',
          targetAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      );
  }
}

// An icon button's face on its print, sinking onto it under the press; a disabled face stands flat.
Widget _onPrint(bool live, bool down, OutlinedBorder? shape, Widget face) =>
    live
    ? ComicPlated(
        down: down,
        shape: shape ?? const RoundedRectangleBorder(),
        child: face,
      )
    : face;

/// The width of the text cursor.
const double _caretWidth = 2;

/// A text field. With [maxLines] above one it is for a longer text.
///
/// With a [validator] or [onSaved] it belongs to the form above it. Resetting
/// the form gives the field the text it had at first; to empty it, reset the
/// form and then clear the controller.
///
/// [onPaper] gives it the background of paper in light mode, for a reply.
///
/// ```dart
/// ComicTextField(hintText: 'Your name', onChanged: (text) {})
/// ```
class ComicTextField extends StatelessWidget {
  /// A text field.
  const ComicTextField({
    super.key,
    this.style,
    this.controller,
    this.initialValue,
    this.hintText,
    this.suggestion,
    this.onChanged,
    this.onSubmitted,
    this.trailing,
    this.leading,
    this.maxLines = 1,
    this.minLines,
    this.prefixText,
    this.keyboardType,
    this.textDirection,
    this.onPaper = false,
    this.obscureText = false,
    this.labelText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.password = false,
    this.revealLabels,
    this.onEditingComplete,
    this.decorate,
    this.failureLine,
    @Deprecated(
      'It has no effect. '
      'This was deprecated in comic_ui 5.13.0 and goes in 6.0.',
    )
    this.nameOnly = false,
    this.showLabel = true,
    this.required = false,
    this.validator,
    this.onSaved,
    this.autovalidateMode,
  }) : assert(maxLines > 0, 'a field shows at least one line'),
       assert(
         minLines == null || (minLines > 0 && minLines <= maxLines),
         'minLines is at least one and no more than maxLines',
       );

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// The text at first, when there is no [controller].
  final String? initialValue;

  /// Shown while it is empty.
  final String? hintText;

  /// How the text could go on: the whole text, with what is typed at its
  /// beginning.
  ///
  /// The rest is shown after the caret. Tab takes all of it, Alt (Ctrl on
  /// Windows) with the arrow key one word, and Escape hides it. A phone shows a
  /// button.
  final String? suggestion;

  /// A text before the user's text, such as a currency.
  final String? prefixText;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Called with the text when the user presses Enter, or the button for done
  /// on an on-screen keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Content after the main words.
  final Widget? trailing;

  /// Content before the main words.
  final Widget? leading;

  /// The most lines it shows before it scrolls. With more than one, it is a box
  /// for notes.
  final int maxLines;

  /// The least lines it shows; [maxLines] when null. With fewer than
  /// [maxLines], it grows with its text.
  final int? minLines;

  /// The on-screen keyboard to show.
  final TextInputType? keyboardType;

  /// The direction of the text; the app's when null. Set [TextDirection.ltr]
  /// for a number or a code in groups, such as "0042 1187", so that its groups
  /// keep their order.
  final TextDirection? textDirection;

  /// Whether its background is the colour of paper, in light mode.
  final bool onPaper;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// The label above it.
  final String? labelText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether it can be used.
  final bool enabled;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The button for done on an on-screen keyboard.
  final TextInputAction? textInputAction;

  /// What the browser or the phone can fill in, such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Rules for what can be typed.
  final List<TextInputFormatter>? inputFormatters;

  /// A password editor with a reveal control, initially hidden.
  final bool password;

  /// The names for a screen reader of the button that shows the password and of
  /// the one that hides it; in the app's language when null.
  final (String, String)? revealLabels;

  /// Called on Enter in place of leaving the field.
  final VoidCallback? onEditingComplete;

  /// Wraps the text input, to give a screen reader your own name and hint with
  /// a [Semantics]; the field's own are then left out.
  final Widget Function(Widget input)? decorate;

  /// Wraps the error text, to change how a screen reader reads it. Without it,
  /// the error is read as soon as it appears.
  final Widget Function(Widget line)? failureLine;

  /// Has no effect.
  @Deprecated(
    'It has no effect. '
    'This was deprecated in comic_ui 5.13.0 and goes in 6.0.',
  )
  final bool nameOnly;

  /// Whether the label is shown. A screen reader reads it either way.
  final bool showLabel;

  /// Whether it must be filled in. The label then has a mark, but only a
  /// [validator] checks it.
  final bool required;

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;

  /// Checks the text in a `RawForm` or a [Form]: it returns the error text, or
  /// null when all is well.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form is saved.
  final FormFieldSetter<String>? onSaved;

  /// When the [validator] checks the text by itself; as the form says when
  /// null.
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    if (validator != null || onSaved != null) {
      return _ComicTextFormField(field: this);
    }
    return RawErrorAnnouncer(
      errorText: failureLine == null ? errorText : null,
      child: _FieldFocus(
        node: focusNode,
        builder: (context, node, hidden, toggle, hovered) =>
            _build(context, node, hidden, toggle, hovered),
      ),
    );
  }

  // This field with the form's error and edits, and the focus a failed submit asks for.
  ComicTextField _inForm({
    required FocusNode focusNode,
    required String? errorText,
    required ValueChanged<String> onChanged,
  }) => ComicTextField(
    style: style,
    controller: controller,
    initialValue: initialValue,
    hintText: hintText,
    suggestion: suggestion,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    trailing: trailing,
    leading: leading,
    maxLines: maxLines,
    minLines: minLines,
    prefixText: prefixText,
    keyboardType: keyboardType,
    textDirection: textDirection,
    onPaper: onPaper,
    obscureText: obscureText,
    labelText: labelText,
    helperText: helperText,
    errorText: errorText,
    required: required,
    enabled: enabled,
    focusNode: focusNode,
    autofocus: autofocus,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    inputFormatters: inputFormatters,
    password: password,
    revealLabels: revealLabels,
    onEditingComplete: onEditingComplete,
    decorate: decorate,
    failureLine: failureLine,
    nameOnly: nameOnly,
    showLabel: showLabel,
  );
  Widget _build(
    BuildContext context,
    FocusNode effectiveFocus,
    bool hidden,
    VoidCallback toggle,
    bool hovered,
  ) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final wrong = errorText != null || comicFieldInError(context);
    final look = comicStyleOf(
      [style, t.components.textFieldStyle],
      comicStates(
        enabled: enabled,
        focused: effectiveFocus.hasFocus,
        hovered: hovered,
        error: wrong,
      ),
    );
    // In dark mode a reply is printed as every field is, on the dark card in cream: on day paper it would stand as a
    // lit box whose cream rim vanishes into its fill.
    final inputInk = c.dark ? c.text : c.onPaper;
    final inputHint = c.dark ? c.textSecondary : c.hint;
    // A talking field's rim is the dark line too: in dark mode the ink line vanished on the ground and the field read
    // 2.5 px shorter than the send button beside it (ui_core's DesignRowCheck); in light mode the two lines are one.
    final rim = comicBorderSide(
      t,
      look,
      wrong ? c.tones.danger : c.darkModeLine,
    );
    // Every field's words at one size: a reply's at 14 on a phone read as a different part beside a form's.
    final textStyle = t.type
        .text(
          16,
          maxLines > 1 ? 1.4 : 1.3,
          weight: FontWeight.w600,
          color: inputInk,
        )
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor ?? inputInk);
    // The editor itself fills the target, including the room above and below
    // its words, so both pointer taps and its semantics use the whole height.
    // A field that grows from fewer lines than it may show stands, at its fewest, as a one-line field does; only a box
    // that shows all its lines from the start is a note box.
    final note = maxLines > 1 && (minLines == null || minLines! >= maxLines);
    final words =
        MediaQuery.textScalerOf(context).scale(textStyle.fontSize ?? 16) *
        (textStyle.height ?? 1.3);
    // A one-line field stands the floor or its own height, whichever is more, and under large text as tall as its
    // words need (comicOneLineHeight); the editor takes all of it, so a tap anywhere in the drawn field reaches the editor
    // (with the floor at 40 the field stays 48).
    final tall = math.max(
      math.max(
        comicTargetOf(context),
        comicSideOf(look, t.density.height(48), vertical: true),
      ),
      note
          ? 0.0
          : comicOneLineHeight(
              context,
              textStyle,
              rim.width,
              capHeight: t.typeface.text.capHeight ?? .7,
            ),
    );
    final reach = note ? 0.0 : math.max(0.0, (tall - words) / 2);
    // What Material's TextField laid under the look's style (its theme's bodyLarge in Comic's text face): every value
    // Comic's own style sets wins. inherit: false keeps an ambient DefaultTextStyle out, as TextField's theme did.
    final fieldStyle = TextStyle(
      inherit: false,
      fontFamily: t.typeface.text.fontFamily,
      fontSize: 16,
      fontWeight: FontWeight.w400,
      letterSpacing: .5,
      height: 1.5,
      textBaseline: TextBaseline.alphabetic,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    ).merge(textStyle);
    final hintLine = hintText == null
        ? null
        // A note box's hint wraps over its lines, as its words would; a one-line field's ends in an ellipsis. At
        // rest it stands where a select's value does. While the caret shows it moves in past the caret (its 1 pt
        // gap and width) and a letter's space, so an empty field's caret stands clear of its first letter. Right to
        // left the caret is past the edge already, and the hint moves in by the letter's space alone.
        : ExcludeSemantics(
            child: AnimatedPadding(
              duration: ComicMotion.of(context).state,
              curve: ComicMotion.of(context).standard,
              padding: EdgeInsetsDirectional.only(
                start: !effectiveFocus.hasFocus
                    ? 0
                    : Directionality.of(context) == TextDirection.rtl
                    ? 3
                    : _caretWidth + 3,
              ),
              child: Text(
                hintText!,
                style: textStyle.copyWith(color: inputHint),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
    // The editor fills the target: the room above and below its words takes taps too, and so does all the field draws
    // round it.
    return RawTextFormField(
      controller: controller,
      enabled: enabled,
      // In error the textbox itself says it is invalid.
      isError: wrong,
      focusNode: effectiveFocus,
      autofocus: autofocus,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      inputFormatters: inputFormatters,
      contextMenuBuilder: ComicTextContextMenu.editable,
      selectionControls: ComicTextSelectionControls.forPlatform(
        defaultTargetPlatform,
      ),
      magnifierConfiguration: ComicTextMagnifier.configuration,
      initialValue: controller == null ? initialValue : null,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      style: fieldStyle,
      suggestion: suggestion,
      suggestionStyle: TextStyle(color: inputHint),
      suggestionButtonBuilder: (context, take) => ComicTakeKey(take: take),
      keyboardType: keyboardType,
      textDirection: textDirection,
      obscureText: obscureText || (password && hidden),
      minLines: minLines ?? maxLines,
      maxLines: maxLines,
      cursorColor: look.foregroundColor ?? inputInk,
      cursorWidth: _caretWidth,
      selectionColor: c.shade.withValues(alpha: .35),
      keyboardAppearance: c.brightness,
      builder: (context, details) {
        final editor = Padding(
          padding: EdgeInsets.symmetric(vertical: reach),
          child: hintLine == null
              ? details.editableText
              : RawTextFieldHint(field: details, hint: hintLine),
        );
        // A one-line entry draws its capitals on the field's middle, as every face's label: the
        // caret, the hint and taps move with it.
        final line = maxLines > 1
            ? editor
            : ComicCapLabel(display: false, child: editor);
        // The field is a node of its own wherever it stands, as every control is: a box round it that is a node (a
        // banner, a group an app labels) keeps its words, and the field keeps its own name.
        final input = Semantics(
          container: true,
          child:
              decorate?.call(line) ??
              Semantics(
                // A required field carries the flag, which only the web says aloud in Flutter 3.47 (on its text entry);
                // elsewhere its name ends with the words, as ui_core's field says them.
                label: labelText == null || !required || kIsWeb
                    ? labelText ?? hintText
                    : '${labelText!}, ${RawWidgetsLocalizations.of(context).requiredHint}',
                isRequired: required ? true : null,
                hint:
                    errorText ??
                    helperText ??
                    (labelText == null ? null : hintText),
                // A combobox's input reads whether its list shows.
                expanded: ComicListOpen.maybeOf(context),
                child: line,
              ),
        );
        final trailing = password
            ? ComicIconButton(
                ComicGlyph(hidden ? RawGlyph.reveal : RawGlyph.conceal),
                style: comicInFieldIcon,
                targetAlignment: AlignmentDirectional.centerEnd,
                semanticLabel: hidden
                    ? (revealLabels?.$1 ??
                          RawWidgetsLocalizations.of(context).showPasswordLabel)
                    : (revealLabels?.$2 ??
                          RawWidgetsLocalizations.of(context)
                              .hidePasswordLabel),
                onPressed: enabled ? toggle : null,
              )
            : this.trailing;
        final own =
            look.padding(Directionality.of(context)) ??
            t.density.padding(
              EdgeInsets.fromLTRB(
                comicFieldTextStart,
                note ? 12 : 0,
                comicFieldTextStart,
                note ? 12 : 0,
              ),
            );
        // The same space after a button with a surface as above it.
        final most = tall - 2 * rim.width - 8;
        final after = comicFaceEnd(context, this.trailing, tall, most);
        EdgeInsets insetIn(ShapeBorder? shape) {
          final direction = Directionality.of(context);
          final inset =
              own + (shape?.dimensions ?? EdgeInsets.zero).resolve(direction);
          return after == null
              ? inset
              : direction == TextDirection.rtl
              ? inset.copyWith(left: after)
              : inset.copyWith(right: after);
        }

        // Beside several lines: what is before the text is on the first line, what
        // is after it on the last.
        final several = maxLines > 1;
        final aside =
            several &&
            (leading != null || prefixText != null || trailing != null);
        Widget onLine(Widget child) => several
            ? SizedBox(
                height: tall,
                child: Center(widthFactor: 1, child: child),
              )
            : child;
        final frame = AnimatedComicShape(
          shape: comicPartShape(
            t,
            look,
            maxLines > 1 ? RawCorner.medium : RawCorner.small,
          ),
          // The keyboard's field pops as every part does: the frame lifts off a hard print of itself (the frame recoloured
          // to the focus ink was the same ink as its rim in light).
          builder: (context, shape) => ComicHighlight(
            // Under a pointer a field takes the page's even tint, as every part a pointer can use: no press's, and
            // none while the keys hold it (it has popped).
            states: {
              if (effectiveFocus.hasFocus)
                WidgetState.focused
              else if (hovered && enabled)
                WidgetState.hovered,
            },
            shape: shape ?? const RoundedRectangleBorder(),
            child: ComicStateDecoration(
              decoration: ShapeDecoration(
                color:
                    look.backgroundColor ??
                    (c.dark
                        ? c.card
                        : onPaper
                        ? c.paper
                        : c.control),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: comicWidthsOf(look).min,
                  maxWidth: comicWidthsOf(look).max,
                  minHeight: note
                      ? math.max(
                          comicTargetOf(context),
                          comicSideOf(
                            look,
                            t.density.height(92),
                            vertical: true,
                          ),
                        )
                      : tall,
                ),
                child: Padding(
                  padding: aside
                      ? insetIn(shape).copyWith(top: 0, bottom: 0)
                      : insetIn(shape),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: look.foregroundColor ?? inputInk,
                      size: look.iconSize ?? 18,
                    ),
                    child: several && !aside
                        ? input
                        : Row(
                            crossAxisAlignment: several
                                ? CrossAxisAlignment.end
                                : CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Row(
                                  crossAxisAlignment: several
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.center,
                                  children: [
                                    if (leading != null) ...[
                                      onLine(leading!),
                                      const SizedBox(width: ComicSpace.close),
                                    ],
                                    if (prefixText != null) ...[
                                      onLine(
                                        Text(
                                          prefixText!,
                                          style: textStyle.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: ComicSpace.close),
                                    ],
                                    Expanded(
                                      child: Padding(
                                        padding: aside
                                            ? EdgeInsets.only(
                                                top: insetIn(shape).top,
                                                bottom: insetIn(shape).bottom,
                                              )
                                            : EdgeInsets.zero,
                                        child: input,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (trailing != null) ...[
                                const SizedBox(width: ComicSpace.close),
                                ComicInField(
                                  most: most,
                                  atEnd: after != null,
                                  child: onLine(trailing),
                                ),
                              ],
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
        // The frame is the box a screen reader outlines (the label and the line under it are read with it, not outlined).
        // In error the textbox says it is invalid (isError above), and so does the form field's node round it, which
        // would otherwise say it is valid.
        final framed = Semantics(
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          child: ComicScreened(on: !enabled, child: frame),
        );
        // A tap or a long press anywhere on the field reaches it, as on Flutter's text field's decoration: in the frame
        // beside the words, and on the label and the line under the frame, as a web form's label takes one (all of it is
        // the text field's builder). A form field round this one (a validator's, or an app's own FormField) is outlined
        // whole for a screen reader, so all of it takes a tap.
        return MouseRegion(
          cursor: enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (labelText != null && showLabel) ...[
                ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      text: labelText,
                      children: [
                        if (required)
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: c.tones.danger),
                          ),
                      ],
                    ),
                    style: t.type.title,
                  ),
                ),
                const SizedBox(height: ComicSpace.close),
              ],
              framed,
              if (errorText != null || helperText != null) ...[
                const SizedBox(height: ComicSpace.close),
                _fieldLine(
                  Text(
                    errorText ?? helperText!,
                    style: t.type.small.copyWith(
                      color: errorText == null
                          ? c.textSecondary
                          : c.tones.danger,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // The editor says the help or the error as its hint.
  Widget _fieldLine(Widget line) => errorText == null || failureLine == null
      ? ExcludeSemantics(child: line)
      : failureLine!(line);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('initialValue', initialValue, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('suggestion', suggestion, defaultValue: null))
      ..add(StringProperty('prefixText', prefixText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('trailing', trailing, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('leading', leading, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(IntProperty('minLines', minLines, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'onPaper',
          value: onPaper,
          ifTrue: 'onPaper',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'obscureText',
          value: obscureText,
          ifTrue: 'obscureText',
          defaultValue: false,
        ),
      )
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'autofillHints',
          autofillHints,
          defaultValue: null,
        ),
      )
      ..add(
        IterableProperty<TextInputFormatter>(
          'inputFormatters',
          inputFormatters,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'password',
          value: password,
          ifTrue: 'password',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<(String, String)>(
          'revealLabels',
          revealLabels,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget input)>.has(
          'decorate',
          decorate,
        ),
      )
      ..add(
        ObjectFlagProperty<Widget Function(Widget line)>.has(
          'failureLine',
          failureLine,
        ),
      )
      ..add(
        FlagProperty(
          'nameOnly',
          value: nameOnly,
          ifTrue: 'nameOnly',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'showLabel',
          value: showLabel,
          ifFalse: 'showLabel: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'required',
          value: required,
          ifTrue: 'required',
          defaultValue: false,
        ),
      )
      ..add(
        ObjectFlagProperty<FormFieldValidator<String>>.has(
          'validator',
          validator,
        ),
      )
      ..add(ObjectFlagProperty<FormFieldSetter<String>>.has('onSaved', onSaved))
      ..add(
        EnumProperty<AutovalidateMode>(
          'autovalidateMode',
          autovalidateMode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

// A text field in a form: ui_core's RawFormField round it, the form's error shown on it, and a focus node a failed
// submit can ask for (the app's, or one of its own).
class _ComicTextFormField extends StatefulWidget {
  const _ComicTextFormField({required this.field});

  final ComicTextField field;

  @override
  State<_ComicTextFormField> createState() => _ComicTextFormFieldState();
}

class _ComicTextFormFieldState extends State<_ComicTextFormField> {
  FocusNode? _own;

  FocusNode get _node => widget.field.focusNode ?? (_own ??= FocusNode());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget.field;
    // With a controller the text is the controller's, whoever changed it.
    String? text(String? value) => field.controller?.text ?? value;
    return RawFormField<String>(
      focusNode: _node,
      initialValue: field.controller?.text ?? field.initialValue ?? '',
      validator: field.validator == null
          ? null
          : (value) => field.validator!(text(value)),
      onSaved: field.onSaved == null
          ? null
          : (value) => field.onSaved!(text(value)),
      autovalidateMode: field.autovalidateMode,
      enabled: field.enabled,
      builder: (state) => field._inForm(
        focusNode: _node,
        errorText: field.errorText ?? state.errorText,
        onChanged: (value) {
          state.didChange(value);
          field.onChanged?.call(value);
        },
      ),
    );
  }
}

class _FieldFocus extends StatefulWidget {
  const _FieldFocus({this.node, required this.builder});
  final FocusNode? node;
  final Widget Function(BuildContext, FocusNode, bool, VoidCallback, bool)
  builder;
  @override
  State<_FieldFocus> createState() => _FieldFocusState();
}

class _FieldFocusState extends State<_FieldFocus> {
  bool _hidden = true, _hovered = false;
  final _owned = FocusNode();
  FocusNode get _node => widget.node ?? _owned;
  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(_changed);
  }

  @override
  void didUpdateWidget(_FieldFocus old) {
    super.didUpdateWidget(old);
    if (old.node != widget.node) {
      (old.node ?? _owned).removeListener(_changed);
      _node.addListener(_changed);
    }
  }

  @override
  void dispose() {
    _node.removeListener(_changed);
    _owned.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: widget.builder(
      context,
      _node,
      _hidden,
      () => setState(() => _hidden = !_hidden),
      _hovered,
    ),
  );
}

/// A button that sends, for the end of a reply field.
///
/// ```dart
/// ComicSendButton(onPressed: () {})
/// ```
class ComicSendButton extends StatelessWidget {
  /// A button that sends.
  const ComicSendButton({
    super.key,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// The name for a screen reader; "Send" in the app's language when null.
  final String? semanticLabel;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Its style, over [ComicComponentThemes.iconButtonStyle].
  ///
  /// Doesn't use `padding`, `maximumSize` and `textStyle`. Also uses
  /// `iconColor`, `overlayColor` and `iconSize`.
  final ComicStyle? style;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return ComicIconButton(
      const Icon(ComicGlyphs.sendHorizontal),
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel ?? ComicLocalizations.of(context).send,
      size: 46,
      onPressed: onPressed,
      style: ComicStyle.layered([
        style,
        t.components.iconButtonStyle,
        ComicStyle(
          backgroundColor: WidgetStatePropertyAll(t.colors.primary),
          foregroundColor: WidgetStatePropertyAll(t.colors.onPrimary),
        ),
      ]),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A field that shows a chosen [value] and calls [onPressed], for a list of
/// your own.
///
/// ```dart
/// ComicSelectField(labelText: 'Account', value: 'Current ··3108', helperText: 'Change', onPressed: () {})
/// ```
class ComicSelectField extends StatelessWidget {
  /// A field that shows [value].
  const ComicSelectField({
    super.key,
    this.style,
    required this.value,
    this.maxLines = 1,
    this.helperText,
    this.labelText,
    this.semanticLabel,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.textFieldStyle].
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// The chosen value.
  final String value;

  /// The most lines [value] can take, 1 by default. The field grows with them. A longer value ends in an ellipsis, so
  /// give one that must not be cut, such as a range of dates, as many lines as it needs.
  final int maxLines;

  /// A small text after the value, such as "Change".
  final String? helperText;

  /// The label above it.
  final String? labelText;

  /// The name for a screen reader, in place of [labelText]. Without both, it is
  /// the [value].
  final String? semanticLabel;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.textFieldStyle],
        base = comicStyleOf([style, t.components.textFieldStyle], const {});
    final name = semanticLabel ?? labelText;
    // A dropdown's face: its column's width, as a text field's.
    final face = comicDropdownWidth(
      context,
      ComicPressable(
        look: base,
        focusNode: focusNode,
        autofocus: autofocus,
        error: comicFieldInError(context),
        onPressed: onPressed,
        // Named, it reads its name and then its value; unnamed, its value is its name.
        semanticLabel: name ?? value,
        value: name == null ? null : value,
        // Under a ComicMenuAnchor (a select), expanded while its list is up.
        expanded: ComicMenuOpen.of(context),
        // The Down arrow opens it, as Enter and Space do.
        keys: onPressed == null
            ? null
            : (_, event) {
                if (event is! KeyDownEvent ||
                    event.logicalKey != LogicalKeyboardKey.arrowDown) {
                  return KeyEventResult.ignored;
                }
                onPressed!();
                return KeyEventResult.handled;
              },
        outline: comicPartShapes(t, base, RawCorner.small),
        overlay: base.overlayColor,
        builder: (context, states) {
          final look = comicStyleOf(layers, states),
              rim = comicBorderSide(
                t,
                comicStyleOf(layers, states),
                comicFieldInError(context) ? c.tones.danger : c.darkModeLine,
              );
          final ink = look.foregroundColor ?? (c.dark ? c.text : c.onPaper);
          final text = t.type
              .text(16, 1.3, weight: FontWeight.w600)
              .merge(look.textStyle)
              .copyWith(color: ink);
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.small),
            builder: (context, shape) => ComicStateDecoration.box(
              constraints: BoxConstraints(
                minWidth: comicWidthsOf(look).min,
                maxWidth: comicWidthsOf(look).max,
                // A select stands as tall as a text field beside it (and as a trough of choices).
                minHeight: comicSideOf(
                  look,
                  ComicTrack.fieldHeight(context),
                  vertical: true,
                ),
              ),
              decoration: ShapeDecoration(
                color: look.backgroundColor ?? (c.dark ? c.card : c.control),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              // The box adds its rim to the padding; the words stand on the field's keyline all the same.
              padding:
                  look.padding(Directionality.of(context)) ??
                  comicFieldInset(t) -
                      EdgeInsetsDirectional.only(
                        start: rim.strokeInset,
                        end: rim.strokeInset,
                      ),
              child: ComicFitRow(
                fill: 0,
                gap: 10,
                fillShare: .3,
                children: [
                  // The value on one line unless [maxLines] gives it more, ended with an ellipsis where it outgrows
                  // the field, as Material's DropdownMenu's: it is read whole, and larger text broke it mid-word
                  // ("Thur / sday").
                  ComicCapLabel(
                    child: Text(
                      value,
                      style: text,
                      maxLines: maxLines,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (helperText != null)
                    Text(
                      helperText!,
                      style: t.type.small.copyWith(
                        color:
                            look.foregroundColor ??
                            (c.dark ? c.textSecondary : c.hint),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  // Up while its list is open, as a combobox's.
                  ComicGlyph(
                    ComicMenuOpen.of(context) ?? false
                        ? RawGlyph.collapse
                        : RawGlyph.dropdown,
                    size: look.iconSize ?? 18,
                    color: look.iconColor ?? ink,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (labelText == null) return face;
    // The label stands above the box as a text field's does; the box is what a menu opens from.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text(labelText!, style: t.type.title)),
        const SizedBox(height: ComicSpace.close),
        face,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('value', value))
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A short label that can be pressed, such as a filter or a quick reply.
///
/// ```dart
/// ComicChip(Text('Fish'), selected: true, onPressed: () {})
/// ```
class ComicChip extends StatelessWidget {
  /// A chip that calls [onPressed], or shows a [label] only.
  const ComicChip(
    this.label, {
    super.key,
    this.style,
    this.onPressed,
    this.selected = false,
    this.onDeleted,
    this.deleteButtonTooltipMessage,
    this.icon,
    this.focusNode,
    this.autofocus = false,
  }) : onSelected = null;

  /// A chip that is switched on and off, such as a filter.
  const ComicChip.filter(
    this.label, {
    super.key,
    this.style,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.focusNode,
    this.autofocus = false,
  }) : onPressed = null,
       onDeleted = null,
       deleteButtonTooltipMessage = null;

  /// Called with the new value of a [ComicChip.filter]; null disables it.
  final ValueChanged<bool>? onSelected;

  VoidCallback? get _press =>
      onSelected == null ? onPressed : () => onSelected!(!selected);

  /// {@macro comic.label}
  final Widget label;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// Called by a button at the end that removes the chip; null shows no button.
  final VoidCallback? onDeleted;

  /// The name of the button that removes the chip, for a screen reader; in the
  /// app's language when null.
  ///
  /// With it, the button is shown without [onDeleted] too, but disabled.
  final String? deleteButtonTooltipMessage;

  /// An icon before the label.
  final Widget? icon;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Whether it is selected.
  final bool selected;

  /// Its style, over [ComicComponentThemes.chipStyle].
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    if (onDeleted != null || deleteButtonTooltipMessage != null) {
      return _removable(context);
    }
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.chipStyle],
        base = comicStyleOf([style, t.components.chipStyle], const {});
    return ComicPressable(
      look: base,
      onPressed: _press,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: comicTextOf(label),
      selected: selected,
      tintColor: selected ? c.onCaption : null,
      outline: comicPartShapes(t, base, RawCorner.extraSmall),
      overlay: base.overlayColor,
      builder: (context, states) {
        final look = comicStyleOf(layers, states),
            rim = comicBorderSide(
              t,
              comicStyleOf(layers, states),
              c.darkModeLine,
            );
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.extraSmall),
          builder: (context, shape) => ComicStateDecoration.box(
            constraints: comicSizeBox(
              look,
              Size(
                look.minimumSize?.width ?? 0,
                look.minimumSize?.height ?? t.density.height(36),
              ),
            ),
            padding:
                (look.padding(Directionality.of(context)) ??
                        t.density.padding(
                          const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                        ))
                    .add(
                      shape == null
                          ? EdgeInsets.zero
                          : const EdgeInsets.all(ComicSpace.close),
                    ),
            decoration: ShapeDecoration(
              color:
                  look.backgroundColor ??
                  (selected
                      ? c.caption
                      : c.dark
                      ? c.card
                      : c.control),
              shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                side: rim,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: icon == null
                  ? ComicCapLabel(
                      child: comicText(
                        label,
                        t.type
                            .text(14, 1.1, weight: FontWeight.w700)
                            .merge(look.textStyle)
                            .copyWith(
                              color:
                                  look.foregroundColor ??
                                  (selected
                                      ? c.onCaption
                                      : c.dark
                                      ? c.text
                                      : c.onPaper),
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ComicGlyphBox(
                          icon!,
                          size: look.iconSize ?? 18,
                          color:
                              look.iconColor ??
                              look.foregroundColor ??
                              (selected
                                  ? c.onCaption
                                  : c.dark
                                  ? c.text
                                  : c.onPaper),
                        ),
                        const SizedBox(width: ComicSpace.close),
                        Flexible(
                          child: ComicCapLabel(
                            child: comicText(
                              label,
                              t.type
                                  .text(14, 1.1, weight: FontWeight.w700)
                                  .merge(look.textStyle)
                                  .copyWith(
                                    color:
                                        look.foregroundColor ??
                                        (selected
                                            ? c.onCaption
                                            : c.dark
                                            ? c.text
                                            : c.onPaper),
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  /// The size of the button that removes the chip, and the space after it.
  static const double _crossBox = 24, _crossEnd = 10;

  Widget _removable(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.chipStyle];
    final direction = Directionality.of(context);
    final disabled = onDeleted == null && _press == null;
    // The chip's face is the plain chip's (its room, its words, its least height), so a chip with its remove stands
    // the plain one's height in one row with it: the cross stands inside the face, the room at its end held
    // for it, as a password field's eye stands inside the field.
    Widget face(Set<WidgetState> states) {
      final look = comicStyleOf(layers, states);
      // The words move to their new ink with the plate under them.
      return ComicStateLerp<Color?>(
        value:
            look.foregroundColor ??
            (selected
                ? c.onCaption
                : c.dark
                ? c.text
                : c.onPaper),
        lerp: Color.lerp,
        builder: (context, ink, _) {
          final words = ComicCapLabel(
            child: comicText(
              label,
              t.type
                  .text(14, 1.1, weight: FontWeight.w700)
                  .merge(look.textStyle)
                  .copyWith(color: ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.extraSmall),
            builder: (context, shape) {
              final room =
                  (look.padding(direction) ??
                          t.density.padding(
                            const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                          ))
                      .add(
                        shape == null
                            ? EdgeInsets.zero
                            : const EdgeInsets.all(ComicSpace.close),
                      )
                      .resolve(direction);
              return ComicStateDecoration.box(
                constraints: comicSizeBox(
                  look,
                  Size(
                    look.minimumSize?.width ?? 0,
                    look.minimumSize?.height ?? t.density.height(36),
                  ),
                ),
                padding: EdgeInsetsDirectional.fromSTEB(
                  direction == TextDirection.rtl ? room.right : room.left,
                  room.top,
                  _crossEnd,
                  room.bottom,
                ),
                decoration: ShapeDecoration(
                  color:
                      look.backgroundColor ??
                      (selected
                          ? c.caption
                          : c.dark
                          ? c.card
                          : c.control),
                  shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                    side: comicBorderSide(t, look, c.darkModeLine),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      ComicGlyphBox(
                        icon!,
                        size: look.iconSize ?? 18,
                        color: look.iconColor ?? ink,
                        applyTextScaling: true,
                      ),
                      const SizedBox(width: ComicSpace.close),
                    ],
                    Flexible(child: words),
                    const SizedBox(width: ComicSpace.close),
                    // The cross's place: it stands over it, the chip's whole height.
                    const SizedBox(width: _crossBox),
                  ],
                ),
              );
            },
          );
        },
      );
    }

    final base = comicStyleOf(layers, const {});
    // A chip that takes nothing at all is disabled, and says so as the plain chip does: its press stays, with nothing
    // to run. A chip that only removes shows its words, its cross the one press.
    final Widget chip = _press == null && !disabled
        ? face({if (selected) WidgetState.selected})
        : ComicPressable(
            look: base,
            semanticLabel: comicTextOf(label),
            selected: selected,
            onPressed: _press,
            focusNode: focusNode,
            autofocus: autofocus,
            outline: comicPartShapes(t, base, RawCorner.extraSmall),
            overlay: base.overlayColor,
            builder: (context, states) => face(states),
          );
    final look = comicStyleOf(layers, {
      if (disabled) WidgetState.disabled,
      if (selected) WidgetState.selected,
    });
    final ink =
        look.foregroundColor ??
        (selected
            ? c.onCaption
            : c.dark
            ? c.text
            : c.onPaper);
    // The cross: its glyph in its place at the face's end, its press the platform's least target wide and tall,
    // centred on the face as the plain chip's target stands round its face (the face never grows for it); a pointer
    // or the keyboard lights a round mark round the glyph.
    final reach = math.max(
      comicTargetOf(context),
      2 * (_crossEnd + _crossBox / 2),
    );
    final cross = ComicPressable(
      look: look,
      semanticLabel:
          deleteButtonTooltipMessage ??
          '${ComicLocalizations.of(context).delete} ${comicTextOf(label) ?? ''}',
      onPressed: onDeleted,
      target: true,
      outline: WidgetStatePropertyAll(t.shapes.capsule),
      builder: (context, states) => SizedBox.square(
        dimension: _crossBox,
        child: Center(child: ComicGlyph(RawGlyph.clear, size: 16, color: ink)),
      ),
    );
    // The face takes what its parent gives, as the plain chip's does: it hugs its words in a row or a wrap, and a
    // stretching column widens it, the cross at its end and the press on the cross. Only the press's room is the
    // target's height; the face keeps its own.
    return Stack(
      fit: StackFit.passthrough,
      alignment: AlignmentDirectional.centerStart,
      children: [
        chip,
        SizedBox(height: reach),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: math.max(0.0, _crossEnd + _crossBox / 2 - reach / 2),
          width: reach,
          child: cross,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has('onSelected', onSelected),
      )
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDeleted', onDeleted))
      ..add(
        StringProperty(
          'deleteButtonTooltipMessage',
          deleteButtonTooltipMessage,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A checkbox without a label. For one with a label, use a `ComicCheckRow`.
///
/// ```dart
/// ComicCheckbox(semanticLabel: 'Keep issue', value: true, onChanged: (v) {})
/// ```
class ComicCheckbox extends StatelessWidget {
  /// A checkbox.
  const ComicCheckbox({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    required this.semanticLabel,
    this.isError = false,
    this.tristate = false,
    this.focusNode,
    this.autofocus = false,
  }) : assert(tristate || value != null);

  /// Whether it can be partly checked too, with the value null.
  final bool tristate;

  /// Whether it is checked; null is partly checked, with [tristate].
  final bool? value;

  /// Reports a new value; null disables changes.
  final ValueChanged<bool?>? onChanged;

  /// The name for a screen reader.
  final String semanticLabel;

  /// Whether it has an error. A screen reader says so.
  final bool isError;

  /// Its style, over [ComicComponentThemes.checkboxStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `overlayColor` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.checkboxStyle];
    final base = comicStyleOf(layers, const {});
    return comicOwnSize(
      child: ComicPressable(
        look: base,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onChanged == null
            ? null
            : () => onChanged!(
                tristate
                    ? (value == false
                          ? true
                          : value == true
                          ? null
                          : false)
                    : value != true,
              ),
        semanticLabel: semanticLabel,
        error: isError || comicFieldInError(context),
        checked: value == true,
        mixed: value == null,
        button: false,
        // A bare box stands on its column's start keyline, its target growing toward the end.
        targetAlignment: AlignmentDirectional.centerStart,
        // The marks are the box's own: drawn below, on the mark, not on its larger target.
        tint: false,
        ring: false,
        builder: (context, states) {
          final look = comicStyleOf(layers, states);
          final box = comicCappedShape(t.shapes.small, 7);
          final rim = comicBorderSide(
            t,
            look,
            isError || comicFieldInError(context)
                ? c.tones.danger
                : c.darkModeLine,
          );
          return AnimatedComicShape(
            shape:
                look.shape ??
                comicCappedShape(comicPartShape(t, look, RawCorner.small), 7),
            builder: (context, shape) => comicOwnSize(
              width: _markExtent(
                comicSideOf(look, 26, vertical: false),
                18,
                shape,
                rim,
                Directionality.of(context),
                vertical: false,
              ),
              height: _markExtent(
                comicSideOf(look, 26, vertical: true),
                18,
                shape,
                rim,
                Directionality.of(context),
                vertical: true,
              ),
              child: ComicHighlight(
                states: states,
                shape: shape ?? box,
                tint: onChanged != null,
                tintColor: value != false ? c.onCaption : null,
                overlay: onChanged == null
                    ? null
                    : base.overlayColor?.resolve(states),
                child: ComicStateDecoration(
                  decoration: ShapeDecoration(
                    color:
                        look.backgroundColor ??
                        (value != false
                            ? c.caption
                            : c.dark
                            ? c.card
                            : c.control),
                    shape: (shape ?? box).copyWith(side: rim),
                  ),
                  child: value != false
                      ? Center(
                          child: Padding(
                            padding: shape?.dimensions ?? EdgeInsets.zero,
                            child: ComicGlyph(
                              value == null
                                  ? RawGlyph.indeterminate
                                  : RawGlyph.check,
                              size: 18,
                              color: look.foregroundColor ?? c.onCaption,
                            ),
                          ),
                        )
                      : null,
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
      ..add(
        FlagProperty(
          'tristate',
          value: tristate,
          ifTrue: 'tristate',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        FlagProperty(
          'isError',
          value: isError,
          ifTrue: 'isError',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// The box of an option, for a choice of your own.
///
/// ```dart
/// ComicChoiceBox(selected: true, onPressed: () {}, child: Text('Mild'))
/// ```
class ComicChoiceBox extends StatelessWidget {
  /// A box around [child].
  const ComicChoiceBox({
    super.key,
    this.style,
    required this.child,
    this.selected = false,
    this.padding = EdgeInsets.zero,
    this.textStart,
    this.onPressed,
    this.semanticLabel,
    this.focusNode,
    this.onKeyEvent,
    this.hint,
    this.many = false,
    this.inGroup = false,
    this.autofocus = false,
  });

  /// What a screen reader reads after the name.
  final String? hint;

  /// Whether several of them can be on together, as checkboxes.
  final bool many;

  /// Whether only one of a group can be on, as radio buttons.
  final bool inGroup;

  /// The content.
  final Widget child;

  /// Whether it is selected.
  final bool selected;

  /// The space around the content.
  final EdgeInsetsGeometry padding;

  /// The space before and after the content, in place of that of [padding].
  final double? textStart;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Handles further keys, such as the arrow keys of a group.
  final KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent;

  /// Its style, over [ComicComponentThemes.optionStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;
  // The room inside the box: [textStart] on either side when set, the vertical room as computed.
  EdgeInsets _inset(EdgeInsets room) => textStart == null
      ? room
      : room.copyWith(left: textStart, right: textStart);

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final layers = [style, t.components.optionStyle],
        look = comicStyleOf([style, t.components.optionStyle], const {});
    return comicSized(
      look,
      ComicPressable(
        look: look,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: semanticLabel,
        selected: many || inGroup ? null : selected,
        checked: many || inGroup ? selected : null,
        inGroup: inGroup,
        hint: hint,
        button: !many && !inGroup,
        focusNode: focusNode,
        keys: onKeyEvent,
        tintColor: selected ? c.onCaption : null,
        outline: comicPartShapes(t, look, RawCorner.small),
        overlay: look.overlayColor,
        builder: (context, states) {
          final look = comicStyleOf(layers, states),
              rim = comicBorderSide(
                t,
                comicStyleOf(layers, states),
                c.darkModeLine,
              );
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.small),
            builder: (context, shape) => ComicStateDecoration(
              decoration: ShapeDecoration(
                color:
                    look.backgroundColor ??
                    (selected
                        ? c.caption
                        : c.dark
                        ? c.card
                        : c.control),
                shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                  side: rim,
                ),
              ),
              child: Padding(
                padding: _inset(
                  (look.padding(Directionality.of(context)) ??
                          padding.resolve(Directionality.of(context))) +
                      EdgeInsets.all(rim.width + (shape == null ? 0 : 8)) +
                      (shape?.dimensions.resolve(Directionality.of(context)) ??
                          EdgeInsets.zero),
                ),
                child: ComicLetteringScope(
                  look.foregroundColor ??
                      (selected
                          ? c.onCaption
                          : c.dark
                          ? c.text
                          : c.onPaper),
                  child: DefaultTextStyle.merge(
                    style: look.textStyle ?? const TextStyle(),
                    child: child,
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
      ..add(StringProperty('hint', hint, defaultValue: null))
      ..add(
        FlagProperty('many', value: many, ifTrue: 'many', defaultValue: false),
      )
      ..add(
        FlagProperty(
          'inGroup',
          value: inGroup,
          ifTrue: 'inGroup',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(DoubleProperty('textStart', textStart, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<KeyEventResult Function(FocusNode, KeyEvent)>.has(
          'onKeyEvent',
          onKeyEvent,
        ),
      )
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// An option of a [ComicChoices].
class ComicChoice {
  /// An option with [label].
  const ComicChoice(
    this.label, {
    this.noteWidget,
    this.labelWidget,
    this.note,
    String? value,
  }) : value = value ?? label;

  /// A widget in place of [note].
  final Widget? noteWidget;

  /// A widget in place of [label], which a screen reader still reads.
  final Widget? labelWidget;

  /// The label.
  final String label;

  /// The value it stands for; its [label] when left out.
  final String value;

  /// A second line below the label, which a screen reader reads as a hint.
  final String? note;
}

/// One choice of a few, each in a box of its own, such as a size.
///
/// Those that don't fit side by side go to the next line, so don't put them in
/// a [Row].
///
/// ```dart
/// ComicChoices(options: const [ComicChoice('All'), ComicChoice('Mild', note: 'For everyone')], value: 'All', onChanged: (v) {})
/// ```
class ComicChoices extends StatelessWidget {
  /// A choice of [options].
  const ComicChoices({
    super.key,
    this.style,
    required this.options,
    this.value,
    this.onChanged,
  });

  /// The options.
  final List<ComicChoice> options;

  /// The value of the selected option; null for none.
  final String? value;

  /// Called with the new value; null disables it.
  final ValueChanged<String>? onChanged;

  /// Its style, over [ComicComponentThemes.optionStyle].
  ///
  /// Also uses `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final words = t.type.title;
    final notes = options.any((o) => o.note != null || o.noteWidget != null);
    return LayoutBuilder(
      builder: (context, box) {
        // The words stand on a text field's inner keyline, so choices and fields stacked in a panel share it.
        final pad = comicFieldTextStartAt(t);
        const gap = ComicSpace.close;
        // From 600 up a tile keeps to its words, side by side as chips are (no button or segmented control
        // stretches to its column), a tile with a note too, its name over its note (ui_core's checks holds a group
        // of choices to what its tiles take); on a phone they share the column in a grid.
        if (t.width >= 600) {
          // Tiles stand gap apart face to face, their targets reaching into the room between (ui_core's RawChipGroup).
          return RawChipGroup(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final o in options)
                ComicChoiceBox(
                  style: style,
                  selected: o.value == value,
                  padding: const EdgeInsets.symmetric(
                    vertical: ComicSpace.close,
                  ),
                  textStart: pad,
                  semanticLabel: o.label,
                  hint: o.note ?? comicTextOf(o.noteWidget),
                  onPressed: onChanged == null
                      ? null
                      : () => onChanged!(o.value),
                  child: Builder(
                    builder: (context) {
                      final tt = ComicTheme.of(context);
                      final name = ComicCapLabel(
                        child: comicText(
                          o.labelWidget ?? Text(o.label),
                          tt.type.title,
                          maxLines: 1,
                          softWrap: false,
                        ),
                      );
                      if (!notes) return name;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          name,
                          if (o.note != null || o.noteWidget != null) ...[
                            const SizedBox(height: ComicSpace.fine),
                            comicText(
                              o.noteWidget ?? Text(o.note!),
                              tt.type.meta,
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
            ],
          );
        }
        var need = notes ? 104.0 : 56.0;
        final scaler = MediaQuery.textScalerOf(context);
        for (final o in options) {
          // A short label stays on one line; a long one may wrap, between its words.
          final holds = o.label.length <= 16
              ? _wholeWidth(o.label, words, scaler)
              : comicWidestWord(o.label, words, textScaler: scaler);
          need = math.max(need, holds + 2 * pad + 10);
          if (o.note != null) {
            // A note may wrap between its words, never inside one.
            need = math.max(
              need,
              comicWidestWord(o.note!, t.type.small, textScaler: scaler) +
                  2 * pad +
                  10,
            );
          }
        }
        final w = box.hasBoundedWidth ? box.maxWidth : 390.0;
        var columns = math.max(
          1,
          math.min(options.length, ((w + gap) / (need + gap)).floor()),
        );
        // One left alone on its row reads worse than a row one shorter.
        if (columns > 2 && options.length % columns == 1) columns -= 1;
        // Choices with a line of detail stand on one line when they fit, else one to a row at the full width, the name
        // at the start and the detail at the end: never a tile left alone under a pair.
        final rows =
            notes && columns < options.length && options.length % columns != 0;
        if (rows) columns = 1;
        return ComicGridOf(
          columns: columns,
          gap: gap,
          runGap: gap,
          children: [
            for (final o in options)
              ComicChoiceBox(
                style: style,
                selected: o.value == value,
                padding: const EdgeInsets.symmetric(vertical: ComicSpace.close),
                textStart: pad,
                semanticLabel: o.label,
                hint: o.note ?? comicTextOf(o.noteWidget),
                onPressed: onChanged == null ? null : () => onChanged!(o.value),
                child: Builder(
                  builder: (context) {
                    final tt = ComicTheme.of(context);
                    if (rows) {
                      // The name and its detail each on the row's middle, as every label sits on its face's.
                      return Row(
                        children: [
                          Expanded(
                            child: ComicCapLabel(
                              child: comicText(
                                o.labelWidget ?? Text(o.label),
                                tt.type.title,
                              ),
                            ),
                          ),
                          if (o.note != null || o.noteWidget != null) ...[
                            const SizedBox(width: ComicSpace.near),
                            Flexible(
                              child: ComicCapLabel(
                                child: comicText(
                                  o.noteWidget ?? Text(o.note!),
                                  tt.type.meta,
                                  textAlign: TextAlign.end,
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    }
                    return SizedBox(
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: notes
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ComicCapLabel(
                            child: comicText(
                              o.labelWidget ?? Text(o.label),
                              tt.type.title,
                              textAlign: notes
                                  ? TextAlign.start
                                  : TextAlign.center,
                            ),
                          ),
                          if (o.note != null || o.noteWidget != null) ...[
                            const SizedBox(height: ComicSpace.fine),
                            comicText(
                              o.noteWidget ?? Text(o.note!),
                              tt.type.meta,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<ComicChoice>('options', options))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A number with a button for less and one for more.
///
/// ```dart
/// ComicNumberField(value: 6, unit: 'servings', onChanged: (_) {})
/// ```
class ComicNumberField extends StatelessWidget {
  /// A number, at [value].
  const ComicNumberField({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.errorText,
    this.min,
    this.max,
    this.step = 1,
    this.format,
    this.unit,
    this.helperText,
    this.lessLabel,
    this.moreLabel,
  }) : assert(step > 0, 'a number field steps by more than nothing');

  /// The number.
  final int value;

  /// Called with the new number; null disables it.
  final ValueChanged<int>? onChanged;

  /// The error text under it; null when there is no error. An empty text only
  /// shows the colour of errors.
  ///
  /// In a [ComicFormField], set the error of the field instead.
  final String? errorText;

  /// The lowest number; null for no limit.
  final int? min;

  /// The highest number; null for no limit.
  final int? max;

  /// How much a button changes it.
  final int step;

  /// Writes the number; when null, as a number in the app's language.
  final String Function(int value)? format;

  /// The unit after the number.
  final String? unit;

  /// The help text under it.
  final String? helperText;

  /// The name for a screen reader of the button for less; in the app's language
  /// when null.
  final String? lessLabel;

  /// The name for a screen reader of the button for more; in the app's language
  /// when null.
  final String? moreLabel;

  /// Its style, over [ComicComponentThemes.stepperStyle].
  ///
  /// Also uses `iconColor`, `overlayColor`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  VoidCallback? _step(int by) {
    final next = value + by, change = onChanged;
    if (change == null ||
        (min != null && next < min!) ||
        (max != null && next > max!)) {
      return null;
    }
    return () => change(next);
  }

  @override
  Widget build(BuildContext context) => comicErrorField(
    errorText: errorText,
    enabled: onChanged != null,
    ownSize: true,
    // A held Space or Enter counts on.
    child: RawStepButtons(child: Builder(builder: _stepper)),
  );

  Widget _stepper(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final layers = [style, t.components.stepperStyle];
    final look = comicStyleOf(layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    // One trough at a field's height: less and more are square cells at its ends, the count between them. A press
    // marks a cell in the trough's outline moved in by the rim and 2 px, so the marks are concentric with it.
    final rim = comicBorderSide(
      t,
      look,
      comicFieldInError(context) ? c.tones.danger : c.darkModeLine,
    );
    final outer = comicPartShape(t, look, RawCorner.small);
    final inner = ComicTrack.cellShape(outer, rim);
    final ink = look.foregroundColor ?? (c.dark ? c.text : c.onPaper);
    final side = ComicTrack.fieldHeight(context) - 2 * rim.width;
    Widget end(bool more) => ComicPressable(
      look: look,
      semanticLabel: more
          ? moreLabel ?? ComicLocalizations.of(context).more
          : lessLabel ?? ComicLocalizations.of(context).less,
      tint: false,
      ring: false,
      sink: false,
      onPressed: more ? _step(step) : _step(-step),
      // The trough is the surface, so a cell's slot in it is its whole target wide (the trough has no room beside it
      // for a target to stand out into) and as high as the trough inside its rim, the cell's mark centred in it.
      builder: (context, states) => SizedBox(
        width: math.max(side, comicTargetOf(context)),
        height: side,
        child: Center(
          child: SizedBox.square(
            dimension: side,
            child: ComicTrackCell(
              states: states,
              shape: inner,
              overlay: look.overlayColor?.resolve(states),
              padding: EdgeInsets.zero,
              child: ComicGlyph(
                more ? RawGlyph.add : RawGlyph.remove,
                size: look.iconSize ?? 20,
                color: look.iconColor ?? ink,
              ),
            ),
          ),
        ),
      ),
    );
    // The count's line holds its glyphs (the letter face stands about 1.29 of
    // its size, ascent to descent) and stands the rim and 2 px inside the
    // trough's outline: at 1.0 that is 45 of a field's 48, and at a larger
    // text size the trough grows with it instead of the count running under
    // the rim (cells span the trough's whole height, under its rim).
    final number = t.type
        .letter(28, lineHeight: 1.3)
        .merge(look.textStyle)
        .copyWith(color: ink);
    Widget slot(bool more) => ConstrainedBox(
      constraints: BoxConstraints(maxHeight: side),
      child: end(more),
    );
    // Its keys hold the count: in a field in error each says it is invalid, as the field's node does.
    final Widget track = ComicValueError(
      error: comicFieldInError(context),
      child: ComicTrack(
        shape: outer,
        side: rim,
        fill: look.backgroundColor ?? (c.dark ? c.card : c.control),
        equal: false,
        grow: const {1},
        cells: [
          slot(false),
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: 64,
              maxWidth: 140,
              maxHeight: ComicTrack.fieldHeight(context),
            ),
            child: Padding(
              padding:
                  look.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(horizontal: 8, vertical: rim.width + 2),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        format?.call(value) ??
                            RawWidgetsLocalizations.of(context)
                                .formatDecimal(value),
                        maxLines: 1,
                        style: number,
                      ),
                      if (unit != null) ...[
                        const SizedBox(width: ComicSpace.close),
                        Text(
                          upperCaseFor(
                            unit!,
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: unit!,
                          maxLines: 1,
                          style: t.type.text(
                            11,
                            1.2,
                            weight: FontWeight.w800,
                            color: c.dark
                                ? c.textSecondary
                                : c.onPaperSecondary,
                            tracking: .06,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          slot(true),
        ],
      ),
    );
    return comicSized(
      look,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // From 600 up a stepper keeps to its count (no stepper stretches to its column); on a phone it
          // takes its column, as a field does.
          if (t.width >= 600) IntrinsicWidth(child: track) else track,
          if (helperText != null)
            Padding(
              padding: const EdgeInsets.only(top: ComicSpace.close),
              child: Text(helperText!, style: t.type.small),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('errorText', errorText, defaultValue: null));
    properties
      ..add(IntProperty('value', value))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(IntProperty('min', min, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(IntProperty('step', step, defaultValue: 1))
      ..add(
        ObjectFlagProperty<String Function(int value)>.has('format', format),
      )
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('lessLabel', lessLabel, defaultValue: null))
      ..add(StringProperty('moreLabel', moreLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _SwitchPainter extends CustomPainter {
  _SwitchPainter(
    this.position,
    this.c, {
    this.fill,
    this.foreground,
    this.side,
    this.shape,
    this.rtl = false,
  });
  final Color? fill, foreground;
  final BorderSide? side;
  final OutlinedBorder? shape;
  final bool rtl;
  final double position;
  final ComicColors c;
  @override
  void paint(Canvas canvas, Size s) {
    final r = Offset.zero & s;
    // A part's own corners name their start and end: the track and its knob draw them in the reading direction.
    final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
    final rim = side ?? BorderSide(color: c.darkModeLine, width: 2.5);
    final outline = shape?.copyWith(side: rim);
    if (outline == null) {
      canvas.drawRect(
        r,
        comicFillPaint(
          fill ?? Color.lerp(c.dark ? c.card : c.control, c.caption, position)!,
        ),
      );
      canvas.drawRect(
        r.deflate(rim.width / 2),
        comicStrokePaint(rim.color, rim.width),
      );
    } else {
      canvas.drawPath(
        outline.getOuterPath(r, textDirection: direction),
        comicFillPaint(
          fill ?? Color.lerp(c.dark ? c.card : c.control, c.caption, position)!,
        ),
      );
      outline.paint(canvas, r, textDirection: direction);
    }
    final knob = Rect.fromLTWH(
      5 + (s.width - s.height) * (rtl ? 1 - position : position),
      5,
      s.height - 10,
      s.height - 10,
    );
    if (shape == null) {
      canvas.drawRect(
        knob,
        comicFillPaint(
          foreground ?? Color.lerp(c.darkModeLine, c.onCaption, position)!,
        ),
      );
    } else {
      canvas.drawPath(
        comicInsetShape(shape!, 5).getOuterPath(knob, textDirection: direction),
        comicFillPaint(
          foreground ?? Color.lerp(c.darkModeLine, c.onCaption, position)!,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(_SwitchPainter o) =>
      o.position != position ||
      o.c != c ||
      o.fill != fill ||
      o.foreground != foreground ||
      o.side != side ||
      o.shape != shape ||
      o.rtl != rtl;
}

/// A switch without a label. For one with a label, use a `ComicSwitchRow`.
///
/// ```dart
/// ComicSwitch(value: on, onChanged: (v) => setState(() => on = v))
/// ```
class ComicSwitch extends StatelessWidget {
  /// A switch.
  const ComicSwitch({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style, over [ComicComponentThemes.switchStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `overlayColor` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// Whether it is on.
  final bool value;

  /// Reports a new value; null disables changes.
  final ValueChanged<bool>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final base = comicStyleOf([style, t.components.switchStyle], const {});
    final target = comicTargetOf(context);
    // An app's size slots size the track; its target stays at least the floor tall.
    final track = Size(
      comicSideOf(base, 48, vertical: false),
      comicSideOf(base, 26, vertical: true),
    );
    return comicOwnSize(
      width: track.width,
      height: math.max(target, track.height),
      child: ComicPressable(
        look: base,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onChanged == null ? null : () => onChanged!(!value),
        semanticLabel: semanticLabel,
        toggled: value,
        // The marks are the track's own: drawn below, on the track, not on its taller target.
        tint: false,
        ring: false,
        builder: (context, states) {
          final look = comicStyleOf([style, t.components.switchStyle], states);
          return RawSwitchDrag(
            value: value,
            onChanged: onChanged,
            travel: track.width - track.height,
            builder: (context, thumb) => AnimatedComicShape(
              shape: comicPartShape(t, look, RawCorner.extraSmall),
              builder: (context, shape) => Center(
                child: comicOwnSize(
                  width: track.width,
                  height: track.height,
                  child: ComicHighlight(
                    states: states,
                    shape: shape ?? t.shapes.capsule,
                    tint: onChanged != null,
                    overlay: onChanged == null
                        ? null
                        : base.overlayColor?.resolve(states),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: thumb.position),
                      duration: thumb.isHeld
                          ? Duration.zero
                          : ComicMotion.of(context).state,
                      curve: ComicMotion.of(context).standard,
                      builder: (context, position, _) => CustomPaint(
                        painter: _SwitchPainter(
                          position,
                          c,
                          fill: look.backgroundColor,
                          foreground: look.foregroundColor,
                          side: comicBorderSide(t, look, c.darkModeLine),
                          shape: shape,
                          rtl: Directionality.of(context) == TextDirection.rtl,
                        ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'value',
          value: value,
          ifTrue: 'value',
          ifFalse: 'value: false',
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

double _wholeWidth(String text, TextStyle style, TextScaler textScaler) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    textScaler: textScaler,
  )..layout();
  final width = tp.width;
  tp.dispose();
  return width;
}

class _Action extends StatelessWidget {
  const _Action({
    required this.label,
    this.onPressed,
    this.icon,
    this.style,
    this.leading,
    required this.busy,
    this.showBusy,
    this.expand = false,
    this.focusNode,
    this.autofocus = false,
    required this.size,
    this.isDestructiveAction = false,
    bool? boxed,
  }) : boxed = boxed ?? isDestructiveAction;
  final Widget label;
  final VoidCallback? onPressed;
  final Widget? icon;

  /// Its style.
  final ComicStyle? style;

  final Widget? leading;
  final bool busy, isDestructiveAction, expand;

  // Boxed at a field's height in a rim, as the outlined button (the destructive outlined button); else quiet words.
  final bool boxed;
  final bool? showBusy;
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;
  final ComicButtonSize size;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final layers = [
      style,
      boxed ? t.components.buttonStyle : t.components.textButtonStyle,
    ];
    final base = comicStyleOf(layers, const {});
    final drawn = ComicPressable(
      look: base,
      onPressed: onPressed,
      semanticLabel: comicTextOf(label),
      busy: busy,
      focusNode: focusNode,
      autofocus: autofocus,
      // The destructive button is boxed at a field's height, as the act and line buttons: it takes the width its row or
      // column gives it, as they do (a sheet's stacked actions, full width). Only the quiet words stand centred in a
      // least target of their own.
      target: !boxed,
      plate: boxed,
      outline: comicPartShapes(t, base, RawCorner.small),
      overlay: base.overlayColor,
      builder: (context, states) {
        final look = comicStyleOf(layers, states);
        final ink =
            look.foregroundColor ??
            (isDestructiveAction ? t.colors.tones.danger : t.colors.shadeText);
        final rim = comicBorderSide(t, look, ink);
        final letters = comicDisplayFor(
          (comicTextOf(label) ?? ''),
          size == ComicButtonSize.small ? t.type.buttonSmall : t.type.button,
          locale: Localizations.maybeLocaleOf(context),
        ).merge(look.textStyle).copyWith(color: ink);
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) => ComicStateDecoration(
            decoration: ShapeDecoration(
              color:
                  look.backgroundColor ??
                  (boxed ? t.colors.card : const Color(0x00000000)),
              shape: (shape ?? const RoundedRectangleBorder()).copyWith(
                side: boxed || look.side != null || look.sideColor != null
                    ? rim
                    : BorderSide.none,
              ),
            ),
            child: ConstrainedBox(
              constraints: comicSizeBox(
                look,
                Size(
                  look.minimumSize?.width ?? 0,
                  look.minimumSize?.height ??
                      // A field's height at every density, as the act and line buttons.
                      (size == ComicButtonSize.large
                          ? math.max(
                              ComicTrack.fieldHeight(context),
                              t.density.height(56),
                            )
                          : ComicTrack.fieldHeight(context)),
                ),
              ),
              child: Padding(
                padding:
                    (look.padding(Directionality.of(context)) ??
                            t.density.padding(
                              const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ))
                        .add(shape?.dimensions ?? EdgeInsets.zero),
                child: Align(
                  alignment: look.alignment ?? Alignment.center,
                  widthFactor: 1,
                  heightFactor: 1,
                  child: ComicFitRow(
                    fill:
                        (leading == null && icon == null && !(showBusy ?? busy))
                        ? 0
                        : 1,
                    gap: 8,
                    shrink: true,
                    children: [
                      if (showBusy ?? busy)
                        ComicCircularProgressIndicator(
                          size: look.iconSize ?? 20,
                          color: look.iconColor ?? ink,
                        )
                      else if (leading != null)
                        ExcludeSemantics(child: leading!)
                      else if (icon != null)
                        ComicGlyphBox(
                          icon!,
                          color: ink,
                          size: look.iconSize ?? 20,
                        ),
                      ComicCapLabel(
                        child: comicText(
                          label,
                          letters,
                          capitals: true,
                          textAlign: TextAlign.center,
                          textScaler: comicLetteringScaler(context, letters),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    // Quiet words with no surface at rest start on their column's edge: the room before them is drawn outward only (its
    // wash and its pop), and the box they take, the one a tap and a screen reader reach, stands at least the floor. Held
    // at a set width (a phone's stacked actions) they stay centred in it.
    final dir = Directionality.of(context);
    final restShape = comicPartShape(t, base, RawCorner.small);
    final rest =
        !boxed &&
        (base.backgroundColor == null || base.backgroundColor!.a == 0) &&
        (base.side == null || base.side!.style == BorderStyle.none);
    final pad = rest
        ? (base.padding(dir) ??
                  t.density.padding(
                    const EdgeInsets.symmetric(
                      horizontal: ComicSpace.gap,
                      vertical: ComicSpace.near,
                    ),
                  ))
              .add(restShape.dimensions)
              .resolve(dir)
        : EdgeInsets.zero;
    final rtl = dir == TextDirection.rtl;
    final lead = rtl ? pad.right : pad.left;
    final room = rtl
        ? EdgeInsets.only(right: lead)
        : EdgeInsets.only(left: lead);
    final placed = lead == 0
        ? drawn
        : RawTapTargetPadding(
            minSize: Size.square(comicTargetOf(context)),
            child: ComicOutward(
              margin: room,
              inwardWhenHeld: true,
              child: drawn,
            ),
          );
    return ComicButtonWidthLimit(
      child: expand ? SizedBox(width: double.infinity, child: placed) : placed,
    );
  }
}

// [box] with at most the height that the field around [context] has room for.
BoxConstraints _inField(BuildContext context, BoxConstraints box) {
  final most = ComicInField.heightOf(context, double.infinity);
  return box.maxHeight <= most
      ? box
      : box.copyWith(minHeight: math.min(box.minHeight, most), maxHeight: most);
}

/// The space after [button] at the end of a field that is [high]: the same as
/// above it, when it draws a surface of its own and is at most [most] high.
/// Null for any other child. Not exported.
double? comicFaceEnd(
  BuildContext context,
  Widget? button,
  double high,
  double most,
) {
  final t = ComicTheme.of(context);
  final (double size, ComicStyle? style) = switch (button) {
    ComicButton(:final _variant) when _variant != _ButtonVariant.text => (
      48,
      null,
    ),
    ComicIconButton(:final size, :final style) => (size, style),
    ComicSendButton(:final style) => (46, style),
    _ => (0, null),
  };
  if (size == 0) return null;
  var face = math.min(t.density.height(size), most);
  if (button is! ComicButton) {
    // The height that its icon needs in its shape, worked out as the button
    // does.
    final look = comicStyleOf([style, t.components.iconButtonStyle], const {});
    face = _markExtent(
      comicSideOf(look, face, vertical: true),
      look.iconSize ?? 18,
      comicPartShape(t, look, RawCorner.small),
      comicBorderSide(t, look, t.colors.darkModeLine),
      Directionality.of(context),
      vertical: true,
      clearance: 2,
    );
  }
  return (high - face) / 2;
}
