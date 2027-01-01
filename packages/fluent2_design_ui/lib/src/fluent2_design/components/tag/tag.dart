import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/signal.dart';
import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/one_choice.dart';
import '../../parts/one_stop.dart';
import '../../parts/well.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../avatar/avatar.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';

/// A tag's background.
enum Fluent2TagAppearance {
  /// Grey, the default.
  filled,

  /// A border without a background.
  outline,

  /// A pale brand colour.
  brand,
}

/// A tag's size.
enum Fluent2TagSize {
  /// 32 tall, the default.
  medium(32, 7, 20, 28, 4, 8, Fluent2Spacing.s),

  /// 24 tall.
  small(24, 5, 16, 20, 2, 6, Fluent2Spacing.sNudge),

  /// 20 tall.
  extraSmall(20, 5, 12, 16, 2, 6, Fluent2Spacing.xs);

  /// A size from its measures.
  const Fluent2TagSize(
    this.height,
    this.side,
    this.glyph,
    this.avatar,
    this.glyphGap,
    this.mediaGap,
    this.groupGap,
  );

  /// The height.
  final double height;

  /// The space at a side without an icon.
  final double side;

  /// The size of the icon and of the remove mark.
  final double glyph;

  /// The size of the avatar.
  final double avatar;

  /// The space after the icon and before the remove mark.
  final double glyphGap;

  /// The space after the avatar.
  final double mediaGap;

  /// The space between the tags of a [Fluent2TagGroup].
  final double groupGap;
}

/// A tag's corners.
enum Fluent2TagShape {
  /// The theme's corners, 4 by default.
  rounded,

  /// Fully round ends.
  circular,
}

/// The colours of a tag in one state.
///
/// ```dart
/// Fluent2TagColors.of(context.fluent2Theme, Fluent2TagAppearance.brand, Fluent2Press.hover)
/// ```
@immutable
final class Fluent2TagColors with Diagnosticable {
  /// The five colours.
  const Fluent2TagColors({
    required this.fill,
    required this.stroke,
    required this.foreground,
    required this.glyph,
    required this.divider,
  });

  /// The background.
  final Color fill;

  /// The border.
  final Color stroke;

  /// The text.
  final Color foreground;

  /// The icon.
  final Color glyph;

  /// The line before the remove button of a [Fluent2InteractionTag].
  final Color divider;

  /// Between [a] and [b], for the animation from one state to the next.
  static Fluent2TagColors lerp(
    Fluent2TagColors a,
    Fluent2TagColors b,
    double t,
  ) => Fluent2TagColors(
    fill: Color.lerp(a.fill, b.fill, t)!,
    stroke: Color.lerp(a.stroke, b.stroke, t)!,
    foreground: Color.lerp(a.foreground, b.foreground, t)!,
    glyph: Color.lerp(a.glyph, b.glyph, t)!,
    divider: Color.lerp(a.divider, b.divider, t)!,
  );

  @override
  bool operator ==(Object other) =>
      other is Fluent2TagColors &&
      other.fill == fill &&
      other.stroke == stroke &&
      other.foreground == foreground &&
      other.glyph == glyph &&
      other.divider == divider;

  @override
  int get hashCode => Object.hash(fill, stroke, foreground, glyph, divider);

