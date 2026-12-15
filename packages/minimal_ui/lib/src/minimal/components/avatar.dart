import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/row_trailing.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'card.dart';
import 'img.dart';

/// A person's circle — 24 in a dense row or a stack, 28 by default, 32
/// beside a heading. With no imagery it draws deterministic initials in
/// colour on a quiet neutral fill whose shade steps by the name, so a person
/// is never a blank silhouette, the same person is always the same shade,
/// and an avatar never borrows the accent or a status colour: identity is not
/// meaning.
///
/// [photo] shows their photograph; the initials stand while it loads and
/// if it fails, so an avatar is never a wrong picture. Announced as an image
/// of [name].
///
/// A disc whatever `shapes` says: an avatar is round by meaning. [style]
/// dresses one, `components.avatar` every one: fill, foreground (the
/// initials), edge or side, shape (a shaped plate for the initials and the
/// picture alike) and textStyle.
///
/// ```dart
/// MinimalAvatar('Hanna Berg', size: 24)
/// ```
class MinimalAvatar extends StatelessWidget {
  /// [name]'s avatar, [size] across.
  const MinimalAvatar(
    this.name, {
    super.key,
    this.size = 28,
    this.image,
    this.photo,
    this.style,
  });

  /// Whose it is: its initials and its spoken label.
  final String name;

  /// Its diameter at the default text scale. Up to 40 (a row's register)
  /// it grows with the reader's text; a larger disc keeps it.
  final double size;

  /// A placeholder picture in place of the initials.
  final MinimalPlaceholderImage? image;

  /// Their photograph, over the initials once it loads.
  final ImageProvider? photo;

  /// This avatar's style, over `components.avatar`.
  /// It reads `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final MinimalStyle? style;

  /// The initials [name] prints: the first letter of its first two words,
  /// in [locale]'s capitals ([upperCaseFor]).
  static String initialsOf(String name, {Locale? locale}) => name
      .trim()
      .split(RegExp(r'\s+'))
      .take(2)
      .map((w) => w.isEmpty ? '' : upperCaseFor(w[0], locale))
      .join();

  /// The fill and the text colour [name]'s initials wear under [t]. A name picks
  /// one of [_steps] shades of the preset's own neutral (its muted fill's
  /// tint, at stepped lightness), so a stack shows distinct avatars without a
  /// colour that would read as meaning; the text colour is the foreground, which
  /// clears AA on every shade. String.hashCode is not stable across runs,
  /// so the hash is its own arithmetic.
  static ({Color fill, Color ink}) colorsOf(String name, MinimalThemeData t) {
    var hash = 0;
    for (final code in name.codeUnits) {
      hash = (hash * 31 + code) & 0x7fffffff;
    }
    // Stir the low bits, which a polynomial hash leaves alike for names of
    // one shape, so a few steps spread; every product stays under 2^53, so
    // the web computes the same face as the VM.
    hash ^= hash >> 13;
    hash = (hash * 0x5bd1) & 0x7fffffff;
    hash ^= hash >> 15;
    final step = hash % _steps;
    final dark = !t.isLightAppearance;
    final grey = dark ? 0.16 + step * 0.035 : 0.95 - step * 0.03;
    // The muted fill's tint (each channel's lean from its mean) carried to
    // the stepped grey: a warm preset's faces are warm greys.
    final base = t.muted;
    final mean = (base.r + base.g + base.b) / 3;
    double channel(double c) => (grey + c - mean).clamp(0.0, 1.0);
    return (
      fill: Color.from(
        alpha: 1,
        red: channel(base.r),
        green: channel(base.g),
        blue: channel(base.b),
      ),
      ink: t.foreground,
    );
  }

  /// How many shades an avatar can wear.
  static const int _steps = 6;

