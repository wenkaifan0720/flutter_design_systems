import 'dart:math' as math;
import 'dart:ui' as ui show TargetImageSize;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawButton, RawTapTargetPadding, RawWidgetsLocalizations;

import 'glass.dart';
import 'hover.dart';
import 'ring.dart';
import 'run.dart';
import 'squircle.dart';
import 'tones.dart';

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
);
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

// How large letters are in their circle: Apple's in Contacts, .465 of it in a list's circle of 45 and in a card's of 215. Two letters stop being
// read in a circle under 18 points; one stands there alone, larger.
const _share = .465, _alone = .6, _pairFrom = 18.0;

String _shown(String initials, double size) =>
    size < _pairFrom ? initials.characters.take(1).string : initials;

// How letters stand in a circle of [size], as large as a group says it.
TextStyle _lettersIn(double size, [double? large]) => TextStyle(
  fontSize: large ?? size * (size < _pairFrom ? _alone : _share),
  height: 1.2,
  leadingDistribution: TextLeadingDistribution.even,
  // Apple's get lighter with the circle too, down to regular in a card's.
  fontWeight: FontWeight.lerp(
    FontWeight.w600,
    FontWeight.w400,
    ((size - 45) / 170).clamp(0, 1),
  ),
  decoration: TextDecoration.none,
);

// The hues an avatar of initials takes when it is given no colour, one picked by its letters.
const _hues = [210.0, 140.0, 25.0, 280.0, 340.0, 185.0, 45.0];

/// A person, or anything with a face, as a circle: their photograph, or their initials on a soft colour of their own.
///
/// It is read, not touched, unless it has [onPressed]: then on a desktop a pointer over it tints it, darker in the light and lighter in the dark, a press shades
/// it more, and the keyboard's ring goes round it. A [presenceColor] dot sits at its lower end corner, cut out of the circle by a thin gap so it is
/// seen on any face. No glass: a face is read.
///
/// Several of them overlap in a [GlassAvatarGroup].
///
/// ```dart
/// GlassAvatar(
///   image: const AssetImage('assets/mira.jpg'),
///   initials: 'MO',
///   presenceColor: const Color(0xFF34C759),
///   semanticLabel: 'Mira Okafor, online',
///   onPressed: openProfile,
/// )
/// ```
class GlassAvatar extends StatefulWidget {
  /// Creates an avatar.
  const GlassAvatar({
    super.key,
    this.image,
    this.initials,
    this.color,
    this.size = 40,
    this.presenceColor,
    this.onPressed,
    this.semanticLabel,
    this.brightness,
    this.focusNode,
    this.autofocus = false,
  });

  /// The photograph. The [initials] show while it loads and where it can't be loaded.
  final ImageProvider? image;

  /// One to three letters, shown where there is no [image]. Where they are too wide for the circle, or for what a [GlassAvatarGroup] leaves
  /// of it, they are drawn smaller; in a circle under 18 points only the first is shown.
  final String? initials;

  /// The colour whose hue the circle of [initials] takes, soft, with its letters darker (lighter in dark); one picked by the letters when
  /// null.
  final Color? color;

  /// How wide it is, in points. Its letters don't grow with the text: the circle keeps its size. In a [GlassAvatarGroup], the group's.
  final double size;

  /// The colour of a dot at its lower end corner, such as green for someone who is here; none when null. Say what it means in
  /// [semanticLabel].
  final Color? presenceColor;

  /// Called after a tap, Enter or Space; it is a picture, not a control, when null.
  final VoidCallback? onPressed;

  /// Who it is, as a screen reader says it; a picture says nothing when null.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  @override
  State<GlassAvatar> createState() => _GlassAvatarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(ColorProperty('presenceColor', presenceColor, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifTrue: 'pressable'),
      );
  }
}