  /// The colours of [appearance] in the state [press], [selected] or not.
  static Fluent2TagColors of(
    Fluent2ThemeData t,
    Fluent2TagAppearance appearance,
    Fluent2Press press, {
    bool selected = false,
  }) {
    final c = t.colors;
    if (press == Fluent2Press.disabled) {
      final outline = appearance == Fluent2TagAppearance.outline;
      return Fluent2TagColors(
        fill: outline ? c.subtleBackground : fluent2WellDisabled(t),
        stroke: outline
            ? fluent2Step(t, c.neutralStrokeDisabled)
            : c.transparentStrokeDisabled,
        foreground: c.neutralForegroundDisabled,
        glyph: c.neutralForegroundDisabled,
        divider: fluent2Step(t, c.neutralStrokeDisabled),
      );
    }
    if (selected) {
      // Chosen, the brand fill alone, as a chosen segment's; an outline tag
      // keeps a stroke, in the brand's.
      return Fluent2TagColors(
        fill: press.pick(
          c.brandBackground,
          c.brandBackgroundHover,
          c.brandBackgroundPressed,
        ),
        stroke: appearance == Fluent2TagAppearance.outline
            ? c.brandStroke1
            : c.transparentStroke,
        foreground: c.neutralForegroundOnBrand,
        glyph: c.neutralForegroundOnBrand,
        divider: c.neutralStrokeOnBrand2,
      );
    }
    switch (appearance) {
      case Fluent2TagAppearance.filled:
        final ink = press.pick(
          c.neutralForeground2,
          c.neutralForeground2Hover,
          c.neutralForeground2Pressed,
        );
        // Fluent's neutralBackground3 step laid over the ground, so a tag
        // shows on the tinted page as on a card; on the page's own grey,
        // outlined as Fluent's outline tag is.
        return Fluent2TagColors(
          fill: fluent2Well(t, press),
          stroke: fluent2WellRim(t, press) ?? c.transparentStroke,
          foreground: ink,
          glyph: ink,
          divider: c.neutralStroke1,
        );
      case Fluent2TagAppearance.outline:
        return Fluent2TagColors(
          fill: press.pick(
            c.subtleBackground,
            fluent2SubtleStep(t, c.subtleBackgroundHover),
            fluent2SubtleStep(t, c.subtleBackgroundPressed),
          ),
          stroke: c.neutralStroke1,
          foreground: press.pick(
            c.neutralForeground2,
            c.neutralForeground2Hover,
            c.neutralForeground2Pressed,
          ),
          glyph: press.pick(
            c.neutralForeground2,
            c.neutralForeground2BrandHover,
            c.neutralForeground2BrandPressed,
          ),
          divider: c.neutralStroke1,
        );
      case Fluent2TagAppearance.brand:
        final ink = press.pick(
          c.brandForeground2,
          c.brandForeground2Hover,
          c.brandForeground2Pressed,
        );
        return Fluent2TagColors(
          fill: press.pick(
            c.brandBackground2,
            c.brandBackground2Hover,
            c.brandBackground2Pressed,
          ),
          stroke: c.transparentStroke,
          foreground: ink,
          glyph: ink,
          divider: c.brandStroke2,
        );
    }
  }

  /// The colour of the remove mark in the state [press].
  static Color dismissOf(
    Fluent2ThemeData t,
    Fluent2TagColors face,
    Fluent2Press press, {
    bool selected = false,
  }) {
    if (press == Fluent2Press.disabled || press == Fluent2Press.rest) {
      return face.glyph;
    }
    if (selected) return t.colors.neutralForegroundOnBrand;
    return press == Fluent2Press.hover
        ? t.colors.compoundBrandForeground1Hover
        : t.colors.compoundBrandForeground1Pressed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('fill', fill))
      ..add(ColorProperty('stroke', stroke))
      ..add(ColorProperty('foreground', foreground))
      ..add(ColorProperty('glyph', glyph))
      ..add(ColorProperty('divider', divider));
  }
}

/// The name for a screen reader: [label], then [secondary].
String _tagSaid(Widget label, Widget? secondary) => [
  fluent2PlainText(label) ?? '',
  if (secondary != null) fluent2PlainText(secondary) ?? '',
].join(', ');

class _TagContent extends StatelessWidget {
  const _TagContent({
    required this.label,
    required this.secondary,
    required this.icon,
    required this.avatar,
    required this.size,
    required this.shape,
    required this.face,
    required this.endRoom,
    this.ownRoom = true,
    this.glyph,
  });

  final Widget label;
  final Widget? secondary;
  final Widget? icon;
  final String? avatar;
  final Fluent2TagSize size;
  final Fluent2TagShape shape;
  final Fluent2TagColors face;

  /// The space after the text.
  final double endRoom;

  /// Whether the tag adds its own space at the start; false when a style sets a
  /// padding.
  final bool ownRoom;

