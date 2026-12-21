/// Appliance's display parts: [ApplianceAvatar] and [ApplianceAvatarGroup]
/// (round portholes), [ApplianceTag] (a printed rating-plate label),
/// [ApplianceMedia] (a picture behind a window), [ApplianceEmptyState] (a
/// dark display with nothing on it yet) and [ApplianceDescriptionList]
/// (terms and their values, as a rating plate reads).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/corners.dart';
import 'shared/state_plate.dart';
import 'material.dart';
import 'shared/slot.dart';
import 'theme.dart';

/// [image] filling its box, [fallback] standing in until its first frame
/// and when it fails, as a media slot's picture does.
Widget _picture(ImageProvider image, Widget fallback) => Image(
  image: image,
  fit: BoxFit.cover,
  frameBuilder: (context, child, frame, synchronouslyLoaded) =>
      frame == null && !synchronouslyLoaded ? fallback : child,
  errorBuilder: (context, error, stack) => fallback,
);

/// A name's initials, at most two.
String _initials(String name, Locale? locale) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final letters = [
    for (final w in words) upperCaseFor(w.characters.first, locale),
  ];
  if (letters.isEmpty) return '';
  if (letters.length == 1) return letters.first;
  return '${letters.first}${letters.last}';
}

/// An avatar: a round porthole sunk in the panel, the person's picture
/// behind it or, until it comes (or when there is none), their initials
/// printed on the porthole's minimum.
///
/// ```dart
/// const ApplianceAvatar(name: 'Ada Brook')
/// ```
class ApplianceAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const ApplianceAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// Whose: their initials, and their name for a screen reader.
  final String name;

  /// Their picture (a `NetworkImage`, an `AssetImage`); null shows the
  /// initials.
  final ImageProvider? image;

  /// Its diameter.
  final double size;

  /// Its style, over [ApplianceThemeData.avatarStyle]. An avatar is a round
  /// lens unless a style gives it an outline of its own.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    // Up to 40, the size it takes in a row beside words, it grows with the
    // reader's text size as the words do; a larger one is a portrait and
    // keeps its size. The initials fill the disc at either.
    final side = layered.squareOf(
      size <= 40 ? MediaQuery.textScalerOf(context).scale(size) : size,
    );
    final direction = Directionality.of(context);
    final letters = Center(
      child: Text(
        _initials(name, Localizations.maybeLocaleOf(context)),
        textScaler: TextScaler.noScaling,
        style: layered.text(
          theme.textTheme.label.copyWith(
            color: c.textMuted,
            fontSize: side * 0.36,
            height: 1,
          ),
        ),
      ),
    );
    // The ring round the picture: two hairlines on a large one, one on a
    // small one.
    final ring = side >= 40 ? ApplianceSpacing.nudge : ApplianceSpacing.hair;
    final inside = layered.padding(direction) ?? EdgeInsets.all(ring);
    // In a place smaller than its diameter the initials shrink with the disc.
    final initials = FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: math.max(0, side - inside.horizontal),
        height: math.max(0, side - inside.vertical),
        child: letters,
      ),
    );
    final picture = _shown(initials);
    // A disc unless an app gives it an outline of its own; the picture
    // clipped concentric with it.
    final outer = applianceOuterCorners(theme, layered, side / 2, direction);
    return Semantics(
      label: name,
      image: picture != null,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: ApplianceSurface(
            decoration: layered.on(
              ApplianceSurfaceDecoration.well(
                c,
                fill: c.trough,
                radius: theme.radiusWell,
              ).copyWith(radius: BorderRadius.circular(side / 2)),
            ),
            child: Padding(
              padding: inside,
              child: outer == null
                  ? ClipOval(child: picture ?? initials)
                  : ClipRRect(
                      clipper: applianceWindowClip(
                        outer,
                        side / 2 - ring,
                        inset: ring,
                        direction: direction,
                      ),
                      child: picture ?? initials,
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
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size, defaultValue: 40));
  }

  // The picture: [image]'s; null, none.
  Widget? _shown(Widget initials) {
    final picture = image;
    if (picture != null) return _picture(picture, initials);
    return null;
  }
}

