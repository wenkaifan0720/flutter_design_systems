/// Keycap's display parts: things read, never pressed. [KeycapAvatar] and
/// [KeycapAvatarGroup] (a person as a flat tile of modifier plastic, their
/// initials printed on it), [KeycapBadge] (a count printed on a small
/// accent tab), [KeycapTag] (a word printed in a small well),
/// [KeycapMedia] (a picture set in a well) and [KeycapDescriptionList]
/// (terms and their values).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'feedback.dart';
import 'theme.dart';

// A face's side under the reader's text size: it grows with text up to
// twice its side, as its initials do, and no further.
double _faceSide(BuildContext context, double size, double? cap) =>
    (cap == null
            ? MediaQuery.textScalerOf(context)
            : MediaQuery.textScalerOf(context).clamp(maxScaleFactor: cap))
        .scale(size);

String _initials(String name, Locale? locale) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return [
    for (final w in words.take(2)) upperCaseFor(w.characters.first, locale),
  ].join();
}

/// A person: a flat tile of modifier plastic, their initials printed on
/// it, or their picture ([image]) set in it. Its corners are a quarter of
/// its size, as a key's are of its height. It grows with the reader's text
/// size up to twice [size], its initials with it.
///
/// ```dart
/// const KeycapAvatar(name: 'Rosa Ines Vidal')
/// ```
class KeycapAvatar extends StatelessWidget {
  /// An avatar for [name].
  const KeycapAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
    this.maxTextScale = 2,
  });

  /// The most the reader's text size grows the avatar, its initials with it.
  /// Null lets it grow in full.
  final double? maxTextScale;

  /// A picture of them; the initials show while it loads, if it fails and
  /// when there is none.
  final ImageProvider? image;

  /// The person's name: its initials are printed, and a screen reader hears
  /// it.
  final String name;

  /// Its side.
  final double size;

  /// Overrides, over [KeycapThemeData.avatarStyle]: [RawStyle.backgroundColor] the
  /// tile, [RawStyle.foregroundColor] the initials.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final face = keycapControlSize(
      layered,
      Size.square(_faceSide(context, size, maxTextScale)),
    );
    final side = face.shortestSide;
    final r = BorderRadius.circular(side / 4);
    final edge = layered.side;
    final outline =
        keycapStyledOutline(theme, layered, RawCorner.small) ??
        (edge == null ? null : RoundedRectangleBorder(borderRadius: r));
    final letters = Center(
      child: Text(
        _initials(name, Localizations.maybeLocaleOf(context)),
        maxLines: 1,
        // Printed on the tile at its side, which has grown with text.
        textScaler: TextScaler.noScaling,
        style: theme.textTheme.label
            .copyWith(
              fontSize: side * 0.38,
              height: 1,
              fontWeight: FontWeight.w600,
            )
            .merge(layered.textStyle)
            .copyWith(
              color:
                  layered.foregroundColor ??
                  layered.textStyle?.color ??
                  c.modifier.legend,
            ),
      ),
    );
    final picture = image;
    final shown = picture != null
        ? Image(
            image: picture,
            fit: BoxFit.cover,
            frameBuilder: (context, child, frame, sync) =>
                frame == null && !sync ? letters : child,
            errorBuilder: (context, error, stack) => letters,
          )
        : letters;
    return Semantics(
      label: name,
      image: picture != null,
      excludeSemantics: true,
      child: SizedBox.fromSize(
        size: face,
        child: outline == null
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: layered.backgroundColor ?? c.modifier.top,
                  borderRadius: r,
                  border: Border.all(color: c.edge, width: 0.5),
                ),
                child: ClipRRect(borderRadius: r, child: shown),
              )
            : DecoratedBox(
                decoration: ShapeDecoration(
                  color: layered.backgroundColor ?? c.modifier.top,
                  shape: outline.copyWith(
                    side: edge ?? BorderSide(color: c.edge, width: 0.5),
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: outline,
                    textDirection: Directionality.of(context),
                  ),
                  child: shown,
                ),
              ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// A few people at once: their tiles overlapping, each set off from the
/// next by a ring of the case, and a last tile counting the rest. A screen
/// reader hears the names and how many more.
///
/// ```dart
/// const KeycapAvatarGroup(names: ['Rosa Vidal', 'Tomas Berg', 'Ana Lu', 'Kofi Mensah'], max: 3)
/// ```
class KeycapAvatarGroup extends StatelessWidget {
  /// A group of [names].
  const KeycapAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.size = 32,
    this.style,
    this.maxTextScale = 2,
  });

  /// The most the reader's text size grows each surface. Null lets them grow
  /// in full.
  final double? maxTextScale;

  /// Overrides for each avatar, over [KeycapThemeData.avatarStyle]: as
  /// [KeycapAvatar.style]; [RawStyle.sideColor] the ring between avatars.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final KeycapStyle? style;

  /// The people.
  final List<String> names;

  /// The most tiles shown before the count.
  final int max;

  /// A tile's side.
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final shown = names.take(max).toList();
    final rest = names.length - shown.length;
    const ring = 2.0;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    // Each face grows with text, as a lone one does.
    final face = keycapControlSize(
      layered,
      Size.square(_faceSide(context, size, maxTextScale)),
    );
    final side = face.height;
    // Overlapped by a fifth: enough to read as one group, little enough
    // that each face's initials stay whole.
    final step = face.width * 0.8;
    final count = shown.length + (rest > 0 ? 1 : 0);
    final ringInk = layered.sideColor ?? c.background;
    // The ring round each face: the style's padding, concentric with the
    // face's outline when the style gives one.
    final around =
        layered
            .padding(Directionality.of(context))
            ?.resolve(Directionality.of(context)) ??
        const EdgeInsets.all(ring);
    final outline = keycapStyledOutline(theme, layered, RawCorner.small);
    final ringShape = outline == null
        ? null
        : keycapOutset(outline, around.top);
    Widget ringed(Widget child) => Container(
      padding: around,
      decoration: ringShape == null
          ? BoxDecoration(
              color: ringInk,
              borderRadius: BorderRadius.circular(side / 4 + around.top),
            )
          : ShapeDecoration(color: ringInk, shape: ringShape),
      child: child,
    );
    return Semantics(
      label: rest <= 0
          ? shown.join(', ')
          : _english(context)
          ? '${shown.join(', ')} and $rest more'
          : '${shown.join(', ')}, +${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
      excludeSemantics: true,
      child: SizedBox(
        width: step * math.max(0, count - 1) + face.width + around.horizontal,
        height: side + around.vertical,
        child: Stack(
          children: [
            for (final (i, n) in shown.indexed)
              PositionedDirectional(
                start: i * step,
                child: ringed(
                  KeycapAvatar(
                    name: n,
                    size: size,
                    style: style,
                    maxTextScale: maxTextScale,
                  ),
                ),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: shown.length * step,
                child: ringed(
                  SizedBox.fromSize(
                    size: face,
                    child: DecoratedBox(
                      decoration: outline == null
                          ? BoxDecoration(
                              color: c.well,
                              borderRadius: BorderRadius.circular(side / 4),
                            )
                          : ShapeDecoration(color: c.well, shape: outline),
                      child: Center(
                        child: Text(
                          '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                          // Printed on a face's size, as initials are.
                          textScaler: TextScaler.noScaling,
                          style: theme.textTheme.figure
                              .copyWith(fontSize: side * 0.36)
                              .merge(layered.textStyle)
                              .copyWith(color: c.textMuted),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<String>('names', names));
  }
}

/// A count printed on a small tab of accent plastic, set at a glyph's
/// corner or a row's end: unread notes, a sync waiting. [KeycapBadge.dot]
/// is the tab alone. Past 99 it reads "99+".
///
/// ```dart
/// const KeycapBadge(count: 3, semanticLabel: '3 unsynced')
/// ```
class KeycapBadge extends StatelessWidget {
  /// A badge reading [count].
  const KeycapBadge({
    super.key,
    required int this.count,
    this.semanticLabel,
    this.style,
  });

  /// A badge with no figure: something new.
  const KeycapBadge.dot({super.key, this.semanticLabel, this.style})
    : count = null;

  /// The figure; none for a dot.
  final int? count;

  /// What a screen reader hears; the figure when null.
  final String? semanticLabel;

  /// Overrides, over [KeycapThemeData.tagStyle]: [RawStyle.backgroundColor] the
  /// tab, [RawStyle.foregroundColor] the figure.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final fill = layered.backgroundColor ?? c.accent.top;
    final n = count;
    final edge = layered.side;
    Decoration plate(double radius) {
      final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
      if (outline == null && edge == null) {
        return BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
        );
      }
      return ShapeDecoration(
        color: fill,
        shape:
            (outline ??
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(radius),
                    ))
                .copyWith(side: edge ?? BorderSide.none),
      );
    }

    final child = n == null
        ? SizedBox.fromSize(
            size: keycapControlSize(layered, const Size.square(8)),
            child: DecoratedBox(decoration: plate(3)),
          )
        : Container(
            constraints: keycapConstraints(
              layered,
              minWidth: 20,
              minHeight: 20,
            ),
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: KeycapSpacing.tight),
            decoration: plate(6),
            // Hugs its figure: an alignment here would stretch it across
            // whatever room its parent offers.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                n > 99
                    ? '${RawWidgetsLocalizations.of(context).formatDecimal(99)}+'
                    : RawWidgetsLocalizations.of(context).formatDecimal(n),
                maxLines: 1,
                style: theme.textTheme.figure
                    .copyWith(
                      fontSize: 12,
                      height: 1,
                      fontWeight: FontWeight.w600,
                    )
                    .merge(layered.textStyle)
                    .copyWith(
                      color: layered.foregroundColor ?? c.accent.legend,
                    ),
              ),
            ),
          );
    return Semantics(
      label:
          semanticLabel ??
          (n == null
              ? null
              : RawWidgetsLocalizations.of(context).formatDecimal(n)),
      excludeSemantics: true,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('count', count, defaultValue: null));
  }
}

/// A word printed in a small well cut into the case: a note's state
/// ("Draft", "Shared"), a label on a row. Read, never pressed (a word that
/// is pressed is a [KeycapChip]). [tone] sets its text colour.
///
/// ```dart
/// const KeycapTag(Text('Draft'))
/// ```
class KeycapTag extends StatelessWidget {
  /// A tag reading [label].
  const KeycapTag(this.label, {super.key, this.tone, this.icon, this.style});

  /// Its word: a [Text], or any widget laid out as given.
  final Widget label;

  /// Its text colour; the text colour when null. A warning prints in the text colour
  /// too, so it carries the warning glyph when [icon] is null.
  final KeycapTone? tone;

  /// A glyph before the word; a warning's own when null.
  final Widget? icon;

  /// Overrides, over [KeycapThemeData.tagStyle]: [RawStyle.foregroundColor]
  /// its text colour, [RawStyle.backgroundColor] its background.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final ink = layered.foregroundColor ?? tone?.colorIn(c) ?? c.text;
    // A warning prints in the words' ink, as a tag with no tone does: its
    // glyph tells the two apart.
    final glyph =
        icon ??
        (tone == KeycapTone.warning
            ? keycapGlyph(context, RawGlyph.warning)
            : null);
    final words = theme.textTheme.secondary
        .copyWith(fontSize: 13, height: 1.2)
        .merge(layered.textStyle);
    return keycapSized(
      layered,
      SizedBox(
        height: keycapControlSize(
          layered,
          Size(
            0,
            KeycapMetrics.grown(
              context,
              layered.minimumSize?.height ?? 26,
              theme.textTheme.secondary.copyWith(fontSize: 13, height: 1.2),
            ),
          ),
        ).height,
        child: KeycapWell(
          radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall)),
          backgroundColor: layered.backgroundColor,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(horizontal: KeycapSpacing.small),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                // The glyph grows with the word beside it.
                IconTheme.merge(
                  data: IconThemeData(
                    size: MediaQuery.textScalerOf(context)
                        .scale(layered.iconSize ?? 14),
                    color: ink,
                  ),
                  child: glyph,
                ),
                const SizedBox(width: KeycapSpacing.tight),
              ],
              Flexible(
                child: keycapText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: words.copyWith(
                    color: ink,
                    fontWeight:
                        layered.textStyle?.fontWeight ?? FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<KeycapTone>('tone', tone, defaultValue: null));
  }
}

/// A picture set in a well: the app's [image], inset so its
/// corners run concentric with the well's; [placeholder] on the background
/// until it loads (or when there is none).
///
/// ```dart
/// const KeycapMedia(image: AssetImage('assets/garden.jpg'), semanticLabel: 'Sketch of the garden beds')
/// ```
class KeycapMedia extends StatelessWidget {
  /// A picture.
  const KeycapMedia({
    super.key,
    required this.semanticLabel,
    this.image,
    this.aspectRatio = 16 / 9,
    this.placeholder,
    this.style,
  });

  /// The picture; [placeholder] shows while it loads, if it fails and when
  /// there is none.
  final ImageProvider? image;

  /// Overrides, over [KeycapThemeData.mediaStyle]: [RawStyle.backgroundColor] the
  /// well's background, [RawStyle.sideColor] its border, [RawStyle.padding] the inset
  /// round the picture.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding` and `iconSize`.
  final KeycapStyle? style;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// Its width over its height.
  final double aspectRatio;

  /// What shows until it loads (a glyph).
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(KeycapSpacing.tight);
    final inset = pad.top;
    final outline = keycapStyledOutline(theme, layered);
    final picture = image;
    final floor = Center(
      child: IconTheme.merge(
        data: IconThemeData(
          size: layered.iconSize ?? 32,
          color: c.textDisabled,
        ),
        child: placeholder ?? const SizedBox.shrink(),
      ),
    );
    final shown = picture != null
        ? Image(
            image: picture,
            fit: BoxFit.cover,
            frameBuilder: (context, child, frame, sync) =>
                frame == null && !sync ? floor : child,
            errorBuilder: (context, error, stack) => floor,
          )
        : floor;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: KeycapWell(
            padding: pad,
            style: keycapWellStyle(layered),
            backgroundColor: layered.backgroundColor,
            borderColor: layered.sideColor,
            // The picture sits concentric in the well: its radius less the
            // inset.
            child: outline == null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(
                      math.max(0, theme.radius(RawCorner.medium) - inset),
                    ),
                    child: shown,
                  )
                : ClipPath(
                    clipper: ShapeBorderClipper(
                      shape: keycapInset(outline, pad),
                      textDirection: Directionality.of(context),
                    ),
                    child: shown,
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
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// Terms and their values (a note's details: created, edited, words),
/// each term in the muted text colour over its value below 600 wide, beside it
/// from 600, the pairs divided by hairlines. A screen reader hears each
/// pair as one.
///
/// ```dart
/// const KeycapDescriptionList(items: [(term: Text('Created'), value: Text('12 March')), (term: Text('Words'), value: Text('1,204'))])
/// ```
class KeycapDescriptionList extends StatelessWidget {
  /// A list of [items].
  const KeycapDescriptionList({super.key, required this.items, this.style});

  /// The pairs.
  final List<({Widget term, Widget value})> items;

  /// Overrides, over [KeycapThemeData.tableStyle].
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final wide = MediaQuery.widthOf(context) >= 600;
    final termStyle = theme.textTheme.secondary.copyWith(color: c.textMuted);
    final valueStyle = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.text);
    return keycapSized(
      layered,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, it) in items.indexed) ...[
            if (i > 0)
              SizedBox(height: 1, child: ColoredBox(color: c.hairline)),
            MergeSemantics(
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: KeycapSpacing.medium),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          SizedBox(
                            width: 180,
                            child: keycapText(it.term, style: termStyle),
                          ),
                          const SizedBox(width: KeycapSpacing.regular),
                          Expanded(
                            child: keycapText(it.value, style: valueStyle),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          keycapText(it.term, style: termStyle),
                          const SizedBox(height: KeycapSpacing.tight / 2),
                          keycapText(it.value, style: valueStyle),
                        ],
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

// Whether the reader's language is English, where Keycap keeps its own
// words; another language takes ui_core's or Material's.
bool _english(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';
