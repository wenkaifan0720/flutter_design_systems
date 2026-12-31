/// Pictures and avatars.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawWidgetsLocalizations, upperCaseFor;

import '../color.dart';
import '../elevation.dart';
import '../component_themes.dart';
import '../icons.dart';
import '../internal/tokens/app_bar_tokens.g.dart';
import '../internal/tokens/chips_tokens.g.dart';
import '../internal/tokens/keys.g.dart';
import '../internal/tokens/large_icon_button_tokens.g.dart';
import '../internal/tokens/list_tokens.g.dart';
import '../internal/tokens/medium_icon_button_tokens.g.dart';
import '../internal/tokens/x_small_icon_button_tokens.g.dart';
import '../parts/style_side.dart';
import '../shape.dart';
import '../spacing.dart';
import '../theme.dart';
import '../parts/style_layers.dart';
import '../parts/child_widgets.dart';
import '../parts/corners.dart';
import '../parts/part_style.dart';

/// The largest number of the hash.
const int _mask31 = 2147483647;

/// The number by which the hash is multiplied.
const int _stir = 23505;

/// A number for [text] that is the same on every run and every platform.
int _stableHash(String text) {
  var hash = 0;
  for (final code in text.codeUnits) {
    hash = (hash * 31 + code) & _mask31;
  }
  hash ^= hash >> 13;
  hash = (hash * _stir) & _mask31;
  return hash ^ (hash >> 15);
}

/// The colour of an avatar, or of a placeholder for a picture.
enum ExpressiveMediaTone {
  /// The theme's main colour.
  primary,

  /// The theme's second colour.
  secondary,

  /// The theme's third colour.
  tertiary;

  /// The colour for [seed], always the same for the same name or id.
  static ExpressiveMediaTone of(String seed) =>
      values[_stableHash(seed) % values.length];

  /// The background in the theme's [colors].
  Color containerIn(ExpressiveColorScheme colors) => switch (this) {
    primary => colors.role(ExpressiveListTokens.itemLeadingAvatarColor),
    secondary => colors.secondaryContainer,
    tertiary => colors.tertiaryContainer,
  };

  /// The colour of the text and icons on it.
  Color contentIn(ExpressiveColorScheme colors) => switch (this) {
    primary => colors.role(ExpressiveListTokens.itemLeadingAvatarLabelColor),
    secondary => colors.onSecondaryContainer,
    tertiary => colors.onTertiaryContainer,
  };
}

/// A coloured drawing in place of a picture that is loading or missing.
class ExpressiveImagePlaceholder extends StatelessWidget {
  /// A drawing for [seed].
  const ExpressiveImagePlaceholder({
    this.seed = '',
    this.glyph = true,
    this.style,
    super.key,
  }) : _framed = true;

  const ExpressiveImagePlaceholder._plain({required this.seed, this.style})
    : glyph = true,
      _framed = false;

  final bool _framed;

  /// Its style, over [ExpressiveThemeData.imageTheme].
  ///
  /// With a `backgroundColor`, it is that colour with an icon and no drawing.
  final ExpressiveComponentThemeData? style;

  /// Any text, such as the id of the picture. It decides the colour and the
  /// shapes.
  final String seed;