  /// The icon's size; when null, that of [size].
  final double? glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final type = size == Fluent2TagSize.medium ? t.body1 : t.caption1;
    final two = secondary != null;
    // One line of words has its capitals on the tag's middle (Fluent's Tag
    // grid keeps 2 of room under its line box for the same end). Two lines (caption1 16 over caption2
    // 14) share the grid's two equal rows of the 30 inside the stroke, each
    // centred in its own, the first by a margin box 2 shorter at its top
    // (`margin-top: -2px`): 1 apart, the pair 1 over the middle.
    final words = two
        ? Transform.translate(
            offset: Offset(0, -t.spacing.xxs / 2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                fluent2Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption1.c(face.foreground),
                ),
                SizedBox(height: t.strokes.thin),
                fluent2Text(
                  secondary!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption2.c(face.foreground),
                ),
              ],
            ),
          )
        : fluent2CapCentred(
            fluent2Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.c(face.foreground),
            ),
          );
    final who = avatar;
    final Widget? lead = who != null
        ? Padding(
            padding: EdgeInsetsDirectional.only(
              start: t.strokes.thin,
              end: size.mediaGap,
            ),
            child: Fluent2Avatar(
              name: who,
              size: size.avatar,
              color: Fluent2AvatarColor.colorful,
              shape: shape == Fluent2TagShape.rounded
                  ? Fluent2AvatarShape.square
                  : Fluent2AvatarShape.circular,
            ),
          )
        : icon != null
        ? Padding(
            padding: EdgeInsetsDirectional.only(
              start: ownRoom ? size.side : 0,
              end: size.glyphGap,
            ),
            child: fluent2IconSlot(
              icon!,
              size: glyph ?? size.glyph,
              color: face.glyph,
            ),
          )
        : null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        lead ?? SizedBox(width: ownRoom ? size.side : 0),
        Flexible(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: t.spacing.xxs,
              end: t.spacing.xxs + endRoom,
            ),
            child: words,
          ),
        ),
      ],
    );
  }
}

