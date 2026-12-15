import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/sizes.dart';
import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/cap_label.dart';
import '../../parts/corners.dart';
import '../../parts/in_row.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// How an avatar is coloured, Fluent's `color`: [neutral] the quiet grey
/// (the default), [brand] the brand's fill, [colorful] one of Fluent's
/// thirty named hues picked by the person's name, the same name the same
/// hue everywhere.
enum Fluent2AvatarColor {
  /// The neutral fill.
  neutral,

  /// The brand fill.
  brand,

  /// A fill from Fluent's avatar palette, picked by the name.
  colorful,
}

/// An avatar's outline, Fluent's `shape`: a [circular] person, a [square]
/// group, team or app (its corners stepping with its size).
enum Fluent2AvatarShape {
  /// A circle.
  circular,

  /// A rounded square, for a group or an app.
  square,
}

/// A person's presence, Fluent's `PresenceBadge` statuses.
enum Fluent2Presence {
  /// Available: a green disc with a check.
  available,

  /// Away: a marigold disc with a clock's hands.
  away,

  /// Busy: a red disc.
  busy,

  /// Do not disturb: a red disc with a bar.
  doNotDisturb,

  /// Offline: a grey ring with a cross.
  offline,

  /// Out of office: a berry ring with a back arrow.
  outOfOffice,

  /// Blocked: a red ring with a slash.
  blocked,

  /// Unknown: a grey ring.
  unknown,
}

/// The initials Fluent's `getInitials` takes from [name]: the first
/// letters of its first and last words, upper case; one letter when
/// [single]; empty for a name of no letters. Capitals are [locale]'s
/// ([upperCaseFor]).
String fluent2Initials(String name, {bool single = false, Locale? locale}) {
  final words = [
    for (final w in name.trim().split(RegExp(r'\s+')))
      if (w.isNotEmpty && RegExp(r'[A-Za-z0-9À-￿]').hasMatch(w[0])) w,
  ];
  if (words.isEmpty) return '';
  final first = upperCaseFor(words.first.characters.first, locale);
  if (single || words.length == 1) return first;
  return first + upperCaseFor(words.last.characters.first, locale);
}

/// The colourful avatar's fill and text colour for [name]: Fluent's thirty named
/// hues (`palette<Name>Background2` under `palette<Name>Foreground2`),
/// chosen by Fluent's own hash of the name.
(Color, Color) fluent2AvatarHue(Fluent2ThemeData t, String name) {
  final s = t.sharedColors;
  final hues = <(Color, Color)>[
    (s.paletteDarkRedBackground2, s.paletteDarkRedForeground2),
    (s.paletteCranberryBackground2, s.paletteCranberryForeground2),
    (s.paletteRedBackground2, s.paletteRedForeground2),
    (s.palettePumpkinBackground2, s.palettePumpkinForeground2),
    (s.palettePeachBackground2, s.palettePeachForeground2),
    (s.paletteMarigoldBackground2, s.paletteMarigoldForeground2),
    (s.paletteGoldBackground2, s.paletteGoldForeground2),
    (s.paletteBrassBackground2, s.paletteBrassForeground2),
    (s.paletteBrownBackground2, s.paletteBrownForeground2),
    (s.paletteForestBackground2, s.paletteForestForeground2),
    (s.paletteSeafoamBackground2, s.paletteSeafoamForeground2),
    (s.paletteDarkGreenBackground2, s.paletteDarkGreenForeground2),
    (s.paletteLightTealBackground2, s.paletteLightTealForeground2),
    (s.paletteTealBackground2, s.paletteTealForeground2),
    (s.paletteSteelBackground2, s.paletteSteelForeground2),
    (s.paletteBlueBackground2, s.paletteBlueForeground2),
    (s.paletteRoyalBlueBackground2, s.paletteRoyalBlueForeground2),
    (s.paletteCornflowerBackground2, s.paletteCornflowerForeground2),
    (s.paletteNavyBackground2, s.paletteNavyForeground2),
    (s.paletteLavenderBackground2, s.paletteLavenderForeground2),
    (s.palettePurpleBackground2, s.palettePurpleForeground2),
    (s.paletteGrapeBackground2, s.paletteGrapeForeground2),
    (s.paletteLilacBackground2, s.paletteLilacForeground2),
    (s.palettePinkBackground2, s.palettePinkForeground2),
    (s.paletteMagentaBackground2, s.paletteMagentaForeground2),
    (s.palettePlumBackground2, s.palettePlumForeground2),
    (s.paletteBeigeBackground2, s.paletteBeigeForeground2),
    (s.paletteMinkBackground2, s.paletteMinkForeground2),
    (s.palettePlatinumBackground2, s.palettePlatinumForeground2),
    (s.paletteAnchorBackground2, s.paletteAnchorForeground2),
  ];
  var hash = 0;
  for (var i = name.length - 1; i >= 0; i--) {
    final ch = name.codeUnitAt(i);
    final shift = i % 8;
    hash ^= ((ch << shift) + (ch >> (8 - shift))) & 0xFFFFFFFF;
  }
  return hues[hash.abs() % hues.length];
}

