import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/content.dart';
import '../../parts/corners.dart';
import '../../localizations.dart';
import '../../theme.dart';

/// A picture that tells the reader something (a permit zone's map, a
/// sign): [image] cropped to [aspectRatio] in a card's corners, its
/// [caption] under it. A screen reader hears [description], which says
/// what the picture shows; one that only decorates is
/// [CivicImage.decorative] and says nothing.
///
/// While it loads the page's pale background stands in its place; when there
/// is none or it fails, the background says so in words ("Picture not
/// available") under a glyph, so a reader knows something is missing.
///
/// Reads [CivicStyle]'s fill (the background) and foreground (the
/// caption and the missing words) and corners (or shape): its `style:`, then
/// [CivicThemeData.imageStyle].
///
/// ```dart
/// CivicImage(
///   image: AssetImage('assets/zone-b.png'),
///   description: 'Map of Zone B: from the river to Mill Lane',
///   caption: Text('Zone B runs from the river to Mill Lane.'),
/// )
/// ```
class CivicImage extends StatelessWidget {
  /// A picture described by [description].
  const CivicImage({
    super.key,
    required this.image,
    required String this.description,
    this.caption,
    this.aspectRatio = 3 / 2,
    this.alignment = Alignment.center,
    this.missingLabel,
    this.style,
  }) : assert(aspectRatio > 0);

  /// A picture that only decorates: a screen reader passes over it.
  const CivicImage.decorative({
    super.key,
    required this.image,
    this.caption,
    this.aspectRatio = 3 / 2,
    this.alignment = Alignment.center,
    this.missingLabel,
    this.style,
  }) : description = null,
       assert(aspectRatio > 0);

  /// The picture; null: the missing picture's background.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader; null for a decorative
  /// one.
  final String? description;

  /// The text under it.
  final Widget? caption;

  /// Its width over its height.
  final double aspectRatio;

  /// Which part of the picture stays in view when it is cropped.
  final Alignment alignment;

  /// The text on the background when there is no picture.
  ///
  /// Null says [CivicLocalizations.pictureMissingLabel] ("Picture not available").
  final String? missingLabel;

  /// Overrides for this picture's look.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `textStyle` and `iconSize`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final text = context.civicText;
    final so = RawStyleOf([style, t.imageStyle], const {});
    final ground = so.backgroundColor ?? t.surface;
    final quiet = so.foregroundColor ?? t.textSecondary;
    final missing = ColoredBox(
      color: ground,
      child: Center(
        child: Padding(
          padding:
              so.padding(Directionality.of(context)) ??
              const EdgeInsets.all(CivicSpacing.s16),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: CivicSpacing.s8,
              children: [
                Icon(
                  LucideIcons.imageOff,
                  size: so.iconSize ?? 32,
                  color: quiet,
                ),
                Text(
                  missingLabel ??
                      CivicLocalizations.of(context).pictureMissingLabel,
                  style: text.bodySmall
                      .merge(so.textStyle)
                      .copyWith(color: quiet),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final loading = ColoredBox(color: ground);
    final picture = image;
    final outline = civicShape(t, so, RawCorner.medium);
    final framed = AspectRatio(
      aspectRatio: aspectRatio,
      child: _stroked(
        so.side,
        outline,
        ClipPath.shape(
          shape: outline,
          child: picture == null
              ? missing
              : Image(
                  image: picture,
                  fit: BoxFit.cover,
                  alignment: alignment,
                  excludeFromSemantics: true,
                  frameBuilder: (context, child, frame, loaded) =>
                      loaded || frame != null ? child : loading,
                  errorBuilder: (context, error, stack) => missing,
                ),
        ),
      ),
    );
    final said = description;
    final body = Semantics(
      image: said != null,
      label: said,
      excludeSemantics: true,
      child: framed,
    );
    final words = caption;
    if (words == null) {
      return said == null ? ExcludeSemantics(child: body) : body;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: CivicSpacing.s8,
      children: [
        if (said == null) ExcludeSemantics(child: body) else body,
        civicText(
          words,
          text.bodySmall.merge(so.textStyle).copyWith(color: quiet),
        ),
      ],
    );
  }

  // [picture] with [side] stroked round its [outline]; as it is with none.
  static Widget _stroked(
    BorderSide? side,
    OutlinedBorder outline,
    Widget picture,
  ) => side == null
      ? picture
      : DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: outline.copyWith(side: side)),
          child: picture,
        );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('description', description, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('caption', caption, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio, defaultValue: 3 / 2))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