/// A small label for a category, a person or a value. With [onDeleted] it can
/// be removed. For a tag that can be pressed or selected, use
/// [Fluent2InteractionTag].
///
/// ```dart
/// Fluent2Tag(Text('Launch'), icon: Fluent2Icon(Fluent2Icons.folder), appearance: Fluent2TagAppearance.brand)
/// ```
class Fluent2Tag extends StatelessWidget {
  /// A tag with [label].
  const Fluent2Tag(
    this.label, {
    this.secondary,
    this.icon,
    this.avatar,
    this.appearance = Fluent2TagAppearance.filled,
    this.size = Fluent2TagSize.medium,
    this.shape = Fluent2TagShape.rounded,
    this.onDeleted,
    this.enabled = true,
    this.deleteLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.tagTheme].
  ///
  /// Doesn't use `textStyle`.
  final Fluent2Style? style;

  /// The label.
  final Widget label;

  /// A second line under the label, only at [Fluent2TagSize.medium].
  final Widget? secondary;

  /// An icon before the label.
  final Widget? icon;

  /// A person's name, to show their avatar before the label. It wins over
  /// [icon].
  final String? avatar;

  /// {@macro fluent2.appearance}
  final Fluent2TagAppearance appearance;

  /// The size.
  final Fluent2TagSize size;

  /// The corners.
  final Fluent2TagShape shape;

  /// Called when the tag is pressed to remove it; null shows no remove mark.
  final VoidCallback? onDeleted;

  /// Whether it can be used; false shows it as disabled.
  final bool enabled;

  /// The name of the remove action for a screen reader; when null, made from
  /// the label.
  final String? deleteLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final layers = [style, t.tagTheme];
    final base = Fluent2StyleOf(layers, const {});
    final radius = _tagCorner(
      t,
      shape,
      size,
      base.shape ?? fluent2RadiusOutline(t, base.borderRadius),
    );
    final held = _tagHeld(t, shape, layers);
    final corners = held == null
        ? BorderRadius.circular(radius)
        : fluent2CornerRadii(t, held, size.height);
    final room = base.padding(Directionality.of(context));
    final glyph = base.iconSize ?? size.glyph;
    Widget face(Fluent2Press press) {
      final states = _statesOf(press);
      final look = Fluent2StyleOf(layers, states);
      return Fluent2Eased<Fluent2TagColors>(
        value: _restyled(
          Fluent2TagColors.of(t, appearance, press),
          look,
          keep: fluent2KeepsSignal(layers, states, _rimInk),
        ),
        lerp: Fluent2TagColors.lerp,
        builder: (context, f) {
          final dismissing = onDeleted != null;
          final row = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: _TagContent(
                  label: label,
                  secondary: size == Fluent2TagSize.medium ? secondary : null,
                  icon: icon,
                  avatar: avatar,
                  size: size,
                  shape: shape,
                  face: f,
                  endRoom: dismissing || room != null ? 0 : size.side,
                  ownRoom: room == null,
                  glyph: glyph,
                ),
              ),
              if (dismissing)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: size.glyphGap,
                    end: room == null ? size.side : 0,
                  ),
                  child: Icon(
                    _dismissGlyph(size),
                    size: glyph,
                    color: Fluent2TagColors.dismissOf(t, f, press),
                  ),
                ),
            ],
          );
          return Container(
            constraints: fluent2Constraints(look, minHeight: size.height),
            decoration: BoxDecoration(
              color: f.fill,
              borderRadius: corners,
              border: Border.all(
                color: f.stroke,
                width: look.side?.width ?? t.strokes.thin,
              ),
            ),
            child: room == null ? row : Padding(padding: room, child: row),
          );
        },
      );
    }

    final dismiss = onDeleted;
    if (dismiss == null) {
      return Semantics(
        label: _tagSaid(label, secondary),
        enabled: enabled ? null : false,
        excludeSemantics: true,
        child: face(enabled ? Fluent2Press.rest : Fluent2Press.disabled),
      );
    }
    return RawTapTargetPadding(
      minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), base),
      // The tag's target is this one; the pressable adds none of its own.
      child: Fluent2Pressable(
        padded: false,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: enabled ? dismiss : null,
        semanticLabel:
            deleteLabel ??
            Fluent2Localizations.of(context)
                .removeLabel(fluent2PlainText(label) ?? ''),
        radius: radius,
        shape: held == null
            ? null
            : WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: corners),
              ),
        builder: (context, states) => face(states.press),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('label', label))
      ..add(fluent2WidgetProperty('secondary', secondary, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('avatar', avatar, defaultValue: null))
      ..add(
        EnumProperty<Fluent2TagAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2TagAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagSize>(
          'size',
          size,
          defaultValue: Fluent2TagSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagShape>(
          'shape',
          shape,
          defaultValue: Fluent2TagShape.rounded,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDeleted', onDeleted))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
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

// A tag's corner: a circular tag's pill; a rounded one takes the style's
// or the tag theme's outline, else Fluent's medium corner, as a corner radius no more than half its height.
double _tagCorner(
  Fluent2ThemeData t,
  Fluent2TagShape shape,
  Fluent2TagSize size,
  OutlinedBorder? styled,
) => fluent2CornerOf(
  styled,
  size.height,
  shape == Fluent2TagShape.circular
      ? fluent2RoundEnd(t.shapeScheme.corners, size.height)
      : t.radiusMedium,
).clamp(0, size.height / 2).toDouble();

// A style's corners held over a tag's own (a circular tag's capsule, a
// rounded one's control corner); null when a styled outline wins or none
// names corners.
RawCorners? _tagHeld(
  Fluent2ThemeData t,
  Fluent2TagShape shape,
  List<Fluent2Style?> layers,
) => Fluent2StyleOf(layers, const {}).partCorners(
  t,
  shape == Fluent2TagShape.circular ? RawCorner.full : RawCorner.small,
);

Set<WidgetState> _statesOf(Fluent2Press press, {bool selected = false}) => {
  if (press == Fluent2Press.disabled) WidgetState.disabled,
  if (press == Fluent2Press.hover) WidgetState.hovered,
  if (press == Fluent2Press.pressed) WidgetState.pressed,
  if (selected) WidgetState.selected,
};

// [f] with the style's colours over Fluent's.
// A rim's colour as a style gives it, for [fluent2KeepsSignal].
(Color?, Color?) _rimInk(Fluent2StyleOf look) =>
    (look.side?.color, look.sideColor);

// [f] under [look]; [keep] holds the state's own rim colour (a disabled
// tag's) under an app's plain side.
Fluent2TagColors _restyled(
  Fluent2TagColors f,
  Fluent2StyleOf look, {
  bool keep = false,
}) {
  final ink = look.foregroundColor;
  return Fluent2TagColors(
    fill: look.backgroundColor ?? f.fill,
    stroke: keep ? f.stroke : look.side?.color ?? look.sideColor ?? f.stroke,
    foreground: ink ?? f.foreground,
    glyph: ink ?? f.glyph,
    divider: f.divider,
  );
}

IconData _dismissGlyph(Fluent2TagSize size) => switch (size) {
  Fluent2TagSize.medium => Fluent2Icons.dismiss,
  Fluent2TagSize.small => Fluent2Icons.dismiss16,
  Fluent2TagSize.extraSmall => Fluent2Icons.dismiss12,
};

/// A tag that can be pressed, or selected with [selected], as for a filter.
/// With [onDeleted] it gets a second, small button to remove it.
///
/// ```dart
/// Fluent2InteractionTag(Text('Design'), selected: true, onPressed: () => toggle('design'))
/// ```
class Fluent2InteractionTag extends StatelessWidget {
  /// A tag with [label] that calls [onPressed].
  const Fluent2InteractionTag(
    this.label, {
    required this.onPressed,
    this.selected,
    this.onDeleted,
    this.secondary,
    this.icon,
    this.avatar,
    this.appearance = Fluent2TagAppearance.filled,
    this.size = Fluent2TagSize.medium,
    this.shape = Fluent2TagShape.rounded,
    this.deleteLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.tagTheme].
  ///
  /// Doesn't use `textStyle`.
  final Fluent2Style? style;

  /// The label.
  final Widget label;

  /// Called when pressed. When it and [onDeleted] are both null, the tag is
  /// disabled.
  final VoidCallback? onPressed;

  /// Whether it is selected; null when it can't be selected.
  final bool? selected;

  /// Called when the remove button is pressed; null shows none.
  final VoidCallback? onDeleted;

  /// A second line under the label, only at [Fluent2TagSize.medium].
  final Widget? secondary;

  /// An icon before [label].
  final Widget? icon;

  /// A person's name, to show their avatar before the label. It wins over
  /// [icon].
  final String? avatar;

  /// {@macro fluent2.appearance}
  final Fluent2TagAppearance appearance;

  /// The size.
  final Fluent2TagSize size;

  /// The corners.
  final Fluent2TagShape shape;

  /// The name of the remove action for a screen reader; when null, made from
  /// the label.
  final String? deleteLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final on = selected ?? false;
    final layers = [style, t.tagTheme];
    final base = Fluent2StyleOf(layers, const {});
    final radius = _tagCorner(
      t,
      shape,
      size,
      base.shape ?? fluent2RadiusOutline(t, base.borderRadius),
    );
    final r = Radius.circular(radius);
    final room = base.padding(Directionality.of(context));
    final glyph = base.iconSize ?? size.glyph;
    // A style's corners: the tag's start corners on its words, its end ones
    // on the dismiss part; where the parts meet stays square.
    final held = _tagHeld(t, shape, layers);
    final rimWidth = base.side?.width ?? t.strokes.thin;
    final dismiss = onDeleted;
    final live = onPressed != null || dismiss != null;
    // With a dismiss the two parts share one face height (the words' line
    // at the text scale inside the strokes, at least the size's), each in
    // its own touch target, the faces pushed together inside them: stretched
    // to the floor's target they would draw it tall with a gap between.
    final scaler = MediaQuery.textScalerOf(context);
    double line(TextStyle s) =>
        scaler.scale(s.fontSize ?? 14) * (s.height ?? 1);
    final words =
        2 * rimWidth +
        (size == Fluent2TagSize.medium && secondary != null
            ? line(t.caption1) + t.strokes.thin + line(t.caption2)
            : line(size == Fluent2TagSize.medium ? t.body1 : t.caption1));
    // A style's sizes, as a Material button's: a fixed height stands as
    // given, a least one never under the words.
    final box = fluent2Constraints(
      base,
      minHeight: math.max(size.height, words),
    );
    final fixedHeight = base.fixedSize?.height.isFinite ?? false;
    final faceHeight = fixedHeight
        ? box.minHeight
        : math.max(box.minHeight, words);
    // The tag's own targets (below) stand round each part, so its pressables
    // add none: a chip group reaches the face through one target alone.
    final isOpen = RawOpener.maybeOf(context, onPressed: onPressed) ?? false;
    final primary = Fluent2Pressable(
      padded: false,
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: _tagSaid(label, secondary),
      selected: selected,
      radius: radius,
      shape: held == null
          ? null
          : WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: fluent2CornerRadii(
                  t,
                  held,
                  faceHeight,
                  topEnd: dismiss == null,
                  bottomEnd: dismiss == null,
                ),
              ),
            ),
      childAlignment: dismiss == null
          ? AlignmentDirectional.center
          : AlignmentDirectional.centerEnd,
      builder: (context, states) {
        final press = states.press;
        final p = live && press == Fluent2Press.disabled && onPressed == null
            ? Fluent2Press.rest
            : isOpen && press != Fluent2Press.disabled
            ? Fluent2Press.pressed
            : press;
        final shown = live ? p : Fluent2Press.disabled;
        final faceStates = _statesOf(shown, selected: on);
        final look = Fluent2StyleOf(layers, faceStates);
        return Fluent2Eased<Fluent2TagColors>(
          value: _restyled(
            Fluent2TagColors.of(t, appearance, shown, selected: on),
            look,
            keep: fluent2KeepsSignal(layers, faceStates, _rimInk),
          ),
          lerp: Fluent2TagColors.lerp,
          builder: (context, f) {
            final edge = BorderSide(color: f.stroke, width: rimWidth);
            final content = _TagContent(
              label: label,
              secondary: size == Fluent2TagSize.medium ? secondary : null,
              icon: icon,
              avatar: avatar,
              size: size,
              shape: shape,
              face: f,
              endRoom: room != null
                  ? 0
                  : dismiss == null
                  ? size.side
                  : size == Fluent2TagSize.medium
                  ? t.spacing.s
                  : t.spacing.sNudge,
              ownRoom: room == null,
              glyph: glyph,
            );
            return Container(
              constraints: dismiss == null
                  ? fluent2Constraints(look, minHeight: size.height)
                  : BoxConstraints(
                      minHeight: faceHeight,
                      maxHeight: fixedHeight ? faceHeight : double.infinity,
                    ),
              decoration: BoxDecoration(
                color: f.fill,
                // Square, a stroke on three sides takes no radius at all
                // (Flutter refuses a zero one).
                borderRadius: held != null
                    ? fluent2CornerRadii(
                        t,
                        held,
                        faceHeight,
                        topEnd: dismiss == null,
                        bottomEnd: dismiss == null,
                      ).resolve(Directionality.of(context))
                    : dismiss == null
                    ? BorderRadius.all(r)
                    : r == Radius.zero
                    ? null
                    : BorderRadiusDirectional.horizontal(start: r)
                          .resolve(Directionality.of(context)),
                border: dismiss == null
                    ? Border.all(color: f.stroke, width: rimWidth)
                    : BorderDirectional(start: edge, top: edge, bottom: edge),
              ),
              child: room == null
                  ? content
                  : Padding(padding: room, child: content),
            );
          },
        );
      },
    );
    // A tag keeps its own width at its start: a column that stretches its
    // children never runs it across.
    Widget own(Widget tag) => Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: tag,
    );
    if (dismiss == null) {
      return own(
        RawTapTargetPadding(
          minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), base),
          child: primary,
        ),
      );
    }
    final secondaryPart = Fluent2Pressable(
      padded: false,
      onPressed: dismiss,
      semanticLabel:
          deleteLabel ??
          Fluent2Localizations.of(context)
              .remove(fluent2PlainText(label) ?? ''),
      radius: radius,
      shape: held == null
          ? null
          : WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: fluent2CornerRadii(
                  t,
                  held,
                  faceHeight,
                  topStart: false,
                  bottomStart: false,
                ),
              ),
            ),
      childAlignment: AlignmentDirectional.centerStart,
      builder: (context, states) {
        final press = states.press;
        final face = isOpen && press != Fluent2Press.disabled
            ? Fluent2Press.pressed
            : press;
        final shownStates = _statesOf(face, selected: on);
        return Fluent2Eased<Fluent2TagColors>(
          value: _restyled(
            Fluent2TagColors.of(t, appearance, face, selected: on),
            Fluent2StyleOf(layers, shownStates),
            keep: fluent2KeepsSignal(layers, shownStates, _rimInk),
          ),
          lerp: Fluent2TagColors.lerp,
          builder: (context, f) {
            final ink =
                press == Fluent2Press.disabled || press == Fluent2Press.rest
                ? f.glyph
                : on
                ? t.colors.neutralForegroundOnBrand
                : appearance == Fluent2TagAppearance.brand
                ? press.pick(
                    f.glyph,
                    t.colors.compoundBrandForeground1Hover,
                    t.colors.compoundBrandForeground1Pressed,
                  )
                : press.pick(
                    f.glyph,
                    t.colors.neutralForeground2BrandHover,
                    t.colors.neutralForeground2BrandPressed,
                  );
            // Fluent's divider is the dismiss part's start border; a rounded
            // box takes one stroke colour, so it is drawn as its own line.
            return Container(
              constraints: BoxConstraints.tightFor(height: faceHeight),
              decoration: BoxDecoration(
                color: f.fill,
                borderRadius: held != null
                    ? fluent2CornerRadii(
                        t,
                        held,
                        faceHeight,
                        topStart: false,
                        bottomStart: false,
                      ).resolve(Directionality.of(context))
                    : r == Radius.zero
                    ? null
                    : BorderRadiusDirectional.horizontal(end: r)
                          .resolve(Directionality.of(context)),
                border: BorderDirectional(
                  end: BorderSide(color: f.stroke, width: rimWidth),
                  top: BorderSide(color: f.stroke, width: rimWidth),
                  bottom: BorderSide(color: f.stroke, width: rimWidth),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 1, child: ColoredBox(color: f.divider)),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: size == Fluent2TagSize.small ? 3 : 5,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: Icon(_dismissGlyph(size), size: glyph, color: ink),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    // A target per part, one control each: each face against the other,
    // its target growing away from the join.
    return own(
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: RawTapTargetPadding(
              minSize: fluent2TapArea(
                Fluent2Layout.minTapTargetOf(context),
                base,
              ),
              alignment: AlignmentDirectional.centerEnd,
              child: primary,
            ),
          ),
          RawTapTargetPadding(
            minSize: fluent2TapArea(
              Fluent2Layout.minTapTargetOf(context),
              base,
            ),
            alignment: AlignmentDirectional.centerStart,
            // What the tag opens, this button doesn't.
            child: RawOpener(
              isOpen: null,
              child: ExcludeFocus(
                excluding: Fluent2OneStop.of(context),
                child: secondaryPart,
              ),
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
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onDeleted', onDeleted))
      ..add(fluent2WidgetProperty('secondary', secondary, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(StringProperty('avatar', avatar, defaultValue: null))
      ..add(
        EnumProperty<Fluent2TagAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2TagAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagSize>(
          'size',
          size,
          defaultValue: Fluent2TagSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagShape>(
          'shape',
          shape,
          defaultValue: Fluent2TagShape.rounded,
        ),
      )
      ..add(StringProperty('deleteLabel', deleteLabel, defaultValue: null))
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

/// A tag in a [Fluent2TagGroup].
///
/// ```dart
/// Fluent2TagItem('docs', 'Documents', icon: Fluent2Icon(Fluent2Icons.document))
/// ```
@immutable
class Fluent2TagItem<T> {
  /// A tag for [value] with [label].
  const Fluent2TagItem(
    this.value,
    this.label, {
    this.labelWidget,
    this.secondary,
    this.icon,
    this.avatar,
    this.dismissible = true,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// The label.
  final String label;

  /// Shown instead of [label], which still names it for a screen reader.
  final Widget? labelWidget;

  /// A second line under the label, only at [Fluent2TagSize.medium].
  final String? secondary;

  /// An icon before [label].
  final Widget? icon;

  /// A person's name, to show their avatar before the label.
  final String? avatar;

  /// Whether it can be removed from its group.
  final bool dismissible;

  /// Whether it can be used.
  final bool enabled;
}

/// Several tags in a row that wraps.
///
/// With [selected] they can be selected: one at a time, or several with
/// [multiple]. With [onDeleted] they can be removed. Without either they are
/// plain labels.
///
/// ```dart
/// Fluent2TagGroup<String>(items: const [Fluent2TagItem('all', 'All'), Fluent2TagItem('docs', 'Documents')], selected: {'all'}, onSelectionChanged: (v) => setState(() => picked = v))
/// ```
class Fluent2TagGroup<T> extends StatelessWidget {
  /// A group of [items].
  const Fluent2TagGroup({
    required this.items,
    this.selected,
    this.onSelectionChanged,
    this.multiple = false,
    this.onDeleted,
    this.appearance = Fluent2TagAppearance.filled,
    this.size = Fluent2TagSize.medium,
    this.shape = Fluent2TagShape.rounded,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The tags, in order.
  final List<Fluent2TagItem<T>> items;

  /// The selected values; null when the tags can't be selected.
  final Set<T>? selected;

  /// Called with the new selection. Pressing the selected tag clears it. Null
  /// disables the tags.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Whether several can be selected at once.
  final bool multiple;

  /// Called with the value of the tag to remove; null shows no remove marks.
  final ValueChanged<T>? onDeleted;

  /// {@macro fluent2.appearance}
  final Fluent2TagAppearance appearance;

  /// The size.
  final Fluent2TagSize size;

  /// The corners.
  final Fluent2TagShape shape;

  /// The name for a screen reader.
  final String? semanticLabel;

  // A one-choice group's tags are one choice of a set, as a segmented
  // button's segments are: radios, checked or not.
  Widget _oneChoice(Widget group) =>
      selected != null && !multiple ? Fluent2OneChoice(child: group) : group;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.tag].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final picked = selected;
    final change = onSelectionChanged;
    final dismiss = onDeleted;
    final tags = <Widget>[
      for (final item in items)
        if (picked != null)
          Fluent2InteractionTag(
            item.labelWidget ?? Text(item.label),
            key: ValueKey<T>(item.value),
            secondary: item.secondary == null ? null : Text(item.secondary!),
            icon: item.icon,
            avatar: item.avatar,
            appearance: appearance,
            size: size,
            shape: shape,
            selected: picked.contains(item.value),
            onPressed: change == null || !item.enabled
                ? null
                : () {
                    final on = picked.contains(item.value);
                    final next = multiple ? {...picked} : <T>{};
                    if (on) {
                      next.remove(item.value);
                    } else {
                      next.add(item.value);
                    }
                    change(next);
                  },
            onDeleted: dismiss == null || !item.dismissible || !item.enabled
                ? null
                : () => dismiss(item.value),
          )
        else
          Fluent2Tag(
            item.labelWidget ?? Text(item.label),
            key: ValueKey<T>(item.value),
            secondary: item.secondary == null ? null : Text(item.secondary!),
            icon: item.icon,
            avatar: item.avatar,
            appearance: appearance,
            size: size,
            shape: shape,
            enabled: item.enabled,
            onDeleted: dismiss == null || !item.dismissible
                ? null
                : () => dismiss(item.value),
          ),
    ];
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      // Faces stand the group's gap apart, along a run and run under run,
      // their targets reaching into the room between (ui_core's
      // RawChipGroup): in a Wrap each target's slack stood between too.
      child: _oneChoice(
        RawChipGroup(
          spacing: size.groupGap,
          runSpacing: size.groupGap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: tags,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2TagItem<T>>('items', items))
      ..add(IterableProperty<T>('selected', selected, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onSelectionChanged',
          onSelectionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifTrue: 'multiple'))
      ..add(ObjectFlagProperty<ValueChanged<T>?>.has('onDeleted', onDeleted))
      ..add(
        EnumProperty<Fluent2TagAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2TagAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagSize>(
          'size',
          size,
          defaultValue: Fluent2TagSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2TagShape>(
          'shape',
          shape,
          defaultValue: Fluent2TagShape.rounded,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