  /// Whether a small one shows an icon.
  final bool glyph;

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final visual = theme.imageTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final fill = visual.backgroundColor?.resolve(states);
    final tone = ExpressiveMediaTone.of(seed);
    if (fill == null) {
      final art = CustomPaint(
        painter: _ShapeArtPainter(
          seed: seed,
          ground: tone.containerIn(colors),
          ink: tone.contentIn(colors),
          other: ExpressiveMediaTone
              .values[(tone.index + 1) % ExpressiveMediaTone.values.length]
              .containerIn(colors),
          glyph: glyph
              ? (
                  ExpressiveSymbols.image,
                  visual.iconSize?.resolve(states) ??
                      ExpressiveMediumIconButtonTokens.iconSize,
                  visual.foregroundColor?.resolve(states) ??
                      tone.contentIn(colors),
                )
              : null,
        ),
        child: const SizedBox.expand(),
      );
      return _framed
          ? ExpressiveSurface(
              componentStyle: visual,
              shape: theme.shapes.none,
              color: tone.containerIn(colors),
              child: art,
            )
          : art;
    }
    // A fill of the app's own: that colour, and the glyph on it.
    final wash = ColoredBox(
      color: fill,
      child: glyph
          ? Center(
              child: ExcludeSemantics(
                child: Icon(
                  ExpressiveSymbols.image,
                  size:
                      visual.iconSize?.resolve(states) ??
                      ExpressiveMediumIconButtonTokens.iconSize,
                  color:
                      visual.foregroundColor?.resolve(states) ??
                      tone.contentIn(colors),
                ),
              ),
            )
          : const SizedBox.expand(),
    );
    return _framed
        ? ExpressiveSurface(
            componentStyle: visual,
            shape: theme.shapes.none,
            color: colors.surfaceContainerHighest,
            child: wash,
          )
        : wash;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('seed', seed, defaultValue: ''))
      ..add(DiagnosticsProperty<bool>('glyph', glyph, defaultValue: true));
  }
}

/// Draws the shapes, or an icon when there is little room.
class _ShapeArtPainter extends CustomPainter {
  _ShapeArtPainter({
    required this.seed,
    required this.ground,
    required this.ink,
    required this.other,
    required this.glyph,
  });

  final String seed;
  final Color ground;
  final Color ink;
  final Color other;
  final (IconData, double, Color)? glyph;

  /// The least size for the shapes.
  static const double _artMinimum = 96;

  /// The large shapes.
  static const List<ExpressiveMaterialShape> _large = [
    ExpressiveMaterialShape.cookie9Sided,
    ExpressiveMaterialShape.sunny,
    ExpressiveMaterialShape.flower,
    ExpressiveMaterialShape.cookie12Sided,
    ExpressiveMaterialShape.softBurst,
    ExpressiveMaterialShape.clover8Leaf,
  ];

  /// The small shapes.
  static const List<ExpressiveMaterialShape> _small = [
    ExpressiveMaterialShape.pill,
    ExpressiveMaterialShape.gem,
    ExpressiveMaterialShape.arch,
    ExpressiveMaterialShape.clover4Leaf,
    ExpressiveMaterialShape.cookie4Sided,
    ExpressiveMaterialShape.slanted,
  ];

  void _shape(
    Canvas canvas,
    ExpressiveMaterialShape shape,
    Offset center,
    double side,
    double turn,
    Color color,
  ) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(turn);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side,
    );
    canvas
      ..drawPath(
        ExpressiveMaterialShapeBorder(shape).getOuterPath(rect),
        Paint()..color = color,
      )
      ..restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = ground);
    final short = size.shortestSide;
    if (!short.isFinite || short <= 0) return;
    if (short < _artMinimum) {
      final glyph = this.glyph;
      if (glyph == null) return;
      final (icon, iconSize, color) = glyph;
      final text = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: iconSize,
            height: 1,
            leadingDistribution: TextLeadingDistribution.even,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, bounds.center - text.size.center(Offset.zero));
      text.dispose();
      return;
    }
    final hash = _stableHash(seed);
    final large = short * 1.1;
    final small = short * .42;
    // The large shape off one of the four corners, the small one across
    // from it, inside.
    final corner = hash % 4;
    final right = corner.isOdd;
    final down = corner >= 2;
    canvas
      ..save()
      ..clipRect(bounds);
    _shape(
      canvas,
      _large[(hash >> 2) % _large.length],
      Offset(
        right ? size.width - large * .12 : large * .12,
        down ? size.height - large * .12 : large * .12,
      ),
      large,
      (hash >> 5) % 360 * math.pi / 180,
      Color.lerp(ground, ink, .12)!,
    );
    _shape(
      canvas,
      _small[(hash >> 9) % _small.length],
      Offset(
        right ? size.width * .18 + small / 2 : size.width * .82 - small / 2,
        down ? size.height * .16 + small / 2 : size.height * .84 - small / 2,
      ),
      small,
      ((hash >> 12) % 8 - 4) * math.pi / 16,
      other,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShapeArtPainter old) =>
      old.seed != seed ||
      old.ground != ground ||
      old.ink != ink ||
      old.other != other ||
      old.glyph != glyph;
}

