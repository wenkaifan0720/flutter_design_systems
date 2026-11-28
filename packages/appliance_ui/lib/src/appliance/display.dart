/// Appliance's display parts: [ApplianceAvatar] and [ApplianceAvatarGroup]
/// (round portholes), [ApplianceTag] (a printed rating-plate label),
/// [ApplianceMedia] (a picture behind a window), [ApplianceEmptyState] (a
/// dark display with nothing on it yet) and [ApplianceDescriptionList]
/// (terms and their values, as a rating plate reads).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/host.dart';
import 'package:ui_core/ui_core.dart';

import 'internal/corners.dart';
import 'internal/state_plate.dart';
import 'material.dart';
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
String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final letters = [for (final w in words) w.characters.first.toUpperCase()];
  if (letters.isEmpty) return '';
  if (letters.length == 1) return letters.first;
  return '${letters.first}${letters.last}';
}

/// An avatar: a round porthole sunk in the panel, the person's picture
/// behind it or, until it comes (or when there is none), their initials
/// printed on the porthole's floor.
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
    this.slotId,
    this.size = 40,
    this.style,
  });

  /// Whose: their initials, and their name for a screen reader.
  final String name;

  /// Their picture (a `NetworkImage`, an `AssetImage`); over [slotId] when
  /// both are given. Null with no [slotId] shows the initials.
  final ImageProvider? image;

  /// Their picture's media slot (`assets/media/<slotId>.jpg`); null with no
  /// [image] shows the initials.
  final String? slotId;

  /// Its diameter.
  final double size;

  /// Its style, over [ApplianceThemeData.avatarStyle]. An avatar stays a
  /// round lens, as a lamp does: a style's corners leave it round.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    // Up to 40, the size it takes in a row beside words, it grows with the
    // reader's text size as the words do; a larger one is a portrait and
    // keeps its size. The initials fill the disc at either.
    final side = size <= 40
        ? MediaQuery.textScalerOf(context).scale(size)
        : size;
    final initials = Center(
      child: Text(
        _initials(name),
        textScaler: TextScaler.noScaling,
        style: layered.text(
          theme.textTheme.label.copyWith(
            color: c.printMuted,
            fontSize: side * 0.36,
            height: 1,
          ),
        ),
      ),
    );
    final picture = image;
    final slot = slotId;
    // The ring round the picture: two hairlines on a large one, one on a
    // small one.
    final ring = side >= 40 ? ApplianceSpacing.nudge : ApplianceSpacing.hair;
    return Semantics(
      label: name,
      image: picture != null || slot != null,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: ApplianceSurface(
            face: layered.on(
              ApplianceFace.well(
                c,
                fill: c.trough,
                radius: theme.radiusWell,
              ).copyWith(radius: BorderRadius.circular(side / 2)),
              // An avatar is a disc, as a lamp is round.
              corners: false,
            ),
            child: Padding(
              padding: EdgeInsets.all(ring),
              child: ClipOval(
                child: picture != null
                    ? _picture(picture, initials)
                    : slot != null
                    ? MediaSlotImage(slotId: slot, fallback: initials)
                    : initials,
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
}

/// An avatar group: portholes overlapping in a row, each ringed in the
/// panel's face; past [max], a last one counts the rest.
///
/// ```dart
/// const ApplianceAvatarGroup(names: ['Ada Brook', 'Sam Lee', 'Kit Ward'])
/// ```
class ApplianceAvatarGroup extends StatelessWidget {
  /// Avatars for [names].
  const ApplianceAvatarGroup({
    super.key,
    required this.names,
    this.slotIds = const {},
    this.max = 4,
    this.size = 32,
    this.style,
  }) : assert(max > 1);

  /// Whose, in order.
  final List<String> names;

  /// Their pictures' media slots, by name.
  final Map<String, String> slotIds;

  /// The most portholes, the last counting the rest.
  final int max;

  /// Each one's diameter.
  final double size;

  /// Its style, over [ApplianceThemeData.avatarStyle]: fill (the overflow badge).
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
    final step = size * 0.7;
    final count = shown.length + (over ? 1 : 0);
    Widget ringed(Widget child) => Container(
      padding: const EdgeInsets.all(ApplianceSpacing.nudge),
      decoration: BoxDecoration(
        color: look.fill ?? c.face,
        shape: BoxShape.circle,
      ),
      child: child,
    );
    return Semantics(
      label: names.join(', '),
      child: ExcludeSemantics(
        child: SizedBox(
          height: size + 4,
          width: count == 0 ? 0 : step * (count - 1) + size + 4,
          child: Stack(
            children: [
              for (final (i, name) in shown.indexed)
                PositionedDirectional(
                  start: step * i,
                  child: ringed(
                    ApplianceAvatar(
                      name: name,
                      slotId: slotIds[name],
                      size: size,
                    ),
                  ),
                ),
              if (over)
                PositionedDirectional(
                  start: step * shown.length,
                  child: ringed(
                    SizedBox.square(
                      dimension: size,
                      child: ApplianceSurface(
                        face: ApplianceFace.key(c, circle: true),
                        child: Center(
                          child: Text(
                            '+$rest',
                            style: theme.textTheme.legend.copyWith(
                              color: c.print,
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

  /// Worth noticing: the signal's ink, its lamp lit.
  signal,

  /// All well: the ready lamp lit.
  ready,

  /// Wrong or gone: the danger colour, its lamp lit red.
  danger,
}

/// A tag: a small label plate stuck to the panel, its words in small
/// capitals; a tone other than [ApplianceTagTone.neutral] lights a lamp
/// on it. It only shows (a chip is the one you press).
///
/// ```dart
/// const ApplianceTag('In stock', tone: ApplianceTagTone.ready)
/// ```
class ApplianceTag extends StatelessWidget {
  /// A tag reading [label].
  const ApplianceTag(
    this.label, {
    super.key,
    this.tone = ApplianceTagTone.neutral,
    this.style,
  });

  /// Its words.
  final String label;

  /// What it says about its subject.
  final ApplianceTagTone tone;

  /// Its style, over [ApplianceThemeData.tagStyle].
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final (ink, lamp) = switch (tone) {
      ApplianceTagTone.neutral => (c.printMuted, null),
      ApplianceTagTone.signal => (c.signalInk, c.signal),
      ApplianceTagTone.ready => (c.print, c.ready),
      ApplianceTagTone.danger => (c.danger, c.danger),
    };
    // Said as written: printed capitals would be spelt out letter by
    // letter. Short of room, the words end in an ellipsis.
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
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
              color: layered.fill ?? c.well,
              borderRadius: BorderRadius.circular(theme.radiusSmallKey / 2),
              border: Border.all(color: c.hairline),
            ),
            final radii => ShapeDecoration(
              color: layered.fill ?? c.well,
              shape: ApplianceCornerShape(
                radii,
                side: BorderSide(color: c.hairline),
              ),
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
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: layered.text(
                    theme.textTheme.legend.copyWith(color: ink),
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
      ..add(StringProperty('label', label))
      ..add(EnumProperty<ApplianceTagTone>('tone', tone));
  }
}

/// An image in a frame, with a placeholder until it loads.
///
/// A picture behind a window: sunk in the panel with a thin frame, the
/// picture ([image], or its media slot's) filling it; until it comes, the
/// window's floor and [placeholder] (a glyph) stand in.
///
/// ```dart
/// const ApplianceMedia(slotId: 'kettle', semanticLabel: 'A cream kettle', aspectRatio: 4 / 3)
/// ```
class ApplianceMedia extends StatelessWidget {
  /// A window on [image], or on [slotId]'s picture.
  const ApplianceMedia({
    super.key,
    this.image,
    this.slotId,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.placeholder,
    this.style,
  }) : assert(
         image != null || slotId != null,
         'ApplianceMedia needs an image or a slotId.',
       );

  /// The picture (a `NetworkImage`, an `AssetImage`); over [slotId] when
  /// both are given.
  final ImageProvider? image;

  /// The picture's media slot (`assets/media/<slotId>.jpg`), when there is
  /// no [image].
  final String? slotId;

  /// What it shows, for a screen reader.
  final String semanticLabel;

  /// Its width over its height.
  final double aspectRatio;

  /// What stands in until it comes.
  final Widget? placeholder;

  /// Its style, over [ApplianceThemeData.panelStyle]: fill (the well), and
  /// corners or shape (the well's; the picture follows them, a window's
  /// inset in).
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
          data: IconThemeData(size: 32, color: c.printDisabled),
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
            face: ApplianceFace.well(
              c,
              fill: look.fill ?? c.trough,
              radius: theme.radiusWell,
            ).copyWith(borderRadius: outer),
            child: Padding(
              padding: const EdgeInsets.all(ApplianceMetrics.windowInset),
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
                child: image != null
                    ? _picture(image!, floor)
                    : MediaSlotImage(slotId: slotId!, fallback: floor),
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
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('slotId', slotId, defaultValue: null))
      ..add(DoubleProperty('aspectRatio', aspectRatio));
  }
}

/// An empty state: a dark display window with only dashes lit in it, a
/// heading, a line on what goes here, and the key that puts something
/// there.
///
/// ```dart
/// ApplianceEmptyState(title: 'Your basket is empty', message: 'Things you add stand here until you check out.')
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

  /// The heading.
  final String title;

  /// What goes here.
  final String? message;

  /// The key that puts something here.
  final Widget? action;

  /// What the window reads.
  final String reading;

  /// Its style, over [ApplianceThemeData.displayStyle]: fill (the window), foreground and textStyle (the title).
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
    properties.add(StringProperty('title', title));
  }
}

/// A description list: each term in small capitals over its value, ruled
/// apart, as a rating plate reads; side by side where there is room.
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (term, value)) in items.indexed)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: ApplianceSpacing.medium,
                ),
                decoration: BoxDecoration(
                  border: i == items.length - 1
                      ? null
                      : Border(bottom: BorderSide(color: c.hairline)),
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
                          term.toUpperCase(),
                          style: t.legend.copyWith(color: c.printMuted),
                        ),
                      ),
                      if (!wide) const SizedBox(height: ApplianceSpacing.nudge),
                      if (wide)
                        Expanded(
                          child: Text(
                            value,
                            style: t.body.copyWith(color: c.print),
                          ),
                        )
                      else
                        Text(
                          value,
                          style: look
                              .text(t.body)
                              .copyWith(color: look.foreground ?? c.print),
                        ),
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
