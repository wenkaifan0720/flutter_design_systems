import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../materials.dart';
import '../merge.dart';
import '../parts/face.dart';
import '../parts/light_frame.dart';
import '../theme.dart';
import '../parts/styled.dart';

/// A surface of glass, or of paint: [child] on [material], cut to [shape]
/// (or [borderRadius]). Over the page it blurs what is behind; on another
/// glass it is raised a step instead; without transparency it is opaque.
///
/// ```dart
/// FrostedSurface(material: FrostedMaterial.sheer, borderRadius: BorderRadius.circular(20), padding: const EdgeInsets.all(16), child: Text('Balance'))
/// ```
class FrostedSurface extends StatelessWidget {
  /// Creates a [FrostedSurface].
  const FrostedSurface({
    required this.material,
    this.borderRadius = BorderRadius.zero,
    this.shape,
    this.padding = EdgeInsets.zero,
    this.child,
    this.style,
    super.key,
  });

  /// What the surface is made of.
  final FrostedMaterial material;

  /// Its corners, unless [shape] cuts it.
  final BorderRadiusGeometry borderRadius;

  /// Its outline, in place of [borderRadius].
  final OutlinedBorder? shape;

  /// The space round [child].
  final EdgeInsetsGeometry padding;

  /// What stands on it.
  final Widget? child;

  /// This part's style, over the theme's `components.surface`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.surface],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => FrostedGlass(
    material: material,
    radius: borderRadius.resolve(Directionality.maybeOf(context)),
    shape: shape,
    padding: padding.resolve(Directionality.maybeOf(context)),
    clipChild: true,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<FrostedMaterial>('material', material))
      ..add(
        DiagnosticsProperty<BorderRadiusGeometry>(
          'borderRadius',
          borderRadius,
          defaultValue: BorderRadius.zero,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }
}

/// Paints [backdrop] (the theme's when null) over the box it is given. It is
/// decoration: it takes no taps and says nothing. Under a [FrostedHost] the
/// light is laid over the whole app and each backdrop paints its own part of
/// it, so pages side by side (a list beside its detail, a page beside the
/// sidebar) stand on one light, with no seam where they meet.
///
/// ```dart
/// Positioned.fill(child: FrostedBackdropView())
/// ```
class FrostedBackdropView extends StatelessWidget {
  /// Creates a [FrostedBackdropView].
  const FrostedBackdropView({this.backdrop, super.key});

  /// What to paint; null is the theme's.
  final FrostedBackdrop? backdrop;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final b = backdrop ?? t.backdrop;
    final Widget painted = switch (b.kind) {
      FrostedBackdropKind.dawn => FrostedAnchoredLight(
        painter: _LightBackdropPainter(
          ground: t.colorScheme.background,
          lights: t.lights,
          dark: t.isDark,
        ),
      ),
      FrostedBackdropKind.night => const FrostedAnchoredLight(
        painter: _NightBackdropPainter(),
      ),
      FrostedBackdropKind.image => FrostedAnchoredLight(
        decoration: BoxDecoration(
          color: t.colorScheme.background,
          image: DecorationImage(image: b.image!, fit: BoxFit.cover),
        ),
      ),
      FrostedBackdropKind.plain => ColoredBox(
        color: b.color ?? t.colorScheme.background,
      ),
      FrostedBackdropKind.decoration => FrostedAnchoredLight(
        decoration: b.decoration!,
      ),
    };
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(child: SizedBox.expand(child: painted)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedBackdrop>(
        'backdrop',
        backdrop,
        defaultValue: null,
      ),
    );
  }
}

/// Where words stand straight on [backdrop] (the theme's when null): a page's
/// own words, a heading, a field's label, a bare row, a tab bar's other tabs.
/// They take the text colour of the appearance that reads on it: over the night sky,
/// a dark picture or a dark decoration in light mode, the night's light text colour; over a
/// light one in dark mode, the day's dark text colour. Words on a surface with a fill (glass,
/// a chosen plate) keep the theme's own, and a backdrop of the theme's own
/// appearance keeps the theme's own throughout. [FrostedScaffold] puts it
/// round its page; an app that paints a [FrostedBackdropView] of its own puts
/// it round what stands on it.
///
/// A picture is measured once it is decoded, its colours over the theme's
/// background; until then, and for a picture neither clearly light nor clearly
/// dark (its text reads about as well in either text colour), the theme's text colour stands.
/// `FrostedBackdrop.image(picture, brightness: Brightness.dark)` says which
/// it is.
///
/// ```dart
/// Stack(children: [const Positioned.fill(child: FrostedBackdropView()), FrostedPageForeground(child: Center(child: Text('Recent')))])
/// ```
class FrostedPageForeground extends StatefulWidget {
  /// [child]'s words straight on [backdrop] in the text colour that reads on it.
  const FrostedPageForeground({this.backdrop, required this.child, super.key});