/// Fluent 2's Avatar: a person (or a group, with [Fluent2AvatarShape.square])
/// as their picture ([image]), else the initials of [name] (or [initials])
/// in the size's type, else the person glyph; coloured by [color]; with a
/// [presence] badge at its bottom end, and the brand ring while [selected].
/// [size] is one of Fluent's (16 to 128, 32 by default). Read as an image
/// named [name] and its presence; with [onPressed] a button.
///
/// ```dart
/// Fluent2Avatar(name: 'Ines Duarte', color: Fluent2AvatarColor.colorful, presence: Fluent2Presence.available)
/// ```
class Fluent2Avatar extends StatelessWidget {
  /// An avatar of [name]: its picture, or its initials.
  const Fluent2Avatar({
    this.name,
    this.initials,
    this.image,
    this.size = 32,
    this.shape = Fluent2AvatarShape.circular,
    this.color = Fluent2AvatarColor.neutral,
    this.presence,
    this.selected = false,
    this.onPressed,
    this.semanticLabel,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// This avatar's own look, slot by slot, over its component theme
  /// ([Fluent2ThemeData.avatarTheme]): the slots its doc names. `padding`
  /// doesn't apply: the picture or the initials fill the avatar's surface.
  ///
  /// Reads only `side`, `shape`, `borderRadius`, `corners`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  /// The person's (or the group's) name: spoken, and the initials' source.
  final String? name;

  /// The letters shown; null takes them from [name].
  final String? initials;

  /// The picture; null draws the initials.
  final ImageProvider? image;

  /// The side, in pixels (Fluent's 16, 20, 24, 28, 32, 36, 40, 48, 56, 64,
  /// 72, 96, 120 or 128). Up to 40 it grows with the reader's text size, as
  /// the text beside it do.
  final double size;

  /// Fluent's `shape`: circular for a person, square for a group or an app.
  final Fluent2AvatarShape shape;

  /// Fluent's `color`: the fill behind the initials.
  final Fluent2AvatarColor color;

  /// The presence badge; null draws none.
  final Fluent2Presence? presence;

  /// The brand ring of a person who is active (speaking, sharing).
  final bool selected;

  /// What a press does (open the profile); null is a picture.
  final VoidCallback? onPressed;

  /// What a screen reader says with [onPressed]; null says [name].
  final String? semanticLabel;

  /// The glyph drawn with neither picture nor initials; null is the
  /// person (or the people, for a square group).
  final Widget? icon;

  /// {@template fluent2.focusNode}
  /// The control's focus node; null makes and disposes its own.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template fluent2.autofocus}
  /// Whether the control takes focus when it first builds.
  /// {@endtemplate}
  final bool autofocus;

  // The largest avatar that grows with the reader's text.
  static const double _rowMax = 40;

  /// The initials' type at [size], Fluent's: caption2Strong to 24,
  /// caption1Strong to 28, body1Strong to 40, subtitle2 to 56, subtitle1
  /// to 96, title3 above.
  static TextStyle typeOf(Fluent2ThemeData t, double size) {
    final style = size <= 24
        ? t.caption2Strong
        : size <= 28
        ? t.caption1Strong
        : size <= 40
        ? t.body1Strong
        : size <= 56
        ? t.subtitle2
        : size <= 96
        ? t.subtitle1
        : t.title3;
    // Letters in a disc sit on a line as tall as the type, centred.
    return style.copyWith(height: 1.25);
  }

  /// The badge's diameter at [size], Fluent's `getBadgeSize`: 6 under 28,
  /// 10 to 40, 12 to 56, 16 to 64, 20 to 96, 28 above.
  static double badgeOf(double size) => size >= 96
      ? 28
      : size >= 64
      ? 20
      : size >= 56
      ? 16
      : size >= 40
      ? 12
      : size >= 28
      ? 10
      : 6;

  /// A square avatar's corner at [size], on [theme]'s corners (Fluent's
  /// own when null): `borderRadiusSmall` to 24, `Medium` to 48, `Large`
  /// to 72, `XLarge` above (2, 4, 6 and 8 by default).
  static double squareRadius(double size, [Fluent2ThemeData? theme]) {
    final c =
        (theme?.shapeScheme ?? Fluent2ThemeData.defaultShapeScheme).corners;
    return size <= 24
        ? c.extraSmall
        : size <= 48
        ? c.small
        : size <= 72
        ? c.medium
        : c.large;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    // An avatar in a row's register (up to 40) grows with the reader's text,
    // as the name beside it does, its initials stepping up Fluent's type
    // with it; a larger one is a portrait and keeps its size.
    final own = this.size > _rowMax
        ? this.size
        : MediaQuery.textScalerOf(context).scale(this.size);
    final look = Fluent2StyleOf([style, t.avatarTheme], const {});
    // A style's sizes, as a Material button's, on the avatar's square.
    final size = fluent2IndicatorSize(look, Size.square(own)).shortestSide;
    final who = name ?? '';
    final letters =
        initials ??
        fluent2Initials(
          who,
          single: size <= 16,
          locale: Localizations.maybeLocaleOf(context),
        );
    final (Color fill, Color ink) = switch (color) {
      Fluent2AvatarColor.neutral => (
        t.colors.neutralBackground6,
        t.colors.neutralForeground3,
      ),
      Fluent2AvatarColor.brand => (
        t.colors.brandBackgroundStatic,
        t.colors.neutralForegroundStaticInverted,
      ),
      Fluent2AvatarColor.colorful => fluent2AvatarHue(t, who),
    };
    // The avatar theme's outline, else a circle, draws a circular avatar; a
    // square one keeps Fluent's corner for its size unless a style gives
    // its own shape.
    final styled =
        look.shape != null || look.borderRadius != null || look.corners != null;
    final outline = shape == Fluent2AvatarShape.circular
        ? look.outline(t, RawCorner.full)
        : styled
        ? look.outline(
            t,
            size <= 24
                ? RawCorner.small
                : size <= 48
                ? RawCorner.medium
                : RawCorner.large,
          )
        : null;
    final radius = shape == Fluent2AvatarShape.circular
        ? BorderRadius.circular(size / 2)
        : BorderRadius.circular(squareRadius(size, t));
    final img = image;
    Widget face;
    if (img != null) {
      face = Image(
        image: img,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, _, _) =>
            _letters(t, look, size, letters, fill, ink),
      );
    } else {
      face = _letters(t, look, size, letters, fill, ink);
    }
    face = outline == null
        ? ClipRRect(
            borderRadius: radius,
            child: SizedBox.square(dimension: size, child: face),
          )
        : ClipPath(
            clipper: ShapeBorderClipper(
              shape: outline,
              textDirection: Directionality.of(context),
            ),
            child: SizedBox.square(dimension: size, child: face),
          );
    // A style's side, drawn round the face on its outline.
    final side = look.side;
    if (side != null) {
      face = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: (outline ?? RoundedRectangleBorder(borderRadius: radius))
              .copyWith(side: side),
        ),
        child: face,
      );
    }
    if (selected) {
      final ring = size <= 48
          ? 2.0
          : size <= 64
          ? 3.0
          : 4.0;
      final rim = BorderSide(color: t.colors.brandStroke1, width: ring);
      face = Container(
        padding: EdgeInsets.all(ring),
        decoration: outline != null
            ? ShapeDecoration(shape: outline.copyWith(side: rim))
            : BoxDecoration(
                borderRadius: shape == Fluent2AvatarShape.circular
                    ? BorderRadius.circular(size)
                    : BorderRadius.circular(squareRadius(size, t) + ring * 2),
                border: Border.all(color: rim.color, width: rim.width),
              ),
        child: Padding(padding: EdgeInsets.all(ring / 2), child: face),
      );
    }
    final p = presence;
    if (p != null) {
      face = Stack(
        clipBehavior: Clip.none,
        children: [
          face,
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: Fluent2PresenceBadge(p, size: badgeOf(size)),
          ),
        ],
      );
    }
    // In a list row whose title it repeats, the name is the row's already:
    // only its presence is news.
    final named = Fluent2RowLeading.repeatsTitle(context, who)
        ? ''
        : who.isNotEmpty
        ? who
        : letters;
    final spoken = [
      if (named.isNotEmpty) named,
      if (p != null) _presenceWord(Fluent2Localizations.of(context), p),
    ].join(', ');
    final tap = onPressed;
    if (tap == null) {
      return Semantics(
        image: true,
        label: spoken.isEmpty ? null : spoken,
        excludeSemantics: true,
        child: face,
      );
    }
    return RawTapTargetPadding(
      minSize: fluent2TapArea(Fluent2Layout.minTapTargetOf(context), look),
      child: Fluent2Pressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: tap,
        semanticLabel: semanticLabel ?? spoken,
        radius: radius.topLeft.x,
        child: face,
      ),
    );
  }

  Widget _letters(
    Fluent2ThemeData t,
    Fluent2StyleOf look,
    double size,
    String letters,
    Color fill,
    Color ink,
  ) => ColoredBox(
    color: fill,
    child: Center(
      child: letters.isEmpty
          ? fluent2IconSlot(
              icon ??
                  Fluent2Icon(
                    shape == Fluent2AvatarShape.square
                        ? Fluent2Icons.people
                        : Fluent2Icons.person,
                  ),
              size: look.iconSize ?? math.max(12, (size * 0.6).roundToDouble()),
              color: ink,
            )
          : fluent2CapCentred(
              Text(
                letters,
                maxLines: 1,
                textScaler: TextScaler.noScaling,
                style: typeOf(t, size).merge(look.textStyle).c(ink),
              ),
            ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(StringProperty('initials', initials, defaultValue: null))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('size', size, defaultValue: 32))
      ..add(
        EnumProperty<Fluent2AvatarShape>(
          'shape',
          shape,
          defaultValue: Fluent2AvatarShape.circular,
        ),
      )
      ..add(
        EnumProperty<Fluent2AvatarColor>(
          'color',
          color,
          defaultValue: Fluent2AvatarColor.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2Presence>('presence', presence, defaultValue: null),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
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

/// Fluent 2's PresenceBadge: the person's [presence] as a disc of [size]
/// (6 to 28) in its colour with its mark (the tick of available, the
/// clock of away, the bar of do not disturb, the ring of offline), on a
/// 1 ring of the surface so it reads over an avatar. Spoken by its
/// status; an avatar carrying one speaks it after the name.
///
/// ```dart
/// Fluent2PresenceBadge(Fluent2Presence.busy, size: 12)
/// ```
class Fluent2PresenceBadge extends StatelessWidget {
  /// A badge showing [presence] at [size].
  const Fluent2PresenceBadge(
    this.presence, {
    this.size = 12,
    this.style,
    super.key,
  });

  /// The presence it shows.
  final Fluent2Presence presence;

  /// Its side, in pixels.
  final double size;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.presenceBadge]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.presenceBadge],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final s = t.sharedColors;
    final ring = size >= 20 ? 2.0 : 1.0;
    final (Color hue, bool hollow) = switch (presence) {
      Fluent2Presence.available => (s.paletteLightGreenForeground3, false),
      Fluent2Presence.away => (s.paletteMarigoldBackground3, false),
      Fluent2Presence.busy => (s.paletteRedBackground3, false),
      Fluent2Presence.doNotDisturb => (s.paletteRedBackground3, false),
      Fluent2Presence.offline => (t.colors.neutralForeground3, true),
      Fluent2Presence.outOfOffice => (s.paletteBerryForeground3, true),
      Fluent2Presence.blocked => (s.paletteRedBackground3, true),
      Fluent2Presence.unknown => (t.colors.neutralForeground3, true),
    };
    return Semantics(
      label: _presenceWord(Fluent2Localizations.of(context), presence),
      excludeSemantics: true,
      child: Container(
        width: size + ring * 2,
        height: size + ring * 2,
        padding: EdgeInsets.all(ring),
        decoration: BoxDecoration(
          color: t.colors.neutralBackground1,
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          size: Size.square(size),
          painter: _PresencePainter(
            presence: presence,
            hue: hue,
            hollow: hollow,
            mark: t.colors.neutralBackground1,
          ),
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
      ..add(EnumProperty<Fluent2Presence>('presence', presence))
      ..add(DoubleProperty('size', size, defaultValue: 12));
  }
}

class _PresencePainter extends CustomPainter {
  _PresencePainter({
    required this.presence,
    required this.hue,
    required this.hollow,
    required this.mark,
  });

  final Fluent2Presence presence;
  final Color hue;
  final bool hollow;
  final Color mark;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2;
    final c = Offset(r, r);
    final w = math.max(1.0, size.width / 8);
    if (hollow) {
      canvas.drawCircle(
        c,
        r - w / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..color = hue,
      );
    } else {
      canvas.drawCircle(c, r, Paint()..color = hue);
    }
    if (size.width < 10) return;
    final ink = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = hollow ? hue : mark;
    final u = size.width;
    switch (presence) {
      case Fluent2Presence.available:
        canvas.drawPath(
          Path()
            ..moveTo(u * 0.3, u * 0.52)
            ..lineTo(u * 0.44, u * 0.66)
            ..lineTo(u * 0.7, u * 0.38),
          ink,
        );
      case Fluent2Presence.away:
        canvas.drawPath(
          Path()
            ..moveTo(u * 0.5, u * 0.28)
            ..lineTo(u * 0.5, u * 0.52)
            ..lineTo(u * 0.66, u * 0.62),
          ink,
        );
      case Fluent2Presence.doNotDisturb:
        canvas.drawLine(Offset(u * 0.3, r), Offset(u * 0.7, r), ink);
      case Fluent2Presence.offline:
        canvas.drawLine(
          Offset(u * 0.36, u * 0.36),
          Offset(u * 0.64, u * 0.64),
          ink,
        );
        canvas.drawLine(
          Offset(u * 0.64, u * 0.36),
          Offset(u * 0.36, u * 0.64),
          ink,
        );
      case Fluent2Presence.outOfOffice:
        canvas.drawPath(
          Path()
            ..moveTo(u * 0.52, u * 0.32)
            ..lineTo(u * 0.34, u * 0.5)
            ..lineTo(u * 0.52, u * 0.68)
            ..moveTo(u * 0.34, u * 0.5)
            ..lineTo(u * 0.68, u * 0.5),
          ink,
        );
      case Fluent2Presence.blocked:
        canvas.drawLine(
          Offset(u * 0.3, u * 0.7),
          Offset(u * 0.7, u * 0.3),
          ink,
        );
      case Fluent2Presence.busy:
      case Fluent2Presence.unknown:
        break;
    }
  }

  @override
  bool shouldRepaint(_PresencePainter old) =>
      old.presence != presence || old.hue != hue || old.mark != mark;
}

/// How a [Fluent2AvatarGroup] lays its people, Fluent's `layout`: [stack]
/// overlapping, each over a ring of the surface; [spread] side by side
/// with a gap.
enum Fluent2AvatarGroupLayout {
  /// Overlapping, each over the next.
  stack,

  /// Side by side, apart.
  spread,
}

/// One person of a [Fluent2AvatarGroup].
@immutable
class Fluent2AvatarPerson {
  /// A person called [name].
  const Fluent2AvatarPerson(this.name, {this.image, this.initials});

  /// The person's name: spoken, and the initials' source.
  final String name;

  /// The person's picture; null draws the initials.
  final ImageProvider? image;

  /// The letters shown; null takes them from [name].
  final String? initials;
}

/// Fluent 2's AvatarGroup: up to [max] of [people] as colourful avatars of
/// [size], stacked (each overlapping the one before by Fluent's step and
/// ringed in neutralBackground2, as Fluent rings them) or spread, then the
/// overflow "+N" in the neutral disc. Read as one image: the names shown
/// and how many more. With [onPressed] (open the list of everyone) a button.
///
/// ```dart
/// Fluent2AvatarGroup(people: [Fluent2AvatarPerson('Ines Duarte'), Fluent2AvatarPerson('Kai Tanaka'), Fluent2AvatarPerson('Mara Okafor')], max: 3)
/// ```
class Fluent2AvatarGroup extends StatelessWidget {
  /// A group of [people]'s avatars.
  const Fluent2AvatarGroup({
    required this.people,
    this.max = 4,
    this.size = 32,
    this.layout = Fluent2AvatarGroupLayout.stack,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(max >= 1, 'a group shows at least one face'),
       assert(size > 0, 'faces of some size');

  /// The people, in order.
  final List<Fluent2AvatarPerson> people;

  /// The most avatars drawn before the overflow; the overflow takes the
  /// last place when there are more.
  final int max;

  /// Each avatar's side, in pixels.
  final double size;

  /// Stacked or spread.
  final Fluent2AvatarGroupLayout layout;

  /// Called when the group is pressed (to list everyone); null makes it an
  /// image.
  final VoidCallback? onPressed;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// The overlap of a stacked group at [size], Fluent's: 2 to 20, 4 to
  /// 32, 8 to 56, 12 to 72, 16 above.
  static double overlapOf(double size) => size <= 20
      ? 2
      : size <= 32
      ? 4
      : size <= 56
      ? 8
      : size <= 72
      ? 12
      : 16;

  /// The gap of a spread group at [size]: 4 to 24, 8 to 56, 12 above.
  static double gapOf(double size) => size <= 24
      ? 4
      : size <= 56
      ? 8
      : 12;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.persona]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.persona],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final more = people.length > max;
    final shown = more ? people.take(max - 1).toList() : people;
    final rest = people.length - shown.length;
    final stack = layout == Fluent2AvatarGroupLayout.stack;
    final ring = stack ? (size <= 24 ? 1.0 : 2.0) : 0.0;
    final step = stack ? size - overlapOf(size) : size + gapOf(size);
    final count = shown.length + (more ? 1 : 0);
    final width = count == 0 ? 0.0 : step * (count - 1) + size + ring * 2;
    Widget disc(Widget child) => Container(
      width: size + ring * 2,
      height: size + ring * 2,
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(
        color: stack ? t.colors.neutralBackground2 : null,
        shape: BoxShape.circle,
      ),
      child: child,
    );
    final children = <Widget>[
      for (final (i, p) in shown.indexed)
        PositionedDirectional(
          start: i * step,
          top: 0,
          child: disc(
            Fluent2Avatar(
              name: p.name,
              initials: p.initials,
              image: p.image,
              size: size,
              color: Fluent2AvatarColor.colorful,
            ),
          ),
        ),
      if (more)
        PositionedDirectional(
          start: shown.length * step,
          top: 0,
          child: disc(
            Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.colors.neutralBackground1,
                shape: BoxShape.circle,
                border: Border.all(color: t.colors.neutralStroke1),
              ),
              child: fluent2CapCentred(
                Text(
                  '+$rest',
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: Fluent2Avatar.typeOf(
                    t,
                    size,
                  ).c(t.colors.neutralForeground1),
                ),
              ),
            ),
          ),
        ),
    ];
    final names = shown.map((p) => p.name).join(', ');
    final spoken = rest > 0 && more
        ? Fluent2Localizations.of(context).namesAndMore(names, rest)
        : names;
    final group = SizedBox(
      width: width,
      height: size + ring * 2,
      child: Stack(clipBehavior: Clip.none, children: children),
    );
    final tap = onPressed;
    if (tap == null) {
      return Semantics(
        image: true,
        label: spoken,
        excludeSemantics: true,
        child: group,
      );
    }
    return Fluent2Pressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: tap,
      semanticLabel: spoken,
      radius: size / 2,
      child: group,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2AvatarPerson>('people', people))
      ..add(IntProperty('max', max, defaultValue: 4))
      ..add(DoubleProperty('size', size, defaultValue: 32))
      ..add(
        EnumProperty<Fluent2AvatarGroupLayout>(
          'layout',
          layout,
          defaultValue: Fluent2AvatarGroupLayout.stack,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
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

/// Fluent 2's Persona: an avatar of [size] with its [presence], beside the
/// person's [name] (body1, or the size's larger type) over a [secondary]
/// line and a [tertiary] one in the quieter text colours. Read as one: the name,
/// the presence and the lines.
///
/// ```dart
/// Fluent2Persona(name: 'Ines Duarte', secondary: Text('Design lead'), presence: Fluent2Presence.available)
/// ```
class Fluent2Persona extends StatelessWidget {
  /// A persona for [name]: an avatar beside their name and its lines.
  const Fluent2Persona({
    required this.name,
    this.secondary,
    this.tertiary,
    this.image,
    this.presence,
    this.size = 40,
    this.color = Fluent2AvatarColor.colorful,
    this.style,
    super.key,
  });

  /// The person's name, the first line.
  final String name;

  /// The second line (a role, an email); null shows none.
  final Widget? secondary;

  /// The third line (a status); null shows none.
  final Widget? tertiary;

  /// The person's picture; null draws the initials.
  final ImageProvider? image;

  /// The presence badge; null draws none.
  final Fluent2Presence? presence;

  /// The avatar's side: 20 to 32 sets one line, 40 and 56 two or three.
  final double size;

  /// Fluent's `color`: the avatar's fill behind the initials.
  final Fluent2AvatarColor color;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.persona]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.persona],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final big = size >= 56;
    final first = big ? t.subtitle2 : t.body1;
    final firstLine = Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: first,
    );
    final firstHeight = first.fontSize! * first.height!;
    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fluent's secondary line stands 2 up into the name's line box
        // (`margin-top: -2px`): the name keeps 2 less of the column.
        if (secondary != null)
          Align(
            alignment: AlignmentDirectional.topStart,
            widthFactor: 1,
            heightFactor: (firstHeight - t.spacing.xxs) / firstHeight,
            child: firstLine,
          )
        else
          firstLine,
        if (secondary != null)
          fluent2Text(
            secondary!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.colors.neutralForeground2),
          ),
        if (tertiary != null)
          fluent2Text(
            tertiary!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.colors.neutralForeground3),
          ),
      ],
    );
    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: size <= 32 ? t.spacing.s : t.spacing.m,
        children: [
          Fluent2Avatar(
            name: name,
            image: image,
            size: size,
            color: color,
            presence: presence,
          ),
          Flexible(child: lines),
        ],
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
      ..add(StringProperty('name', name))
      ..add(fluent2WidgetProperty('secondary', secondary, defaultValue: null))
      ..add(fluent2WidgetProperty('tertiary', tertiary, defaultValue: null))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(
        EnumProperty<Fluent2Presence>('presence', presence, defaultValue: null),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(
        EnumProperty<Fluent2AvatarColor>(
          'color',
          color,
          defaultValue: Fluent2AvatarColor.colorful,
        ),
      );
  }
}

// A presence's words, in the app's language.
String _presenceWord(Fluent2Localizations words, Fluent2Presence presence) =>
    switch (presence) {
      Fluent2Presence.available => words.presenceAvailable,
      Fluent2Presence.away => words.presenceAway,
      Fluent2Presence.busy => words.presenceBusy,
      Fluent2Presence.doNotDisturb => words.presenceDoNotDisturb,
      Fluent2Presence.offline => words.presenceOffline,
      Fluent2Presence.outOfOffice => words.presenceOutOfOffice,
      Fluent2Presence.blocked => words.presenceBlocked,
      Fluent2Presence.unknown => words.presenceUnknown,
    };