  /// The initials' size: a share of the disc, never under the smallest
  /// legible cap (a 24 px avatar in a dense row).
  static double initialsSizeOf(double size) =>
      math.max(size * 0.38, _initialsFloor);
  static const double _initialsFloor = 10;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.avatar], const {});
    final plate = _plate(t, so);
    final picture = image;
    // A disc in a row's register (up to 40) grows with the reader's text, as
    // the name beside it does; a larger one is a portrait and keeps its size.
    // A style's `minimumSize`, `fixedSize` and `maximumSize` hold it.
    final box = so.boxSize(
      Size.square(
        size > _rowMax ? size : MediaQuery.textScalerOf(context).scale(size),
      ),
    );
    Widget clip(Widget child) => plate == null
        ? ClipOval(child: child)
        : minimalClip(plate, child: child);
    final Widget face;
    if (photo case final shot?) {
      final initials = _initials(context, t, so, box);
      face = clip(
        Image(
          image: shot,
          width: box.width,
          height: box.height,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, sync) =>
              frame == null && !sync ? initials : child,
          errorBuilder: (context, error, stack) => initials,
        ),
      );
    } else if (picture != null) {
      face = clip(
        MinimalMedia(picture, width: box.width, height: box.height, radius: 0),
      );
    } else {
      face = _initials(context, t, so, box);
    }
    // In a row it only repeats (the title's own name), it says nothing: the
    // row's title already does.
    if (MinimalRowLeading.repeatsTitle(context, name)) {
      return ExcludeSemantics(child: face);
    }
    return Semantics(
      image: true,
      label: name,
      child: ExcludeSemantics(child: face),
    );
  }

  /// The largest disc that grows with the reader's text: a row's.
  static const double _rowMax = 40;

  /// The plate: a disc by role, but a layer's `shape` or `borderRadius` as
  /// given, and its `corners` held over the full step; null, the disc.
  static OutlinedBorder? _plate(MinimalThemeData t, RawStyleOf so) =>
      so.shape ??
      so.radiusOutline(t) ??
      (so.corners == null
          ? null
          : minimalCornersOutline(t, so.corners, RawCorner.full));

  Widget _initials(
    BuildContext context,
    MinimalThemeData t,
    RawStyleOf so,
    Size box,
  ) {
    final colors = colorsOf(name, t);
    final fill = so.backgroundColor ?? colors.fill;
    final ink = so.foregroundColor ?? colors.ink;
    // A faint ring in the face's own ink, so a quiet fill still reads as a
    // disc on the page ground.
    final ring = so.borderSide(colors.ink.withValues(alpha: 0.18), t.hairline);
    final plate = _plate(t, so);
    return Container(
      width: box.width,
      height: box.height,
      alignment: Alignment.center,
      decoration: plate == null
          ? BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: ring == BorderSide.none
                  ? null
                  : Border.fromBorderSide(ring),
            )
          : minimalFrame(plate, fill: fill, side: ring),
      child: Text(
        initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
        maxLines: 1,
        // The initials are sized to the disc, which has already grown with
        // the reader's text: scaling them again would overfill it.
        textScaler: TextScaler.noScaling,
        style: so.text(
          t.caption.semibold.copyWith(
            fontSize: initialsSizeOf(box.shortestSide),
            height: 1,
          ),
          ink,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size, defaultValue: 28))
      ..add(
        DiagnosticsProperty<MinimalPlaceholderImage>(
          'image',
          image,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ImageProvider>('photo', photo, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An overlapping row of avatars with a `+N` overflow disc — the members of
/// a project, the people on a thread. Each circle stands in a ring of the
/// background the stack stands on — the page, or the card around it — and that
/// ring alone cuts neighbours apart: in a stack an avatar's own faint border
/// takes the background's colour too, so no grey line runs between two avatars.
/// The first avatar stands at the start edge and each next one toward the
/// end, so right to left the stack reads from the right, as its names do.
/// Announced as one image listing the names.
///
/// ```dart
/// MinimalAvatarGroup(['Hanna Berg', 'Oskar Lind', 'Ines Duarte'], max: 3)
/// ```
class MinimalAvatarGroup extends StatelessWidget {
  /// The avatars of [names], overlapping.
  const MinimalAvatarGroup(
    this.names, {
    super.key,
    this.size,
    this.max = 4,
    this.style,
  });

  /// Whose they are, in order.
  final List<String> names;

  /// Each circle's outer size, its ring included; null takes the style's
  /// size, else 24.
  final double? size;

  /// The stack's style, over `components.avatarGroup`: `side` the ring round
  /// each avatar (its colour, the background's unless given, and its width), or
  /// `edge` its colour alone; `fill` the overflow disc, `foreground` and
  /// `textStyle` its figure; `shape`, `borderRadius` and `corners` the
  /// ring's and the disc's outline (each avatar's own is `components.avatar`'s);
  /// and `minimumSize`, `maximumSize` and `fixedSize` a circle's size. The
  /// ring is `side`, not space: `padding`, `iconColor`, `iconSize`,
  /// `shadows` and `depth` do not apply.
  final MinimalStyle? style;

  /// How many avatars show before the rest fold into `+N`.
  final int max;

  /// How much of each circle the next one covers at most: enough to read
  /// as a stack, and less where two initials would be bitten (build).
  static const double _overlapRatio = 0.2;

  /// The ring of background round each avatar; the avatar's own border, in the background
  /// too, widens the cut between neighbours by a hairline.
  static const double _ring = 1.5;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.avatarGroup], const {});
    final ground =
        so.side?.color ??
        so.sideColor ??
        MinimalCard.backgroundOf(context) ??
        t.background;
    final ring = so.side?.width ?? _ring;
    final size = this.size ?? so.boxSize(const Size.square(24)).shortestSide;
    final OutlinedBorder? disc = so.shaped
        ? so.outline(t, RawCorner.full)
        : null;
    final shown = names.take(max).toList();
    final overflow = names.length - shown.length;
    // A small stack's initials stop at their legible floor while the disc
    // shrinks, so the overlap also stops where the next face's ring would
    // reach the covered face's initials (two capitals, about 1.5 em wide,
    // centred on the disc).
    final initials = MinimalAvatar.initialsSizeOf(size - ring * 2);
    final step = math.max(
      size * (1 - _overlapRatio),
      size / 2 + initials * 0.75 + ring,
    );
    final count = shown.length + (overflow > 0 ? 1 : 0);
    final spoken = MinimalLocalizations.of(context)
        .namesAndMore(shown, overflow);
    // A face's rim in the ground: the ring round it is the only cut.
    final rim = minimalLineSide(ground, t.hairline);
    final face = MinimalStyle(side: WidgetStatePropertyAll(rim));
    return Semantics(
      image: true,
      label: spoken,
      child: ExcludeSemantics(
        child: SizedBox(
          height: size,
          width: count == 0 ? 0 : size + (count - 1) * step,
          child: Stack(
            // Overlapping chrome must never rect-clip: a tight parent would
            // slice the last circle at a hard edge.
            clipBehavior: Clip.none,
            children: [
              for (final (i, name) in shown.indexed)
                PositionedDirectional(
                  start: i * step,
                  child: _ringed(
                    ground,
                    ring,
                    disc,
                    MinimalAvatar(name, size: size - ring * 2, style: face),
                  ),
                ),
              if (overflow > 0)
                PositionedDirectional(
                  start: shown.length * step,
                  child: _ringed(
                    ground,
                    ring,
                    disc,
                    Container(
                      width: size - ring * 2,
                      height: size - ring * 2,
                      alignment: Alignment.center,
                      // The muted disc in the border's hairline, as a
                      // neutral count is: the bare muted fill all but
                      // vanished on the ground.
                      decoration: disc != null
                          ? minimalFrame(
                              disc,
                              fill: so.backgroundColor ?? t.muted,
                              side: minimalLineSide(t.border, t.hairline),
                            )
                          : BoxDecoration(
                              color: so.backgroundColor ?? t.muted,
                              shape: BoxShape.circle,
                              border: Border.fromBorderSide(
                                minimalLineSide(t.border, t.hairline),
                              ),
                            ),
                      // In the ink, as a face's initials are: the quiet
                      // ink on the pale disc only just clears AA and, this
                      // small, all but disappears.
                      child: Text(
                        '+$overflow',
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: so.text(
                          t.mono.medium.copyWith(
                            fontSize: size * 0.36,
                            height: 1,
                          ),
                          so.foregroundColor ?? t.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ringed(
    Color ground,
    double ring,
    OutlinedBorder? disc,
    Widget child,
  ) => Container(
    padding: EdgeInsets.all(ring),
    decoration: disc == null
        ? BoxDecoration(color: ground, shape: BoxShape.circle)
        : minimalFrame(disc, fill: ground),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('names', names))
      ..add(DoubleProperty('size', size, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