  /// What the text stands on; null is the theme's.
  final FrostedBackdrop? backdrop;

  /// What stands on it.
  final Widget child;

  /// How much better the other appearance's text colour must read on a measured
  /// backdrop before the text takes it: a picture of mixed light keeps the
  /// theme's.
  static const double clearly = 1.25;

  @override
  State<FrostedPageForeground> createState() => _FrostedPageForegroundState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedBackdrop>(
        'backdrop',
        backdrop,
        defaultValue: null,
      ),
    );
  }
}

class _FrostedPageForegroundState extends State<FrostedPageForeground> {
  // Each picture as measured: its colours at 16 by 16, straight RGBA. A few
  // at most; pages over one backdrop share its measure.
  static final Map<ImageProvider, Uint8List> _measured = {};
  static const int _side = 16;

  ImageProvider? _picture;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  static ImageProvider? _pictureOf(FrostedBackdrop b) => b.brightness != null
      ? null
      : switch (b.kind) {
          FrostedBackdropKind.image => b.image,
          FrostedBackdropKind.decoration => switch (b.decoration) {
            BoxDecoration(image: final DecorationImage picture) =>
              picture.image,
            _ => null,
          },
          _ => null,
        };

  void _watch(ImageProvider? picture) {
    if (picture == _picture) return;
    _stop();
    _picture = picture;
    if (picture == null || _measured.containsKey(picture)) return;
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, _) {
      if (!identical(_listener, listener)) {
        info.dispose();
        return;
      }
      _stop();
      _measure(picture, info);
    }, onError: (_, _) => _stop());
    _listener = listener;
    _stream = picture.resolve(createLocalImageConfiguration(context))
      ..addListener(listener);
  }

  void _stop() {
    final (stream, listener) = (_stream, _listener);
    _stream = null;
    _listener = null;
    if (stream != null && listener != null) stream.removeListener(listener);
  }

  Future<void> _measure(ImageProvider picture, ImageInfo info) async {
    try {
      final image = info.image;
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        Offset.zero & const Size.square(_side + .0),
        Paint()..filterQuality = FilterQuality.medium,
      );
      final drawn = recorder.endRecording();
      final small = drawn.toImageSync(_side, _side);
      drawn.dispose();
      final bytes = await small.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      small.dispose();
      if (bytes == null) return;
      if (_measured.length >= 8) _measured.remove(_measured.keys.first);
      _measured[picture] = bytes.buffer.asUint8List();
    } finally {
      info.dispose();
    }
    if (mounted && _picture == picture) setState(() {});
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  /// The backdrop's light, as relative luminance: its colours' geometric
  /// mean (so a dark half and a light half meet in the middle, as the text's
  /// contrast does), over the theme's [background]. Null where it is not known.
  static double? _toneOf(FrostedBackdrop b, Color background) {
    double over(Color c) => Color.alphaBlend(c, background).computeLuminance();
    double mean(Iterable<double> tones) {
      var (sum, n) = (0.0, 0);
      for (final l in tones) {
        sum += math.log(l + .05);
        n++;
      }
      return n == 0 ? double.nan : math.exp(sum / n) - .05;
    }

    final picture = _pictureOf(b);
    final pixels = picture == null ? null : _measured[picture];
    if (pixels != null) {
      final under = switch (b.decoration) {
        BoxDecoration(:final color?) => Color.alphaBlend(color, background),
        _ => background,
      };
      return mean([
        for (var i = 0; i + 3 < pixels.length; i += 4)
          Color.alphaBlend(
            Color.fromARGB(
              pixels[i + 3],
              pixels[i],
              pixels[i + 1],
              pixels[i + 2],
            ),
            under,
          ).computeLuminance(),
      ]);
    }
    if (picture != null) return null;
    final colours = switch (b.decoration) {
      BoxDecoration(:final color, :final gradient) => [
        ?color,
        ...?gradient?.colors,
      ],
      ShapeDecoration(:final color, :final gradient) => [
        ?color,
        ...?gradient?.colors,
      ],
      _ => const <Color>[],
    };
    final tone = mean(colours.map(over));
    return tone.isNaN ? null : tone;
  }

  /// The night sky's middle: its deep blue lit by its glows.
  static const Color _night = Color(0xFF26407E);

  /// [b]'s colour as the text see it: a plain one's own, the night sky's
  /// middle, else a grey as light as its measure (as given: the far end).
  static Color _groundOf(FrostedBackdrop b, Color ground) {
    if (b.kind == FrostedBackdropKind.night) return _night;
    if (b.kind == FrostedBackdropKind.plain) {
      return Color.alphaBlend(b.color ?? ground, ground);
    }
    final tone =
        _toneOf(b, ground) ??
        switch (b.brightness) {
          Brightness.dark => _night.computeLuminance(),
          _ => ground.computeLuminance(),
        };
    final v = tone <= .0031308
        ? 12.92 * tone
        : 1.055 * math.pow(tone, 1 / 2.4) - .055;
    return Color.from(alpha: 1, red: v, green: v, blue: v);
  }

  /// Whether the text straight on [b] take [other]'s text colour over [base]'s.
  static bool _takesOther(
    FrostedThemeData base,
    FrostedThemeData other,
    FrostedBackdrop b,
  ) {
    if (other.isDark == base.isDark) return false;
    final given =
        b.brightness ??
        (b.kind == FrostedBackdropKind.night ? Brightness.dark : null);
    if (given != null) return given != base.brightness;
    final ground = base.colorScheme.background;
    final tone = switch (b.kind) {
      FrostedBackdropKind.dawn || FrostedBackdropKind.night => null,
      FrostedBackdropKind.plain => Color.alphaBlend(
        b.color ?? ground,
        ground,
      ).computeLuminance(),
      FrostedBackdropKind.image ||
      FrostedBackdropKind.decoration => _toneOf(b, ground),
    };
    if (tone == null) return false;
    double reads(Color ink) {
      final l = ink.computeLuminance();
      return (math.max(l, tone) + .05) / (math.min(l, tone) + .05);
    }

    return reads(other.colorScheme.textPrimary) >=
        FrostedPageForeground.clearly * reads(base.colorScheme.textPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final base = FrostedTheme.of(context);
    final backdrop = widget.backdrop ?? base.backdrop;
    _watch(_pictureOf(backdrop));
    var other = base.isDark
        ? FrostedTheme.lightOf(context)
        : FrostedTheme.darkOf(context);
    // An app may name one theme for both appearances.
    if (other.isDark == base.isDark) {
      other = base.isDark ? base.lightTwin : base.darkTwin;
    }
    if (_takesOther(base, other, backdrop)) {
      return FrostedPageForegroundScope.pageOf(
        context,
        base: base,
        other: other,
        background: _groundOf(backdrop, base.colorScheme.background),
        child: widget.child,
      );
    }
    // A page over the theme's own backdrop inside one over another keeps the
    // theme's ink.
    return FrostedPageForegroundScope.maybeOf(context) == null
        ? widget.child
        : FrostedPageForegroundScope.own(base: base, child: widget.child);
  }
}

