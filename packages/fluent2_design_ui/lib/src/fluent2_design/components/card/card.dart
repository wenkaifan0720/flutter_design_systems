import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawBoxDecoration, RawCorner, RawShapeDecoration;

import '../../parts/sizes.dart';
import '../../parts/mobile.dart';
import '../../parts/relief.dart';
import '../../parts/corners.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../list/check_indicator.dart';
import '../pressable/pressable.dart';
import '../../parts/words.dart';
import '../../parts/subtle.dart';

/// How a [Fluent2Card] stands out from the page.
enum Fluent2CardAppearance {
  /// A surface with a shadow, the default.
  filled,

  /// The same on a slightly darker surface.
  filledAlternative,

  /// A border without a background or a shadow.
  outline,

  /// Nothing until it is hovered.
  subtle,
}

/// The space inside a card and its corners.
enum Fluent2CardSize {
  /// A space of 8.
  small,

  /// A space of 12.
  medium,

  /// A space of 16.
  large,
}

/// Whether a [Fluent2Card] lays out its children in a column or a row.
enum Fluent2CardOrientation {
  /// One below the other.
  vertical,

  /// Side by side.
  horizontal,
}

/// A card for one item, such as a file, a meeting or a person.
///
/// With [onPressed] the whole card can be pressed. With [selected] it can be
/// selected and shows a check box; then [onSelected] is called instead of
/// [onPressed].
///
/// ```dart
/// Fluent2Card(onPressed: open, children: [Fluent2CardHeader(header: Text('Q3 plan.docx'), description: Text('Kai Tanaka edited 2h ago'))])
/// ```
class Fluent2Card extends StatelessWidget {
  /// A card with [children].
  const Fluent2Card({
    required this.children,
    this.appearance = Fluent2CardAppearance.filled,
    this.size = Fluent2CardSize.medium,
    this.orientation = Fluent2CardOrientation.vertical,
    this.onPressed,
    this.selected,
    this.onSelected,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Its style, over [Fluent2ThemeData.cardTheme].
  ///
  /// Doesn't use `foreground`, `textStyle`, `iconSize` and `tapTargetSize`.
  /// Also uses `depth` and `shadows`.
  final Fluent2Style? style;

  /// The content, such as [Fluent2CardPreview], [Fluent2CardHeader], text and
  /// [Fluent2CardFooter].
  final List<Widget> children;

  /// How it stands out from the page.
  final Fluent2CardAppearance appearance;

  /// The space around and between the children.
  final Fluent2CardSize size;

  /// Whether the children are in a column or a row.
  final Fluent2CardOrientation orientation;

  /// Called when the card is pressed; null makes it a plain surface. Not used
  /// when [selected] is set.
  final VoidCallback? onPressed;

  /// Whether it is selected; null when it can't be selected.
  final bool? selected;

  /// Called with the new value of [selected]; null disables a card that has
  /// one.
  final ValueChanged<bool>? onSelected;

  /// The name for a screen reader; when null, the text inside.
  final String? semanticLabel;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// The space around and between the children at [size].
  static double paddingOf(Fluent2CardSize size) => switch (size) {
    Fluent2CardSize.small => Fluent2Spacing.s,
    Fluent2CardSize.medium => Fluent2Spacing.m,
    Fluent2CardSize.large => Fluent2Spacing.l,
  };

  /// The corner radius at [size] in [theme]; Fluent's own when that is null.
  static double radiusOf(Fluent2CardSize size, [Fluent2ThemeData? theme]) {
    final c =
        (theme?.shapeScheme ?? Fluent2ThemeData.defaultShapeScheme).corners;
    return c.radius(_stepOf(size, theme));
  }

  // On a phone 12, and 8 for the smallest (BasicCardTokens.kt,
  // CardNudgeTokenSet.swift).
  static RawCorner _stepOf(Fluent2CardSize size, Fluent2ThemeData? theme) {
    final phone = theme != null && fluent2OnMobile(theme);
    return switch (size) {
      Fluent2CardSize.small => phone ? RawCorner.large : RawCorner.extraSmall,
      _ when phone => RawCorner.extraLarge,
      Fluent2CardSize.medium => RawCorner.small,
      Fluent2CardSize.large => RawCorner.medium,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final selectable = selected != null;
    final change = onSelected;
    final VoidCallback? press = selectable
        ? (change == null ? null : () => change(!selected!))
        : onPressed;
    final interactive = press != null;
    final disabled = selectable && press == null;
    final radius = radiusOf(size, t);
    final corner = BorderRadius.circular(radius);
    final on = selected ?? false;
    final layers = [style, t.cardTheme];
    // A style's padding stands for the card's own room round its parts; the
    // gap between them stays the size's.
    final content = _layout(
      paddingOf(size),
      Fluent2StyleOf(layers, const {}).padding(Directionality.of(context)),
      Directionality.of(context) == TextDirection.rtl,
    );
    final preview = children.any((c) => c is Fluent2CardPreview);
    // The style's outline, else its corners held over the card's own step.
    final step = _stepOf(size, t);
    OutlinedBorder? outline(Set<WidgetState> states) =>
        Fluent2StyleOf(layers, states).outline(t, step);

    Widget face(Set<WidgetState> states) {
      final s = {
        ...states,
        if (disabled) WidgetState.disabled,
        if (on) WidgetState.selected,
      };
      return Fluent2Eased<_CardFace>(
        value: _face(t, s.press, on),
        lerp: _CardFace.lerp,
        same: _CardFace.same,
        duration: t.motion.fast,
        builder: (context, f) {
          final look = Fluent2StyleOf(layers, s);
          final wash = Fluent2Style.first(layers, (x) => x.overlayColor, s);
          final fill = look.backgroundColor ?? f.fill;
          final rim = fluent2Border(t, look, f.stroke);
          final shape = outline(s);
          final Widget clipped = !preview
              ? content
              : shape == null
              ? ClipRRect(borderRadius: corner, child: content)
              : ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.of(context),
                  ),
                  child: content,
                );
          Widget box = Container(
            decoration: shape == null
                ? RawBoxDecoration(
                    color: wash == null ? fill : Color.alphaBlend(wash, fill),
                    borderRadius: corner,
                    boxShadow: fluent2Shadows(look, f.shadow),
                  )
                : RawShapeDecoration(
                    color: wash == null ? fill : Color.alphaBlend(wash, fill),
                    shape: shape,
                    shadows: fluent2Shadows(look, f.shadow),
                  ),
            foregroundDecoration: shape == null
                ? BoxDecoration(
                    borderRadius: corner,
                    border: Border.all(color: rim.color, width: rim.width),
                  )
                : ShapeDecoration(shape: shape.copyWith(side: rim)),
            // Its parts share the card's keylines (the keyline check).
            child: clipped,
          );
          if (selectable) {
            box = Stack(
              children: [
                box,
                PositionedDirectional(
                  top: t.spacing.m,
                  end: t.spacing.m,
                  child: Fluent2CheckIndicator(
                    checked: selected,
                    press: s.press,
                  ),
                ),
              ],
            );
          }
          return fluent2Sized(look, box);
        },
      );
    }

    if (!interactive && !disabled) {
      // A card that is no press keeps its parts' own nodes (a heading, a
      // card's buttons), unless a label speaks for the whole.
      return Semantics(
        container: true,
        explicitChildNodes: semanticLabel == null,
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: face(const {}),
      );
    }
    // The chosen state goes on the node that speaks: on a container round
    // it, a reader heard an empty "checked" and then the card.
    return Semantics(
      container: true,
      child: Fluent2Pressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: press,
        semanticLabel: semanticLabel,
        checked: selectable ? selected : null,
        // A control on the card (a footer's button) keeps its own node, a
        // screen reader reaching it apart from the card. The card stands
        // far past the tap floor, so it takes no tap target, which would
        // merge the control into the card's node.
        mergeSemantics: false,
        padded: false,
        radius: radius,
        shape: WidgetStateProperty.resolveWith(outline),
        builder: (context, states) => face(states),
      ),
    );
  }