class _GlassAvatarState extends State<GlassAvatar>
    with TickerProviderStateMixin, Hovers {
  Set<WidgetState> _states = const {};

  void _changed(Set<WidgetState> states) {
    follow(states);
    if (!setEquals(states, _states)) setState(() => _states = {...states});
  }

  Widget _letters(
    BuildContext context,
    double size,
    _InGroup? group,
    double dark,
    double strong,
  ) {
    final words = widget.initials ?? '';
    final hue = switch (widget.color) {
      final c? => HSLColor.fromColor(c).hue,
      null => _hues[words.codeUnits.fold(0, (a, b) => a + b) % _hues.length],
    };
    double lerp(double a, double b) => a + (b - a) * dark;
    final fill = HSLColor.fromAHSL(1, hue, .45, lerp(.82, .32)).toColor();
    final ink = HSLColor.fromAHSL(
      1,
      hue,
      .5,
      lerp(.3 - .08 * strong, .88 + .06 * strong),
    ).toColor();
    return _InCircle(
      size: size,
      seen: group?.seen,
      color: fill,
      child: Text(
        _shown(words, size),
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: _lettersIn(size, group?.letters).copyWith(color: ink),
      ),
    );
  }

  Widget _face(BuildContext context) {
    final group = _InGroup.of(context), size = group?.size ?? widget.size;
    final calm = Moves.of(context) == Moves.none,
        rtl = Directionality.of(context) == TextDirection.rtl;
    return TonesChange(
      brightness: widget.brightness,
      builder: (context, dark, strong) {
        final initials = _letters(context, size, group, dark, strong);
        final image = widget.image;
        Widget face = image == null
            ? initials
            : Image(
                // Decoded no larger than it is shown.
                image: _Thumb(
                  image,
                  (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
                ),
                width: size,
                height: size,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                frameBuilder: (context, child, frame, sync) =>
                    frame == null && !sync ? initials : child,
                errorBuilder: (context, _, _) => initials,
              );
        final presence = widget.presenceColor,
            place = _Face.place(Size.square(size), rtl: rtl),
            cut = _Face(dot: presence != null && !Squircle.round, rtl: rtl);
        face = ClipPath(clipper: cut, child: face);
        if (widget.onPressed != null) {
          final pressed = _states.contains(WidgetState.pressed);
          face = Stack(
            children: [
              face,
              Positioned.fill(
                child: Eased(
                  to: pressed ? 1 : 0,
                  seconds: calm ? 0 : .1,
                  curve: Curves.easeOut,
                  builder: (context, press, _) => AnimatedBuilder(
                    animation: hover,
                    builder: (context, _) {
                      final shade = Color.alphaBlend(
                        const Color(0xFF000000).withValues(alpha: .16 * press),
                        pointed(dark, hover.value),
                      );
                      return shade.a == 0
                          ? const SizedBox.expand()
                          : ClipPath(
                              clipper: cut,
                              child: ColoredBox(color: shade),
                            );
                    },
                  ),
                ),
              ),
            ],
          );
        }
        if (presence != null && Squircle.round) {
          face = Holed(
            child: CustomPaint(
              foregroundPainter: Hole(place.inflate(_Face.gap)),
              child: face,
            ),
          );
        }
        if (widget.onPressed != null) {
          face = Ring(
            shown: _states.contains(WidgetState.focused),
            shape: const GlassShape.capsule(),
            child: face,
          );
        }
        if (presence != null) {
          face = Stack(
            children: [
              face,
              Positioned.fromRect(
                rect: place,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: presence,
                  ),
                ),
              ),
            ],
          );
        }
        return face;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final press = widget.onPressed;
    if (press == null) {
      final label = widget.semanticLabel;
      final face = ExcludeSemantics(child: _face(context));
      return label == null
          ? face
          : Semantics(image: true, label: label, child: face);
    }
    return RawTapTargetPadding(
      child: RawButton(
        onPressed: press,
        semanticLabel: widget.semanticLabel,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onStatesChanged: _changed,
        excludeSemantics: true,
        builder: (context, states, _) => _face(context),
      ),
    );
  }
}

// The circle of a face, with a gap round its presence dot when it has one.
class _Face extends CustomClipper<Path> {
  const _Face({required this.dot, required this.rtl});
  final bool dot, rtl;

  // The dot of a face of [size], at its lower end corner (the left, right to left): 0.205 of it wide, its middle 0.875 of the way along
  // and down.
  static Rect place(Size size, {required bool rtl}) => Rect.fromCircle(
    center: Offset(size.width * (rtl ? .125 : .875), size.height * .875),
    radius: size.width * .1025,
  );

  // How wide the gap round the dot is, in points.
  static const gap = 2.0;

  @override
  Path getClip(Size size) {
    final face = Path()..addOval(Offset.zero & size);
    if (!dot) return face;
    final d = place(size, rtl: rtl);
    return Path.combine(
      PathOperation.difference,
      face,
      Path()..addOval(d.inflate(gap)),
    );
  }

  @override
  bool shouldReclip(_Face old) => old.dot != dot || old.rtl != rtl;
}

/// Avatars side by side, each overlapping the one before and cut from it by a thin gap, and a circle that counts those past [max].
///
/// Each avatar takes the group's [size]. The next circle covers a little under a fifth of each; initials stand in the middle of what is left,
/// whole, all in one size. Right to left, the first is on the right.
///
/// ```dart
/// GlassAvatarGroup(
///   max: 5,
///   semanticLabel: 'Mira, Jon, Ana and 5 more',
///   children: [for (final p in people) GlassAvatar(image: p.photo, initials: p.initials)],
/// )
/// ```
class GlassAvatarGroup extends StatelessWidget {
  /// Creates a group of [children].
  const GlassAvatarGroup({
    super.key,
    required this.children,
    this.max = 5,
    this.size = 40,
    this.semanticLabel,
    this.brightness,
  });

  /// The avatars, usually [GlassAvatar]s, the first at the start.
  final List<Widget> children;

  /// How many are shown before the rest are counted.
  final int max;

  /// How wide each circle is, in points.
  final double size;

  /// The whole group as a screen reader says it ("Mira, Jon and 3 more"); each avatar, and "+3", when null.
  final String? semanticLabel;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // How far each circle is from the one before: the next covers .175 of it, and the gap .05 more.
  double get _step => size * .825;

  // How much of each but the last is seen.
  double get _seen => _step - _Face.gap;

  // One size for the letters of all [circles], the largest at which each has room for its own.
  double _lettersOf(BuildContext context, List<Widget> circles) {
    final own = _lettersIn(size);
    var style = DefaultTextStyle.of(context).style.merge(own);
    if (MediaQuery.boldTextOf(context)) {
      style = style.copyWith(fontWeight: FontWeight.bold);
    }
    var share = 1.0;
    for (final (i, circle) in circles.indexed) {
      final words = switch (circle) {
        GlassAvatar(image: null, :final initials?) => _shown(initials, size),
        _More(:final words) => words,
        _ => '',
      };
      if (words.isEmpty) continue;
      final wide = TextPainter.computeWidth(
        text: TextSpan(text: words, style: style),
        textDirection: TextDirection.ltr,
      );
      final room = _InCircle.room(size, i == circles.length - 1 ? null : _seen);
      share = math.min(share, room / wide);
    }
    return own.fontSize! * share;
  }

  @override
  Widget build(BuildContext context) {
    final shown = children.length > max ? max : children.length,
        rest = children.length - shown;
    final count = rest > 0 ? shown + 1 : shown;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // In a browser all of them share a layer, and each takes its circle and the gap out of what is there before it is drawn itself.
    final shared = Squircle.round && count > 1;
    Widget at(int i, Widget child) => PositionedDirectional(
      start: _step * i,
      top: 0,
      width: size,
      height: size,
      child: child,
    );
    final circles = [
      ...children.take(shown),
      if (rest > 0)
        _More(
          '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
          size: size,
          brightness: brightness,
        ),
    ];
    final letters = _lettersOf(context, circles);
    Widget place(int i, Widget circle) {
      final last = i == count - 1;
      final child = _InGroup(
        size: size,
        seen: last ? null : _seen,
        letters: letters,
        child: circle,
      );
      return at(
        i,
        shared || last
            ? child
            : ClipPath(
                clipper: _Bite(step: rtl ? -_step : _step),
                child: child,
              ),
      );
    }

    final row = Stack(
      children: [
        for (final (i, circle) in circles.indexed) ...[
          if (shared && i > 0)
            at(
              i,
              CustomPaint(
                painter: Hole(
                  (Offset.zero & Size.square(size)).inflate(_Face.gap),
                ),
              ),
            ),
          place(i, circle),
        ],
      ],
    );
    final group = SizedBox(
      width: count == 0 ? 0 : _step * (count - 1) + size,
      height: size,
      child: shared ? Holed(child: row) : row,
    );
    final label = semanticLabel;
    return label == null
        ? group
        : Semantics(
            container: true,
            label: label,
            child: ExcludeSemantics(child: group),
          );
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({
    required this.size,
    required this.seen,
    required this.letters,
    required super.child,
  });
  final double size;

  // How large the letters are in all its circles.
  final double letters;

  // How much of the circle the next one leaves to be seen, from its start; null for the last.
  final double? seen;

  static _InGroup? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>();

  @override
  bool updateShouldNotify(_InGroup old) =>
      old.size != size || old.seen != seen || old.letters != letters;
}

// Letters in a circle of a colour: in its middle, or in the middle of what is [seen] of it, and smaller where they are wider than that.
class _InCircle extends StatelessWidget {
  const _InCircle({
    required this.size,
    required this.seen,
    required this.color,
    required this.child,
  });
  final double size;
  final double? seen;
  final Color color;
  final Widget child;

  // The room on each side of letters as wide as they may be, less where the next circle bends away from them.
  static const _beside = .07, _besideSeen = .05;

  // How wide letters may be.
  static double room(double size, double? seen) =>
      (seen ?? size) - 2 * size * (seen == null ? _beside : _besideSeen);

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: AlignmentDirectional.centerStart,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    child: SizedBox(
      width: seen ?? size,
      child: Center(
        child: SizedBox(
          width: room(size, seen),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}

// A circle less the next one along, and a gap round it.
class _Bite extends CustomClipper<Path> {
  const _Bite({required this.step});
  final double step;

  @override
  Path getClip(Size size) {
    final next = Rect.fromLTWH(
      step,
      0,
      size.width,
      size.height,
    ).inflate(_Face.gap);
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(Offset.zero & size),
      Path()..addOval(next),
    );
  }

  @override
  bool shouldReclip(_Bite old) => old.step != step;
}

// The circle that counts the avatars not shown.
class _More extends StatelessWidget {
  const _More(this.words, {required this.size, required this.brightness});
  final String words;
  final double size;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) => _InCircle(
      size: size,
      seen: null,
      color: _ink.at(dark, strong).withValues(alpha: .08 + .04 * strong),
      child: Text(
        words,
        maxLines: 1,
        textDirection: TextDirection.ltr,
        textScaler: TextScaler.noScaling,
        style: _lettersIn(
          size,
          _InGroup.of(context)?.letters,
        ).copyWith(color: _second.at(dark, strong)),
      ),
    ),
  );
}

// A photograph decoded with its shorter side at [pixels], as it fills the circle, never larger than it is: a camera's photograph kept whole
// would hold tens of megabytes for a face of forty points.
@immutable
class _Thumb extends ImageProvider<_ThumbKey> {
  const _Thumb(this.image, this.pixels);

  final ImageProvider image;
  final int pixels;

  @override
  Future<_ThumbKey> obtainKey(ImageConfiguration configuration) =>
      image.obtainKey(configuration).then((key) => _ThumbKey(key, pixels));

  @override
  ImageStreamCompleter loadImage(_ThumbKey key, ImageDecoderCallback decode) =>
      image.loadImage(
        key.image,
        (buffer, {getTargetSize}) => decode(
          buffer,
          getTargetSize: (width, height) {
            final scale = pixels / math.min(width, height);
            return scale >= 1
                ? ui.TargetImageSize(width: width, height: height)
                : ui.TargetImageSize(
                    width: (width * scale).round(),
                    height: (height * scale).round(),
                  );
          },
        ),
      );

  @override
  bool operator ==(Object other) =>
      other is _Thumb && other.image == image && other.pixels == pixels;

  @override
  int get hashCode => Object.hash(image, pixels);
}

@immutable
class _ThumbKey {
  const _ThumbKey(this.image, this.pixels);

  final Object image;
  final int pixels;

  @override
  bool operator ==(Object other) =>
      other is _ThumbKey && other.image == image && other.pixels == pixels;

  @override
  int get hashCode => Object.hash(image, pixels);
}