/// The preset's dawn, the whole screen through: its background, then three
/// broad glows of its lilac, rose and peach (top start, middle end, low
/// start), each a radial gradient to nothing.
class _LightBackdropPainter extends CustomPainter {
  const _LightBackdropPainter({
    required this.ground,
    required this.lights,
    required this.dark,
  });

  final Color ground;
  final FrostedLights lights;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = ground);
    final span = math.max(size.width, math.min(size.height, 900.0));
    // The shares and the boost are the ones the theme holds its inks to
    // (FrostedLights.peaksOver), so no word stands on a deeper wash than it
    // was made to read on.
    const shares = FrostedLights.backdropShares;
    final glows = <(Offset, double, Color, double)>[
      (
        Offset(size.width * .08, size.height * .06),
        .62,
        lights.lilac,
        shares[0],
      ),
      (
        Offset(size.width * .92, size.height * .34),
        .56,
        lights.rose,
        shares[1],
      ),
      (
        Offset(size.width * .22, size.height * .78),
        .60,
        lights.peach,
        shares[2],
      ),
      (Offset(size.width * .86, size.height * .96), .42, lights.lilac, .6),
    ];
    final strength = lights.strength * FrostedLights.backdropBoost(night: dark);
    for (final (centre, reach, colour, share) in glows) {
      final r = span * reach;
      final alpha = math.min(1.0, colour.a * share * strength);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            centre,
            r,
            [
              colour.withValues(alpha: alpha),
              colour.withValues(alpha: alpha * .45),
              colour.withValues(alpha: 0),
            ],
            const [0, .45, 1],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_LightBackdropPainter old) =>
      old.ground != ground || old.lights != lights || old.dark != dark;
}