/// An avatar group: portholes overlapping in a row, each ringed in the
/// panel's surface; past [max], a last one counts the rest.
///
/// ```dart
/// const ApplianceAvatarGroup(names: ['Ada Brook', 'Sam Lee', 'Kit Ward'])
/// ```
class ApplianceAvatarGroup extends StatelessWidget {
  /// Avatars for [names].
  const ApplianceAvatarGroup({
    super.key,
    required this.names,
    this.max = 4,
    this.size = 32,
    this.style,
  }) : assert(max > 1);

  /// Whose, in order.
  final List<String> names;

  /// The most portholes, the last counting the rest.
  final int max;

  /// Each one's diameter.
  final double size;

  /// Its style, over [ApplianceThemeData.avatarStyle]: fill (the overflow badge).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).avatarStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final over = names.length > max;
    final shown = over ? names.take(max - 1).toList() : names;
    final rest = names.length - shown.length;
    // The style's fill is the rings'; the rest is the portholes', over
    // [ApplianceThemeData.avatarStyle].
    final members = RawStyle(
      side: style?.side,
      shape: style?.shape,
      borderRadius: style?.borderRadius,
      corners: style?.corners,
      padding: style?.padding,
      minimumSize: style?.minimumSize,
      maximumSize: style?.maximumSize,
      fixedSize: style?.fixedSize,
      textStyle: style?.textStyle,
      depth: style?.depth,
      shadows: style?.shadows,
    );
    final member = RawStyleOf([members, theme.avatarStyle], const {});
    final size = member.squareOf(this.size);
    final direction = Directionality.of(context);
    // The side each porthole takes: up to 40 it grows with the reader's
    // text, as ApplianceAvatar does.
    final side = size <= 40
        ? member.squareOf(MediaQuery.textScalerOf(context).scale(size))
        : size;
    final count = shown.length + (over ? 1 : 0);
    // Each porthole but the last is covered from its end by the next one's
    // ring. They overlap by 30%, less where a face's initials would run
    // under that ring: both letters stay whole.
    final glass = side >= 40 ? ApplianceSpacing.nudge : ApplianceSpacing.hair;
    var step = side * 0.7;
    for (final (i, name) in shown.indexed) {
      if (i == count - 1) continue;
      final painter = TextPainter(
        text: TextSpan(
          text: _initials(name, Localizations.maybeLocaleOf(context)),
          style: member.text(
            theme.textTheme.label.copyWith(fontSize: side * 0.36, height: 1),
          ),
        ),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      // The initials scale down to the glass inside the porthole's ring.
      final across = math.min(painter.width, side - 2 * glass);
      painter.dispose();
      step = math.max(step, ApplianceSpacing.nudge + (side + across) / 2 + 1);
    }
    // A ring the porthole's outline, a hairline wider.
    final outer = applianceOuterCorners(theme, member, size / 2, direction);
    Widget ringed(Widget child) => Container(
      padding: const EdgeInsets.all(ApplianceSpacing.nudge),
      decoration: outer == null
          ? BoxDecoration(
              color: look.backgroundColor ?? c.surface,
              shape: BoxShape.circle,
            )
          : ShapeDecoration(
              color: look.backgroundColor ?? c.surface,
              shape: ApplianceCornerShape(
                applianceNestedCorners(outer, inset: -ApplianceSpacing.nudge),
              ),
            ),
      child: child,
    );
    return Semantics(
      label: names.join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: side + 4,
          width: count == 0 ? 0 : step * (count - 1) + side + 4,
          child: Stack(
            children: [
              for (final (i, name) in shown.indexed)
                PositionedDirectional(
                  start: step * i,
                  child: ringed(
                    ApplianceAvatar(name: name, size: size, style: members),
                  ),
                ),
              if (over)
                PositionedDirectional(
                  start: step * shown.length,
                  child: ringed(
                    SizedBox.square(
                      dimension: side,
                      child: ApplianceSurface(
                        decoration: member.on(
                          ApplianceSurfaceDecoration.key(c, circle: true),
                        ),
                        child: Center(
                          child: Text(
                            '+$rest',
                            style: member.text(
                              theme.textTheme.legend.copyWith(color: c.text),
                            ),
                          ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('names', names))
      ..add(IntProperty('max', max, defaultValue: 4));
  }
}

/// What an [ApplianceTag] says about its subject.
enum ApplianceTagTone {
  /// Plain: printed on the plate.
  neutral,

  /// Worth noticing: the signal's text colour, its lamp lit.
  signal,

  /// All well: the ready lamp lit.
  ready,

  /// Wrong or gone: the danger colour, its lamp in red.
  danger,
}

/// A tag: a small label plate stuck to the panel, its text in small
/// capitals; a tone other than [ApplianceTagTone.neutral] lights a lamp
/// on it. It only shows (a chip is the one you press).
///
/// ```dart
/// const ApplianceTag(Text('In stock'), tone: ApplianceTagTone.ready)
/// ```
class ApplianceTag extends StatelessWidget {
  /// A tag reading [label].
  const ApplianceTag(
    this.label, {
    super.key,
    this.tone = ApplianceTagTone.neutral,
    this.style,
  });

  /// Its text: a [Text] printed as a legend, in capitals (said as written),
  /// or any widget as given.
  final Widget label;

  /// What it says about its subject.
  final ApplianceTagTone tone;

  /// Its style, over [ApplianceThemeData.tagStyle].
  ///
  /// `depth` doesn't apply: a tag is printed flat on the panel.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final (ink, lamp) = switch (tone) {
      ApplianceTagTone.neutral => (c.textMuted, null),
      ApplianceTagTone.signal => (c.signalText, c.signal),
      ApplianceTagTone.ready => (c.text, c.ready),
      ApplianceTagTone.danger => (c.danger, c.danger),
    };
    // Said as written: printed capitals would be spelt out letter by
    // letter. Short of room, the words end in an ellipsis.
    final words = applianceTextOf(label);
    final rule = layered.side ?? BorderSide(color: c.hairline);
    return Semantics(
      label: words,
      child: ExcludeSemantics(
        excluding: words != null,
        child: Container(
          constraints: layered.sizeConstraints,
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: ApplianceSpacing.small,
                vertical: ApplianceSpacing.nudge,
              ),
          // A printed plate, half a small key's corner; a style's corners
          // shape it, its rule drawn round them.
          decoration: switch (applianceOuterCorners(
            theme,
            layered,
            theme.radiusSmallKey / 2,
            Directionality.of(context),
          )) {
            null => BoxDecoration(
              color: layered.backgroundColor ?? c.well,
              borderRadius: BorderRadius.circular(theme.radiusSmallKey / 2),
              border: Border.fromBorderSide(rule),
              boxShadow: layered.shadows,
            ),
            final radii => ShapeDecoration(
              color: layered.backgroundColor ?? c.well,
              shape: ApplianceCornerShape(radii, side: rule),
              shadows: layered.shadows,
            ),
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lamp != null) ...[
                // The lamp grows with the words beside it.
                ApplianceLamp(
                  lit: true,
                  size: MediaQuery.textScalerOf(context).scale(6),
                  color: lamp,
                ),
                const SizedBox(width: ApplianceSpacing.tight),
              ],
              Flexible(
                child: applianceSlot(
                  label,
                  layered.text(theme.textTheme.legend.copyWith(color: ink)),
                  (words, style) => Text(
                    upperCaseFor(words, Localizations.maybeLocaleOf(context)),
                    semanticsLabel: words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: style,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
      ..add(EnumProperty<ApplianceTagTone>('tone', tone));
  }
}

/// An image in a frame, with a placeholder until it loads.
///
/// A picture behind a window: sunk in the panel with a thin frame, the
/// picture ([image]) filling it; until it comes, the
/// window's minimum and [placeholder] (a glyph) stand in.
///
/// ```dart
/// const ApplianceMedia(image: AssetImage('assets/kettle.jpg'), semanticLabel: 'A cream kettle', aspectRatio: 4 / 3, placeholder: Icon(LucideIcons.cookingPot))
/// ```
class ApplianceMedia extends StatelessWidget {
  /// A window on [image].
  const ApplianceMedia({
    super.key,
    this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.placeholder,
    this.style,
  });

  /// The picture (a `NetworkImage`, an `AssetImage`); null, the window's
  /// minimum and [placeholder] stand alone.
  final ImageProvider? image;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its width over its height.
  final double aspectRatio;

  /// What stands in until it comes.
  final Widget? placeholder;

  /// Its style, over [ApplianceThemeData.panelStyle]: fill (the well), and
  /// corners or shape (the well's; the picture follows them, a window's
  /// inset in).
  ///
  /// `textStyle` doesn't apply: it shows a picture, no words.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `iconSize`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).panelStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final outer = applianceOuterCorners(
      theme,
      look,
      theme.radiusWell,
      direction,
    );
    final inner = theme.radiusWell - ApplianceMetrics.windowInset;
    final floor = ColoredBox(
      color: c.trough,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: look.iconSize ?? 32, color: c.textDisabled),
          child: placeholder ?? const SizedBox.shrink(),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: ApplianceSurface(
            decoration: look
                .borderOn(
                  ApplianceSurfaceDecoration.well(
                    c,
                    fill: look.backgroundColor ?? c.trough,
                    radius: theme.radiusWell,
                  ),
                )
                .copyWith(borderRadius: outer),
            child: Padding(
              padding:
                  look.padding(direction) ??
                  const EdgeInsets.all(ApplianceMetrics.windowInset),
              // The picture's clip stands concentric with the well's corners,
              // a window's inset in.
              child: ClipRRect(
                borderRadius: BorderRadius.circular(inner),
                clipper: applianceWindowClip(
                  outer,
                  inner,
                  inset: ApplianceMetrics.windowInset,
                  direction: direction,
                ),
                child: _window(floor),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // The picture in the window: [image]'s, else the floor.
  Widget _window(Widget floor) {
    final picture = image;
    if (picture != null) return _picture(picture, floor);
    return floor;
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

/// An empty state: a dark display window with only dashes lit in it, a
/// heading, a line on what goes here, and the key that puts something
/// there.
///
/// ```dart
/// ApplianceEmptyState(title: const Text('Your basket is empty'), message: const Text('Things you add stand here until you check out.'))
/// ```
class ApplianceEmptyState extends StatelessWidget {
  /// An empty state headed [title].
  const ApplianceEmptyState({
    super.key,
    required this.title,
    this.message,
    this.action,
    this.reading = '- - -',
    this.style,
  });

  /// The heading: a [Text] in Appliance's heading surface, or any widget as
  /// given.
  final Widget title;

  /// What goes here.
  final Widget? message;

  /// The key that puts something here.
  final Widget? action;

  /// What the window reads.
  final String reading;

  /// Its style, over [ApplianceThemeData.displayStyle]: fill (the window), foreground and textStyle (the title).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: ApplianceStatePlate(
      reading: reading,
      title: title,
      message: message,
      action: action,
      style: style,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A description list: each term in small capitals over its value, ruled
/// apart, as a rating plate reads; side by side where there is space.
///
/// It stands on the housing as it is, as a page's details do, or on an
/// [AppliancePanel] among other faceplates.
///
/// ```dart
/// const ApplianceDescriptionList(items: [('Capacity', '1.7 litres'), ('Power', '3 kW')])
/// ```
class ApplianceDescriptionList extends StatelessWidget {
  /// Terms and their values.
  const ApplianceDescriptionList({super.key, required this.items, this.style});

  /// The terms and their values, in order.
  final List<(String term, String value)> items;

  /// Its style, over [ApplianceThemeData.listTileStyle]: foreground, textStyle (values).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: the list has no surface,
  /// only rules between its rows.
  ///
  /// Reads only `foreground`, `side`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = RawStyleOf([
      style,
      ApplianceTheme.of(context).listTileStyle,
    ], const {});
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 480;
        final rule = look.side ?? BorderSide(color: c.hairline);
        final valueStyle = look
            .text(t.body)
            .copyWith(color: look.foregroundColor ?? c.text);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (term, value)) in items.indexed)
              Container(
                constraints: look.sizeConstraints,
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      vertical: ApplianceSpacing.medium,
                    ),
                decoration: BoxDecoration(
                  border: i == items.length - 1 ? null : Border(bottom: rule),
                ),
                child: MergeSemantics(
                  child: Flex(
                    direction: wide ? Axis.horizontal : Axis.vertical,
                    crossAxisAlignment: wide
                        ? CrossAxisAlignment.baseline
                        : CrossAxisAlignment.start,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      SizedBox(
                        width: wide ? 180 : null,
                        child: Text(
                          upperCaseFor(
                            term,
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: term,
                          style: t.legend.copyWith(color: c.textMuted),
                        ),
                      ),
                      if (!wide) const SizedBox(height: ApplianceSpacing.nudge),
                      if (wide)
                        Expanded(child: Text(value, style: valueStyle))
                      else
                        Text(value, style: valueStyle),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}