/// A picture with an optional [aspectRatio] and round corners. A [placeholder]
/// shows while it loads and when it fails.
///
/// Give it a [semanticLabel], or a screen reader doesn't read it.
///
/// ```dart
/// ExpressiveMedia(image: const AssetImage('assets/harbour.jpg'), aspectRatio: 16 / 9, corner: ExpressiveCorner.extraLarge)
/// ```
class ExpressiveMedia extends StatelessWidget {
  /// The picture [image].
  const ExpressiveMedia({
    this.image,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.corner = ExpressiveCorner.none,
    this.placeholder,
    this.semanticLabel,
    this.style,
    super.key,
  }) : shape = null;

  /// A picture in one of Material's shapes, such as a flower.
  const ExpressiveMedia.shaped({
    this.image,
    required ExpressiveMaterialShape this.shape,
    this.aspectRatio = 1,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.placeholder,
    this.semanticLabel,
    this.style,
    super.key,
  }) : corner = ExpressiveCorner.none;

  /// Its style, over [ExpressiveThemeData.imageTheme].
  final ExpressiveComponentThemeData? style;

  /// The picture; null shows the [placeholder].
  final ImageProvider? image;

  /// The width divided by the height; when null, it fills the space.
  final double? aspectRatio;

  /// How the picture fills its frame.
  final BoxFit fit;

  /// What stays in view when the picture is cropped.
  final AlignmentGeometry alignment;

  /// The corners.
  final ExpressiveCorner corner;

  /// The shape; null for a rectangle.
  final ExpressiveMaterialShape? shape;

  /// What shows while the picture loads and when it fails; an
  /// [ExpressiveImagePlaceholder] when null.
  final Widget? placeholder;

  /// What the picture shows, for a screen reader. When null, it doesn't read
  /// the picture.
  final String? semanticLabel;