/// The night sky: deep blue into violet down the screen, a band of green
/// light and a violet glow low over it, and stars, fewer toward the glow.
class _NightBackdropPainter extends CustomPainter {
  const _NightBackdropPainter();

  /// The band at the top a page's title and its bar stand in.
  static const double _titleBand = 132;

  /// How far under the band the stars come in.
  static const double _titleFade = 48;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          const [Color(0xFF070A1C), Color(0xFF111338), Color(0xFF24154A)],
          const [0, .55, 1],
        ),
    );
    final span = math.max(size.width, math.min(size.height, 900.0));
    final glows = <(Offset, double, Color)>[
      (
        Offset(size.width * .18, size.height * .30),
        .70,
        const Color(0x8C1FC7A6),
      ),
      (
        Offset(size.width * .78, size.height * .18),
        .55,
        const Color(0x7A3B82F6),
      ),
      (
        Offset(size.width * .70, size.height * .82),
        .75,
        const Color(0x99A855F7),
      ),
      (
        Offset(size.width * .12, size.height * .92),
        .45,
        const Color(0x66EC4899),
      ),
    ];
    for (final (centre, reach, colour) in glows) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            centre,
            span * reach,
            [
              colour,
              colour.withValues(alpha: colour.a * .35),
              colour.withValues(alpha: 0),
            ],
            const [0, .5, 1],
          ),
      );
    }
    // Stars: the same scatter at every size, one per 6,000 square points,
    // none in the band a page's title stands in (a star by a word reads as
    // a stray mark), coming in under it.
    final random = math.Random(7);
    final count = (size.width * size.height / 6000).clamp(24, 260).round();
    final star = Paint();
    for (var i = 0; i < count; i++) {
      final p = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final bright = random.nextDouble();
      final clear = ((p.dy - _titleBand) / _titleFade).clamp(0.0, 1.0);
      if (clear == 0) continue;
      star.color = const Color(0xFFFFFFFF)
          .withValues(alpha: (.25 + .55 * bright * bright) * clear);
      canvas.drawCircle(p, .6 + bright * .9, star);
    }
  }

  @override
  bool shouldRepaint(_NightBackdropPainter old) => false;
}

/// Marks a subtree that stands on glass: a glass surface inside it is raised a
/// step rather than blurring a second time. With [on] false it marks a
/// subtree that stands off the glass around it (a panel raised over the
/// page from a field on a card): its glass reads what is behind it itself.
///
/// Every glass face says so to what stands on it, with its [material]: a
/// card's sheer glass, a section's pane, a sheet's or a dialog's slab, a
/// bar's. Read it with [maybeOf]. An app's own host that draws glass of its
/// own wraps its content in one, and the parts inside stand on it as on the
/// look's card:
///
/// ```dart
/// FrostedOnGlass(
///   material: FrostedMaterial.sheer,
///   child: FrostedButton(onPressed: () {}, child: const Text('Share')),
/// )
/// ```
///
/// A part chooses whether to be raised on it ([FrostedMerge],
/// [FrostedMergeScope], [FrostedThemeData.merges]).
///
/// {@category Theme}
class FrostedOnGlass extends InheritedWidget {
  /// Creates a [FrostedOnGlass].
  const FrostedOnGlass({
    required super.child,
    this.on = true,
    this.material,
    super.key,
  });

  /// Whether the subtree stands on glass.
  final bool on;

  /// The glass it stands on (sheer, pane, well, slab or bar), or null when
  /// it stands off the glass or its host did not say.
  final FrostedMaterial? material;

  /// Whether [context] stands on glass.
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FrostedOnGlass>()?.on ?? false;

  /// The nearest [FrostedOnGlass] above [context], or null on the page.
  ///
  /// [context] depends on it, so it builds again when the glass under it
  /// changes.
  static FrostedOnGlass? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FrostedOnGlass>();

  @override
  bool updateShouldNotify(FrostedOnGlass oldWidget) =>
      oldWidget.on != on || oldWidget.material != material;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('on', value: on, ifFalse: 'off the glass', showName: true),
      )
      ..add(
        EnumProperty<FrostedMaterial>('material', material, defaultValue: null),
      );
  }
}

/// Whether [context]'s glass draws its opaque form: the theme asks for it
/// ([FrostedThemeData.opaqueMaterials]) or the platform reports high
/// contrast.
bool frostedOpaqueAt(BuildContext context) =>
    context.frostedTheme.opaqueMaterials ||
    (MediaQuery.maybeHighContrastOf(context) ?? false);
