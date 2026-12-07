import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../helpers/styled.dart';
import '../component_themes.dart';
import '../theme.dart';

/// What a [MinimalPlaceholderImage] stands for: it picks the placeholder's glyph and
/// seeds its tint.
enum MinimalMediaKind {
  /// A dish, a drink, a table.
  food,

  /// A place, a stay, a trip.
  travel,

  /// A thing for sale.
  product,

  /// A space, a space.
  interior,

  /// A pattern, a texture: nothing in particular.
  abstract,

  /// An avatar.
  avatar,

  /// A sport, a workout.
  athletic,

  /// A gathering, a stage, a ticket.
  event,

  /// A landscape, a plant, an animal.
  nature,
}

/// Reference to a placeholder image — never a URL, because network images
/// are banned so every render is deterministic and offline-safe.
///
/// The kind and the index seed the painter, so the same reference always
/// draws the same placeholder.
///
/// ```dart
/// MinimalPlaceholderImage(MinimalMediaKind.product, 3)
/// ```
@immutable
class MinimalPlaceholderImage {
  /// The [index]th placeholder of [kind].
  const MinimalPlaceholderImage(this.kind, this.index);

  /// What it stands for.
  final MinimalMediaKind kind;

  /// Which one: the same index draws the same placeholder.
  final int index;
}

/// An image in the theme's `shapes.small` inside a hairline: a photograph
/// ([MinimalMedia.photo]) or Minimal's placeholder, a muted, deterministic
/// gradient under a faint diagonal hatch, the drafting-table sign for "an
/// image goes here". A photograph shows the placeholder while it loads and
/// if it fails.
///
/// Decorative unless given a [semanticLabel].
///
/// ```dart
/// MinimalMedia.photo(AssetImage('assets/bakery.jpg'), height: 180)
/// ```
class MinimalMedia extends StatelessWidget {
  /// The placeholder [src] in a frame.
  const MinimalMedia(
    MinimalPlaceholderImage this.src, {
    super.key,
    this.width,
    this.height,
    this.radius,
    this.shape,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.style,
  }) : photo = null;

  /// The photograph [photo] in a frame, [placeholder] standing while it
  /// loads and if it fails.
  const MinimalMedia.photo(
    ImageProvider this.photo, {
    super.key,
    MinimalPlaceholderImage? placeholder,
    this.width,
    this.height,
    this.radius,
    this.shape,
    this.fit = BoxFit.cover,
    this.semanticLabel,
    this.style,
  }) : src = placeholder;

  /// The placeholder it draws: for a photograph, the one that stands while
  /// it loads and if it fails (a quiet abstract one when null).
  final MinimalPlaceholderImage? src;

  /// The photograph, in the photo form.
  final ImageProvider? photo;

  /// The placeholder a photograph stands on when it names none.
  static const _quiet = MinimalPlaceholderImage(MinimalMediaKind.abstract, 0);

  /// Its width; null takes all the width the parent allows, in a [Stack] or
  /// a start-aligned [Column] too, where the width is loose.
  final double? width;

  /// Its height; null leaves it to the parent.
  final double? height;

  /// One corner radius for this image; null takes [shape].
  final double? radius;

  /// The frame's outline; null (with no [radius]) takes the theme's
  /// `shapes.small`, so the image follows the corner setting.
  final OutlinedBorder? shape;

  /// How a photograph sits in its frame. The placeholder always covers its
  /// box.
  final BoxFit fit;

  /// What the image shows, for a screen reader. Null leaves the image
  /// decorative (silent).
  final String? semanticLabel;