  Widget _layout(double p, EdgeInsets? room, bool rtl) {
    final parts = <Widget>[];
    final vertical = orientation == Fluent2CardOrientation.vertical;
    final start = room == null ? p : (rtl ? room.right : room.left);
    final end = room == null ? p : (rtl ? room.left : room.right);
    final top = room?.top ?? p;
    final bottom = room?.bottom ?? p;
    for (final (i, child) in children.indexed) {
      if (i > 0) {
        parts.add(SizedBox(width: vertical ? 0 : p, height: vertical ? p : 0));
      }
      final preview = child is Fluent2CardPreview;
      if (vertical) {
        parts.add(
          preview
              ? child
              : Padding(
                  padding: EdgeInsetsDirectional.only(start: start, end: end),
                  child: child,
                ),
        );
      } else {
        final grows = child is Fluent2CardHeader || child is Fluent2CardFooter;
        final padded = preview
            ? child
            : Padding(
                padding: EdgeInsets.only(top: top, bottom: bottom),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: grows ? null : 1,
                  child: child,
                ),
              );
        parts.add(grows ? Expanded(child: padded) : padded);
      }
    }
    final first = children.isNotEmpty && children.first is Fluent2CardPreview;
    final last = children.isNotEmpty && children.last is Fluent2CardPreview;
    if (vertical) {
      return Padding(
        padding: EdgeInsets.only(
          top: first ? 0 : top,
          bottom: last ? 0 : bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: parts,
        ),
      );
    }
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: first ? 0 : start,
        end: last ? 0 : end,
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: parts,
        ),
      ),
    );
  }

  _CardFace _face(Fluent2ThemeData t, Fluent2Press press, bool on) {
    final c = t.colors;
    final lifted = press == Fluent2Press.hover || press == Fluent2Press.pressed;
    if (press == Fluent2Press.disabled) {
      final outline = appearance == Fluent2CardAppearance.outline;
      return _CardFace(
        outline ? c.transparentBackground : fluent2WellDisabled(t),
        fluent2Step(t, c.neutralStrokeDisabled),
        outline ? const [] : t.shadows.shadow2,
      );
    }
    // On Windows a filled card is WinUI's card (an Expander's header and
    // content: `CardBackgroundFillColorDefault`, `Secondary` for the
    // alternative, in `CardStrokeColorDefault`, no shadow), the pointer's
    // wash a list item's (`SubtleFillColorSecondary`, `Tertiary` pressed)
    // over it. A chosen card keeps Fluent's chosen face: WinUI has none.
    // The fill is laid over the card's own theme's ground, so a card themed
    // apart from its page (a dark card on a light page) keeps its words'
    // contrast instead of showing the page through.
    if (fluent2OnWindows(t) &&
        !on &&
        (appearance == Fluent2CardAppearance.filled ||
            appearance == Fluent2CardAppearance.filledAlternative)) {
      return _CardFace(
        Color.alphaBlend(
          fluent2WinCardFill(
            t,
            press,
            alternative: appearance == Fluent2CardAppearance.filledAlternative,
          ),
          fluent2SolidBackground(t),
        ),
        Fluent2WinColors.of(t).cardStrokeColorDefault,
        const [],
      );
    }
    // Selected: Fluent's selected fill inside its selected stroke.
    final edge = on ? c.neutralStroke1Selected : null;
    return switch (appearance) {
      Fluent2CardAppearance.filled => _CardFace(
        on
            ? c.neutralBackground1Selected
            : press.pick(
                c.neutralBackground1,
                c.neutralBackground1Hover,
                c.neutralBackground1Pressed,
              ),
        edge ?? c.transparentStroke,
        lifted && !on ? t.shadows.shadow8 : t.shadows.shadow4,
      ),
      Fluent2CardAppearance.filledAlternative => _CardFace(
        on
            ? c.neutralBackground2Selected
            : press.pick(
                c.neutralBackground2,
                c.neutralBackground2Hover,
                c.neutralBackground2Pressed,
              ),
        edge ?? c.transparentStroke,
        lifted && !on ? t.shadows.shadow8 : t.shadows.shadow4,
      ),
      Fluent2CardAppearance.outline => _CardFace(
        on
            ? c.transparentBackgroundSelected
            : press.pick(
                c.transparentBackground,
                c.transparentBackgroundHover,
                c.transparentBackgroundPressed,
              ),
        edge ??
            press.pick(
              c.neutralStroke1,
              c.neutralStroke1Hover,
              c.neutralStroke1Pressed,
            ),
        const [],
      ),
      Fluent2CardAppearance.subtle => _CardFace(
        on
            ? fluent2SubtleStep(t, c.subtleBackgroundSelected)
            : press.pick(
                c.subtleBackground,
                fluent2SubtleStep(t, c.subtleBackgroundHover),
                fluent2SubtleStep(t, c.subtleBackgroundPressed),
              ),
        edge ?? c.transparentStroke,
        const [],
      ),
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(
        EnumProperty<Fluent2CardAppearance>(
          'appearance',
          appearance,
          defaultValue: Fluent2CardAppearance.filled,
        ),
      )
      ..add(
        EnumProperty<Fluent2CardSize>(
          'size',
          size,
          defaultValue: Fluent2CardSize.medium,
        ),
      )
      ..add(
        EnumProperty<Fluent2CardOrientation>(
          'orientation',
          orientation,
          defaultValue: Fluent2CardOrientation.vertical,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has('onSelected', onSelected),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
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

@immutable
final class _CardFace {
  const _CardFace(this.fill, this.stroke, this.shadow);

  final Color fill;
  final Color stroke;
  final List<BoxShadow> shadow;

  static _CardFace lerp(_CardFace a, _CardFace b, double t) => _CardFace(
    Color.lerp(a.fill, b.fill, t)!,
    Color.lerp(a.stroke, b.stroke, t)!,
    BoxShadow.lerpList(a.shadow, b.shadow, t) ?? b.shadow,
  );

  static bool same(_CardFace a, _CardFace b) {
    if (a.fill != b.fill ||
        a.stroke != b.stroke ||
        a.shadow.length != b.shadow.length) {
      return false;
    }
    for (var i = 0; i < a.shadow.length; i++) {
      if (a.shadow[i] != b.shadow[i]) return false;
    }
    return true;
  }
}

/// The header of a [Fluent2Card]: a title with an optional second line, image
/// and action.
///
/// ```dart
/// Fluent2CardHeader(image: const Fluent2Avatar(name: 'Mara Okafor', color: Fluent2AvatarColor.colorful), header: Text('Mara Okafor mentioned you'), description: Text('Brand guidelines.pdf · 5m ago'))
/// ```
class Fluent2CardHeader extends StatelessWidget {
  /// A header with [header] as its title.
  const Fluent2CardHeader({
    required this.header,
    this.description,
    this.image,
    this.action,
    this.style,
    super.key,
  });

  /// The title.
  final Widget header;

  /// The second line.
  final Widget? description;

  /// Shown before the title, such as an avatar or a file icon.
  final Widget? image;

  /// Shown at the end, such as a button for more options.
  final Widget? action;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.card].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final description = this.description;
    final image = this.image;
    final action = this.action;
    return Row(
      spacing: t.spacing.m,
      children: [
        ?image,
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              fluent2Text(
                header,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.body1Strong,
              ),
              if (description != null)
                fluent2Text(
                  description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: t.caption1.c(t.textTertiary),
                ),
            ],
          ),
        ),
        ?action,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('header', header))
      ..add(
        fluent2WidgetProperty('description', description, defaultValue: null),
      );
  }
}

