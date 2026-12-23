// Routine controls share Comic's ink, lettering and conventional corner scale.
// Speech balloons belong to messages, not to actions or editing surfaces.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;
import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import 'glyphs.dart';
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
    ? c.nightLine
    : c.text;

// Marks retain a four-pixel reading gutter within the caller's outline.
// Their hit target grows with the face.
double _markExtent(
  double base,
  double glyph,
  OutlinedBorder? shape,
  BorderSide rim,
  TextDirection direction, {
  bool vertical = false,
}) {
  final dimensions = shape?.dimensions.resolve(direction) ?? EdgeInsets.zero;
  const clearance = 4.0;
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

/// A button's visual scale. Its tap target stays at least the smallest target ([comicTargetOf]).
enum ComicButtonSize {
  /// Small type and compact padding.
  small,

  /// Standard reading size.
  medium,

  /// Larger type and generous padding.
  large,
}

/// A button: the plain outlined box by default, [ComicButton.filled] for the screen's primary action, [ComicButton.text]
/// for quiet words with no box. [isDestructiveAction] draws any of them in the danger tone, as Cupertino names it.
///
/// ```dart
/// ComicButton.filled(icon: Icon(ComicGlyphs.plus), onPressed: () {}, child: Text('New plan'))
/// ```
class ComicButton extends StatelessWidget {
  /// Creates an outlined button: a square box in the lettering.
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

  /// Creates the filled primary action, one a screen.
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

  /// Creates a text button: the text alone, with no box at rest.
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

  /// The button's words: a Text is lettered in capitals and read as written; any other widget is laid out as given
  /// under the button's lettering.
  final Widget child;

  /// Called when the button is pressed; null disables it.
  final VoidCallback? onPressed;

  /// An optional glyph before the text.
  final Widget? icon;

  /// An optional widget before the text, in the icon's place; it wins over [icon].
  final Widget? leading;

  /// The button's scale: its lettering and, for [ComicButtonSize.large], its height.
  final ComicButtonSize size;

  /// Takes no press while keeping its focus and part, and shows progress in the icon's place.
  final bool busy;

  /// Whether the progress shows; null follows [busy] (a host that delays the progress sets it).
  final bool? showBusy;

  /// Whether the button fills the width it is given.
  final bool expand;

  /// The caller's focus node.
  final FocusNode? focusNode;

  /// Whether the button asks for the focus when it first appears.
  final bool autofocus;

  /// {@template comic.style}
  /// Per-state appearance above the component theme.
  /// {@endtemplate}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// A [ComicStyle] from plain values, each the same in every state: one button's own [fill], [foreground] (its text
  /// and mark), [edge] (its border's colour) or whole [side], [shape], [padding], [minimumSize], [textStyle] and
  /// [iconSize]. What is left null stays the theme's. For a value that changes with the state, build the
  /// [ComicStyle] with a `WidgetStateProperty`.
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

  /// Whether the button deletes or loses something: drawn in the danger tone.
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

  /// Suppresses input while preserving focus and showing progress.
  final bool busy;

  /// Whether to fill the available width.
  final bool expand;

  /// Overrides the busy indicator, for hosts that delay progress.
  final bool? showBusy;

  /// Caller-owned focus.
  final FocusNode? focusNode;

  /// Whether the button asks for the focus when it first appears.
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
              const EdgeInsets.symmetric(
                horizontal: ComicSpace.gap,
                vertical: ComicSpace.near,
              ),
            );
        final rim = comicFilledBorderSide(t, look, c.nightLine);
        return AnimatedComicShape(
          shape: comicPartShape(t, look, RawCorner.small),
          builder: (context, shape) {
            final content = ConstrainedBox(
              constraints: comicSizeBox(
                look,
                Size(minimum?.width ?? 0, minimum?.height ?? height),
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

  /// Suppresses input while preserving focus and showing progress.
  final bool busy;

  /// Whether to fill the available width.
  final bool expand;

  /// Overrides the busy indicator, for hosts that delay progress.
  final bool? showBusy;

  /// Caller-owned focus.
  final FocusNode? focusNode;

  /// Whether the button asks for the focus when it first appears.
  final bool autofocus;

  final ComicButtonSize size;

  /// {@macro comic.label}
  final Widget label;

  /// The optional glyph beside the text.
  final Widget? icon;

  final Widget? leading;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// Per-state style, above the component theme and the look.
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
              const EdgeInsets.symmetric(
                horizontal: ComicSpace.gap,
                vertical: ComicSpace.near,
              ),
            );
        final given = comicBorderSide(t, look, c.nightLine);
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
              constraints: look.fixedSize == null && look.maximumSize == null
                  ? BoxConstraints(
                      minWidth: minimum?.width ?? 0,
                      minHeight: minimum?.height ?? height,
                      maxWidth: expand ? double.infinity : measure,
                    )
                  : comicSizeBox(
                      look,
                      Size(minimum?.width ?? 0, minimum?.height ?? height),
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

/// A square button with one icon, for a bar or a row. It keeps its size at its column's start, and needs a [semanticLabel] for a screen
/// reader.
///
/// ```dart
/// ComicIconButton(Icon(ComicGlyphs.bell), semanticLabel: 'Alerts', onPressed: () {})
/// ```
class ComicIconButton extends StatelessWidget {
  /// Creates a [ComicIconButton].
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

  /// The optional glyph beside the text.
  final Widget icon;

  /// What a screen reader calls the button: the glyph is all it draws.
  final String semanticLabel;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// The visual size in logical pixels.
  final double size;

  /// Caller-owned focus.
  final FocusNode? focusNode;

  /// Whether the action is toggled on, and said as selected.
  final bool isSelected;

  /// Whether a dot badge, with no count, stands on the button.
  final bool dot;

  /// An optional count or indicator beside the destination.
  final int? badge;

  /// The spoken description of the destination badge.
  final String? badgeLabel;

  /// Per-state style, above the component theme and the look.
  ///
  /// `padding` doesn't apply: the icon stands on the middle of its square, which `fixedSize` or `minimumSize` sizes.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// Where the part stands in its tap target when the target is larger than the part: centred, or on the edges named,
  /// the target growing away from them ([AlignmentDirectional.centerStart] for a part on its column's start keyline, a
  /// month's back arrow; [AlignmentDirectional.centerEnd] for a field's trailing key).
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
        targetAlignment: targetAlignment,
        builder: (context, states) {
          final look = comicStyleOf(layers, states);
          final fill = look.backgroundColor;
          // A disabled key is drawn flat in the disabled ink, its rim and its
          // glyph, as a disabled filled button's words are: with no print and
          // its own ink it would read as a key held down.
          final off = !states.enabled;
          final given =
              fill != null && fill.a == 1 && fill != c.card && fill != c.control
              ? comicFilledBorderSide(t, look, c.nightLine)
              : comicBorderSide(t, look, c.nightLine);
          final rim = off && look.side == null && look.sideColor == null
              ? given.copyWith(color: comicDisabledInk(c))
              : given;
          return AnimatedComicShape(
            shape: comicPartShape(t, look, RawCorner.small),
            builder: (context, shape) => comicOwnSize(
              width: _markExtent(
                comicSideOf(look, t.density.height(size), vertical: false),
                look.iconSize ?? 20,
                shape,
                rim,
                Directionality.of(context),
                vertical: false,
              ),
              height: _markExtent(
                comicSideOf(look, t.density.height(size), vertical: true),
                look.iconSize ?? 20,
                shape,
                rim,
                Directionality.of(context),
                vertical: true,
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
                            size: look.iconSize ?? 20,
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
                                          side: BorderSide(color: c.nightLine),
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

/// A field's caret, as wide as Flutter's own.
const double _caretWidth = 2;

/// A field on the control surface. [onPaper] uses the paper surface for a reply in light mode; in dark mode every field is on the
/// night card. Its outline remains on the same corner scale.
/// [maxLines] above one makes a note box; [trailing] holds a send button or a unit.
///
/// With a [validator] or [onSaved] it is a form field in the `RawForm` (or Flutter's `Form`) above, Material's
/// `TextFormField` underneath. With a controller, the field's initial value is the controller's text when the field
/// was first built, as Material's `TextFormField` takes it; reset() restores it and takes the error away. To empty a
/// form, call reset() and then clear the controllers.
///
/// ```dart
/// ComicTextField(hintText: 'Your name', onChanged: (text) {})
/// ```
class ComicTextField extends StatelessWidget {
  /// Creates a [ComicTextField].
  const ComicTextField({
    super.key,
    this.style,
    this.controller,
    this.initialValue,
    this.hintText,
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

  /// The caller-owned editing controller.
  final TextEditingController? controller;

  /// Initial text when no editing controller is supplied.
  final String? initialValue;

  /// Placeholder text shown when the field is empty.
  final String? hintText;

  /// Text displayed before the editable value.
  final String? prefixText;

  /// Reports each edit; [enabled] is what turns the field off.
  final ValueChanged<String>? onChanged;

  /// Reports text submitted from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Content after the main words.
  final Widget? trailing;

  /// Content before the main words.
  final Widget? leading;

  /// The most lines the field shows before it scrolls; above one it is a note box.
  final int maxLines;

  /// The fewest lines the field shows; null shows [maxLines] from the start.
  ///
  /// Fewer than [maxLines] makes a field that grows with its words: it starts
  /// as tall as a one-line field, its words on the same middle, and adds a line
  /// as each fills, up to [maxLines]. Null, or [maxLines], is a note box.
  final int? minLines;

  /// The keyboard requested for editing.
  final TextInputType? keyboardType;

  /// The direction of the entered text, as [TextField.textDirection]; null follows the ambient [Directionality]. A
  /// number or code in groups ("0042 1187") holds [TextDirection.ltr] in a right-to-left app, or its groups swap.
  final TextDirection? textDirection;

  /// Uses the paper surface for a reply, in light mode.
  final bool onPaper;

  /// Hides entered text.
  final bool obscureText;

  /// The label stays above the frame, even while focused.
  final String? labelText;

  /// Supporting text under the field; an error takes its place.
  final String? helperText;

  /// The error message and invalid semantics, when present.
  final String? errorText;

  /// Whether input and selection are available.
  final bool enabled;

  /// An optional focus node owned by the caller.
  final FocusNode? focusNode;

  /// Whether the field requests initial focus.
  final bool autofocus;

  /// The action shown on the keyboard.
  final TextInputAction? textInputAction;

  /// Hints passed to the platform autofill service.
  final Iterable<String>? autofillHints;

  /// Input formatters applied by Flutter's text editor.
  final List<TextInputFormatter>? inputFormatters;

  /// A password editor with a reveal control, initially hidden.
  final bool password;

  /// Spoken reveal and conceal labels, in that order.
  final (String, String)? revealLabels;

  /// Replaces the editor's default focus traversal after submission.
  final VoidCallback? onEditingComplete;

  /// Decorates the editable input with application semantics.
  final Widget Function(Widget input)? decorate;

  /// Decorates the visible error line, for example as a live region.
  final Widget Function(Widget line)? failureLine;

  /// Keeps the placeholder out of the editor's accessible name.
  final bool nameOnly;

  /// False to retain the spoken label without drawing a separate line.
  final bool showLabel;

  /// Whether it must be filled: a mark beside the label, and said aloud, as a `ComicDateField`'s and a
  /// `ComicFormField`'s are. It checks nothing itself: a [validator] says what is wrong.
  final bool required;

  /// Per-state field frame, text and metrics.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final ComicStyle? style;

  /// Checks the text in the `RawForm` (or Flutter's `Form`) above, as `TextFormField`'s validator does: the text
  /// it returns show under the field, its border turns to the danger tone, and a failed submit moves focus here. Null,
  /// with [onSaved] null too: the field takes no part in a form, and [errorText] is the app's to set.
  final FormFieldValidator<String>? validator;

  /// Called with the text when the form above saves.
  final FormFieldSetter<String>? onSaved;

  /// When [validator] runs before the form is submitted; null: as the form says (after a failed submit, on each edit).
  final AutovalidateMode? autovalidateMode;

  @override
  Widget build(BuildContext context) {
    if (validator != null || onSaved != null) {
      return _ComicTextFormField(field: this);
    }
    return _FieldFocus(
      node: focusNode,
      builder: (context, node, hidden, toggle, hovered) =>
          _build(context, node, hidden, toggle, hovered),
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
    // By night a reply is printed as every field is, on the night card in cream: on day paper it would stand as a lit
    // box whose cream rim vanishes into its fill.
    final inputInk = c.dark ? c.text : c.onPaper;
    final inputHint = c.dark ? c.textSecondary : c.hint;
    // A talking field's rim is the night line too: by night the ink line vanished on the ground and the field read
    // 2.5 px shorter than the send button beside it (ui_core's DesignRowCheck); by day the two lines are one.
    final rim = comicBorderSide(t, look, wrong ? c.tones.danger : c.nightLine);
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
      fontFamily: t.typeface.text.family,
      package: t.typeface.text.package,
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
        // gap and width) and a letter's space, so an empty field's caret stands clear of its first letter.
        : ExcludeSemantics(
            child: AnimatedPadding(
              duration: ComicMotion.of(context).state,
              curve: ComicMotion.of(context).standard,
              padding: EdgeInsetsDirectional.only(
                start: effectiveFocus.hasFocus ? _caretWidth + 3 : 0,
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
                  padding:
                      (look.padding(Directionality.of(context)) ??
                              t.density.padding(
                                EdgeInsets.fromLTRB(
                                  comicFieldTextStart,
                                  note ? 12 : 0,
                                  comicFieldTextStart,
                                  note ? 12 : 0,
                                ),
                              ))
                          .add(shape?.dimensions ?? EdgeInsets.zero),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: look.foregroundColor ?? inputInk,
                      size: look.iconSize ?? 18,
                    ),
                    child: maxLines > 1
                        ? input
                        : Row(
                            children: [
                              if (leading != null) ...[
                                leading!,
                                const SizedBox(width: ComicSpace.close),
                              ],
                              if (prefixText != null) ...[
                                Text(
                                  prefixText!,
                                  style: textStyle.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: ComicSpace.close),
                              ],
                              Expanded(child: input),
                              if (trailing != null) ...[
                                const SizedBox(width: ComicSpace.close),
                                trailing,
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

  Widget _fieldLine(Widget line) => errorText == null
      ? ExcludeSemantics(child: line)
      : failureLine?.call(line) ??
            Semantics(container: true, liveRegion: true, child: line);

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

/// The small act at the end of a reply field.
///
/// ```dart
/// ComicSendButton(onPressed: () {})
/// ```
class ComicSendButton extends StatelessWidget {
  /// Creates a reply action using the icon-button theme.
  const ComicSendButton({
    super.key,
    this.onPressed,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
  });

  /// Overrides the localized send label.
  final String? semanticLabel;

  /// Null disables the action.
  final VoidCallback? onPressed;

  /// Per-state appearance above the icon theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `fixedSize` and
  /// `iconSize`.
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

/// A read-only picker: a value, a dim note and a arrow, in a field's box, under an optional [labelText].
/// A screen reader names it by [semanticLabel], else [labelText], and reads [value] after the name.
///
/// ```dart
/// ComicSelectField(labelText: 'Account', value: 'Current ··3108', helperText: 'Change', onPressed: () {})
/// ```
class ComicSelectField extends StatelessWidget {
  /// Creates a [ComicSelectField].
  const ComicSelectField({
    super.key,
    this.style,
    required this.value,
    this.helperText,
    this.labelText,
    this.semanticLabel,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// Per-state field appearance.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// The current value represented by the control or record.
  final String value;

  /// Secondary explanatory text.
  final String? helperText;

  /// The field's name, shown above its box in the field-label style (as [ComicTextField]'s) and spoken as the
  /// field's name. Null: no line above the box.
  final String? labelText;

  /// The name a screen reader speaks, in place of [labelText]: for a select with no visible label, or one whose label
  /// leans on what is beside it. Null: [labelText]; with neither, the select is named by its [value].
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
                comicFieldInError(context) ? c.tones.danger : c.nightLine,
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
                  // The value on one line, ended with an ellipsis where it outgrows the field, as Material's
                  // DropdownMenu's: it is read whole, and larger text broke it mid-word ("Thur / sday").
                  ComicCapLabel(
                    child: Text(
                      value,
                      style: text,
                      maxLines: 1,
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
                  ComicGlyph(
                    RawGlyph.dropdown,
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

/// A short filter or quick reply, as wide as its word, on the family's capsule step. It wears the lamp when [selected]; a choice is highlighted,
/// not acted on.
///
/// ```dart
/// ComicChip(Text('Fish'), selected: true, onPressed: () {})
/// ```
class ComicChip extends StatelessWidget {
  /// Creates a [ComicChip].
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

  /// Creates a filter chip: a choice the reader turns on and off, highlighted when [selected]. [onSelected] reports the new
  /// state; null disables it.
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

  /// A filter chip's change: its new state. Null on a plain chip, which reports [onPressed].
  final ValueChanged<bool>? onSelected;

  VoidCallback? get _press =>
      onSelected == null ? onPressed : () => onSelected!(!selected);

  /// {@macro comic.label}
  final Widget label;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// Removes this chip through a separate control.
  final VoidCallback? onDeleted;

  /// Overrides the localized removal name; also shows a disabled remove control.
  final String? deleteButtonTooltipMessage;

  /// Optional mark before the label.
  final Widget? icon;

  /// The caller's focus node for the chip's press, if any.
  final FocusNode? focusNode;

  /// Whether the chip asks for the focus when it first appears.
  final bool autofocus;

  /// Whether this choice is selected.
  final bool selected;

  /// Per-state style, above the component theme and the look.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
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
            rim = comicBorderSide(t, comicStyleOf(layers, states), c.nightLine);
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

  /// The cross's place, and the space from it to the chip's end: it stands as far in as down from the top of a chip
  /// the plain one's height, concentric with the capsule's end.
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
                    side: comicBorderSide(t, look, c.nightLine),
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

/// A square tick box, with its tap target around it.
///
/// ```dart
/// ComicCheckbox(semanticLabel: 'Keep issue', value: true, onChanged: (v) {})
/// ```
class ComicCheckbox extends StatelessWidget {
  /// Creates a [ComicCheckbox].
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

  /// Whether null is a third state. The cycle is false, true, null.
  final bool tristate;

  /// The current value represented by the control or record.
  final bool? value;

  /// Reports a new value; null disables changes.
  final ValueChanged<bool?>? onChanged;

  /// What a screen reader calls the box: nothing draws it ([ComicCheckRow] draws its text beside the box).
  final String semanticLabel;

  /// Whether validation failed, announced and exposed as WidgetState.error.
  final bool isError;

  /// Per-state style, above the component theme and the look.
  ///
  /// `padding` doesn't apply: the box is a mark, with no space inside it.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize` and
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
                : c.nightLine,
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

/// The box of every option: a contour on the control's fill; selected, it wears the lamp, and everything in it reads on that
/// by itself.
///
/// ```dart
/// ComicChoiceBox(selected: true, onPressed: () {}, child: Text('Mild'))
/// ```
class ComicChoiceBox extends StatelessWidget {
  /// Creates a [ComicChoiceBox].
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

  /// Supporting accessibility information.
  final String? hint;

  /// Whether the box is a checkbox, one of many that can be on together.
  final bool many;

  /// Whether the box is one of an exclusive group, as a radio is.
  final bool inGroup;

  /// Content placed inside this widget.
  final Widget child;

  /// Whether this choice is selected.
  final bool selected;

  /// Space between the content and its boundary.
  final EdgeInsetsGeometry padding;

  /// Where the text starts from the box's outer edges, on either side: a text field's in a stack of fields
  /// (ComicChoices sets it). Null keeps [padding] inside the border.
  final double? textStart;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// What a screen reader calls the box, in place of the text its [child] draws.
  final String? semanticLabel;

  /// Optional caller-owned focus node.
  final FocusNode? focusNode;

  /// Additional keys handled by a grouped choice.
  final KeyEventResult Function(FocusNode, KeyEvent)? onKeyEvent;

  /// Per-state style, above the component theme and the look.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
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
                c.nightLine,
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

/// One choice in a [ComicChoices]: its text, an optional small line, and the value it stands for (its text if left out).
class ComicChoice {
  /// Creates a [ComicChoice].
  const ComicChoice(
    this.label, {
    this.noteWidget,
    this.labelWidget,
    this.note,
    String? value,
  }) : value = value ?? label;

  /// The note as a widget, drawn in its place: a [Text] is lettered as the string is; any other widget is laid out as given. The string stays what a screen reader, type-ahead and search read.
  final Widget? noteWidget;

  /// The label as a widget, drawn in its place: a [Text] is lettered as the string is; any other widget is laid out as given. The string stays what a screen reader, type-ahead and search read.
  final Widget? labelWidget;

  /// The visible or spoken name of the component.
  final String label;

  /// The current value represented by the control or record.
  final String value;

  /// Secondary explanatory text.
  final String? note;
}

/// One choice from a few, as tiles: a filter, a grade, a size, a kind. Give it the text: on a phone it puts as many on a row
/// as hold their longest word, and the rest on the next rows, so no tile crushes; from 600 up each tile keeps to its text
/// (its name over its note), side by side. Never write this as a `Row` of `Expanded` boxes. The selected tile wears the lamp.
///
/// ```dart
/// ComicChoices(options: const [ComicChoice('All'), ComicChoice('Mild', note: 'For everyone')], value: 'All', onChanged: (v) {})
/// ```
class ComicChoices extends StatelessWidget {
  /// Creates a [ComicChoices].
  const ComicChoices({
    super.key,
    this.style,
    required this.options,
    this.value,
    this.onChanged,
  });

  /// Choices available to the user.
  final List<ComicChoice> options;

  /// The value of the selected option; none, if null.
  final String? value;

  /// Reports a new value; null disables changes.
  final ValueChanged<String>? onChanged;

  /// Per-state appearance forwarded to the public control.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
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

/// A number stepper: one trough at a field's height, less and more as square cells at its ends and the lettered
/// count with its unit between them; a note under it. A press marks its cell concentric with the trough.
///
/// ```dart
/// ComicNumberField(value: 6, unit: 'servings', onChanged: (_) {})
/// ```
class ComicNumberField extends StatelessWidget {
  /// Creates a [ComicNumberField].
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

  /// The count shown.
  final int value;

  /// Receives the count a step less or more; null disables both steps.
  final ValueChanged<int>? onChanged;

  /// What is wrong, under the stepper, as a text field shows it: its stepper takes the danger
  /// ink and says it is invalid. Empty, the ink alone (the words stand elsewhere). A [ComicFormField] round it does
  /// the same with its own error.
  final String? errorText;

  /// The least the count may be; a step below it is disabled. Null leaves that end open.
  final int? min;

  /// The most the count may be; a step above it is disabled. Null leaves that end open.
  final int? max;

  /// How far one press moves the count.
  final int step;

  /// Writes the count, `'$value'` when null.
  final String Function(int value)? format;

  /// The word under the number, when the row around it hasn't said.
  final String? unit;

  /// Secondary explanatory text.
  final String? helperText;

  /// Overrides the localized decrease label.
  final String? lessLabel;

  /// Overrides the localized increase label.
  final String? moreLabel;

  /// Appearance above the stepper component theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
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
    child: Builder(builder: _stepper),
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
      comicFieldInError(context) ? c.tones.danger : c.nightLine,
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
      // for a target to stand out into), the cell's mark centred in it.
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
          end(false),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 64, maxWidth: 140),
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
                        format?.call(value) ?? '$value',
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
          end(true),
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
    final rim = side ?? BorderSide(color: c.nightLine, width: 2.5);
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
          foreground ?? Color.lerp(c.nightLine, c.onCaption, position)!,
        ),
      );
    } else {
      canvas.drawPath(
        comicInsetShape(shape!, 5).getOuterPath(knob, textDirection: direction),
        comicFillPaint(
          foreground ?? Color.lerp(c.nightLine, c.onCaption, position)!,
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

/// An animated lever on an outlined track, highlighted by the caption colour while on.
///
/// ```dart
/// ComicSwitch(value: on, onChanged: (v) => setState(() => on = v))
/// ```
class ComicSwitch extends StatelessWidget {
  /// Creates a [ComicSwitch].
  const ComicSwitch({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
  });

  /// Per-state track and lever appearance.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `tapTargetSize`.
  final ComicStyle? style;

  /// The current value represented by the control or record.
  final bool value;

  /// Reports a new value; null disables changes.
  final ValueChanged<bool>? onChanged;

  /// What a screen reader calls the switch: nothing draws it ([ComicSwitchRow] draws its text beside it).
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
          return AnimatedComicShape(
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
                    tween: Tween(end: value ? 1 : 0),
                    duration: ComicMotion.of(context).state,
                    curve: ComicMotion.of(context).standard,
                    builder: (context, position, _) => CustomPaint(
                      painter: _SwitchPainter(
                        position,
                        c,
                        fill: look.backgroundColor,
                        foreground: look.foregroundColor,
                        side: comicBorderSide(t, look, c.nightLine),
                        shape: shape,
                        rtl: Directionality.of(context) == TextDirection.rtl,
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

  /// Per-state style above the component theme.
  final ComicStyle? style;

  final Widget? leading;
  final bool busy, isDestructiveAction, expand;

  // Boxed at a field's height in a rim, as the outlined button (the destructive outlined button); else quiet words.
  final bool boxed;
  final bool? showBusy;
  final FocusNode? focusNode;

  /// Whether the button asks for the focus when it first appears.
  final bool autofocus;
  final ComicButtonSize size;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final layers = [
      style,
      boxed ? t.components.filledButtonStyle : t.components.textButtonStyle,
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