  /// The frame's style, over `components.media`: `shape`, `borderRadius`
  /// and `corners` its outline (under [shape] and [radius]), `side` (or
  /// `edge`) the hairline over the picture, `fill` the background under it (a
  /// photo with clear parts), `shadows` and `depth` a lift, and
  /// `minimumSize`, `maximumSize` and `fixedSize` its size (under [width]
  /// and [height]). A picture has no space, words or glyph of the look's:
  /// `padding`, `foreground`, `textStyle`, `iconColor` and `iconSize` do
  /// not apply.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final Widget content;
    if (photo case final picture?) {
      final standIn = _Placeholder(src: src ?? _quiet, tokens: t);
      content = Image(
        image: picture,
        fit: fit,
        frameBuilder: (context, child, frame, sync) =>
            frame == null && !sync ? standIn : child,
        errorBuilder: (context, error, stack) => standIn,
      );
    } else {
      content = _Placeholder(src: src!, tokens: t);
    }
    final so = RawStyleOf([style, t.components.media], const {});
    final r = radius;
    final frame =
        shape ??
        (r == null
            ? so.outlineOr(t, RawCorner.small, t.shapes.small)
            : RoundedRectangleBorder(borderRadius: BorderRadius.circular(r)));
    final box = so.boxConstraints();
    final image = Container(
      // Under LOOSE horizontal constraints — what a Stack hands its
      // non-positioned children, and what a CrossAxisAlignment.start column
      // hands its own — an unstated width means the width the caller has,
      // which is what every full-bleed register asks for.
      width: width ?? double.infinity,
      height: height,
      constraints: box == const BoxConstraints() ? null : box,
      clipBehavior: Clip.antiAlias,
      decoration: minimalFrame(
        frame.copyWith(side: BorderSide.none),
        fill: so.backgroundColor,
        shadows: so.lift(t, null),
      ),
      // The hairline sits over the picture, so a photograph and a
      // placeholder share one edge with the page's other objects.
      foregroundDecoration: minimalFrame(
        frame,
        side: so.side ?? minimalLineSide(so.sideColor ?? t.border, t.hairline),
      ),
      child: content,
    );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: image);
    return Semantics(
      image: true,
      label: label,
      child: ExcludeSemantics(child: image),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<MinimalPlaceholderImage>(
          'src',
          src,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('photo', photo, defaultValue: null),
      )
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(EnumProperty<BoxFit>('fit', fit, defaultValue: BoxFit.cover))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// The placeholder: a flat quiet fill (no light falls on Minimal, so no
/// gradient; nothing on the page is coloured, so no hue), a step lighter or
/// darker by index so a grid of them still reads as several pictures, a
/// faint 45° hatch, and on a small tile the kind's glyph.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.src, required this.tokens});

  final MinimalPlaceholderImage src;
  final MinimalThemeData tokens;

  @override
  Widget build(BuildContext context) {
    final t = tokens;
    final dark = !t.isLightAppearance;
    final seed = (src.kind.index * 53 + src.index * 29) % 3;
    // The quiet fill, or one or two steps on toward the well: close to the
    // ground in both appearances, so a placeholder never shouts over the
    // content beside it.
    final fill = Color.lerp(t.muted, t.sunken, seed / 2)!;
    return LayoutBuilder(
      builder: (context, constraints) {
        // The glyph helps a small tile read as imagery; on a hero-sized
        // fill it reads as a broken image, so large fills stay bare.
        final large =
            constraints.maxWidth >= 110 || constraints.maxHeight >= 110;
        return DecoratedBox(
          decoration: BoxDecoration(color: fill),
          child: CustomPaint(
            painter: _Hatch(t.foreground.withValues(alpha: dark ? 0.06 : 0.05)),
            // Bare, the hatch takes the box it is given (nothing along an
            // unbounded axis, as a childless Container would).
            size: Size(
              constraints.hasBoundedWidth ? constraints.maxWidth : 0,
              constraints.hasBoundedHeight ? constraints.maxHeight : 0,
            ),
            child: large
                ? null
                : Center(
                    child: MinimalIcon(
                      switch (src.kind) {
                        MinimalMediaKind.food => LucideIcons.utensils,
                        MinimalMediaKind.travel => LucideIcons.plane,
                        MinimalMediaKind.product => LucideIcons.package,
                        MinimalMediaKind.interior => LucideIcons.house,
                        MinimalMediaKind.abstract => LucideIcons.shapes,
                        MinimalMediaKind.avatar => LucideIcons.user,
                        MinimalMediaKind.athletic => LucideIcons.dumbbell,
                        MinimalMediaKind.event => LucideIcons.calendar,
                        MinimalMediaKind.nature => LucideIcons.leaf,
                      },
                      size: MinimalIconSize.i18,
                      color: t.textTertiary,
                    ),
                  ),
          ),
        );
      },
    );
  }
}

/// A faint 45° hatch, one hairline every [_pitch] px.
class _Hatch extends CustomPainter {
  const _Hatch(this.color);

  final Color color;

  static const double _pitch = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var x = -size.height; x < size.width; x += _pitch) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch oldDelegate) => color != oldDelegate.color;
}