  /// The outline of the picture in the [theme].
  ShapeBorder maskIn(ExpressiveThemeData theme) {
    final library = shape;
    return theme.imageTheme
            .layeredUnder(style)
            .shape
            ?.resolve(const <WidgetState>{}) ??
        (library == null
            ? theme.shapes.corner(corner)
            : ExpressiveMaterialShapeBorder(library));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final ImageProvider? provider = image;
    final fallback =
        placeholder ??
        ExpressiveImagePlaceholder._plain(
          seed: '${provider ?? semanticLabel ?? ''}',
          style: style,
        );
    Widget picture = provider == null
        ? fallback
        : _picture(
            provider,
            fit: fit,
            alignment: alignment,
            fallback: fallback,
          );
    picture = SizedBox.expand(child: picture);
    picture = ExpressiveSurface(
      componentStyle: theme.imageTheme,
      style: style,
      clipBehavior:
          corner == ExpressiveCorner.none &&
              shape == null &&
              theme.imageTheme.layeredUnder(style).outlineIn(theme, {}) == null
          ? Clip.none
          : Clip.antiAlias,
      shape: maskIn(theme),
      color: expressiveTransparent,
      child: picture,
    );
    final ratio = aspectRatio;
    if (ratio != null) {
      picture = AspectRatio(aspectRatio: ratio, child: picture);
    } else {
      // No ratio: the picture fills its box. A box unbounded on an axis (a
      // scrolling column) has none to fill, so it falls back to square.
      final bounded = picture;
      picture = LayoutBuilder(
        builder: (context, constraints) =>
            constraints.hasBoundedWidth && constraints.hasBoundedHeight
            ? bounded
            : AspectRatio(aspectRatio: 1, child: bounded),
      );
    }
    final label = semanticLabel;
    return label == null
        ? ExcludeSemantics(child: picture)
        : Semantics(
            image: true,
            label: label,
            child: ExcludeSemantics(child: picture),
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 1))
      ..add(DiagnosticsProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      )
      ..add(
        EnumProperty<ExpressiveCorner>(
          'corner',
          corner,
          defaultValue: ExpressiveCorner.none,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMaterialShape>(
          'shape',
          shape,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// The size of an avatar.
enum ExpressiveAvatarSize {
  /// 24, for rows with little room.
  extraSmall(
    ExpressiveChipsTokens.avatarSize,
    ExpressiveChipsTokens.leadingIconSize,
    ExpressiveTypeKey.labelSmall,
  ),

  /// 32, for an app bar.
  small(
    ExpressiveAppBarTokens.avatarSize,
    ExpressiveXSmallIconButtonTokens.iconSize,
    ExpressiveTypeKey.labelLarge,
  ),

  /// 40, for a list.
  medium(
    ExpressiveListTokens.itemLeadingAvatarSize,
    ExpressiveListTokens.itemLeadingIconSize,
    ExpressiveListTokens.itemLeadingAvatarLabelFont,
  ),

  /// 56, for the top of a page.
  large(
    ExpressiveMediumIconButtonTokens.containerHeight,
    ExpressiveMediumIconButtonTokens.iconSize,
    ExpressiveTypeKey.titleLarge,
  ),

  /// 96, for a person's own page.
  extraLarge(
    ExpressiveLargeIconButtonTokens.containerHeight,
    ExpressiveLargeIconButtonTokens.iconSize,
    ExpressiveTypeKey.headlineLarge,
  );

  const ExpressiveAvatarSize(this.dimension, this.iconSize, this.label);

  /// The width and height.
  final double dimension;

  /// The size of an icon in it.
  final double iconSize;

  /// The text style of the initials.
  final ExpressiveTypeKey label;
}

/// A person's picture, or an icon or their initials when there is none.
///
/// ```dart
/// ExpressiveAvatar(name: 'Mara Quist', image: const AssetImage('assets/mara.jpg'), size: ExpressiveAvatarSize.large)
/// ```
class ExpressiveAvatar extends StatelessWidget {
  /// An avatar for [name].
  const ExpressiveAvatar({
    required this.name,
    this.image,
    this.icon,
    this.size = ExpressiveAvatarSize.medium,
    this.tone,
    this.shape,
    this.style,
    super.key,
  });

  /// Its style, over [ExpressiveThemeData.avatarTheme].
  ///
  /// Doesn't use `iconColor`, `alignment`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The person's name, for the initials, the colour and a screen reader.
  final String name;

  /// The picture. While it loads and when it fails, the initials show.
  final ImageProvider? image;

  /// An icon in place of the initials.
  final Widget? icon;

  /// The size.
  final ExpressiveAvatarSize size;

  /// The colour; when null, it comes from [name].
  final ExpressiveMediaTone? tone;

  /// One of Material's shapes; a circle when null.
  final ExpressiveMaterialShape? shape;

  /// The initials of [name]: the first letters of its first two words, in the
  /// capitals of [locale].
  static String initialsOf(String name, {Locale? locale}) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map(
        (word) => upperCaseFor(String.fromCharCode(word.runes.first), locale),
      )
      .join();

  @override
  Widget build(BuildContext context) {
    final library = shape;
    final theme = context.expressiveTheme;
    final colors = theme.colors;
    final resolved = tone ?? ExpressiveMediaTone.of(name);
    final visual = theme.avatarTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final ink =
        visual.foregroundColor?.resolve(states) ?? resolved.contentIn(colors);
    final customMask = visual.outlineIn(theme, states);
    final corners = visual.corners?.resolve(states);
    final OutlinedBorder mask =
        customMask ??
        expressiveCornersOver(
          theme,
          corners,
          library == null
              ? const CircleBorder()
              : ExpressiveMaterialShapeBorder(library),
        );
    final round = customMask == null && library == null && corners == null;
    final outline = expressiveStyleOutline(visual.outline, states);
    final side =
        expressiveStyleSide(visual.side, states) ??
        (outline == null
            ? BorderSide.none
            : BorderSide(color: outline, width: 1));
    final minimum = visual.minimumSize?.resolve(states) ?? Size.zero;
    final baseDimension = math.max(
      math.max(minimum.width, minimum.height),
      theme.density.width(size.dimension),
    );
    final inset = mask
        .copyWith(side: side)
        .dimensions
        .resolve(Directionality.of(context));
    final padding =
        (visual.padding?.resolve(states) ?? EdgeInsets.zero).resolve(
          Directionality.of(context),
        ) +
        inset;
    final dimension = math.max(
      math.max(minimum.width, minimum.height),
      math.max(
        baseDimension,
        math.max(padding.horizontal, padding.vertical) + 12,
      ),
    );
    final fill = Color.alphaBlend(
      visual.overlayColor?.resolve(states) ?? expressiveTransparent,
      visual.backgroundColor?.resolve(states) ?? resolved.containerIn(colors),
    );
    // A style's own or most size sets the avatar; it keeps the size's square
    // otherwise.
    final fixed = visual.fixedSize?.resolve(states);
    final most = visual.maximumSize?.resolve(states);
    final box = fixed == null && most == null
        ? Size.square(dimension)
        : expressiveStyleBounds(
            Size.square(dimension),
            minimum: visual.minimumSize?.resolve(states),
            maximum: most,
            fixed: fixed,
          ).constrain(Size.square(dimension));
    final glyph = icon;
    final initials = initialsOf(
      name,
      locale: Localizations.maybeLocaleOf(context),
    );
    final Widget face = ColoredBox(
      color: fill,
      child: Padding(
        padding: padding,
        child: Center(
          child: _fitAvatarContent(
            context,
            circle: round,
            diameter:
                math.min(box.width, box.height) -
                math.max(padding.horizontal, padding.vertical),
            child: glyph != null || initials.isEmpty
                ? expressivePlainIconChild(
                    glyph ?? const Icon(ExpressiveSymbols.person),
                    size: visual.iconSize?.resolve(states) ?? size.iconSize,
                    color: ink,
                  )
                : Text(
                    initials,
                    maxLines: 1,
                    style: theme.type
                        .of(size.label)
                        .merge(visual.textStyle?.resolve(states))
                        .copyWith(color: ink),
                  ),
          ),
        ),
      ),
    );
    final ImageProvider? photo = image;
    final Widget content = photo == null
        ? face
        : _picture(
            photo,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            fallback: face,
          );

    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(
        child: SizedBox(
          width: box.width,
          height: box.height,
          child: ExpressiveCastShadow(
            shape: mask,
            elevation: visual.elevation?.resolve(states),
            shadows: visual.shadows?.resolve(states),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: ShapeDecoration(shape: mask.copyWith(side: side)),
              child: ClipPath(
                clipper: ShapeBorderClipper(
                  shape: mask,
                  textDirection: Directionality.maybeOf(context),
                ),
                child: SizedBox.expand(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('name', name))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveAvatarSize>(
          'size',
          size,
          defaultValue: ExpressiveAvatarSize.medium,
        ),
      )
      ..add(EnumProperty<ExpressiveMediaTone>('tone', tone, defaultValue: null))
      ..add(
        EnumProperty<ExpressiveMaterialShape>(
          'shape',
          shape,
          defaultValue: null,
        ),
      );
  }
}

/// A person in an [ExpressiveAvatarGroup].
@immutable
class ExpressiveAvatarGroupMember {
  /// A person with [name].
  const ExpressiveAvatarGroupMember(this.name, {this.image});

  /// The person's name.
  final String name;

  /// Their picture.
  final ImageProvider? image;
}

/// The avatars of several people beside each other, with a number for those
/// that aren't shown.
///
/// ```dart
/// ExpressiveAvatarGroup(members: const [ExpressiveAvatarGroupMember('Noor Wahid'), ExpressiveAvatarGroupMember('Ada Kim'), ExpressiveAvatarGroupMember('Jon Ruiz')], total: 7)
/// ```
class ExpressiveAvatarGroup extends StatelessWidget {
  /// A row of [members].
  const ExpressiveAvatarGroup({
    required this.members,
    this.total,
    this.max = 4,
    this.size = ExpressiveAvatarSize.small,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(max > 0, 'a pile shows at least one face');

  /// The style of each avatar, over [ExpressiveThemeData.avatarTheme].
  ///
  /// Doesn't use `iconSize` and `iconColor`. Also uses `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The people, in order.
  final List<ExpressiveAvatarGroupMember> members;

  /// The number of all people; when null, the number of [members].
  final int? total;

  /// How many are shown before the others are counted.
  final int max;

  /// The size of an avatar.
  final ExpressiveAvatarSize size;

  /// The name for a screen reader; when null, it reads the names.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final visual = t.avatarTheme.layeredUnder(style);
    const states = <WidgetState>{};
    final customMask = visual.outlineIn(t, states);
    final corners = visual.corners?.resolve(states);
    final mask =
        customMask ?? expressiveCornersOver(t, corners, const CircleBorder());
    final round = customMask == null && corners == null;
    // No rim of its own: an avatar's edge is the style's side or outline.
    final outline = expressiveStyleOutline(visual.outline, states);
    final side =
        expressiveStyleSide(visual.side, states) ??
        (outline == null
            ? BorderSide.none
            : BorderSide(color: outline, width: ExpressiveSpacing.s2));
    final minimum = visual.minimumSize?.resolve(states) ?? Size.zero;
    final baseDimension = math.max(
      math.max(minimum.width, minimum.height),
      t.density.width(size.dimension),
    );
    final inset = mask
        .copyWith(side: side)
        .dimensions
        .resolve(Directionality.of(context));
    final padding =
        (visual.padding?.resolve(states) ?? EdgeInsets.zero).resolve(
          Directionality.of(context),
        ) +
        inset;
    final dimension = math.max(
      math.max(minimum.width, minimum.height),
      math.max(
        baseDimension,
        math.max(padding.horizontal, padding.vertical) + 12,
      ),
    );
    // A style's own or most size sets each avatar; the size's square otherwise.
    final fixed = visual.fixedSize?.resolve(states);
    final most = visual.maximumSize?.resolve(states);
    final box = fixed == null && most == null
        ? Size.square(dimension)
        : expressiveStyleBounds(
            Size.square(dimension),
            minimum: visual.minimumSize?.resolve(states),
            maximum: most,
            fixed: fixed,
          ).constrain(Size.square(dimension));
    // Each avatar stands the spacing scale's 4dp after the one before.
    final step = box.width + ExpressiveSpacing.s4;
    // A styled rim shares its safe area with the initials and paints only
    // once; the group casts each avatar's shadows, so the avatar casts none.
    final faceStyle = visual.isEmpty && customMask == null
        ? style
        : visual.copyWith(
            side: const WidgetStatePropertyAll(BorderSide.none),
            padding: WidgetStatePropertyAll(
              padding -
                  mask
                      .copyWith(side: BorderSide.none)
                      .dimensions
                      .resolve(Directionality.of(context)),
            ),
            elevation: const WidgetStatePropertyAll(0),
            shadows: const WidgetStatePropertyAll(<BoxShadow>[]),
          );
    final elevation = visual.elevation?.resolve(states);
    final shadows = visual.shadows?.resolve(states);
    return LayoutBuilder(
      builder: (context, constraints) {
        final all = math.max(total ?? members.length, members.length);
        final capacity = constraints.maxWidth.isFinite
            ? math.max(
                1,
                1 + ((constraints.maxWidth - box.width) / step).floor(),
              )
            : max + 1;
        final desired = math.min(max, members.length);
        final shown = math.min(
          desired,
          math.max(0, capacity - (all > desired || desired > capacity ? 1 : 0)),
        );
        final rest = all - shown;
        Widget face(ExpressiveAvatarGroupMember value) => value.image == null
            ? ExpressiveAvatar(name: value.name, size: size, style: faceStyle)
            : ClipPath(
                clipper: ShapeBorderClipper(shape: mask),
                child: Image(
                  image: value.image!,
                  width: box.width,
                  height: box.height,
                  fit: BoxFit.cover,
                ),
              );
        Widget ringed(Widget face) => ExpressiveCastShadow(
          shape: mask,
          elevation: elevation,
          shadows: shadows,
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: mask.copyWith(side: side)),
            position: DecorationPosition.foreground,
            child: face,
          ),
        );
        final discs = <Widget>[
          for (var i = 0; i < shown; i++) ringed(face(members[i])),
          if (rest > 0)
            ringed(
              SizedBox(
                width: box.width,
                height: box.height,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: Color.alphaBlend(
                      visual.overlayColor?.resolve(states) ??
                          expressiveTransparent,
                      visual.backgroundColor?.resolve(states) ??
                          t.colors.surfaceContainerHighest,
                    ),
                    shape: mask,
                  ),
                  child: Padding(
                    padding: padding,
                    child: Center(
                      child: _fitAvatarContent(
                        context,
                        circle: round,
                        diameter:
                            math.min(box.width, box.height) -
                            math.max(padding.horizontal, padding.vertical),
                        child: Text(
                          '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                          maxLines: 1,
                          style: t.type
                              .of(size.label)
                              .merge(visual.textStyle?.resolve(states))
                              .copyWith(
                                color:
                                    visual.foregroundColor?.resolve(states) ??
                                    t.colors.onSurfaceVariant,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ];
        final spoken =
            semanticLabel ??
            <String>[
              for (var i = 0; i < shown; i++) members[i].name,
              if (rest > 0)
                '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
            ].join(', ');
        return Semantics(
          container: true,
          label: spoken,
          child: ExcludeSemantics(
            child: SizedBox(
              width: discs.isEmpty ? 0 : box.width + step * (discs.length - 1),
              height: box.height,
              child: Stack(
                children: <Widget>[
                  for (var i = 0; i < discs.length; i++)
                    PositionedDirectional(
                      start: step * i,
                      top: 0,
                      width: box.width,
                      height: box.height,
                      child: discs[i],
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
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<ExpressiveAvatarGroupMember>('members', members))
      ..add(IntProperty('total', total, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(
        EnumProperty<ExpressiveAvatarSize>(
          'size',
          size,
          defaultValue: ExpressiveAvatarSize.small,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

// A circle fits any centered rectangle whose diagonal fits its diameter.
// Using an inscribed square needlessly shrinks short initials and counts.
//
// Words are measured by their glyph band (the line's ascent and descent, not
// the style's leading), and every avatar of one size and style prints its
// words at one scale: the one the widest pair of capitals ("MW") needs, so
// "MO" sits beside "SR" and "Y" at the same size. Words wider still (three
// letters, a long count) shrink further on their own.
Widget _fitAvatarContent(
  BuildContext context, {
  required Widget child,
  required bool circle,
  required double diameter,
}) {
  final fitted = FittedBox(fit: BoxFit.scaleDown, child: child);
  if (!circle) return fitted;
  final Size natural;
  final double scale;
  if (child is Text) {
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    (Size, double) measure(String text) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: child.style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final size = painter.size;
      final lines = painter.computeLineMetrics();
      final ink = lines.isEmpty
          ? size.height
          : lines.first.ascent + lines.first.descent;
      painter.dispose();
      final diagonal = math.sqrt(size.width * size.width + ink * ink);
      return (
        size,
        diagonal <= diameter ? 1.0 : math.max(0, diameter) / diagonal,
      );
    }

    final (size, own) = measure(child.data ?? '');
    natural = size;
    scale = math.min(own, measure('MW').$2);
  } else if (child is Icon) {
    natural = Size.square(
      child.size ??
          IconTheme.of(context).size ??
          ExpressiveListTokens.itemLeadingIconSize,
    );
    final diagonal = natural.width * math.sqrt2;
    scale = diagonal <= diameter ? 1.0 : math.max(0, diameter) / diagonal;
  } else {
    return fitted;
  }
  if (scale >= 1) return fitted;
  return SizedBox(
    width: natural.width * scale,
    height: natural.height * scale,
    child: fitted,
  );
}

/// The picture, with [fallback] while it loads and when it fails.
Widget _picture(
  ImageProvider image, {
  required BoxFit fit,
  required AlignmentGeometry alignment,
  required Widget fallback,
}) => Image(
  image: image,
  fit: fit,
  alignment: alignment,
  excludeFromSemantics: true,
  gaplessPlayback: true,
  frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
      wasSynchronouslyLoaded || frame != null ? child : fallback,
  errorBuilder: (context, error, stackTrace) => fallback,
);