/// A picture that reaches the edges of a [Fluent2Card]. In a vertical card give
/// it an [aspectRatio] or a [height], in a horizontal one a [width].
///
/// ```dart
/// Fluent2CardPreview(aspectRatio: 16 / 9, child: Fluent2Image(image: cover, fit: Fluent2ImageFit.cover))
/// ```
class Fluent2CardPreview extends StatelessWidget {
  /// A preview with [child].
  const Fluent2CardPreview({
    required this.child,
    this.aspectRatio,
    this.height,
    this.width,
    this.logo,
    this.style,
    super.key,
  });

  /// The picture.
  final Widget child;

  /// The width divided by the height.
  final double? aspectRatio;

  /// The height; not used with an [aspectRatio].
  final double? height;

  /// The width, for a horizontal card.
  final double? width;

  /// A small mark on the picture, such as an app's logo.
  final Widget? logo;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.card].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final ratio = aspectRatio;
    final logo = this.logo;
    Widget picture = SizedBox(
      width: width,
      height: ratio == null ? height : null,
      child: child,
    );
    if (ratio != null) {
      picture = AspectRatio(aspectRatio: ratio, child: picture);
    }
    if (logo == null) return picture;
    return Stack(
      children: [
        picture,
        PositionedDirectional(
          start: Fluent2Spacing.m,
          bottom: Fluent2Spacing.m,
          child: SizedBox.square(dimension: 32, child: logo),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('width', width, defaultValue: null));
  }
}

/// The buttons at the bottom of a [Fluent2Card].
///
/// ```dart
/// Fluent2CardFooter(children: [Fluent2Button(icon: Fluent2Icon(Fluent2Icons.open), onPressed: open, child: Text('Open')), Fluent2Button(icon: Fluent2Icon(Fluent2Icons.share), onPressed: share, child: Text('Share'))])
/// ```
class Fluent2CardFooter extends StatelessWidget {
  /// A footer with [children].
  const Fluent2CardFooter({
    this.children = const <Widget>[],
    this.action,
    this.style,
    super.key,
  });

  /// The buttons at the start.
  final List<Widget> children;

  /// A button at the end.
  final Widget? action;

  /// Its style, around the whole component; see [Fluent2Styled]. The components
  /// inside use [Fluent2ComponentThemes.card].
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) =>
      Fluent2Styled(layers: [style], child: _buildPart(context));

  Widget _buildPart(BuildContext context) {
    final action = this.action;
    return Row(
      spacing: Fluent2Spacing.m,
      children: [
        Expanded(
          child: Wrap(
            spacing: Fluent2Spacing.m,
            runSpacing: Fluent2Spacing.s,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
        ),
        ?action,
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
  }
}
