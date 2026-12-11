import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';

/// What a [PixelBanner] or a [PixelStatusView] is about: its colour and its
/// glyph.
///
/// {@category Feedback}
enum PixelTone {
  /// For your information.
  info,

  /// It went well.
  success,

  /// Take care.
  warning,

  /// It went wrong.
  danger,
}

PixelRamp _toneRamp(PixelColors c, PixelTone tone) => switch (tone) {
  PixelTone.info => c.info,
  PixelTone.success => c.success,
  PixelTone.warning => c.warning,
  PixelTone.danger => c.danger,
};

PixelIconData _toneIcon(PixelTone tone) => switch (tone) {
  PixelTone.info => PixelIcons.info,
  PixelTone.success => PixelIcons.success,
  PixelTone.warning => PixelIcons.warning,
  PixelTone.danger => PixelIcons.error,
};

/// A message across the top of a page or a section: a window with a stripe
/// and a glyph in its tone's colour, a title, words, and actions at its
/// end. It stays until dismissed; a screen reader hears it when it shows.
///
/// ```dart
/// PixelBanner(
///   tone: PixelTone.warning,
///   title: const Text('Offline'),
///   message: const Text('Changes are kept here until you are back.'),
///   onDismiss: hide,
/// )
/// ```
///
/// {@category Feedback}
class PixelBanner extends StatelessWidget {
  /// A banner reading [message].
  const PixelBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = PixelTone.info,
    this.icon,
    this.actions = const [],
    this.onDismiss,
    this.style,
  });

  /// Its words.
  final Widget message;

  /// A line over the words.
  final Widget? title;

  /// What it is about.
  final PixelTone tone;

  /// Its glyph; the tone's when null.
  final PixelIconData? icon;

  /// Buttons at its end, under the words when the banner is narrow.
  final List<Widget> actions;

  /// Shows a close key that calls this.
  final VoidCallback? onDismiss;

  /// Overrides, over [PixelThemeData.bannerStyle]: its face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its words
  /// (`foregroundColor`, `textStyle`), its outline (`sideColor`), its
  /// corners (`corners`) and its room (`padding`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `corners`, `padding`, `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.bannerStyle], const {});
    final ramp = look.ramp(c.surface);
    final toneRamp = _toneRamp(c, tone);
    final ink = look.words(ramp.onFace);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelInsetsFor(Directionality.of(context), 9, 4, 4, 4);
    final heading = title;
    final dismiss = onDismiss;
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (heading != null)
          pixelLabel(
            heading,
            style: theme.textTheme.label,
            color: ink,
            maxLines: 2,
          ),
        pixelLabel(
          message,
          style: look.text(theme.textTheme.body),
          color: heading == null ? ink : c.textMuted,
          maxLines: null,
        ),
      ],
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: PixelPaint(
        painter: (canvas) {
          canvas
            ..window(
              colors: c,
              effects: theme.effects,
              ramp: ramp,
              corner: look.cornerSteps(
                PixelCorners.small,
                height: canvas.height,
              ),
              raised: false,
              edge: look.sideColor,
            )
            ..startRect(2, 2, 3, canvas.height - 4, toneRamp.face);
          if (theme.effects.bevels) {
            canvas.startRect(2, 2, 1, canvas.height - 4, toneRamp.light);
          }
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            room.left * u,
            room.top * u,
            room.right * u,
            room.bottom * u,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Keys go under the words when beside them they would starve
              // the words: a narrow banner, or large text (fifteen ems).
              final em = theme.textTheme.body.fontSize ?? 14;
              final narrow =
                  actions.isNotEmpty && constraints.maxWidth < 15 * em;
              final keys = Wrap(
                spacing: grid.art(3),
                runSpacing: grid.art(3),
                children: actions,
              );
              final first = heading == null
                  ? look.text(theme.textTheme.body)
                  : theme.textTheme.label;
              final row = Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  pixelFirstLine(
                    context,
                    first,
                    PixelIcon(
                      icon ?? _toneIcon(tone),
                      color: c.isDark ? toneRamp.light : toneRamp.shade,
                    ),
                  ),
                  const PixelGapX(4),
                  Expanded(
                    child: words,
                  ),
                  if (!narrow && actions.isNotEmpty) ...[
                    const PixelGapX(4),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: grid.floorExtent(constraints.maxWidth * 0.6),
                      ),
                      child: keys,
                    ),
                  ],
                  if (dismiss != null) ...[
                    const PixelGapX(3),
                    PixelIconButton(
                      icon: const PixelIcon(PixelIcons.close),
                      semanticLabel: RawWidgetsLocalizations.of(
                        context,
                      ).closeButtonLabel,
                      onPressed: dismiss,
                    ),
                  ],
                ],
              );
              if (!narrow) return row;
              // Under the words, level with them, the dismiss key's room
              // theirs too.
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  row,
                  const PixelGapY(4),
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: grid.art(PixelIcons.info.width + 4),
                    ),
                    child: keys,
                  ),
                  const PixelGapY(2),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<PixelTone>('tone', tone));
  }
}

/// A stand-in for what is still loading: a dithered block the size of the
/// thing to come, with a brighter band stepping across it eight frames a
/// pass (still under Reduce Motion). Give one of a group a [semanticLabel]
/// ("Loading tasks"); the rest say nothing.
///
/// ```dart
/// const PixelSkeleton(width: 80, height: 8, semanticLabel: 'Loading')
/// ```
///
/// {@category Feedback}
class PixelSkeleton extends StatefulWidget {
  /// A block [width] by [height] art pixels; a null [width] fills the
  /// room.
  const PixelSkeleton({
    super.key,
    this.width,
    this.height = 8,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A line of text's stand-in.
  const PixelSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 6,
       circle = false;

  /// A disc [size] art pixels across (an avatar's stand-in).
  const PixelSkeleton.circle({
    super.key,
    int size = 20,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       circle = true;

  /// Its width in art pixels; null fills the room.
  final int? width;

  /// Its height in art pixels.
  final int height;

  /// Whether it is a disc.
  final bool circle;

  /// What a screen reader says for it; null says nothing.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.skeletonStyle]: its dither
  /// (`backgroundColor`), the band that crosses it (`foregroundColor`) and
  /// its corners (`corners`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor` and `corners`.
  final PixelStyle? style;

  @override
  State<PixelSkeleton> createState() => _PixelSkeletonState();
}

class _PixelSkeletonState extends State<PixelSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: PixelMotion.standard.frames(8) * 2,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final running = !PixelMotion.reducedIn(context);
    if (running && !_run.isAnimating) {
      _run.repeat();
    } else if (!running && _run.isAnimating) {
      _run.stop();
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([widget.style, theme.skeletonStyle], const {});
    final base =
        look.backgroundColor ??
        Color.lerp(c.background, c.textFaint, c.isDark ? 0.5 : 0.35)!;
    final band = look.words(c.surface.light);
    final wide = widget.width;
    Widget block = PixelPaint(
      repaint: _run,
      painter: (canvas) {
        final shape = PixelShape.box(
          canvas.width,
          canvas.height,
          widget.circle
              ? PixelCorners.circle(canvas.height)
              : look.cornerSteps(PixelCorners.small, height: canvas.height),
        );
        canvas.shape(shape, base);
        if (_run.isAnimating) {
          final frame = (_run.value * 8).floor() % 8;
          final w = (canvas.width / 4).ceil().clamp(2, 12);
          final at = frame * (canvas.width + w) ~/ 8 - w;
          final x0 = at.clamp(0, canvas.width);
          final x1 = (at + w).clamp(0, canvas.width);
          if (x1 > x0) {
            final lo = canvas.rtl ? canvas.width - x1 : x0;
            final hi = lo + x1 - x0;
            canvas.ditherShape(
              PixelShape(
                shape.width,
                shape.height,
                [for (final start in shape.starts) start.clamp(lo, hi)],
                [for (final end in shape.ends) end.clamp(lo, hi)],
              ),
              band,
              2,
            );
          }
        }
      },
      child: SizedBox(
        width: wide == null ? double.infinity : grid.art(wide),
        height: grid.art(widget.height),
      ),
    );
    final said = widget.semanticLabel;
    block = said == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: said, container: true, child: block);
    return block;
  }
}

/// A whole area's state when it has nothing to show: empty, failed,
/// offline, done. A glyph in a sunken disc, a title, words under it and
/// actions; a screen reader hears the title as a heading.
///
/// ```dart
/// PixelStatusView(
///   icon: PixelIcons.tasks,
///   title: const Text('No tasks yet'),
///   message: const Text('Add one to start your day.'),
///   actions: [PixelButton(onPressed: add, child: const Text('Add a task'))],
/// )
/// ```
///
/// {@category Feedback}
class PixelStatusView extends StatelessWidget {
  /// A status reading [title].
  const PixelStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.tone,
    this.actions = const [],
    this.compact = false,
    this.style,
  });

  /// What happened, in a few words.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// Its glyph; the [tone]'s when null, none when both are.
  final PixelIconData? icon;

  /// Colours the glyph (a failure in danger, a success in success); null
  /// keeps it quiet.
  final PixelTone? tone;

  /// Buttons under the words.
  final List<Widget> actions;

  /// Whether it sits in a small place (a card, a list): a smaller glyph
  /// and title.
  final bool compact;

  /// Overrides, over [PixelThemeData.statusViewStyle]: the title
  /// (`foregroundColor`, `textStyle`), the glyph (`iconColor`) and its
  /// room (`padding`).
  ///
  /// Reads only `foregroundColor`, `iconColor`, `padding` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.statusViewStyle], const {});
    final kind = tone;
    final glyph = icon ?? (kind == null ? null : _toneIcon(kind));
    final ramp = kind == null ? null : _toneRamp(c, kind);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 6, top: 6, right: 6, bottom: 6);
    final more = message;
    // One pixel size throughout: the glyph is never scaled up.
    final disc = compact ? 16 : 22;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        room.left * u,
        room.top * u,
        room.right * u,
        room.bottom * u,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            PixelPaint(
              size: (disc, disc),
              painter: (canvas) => canvas.well(
                colors: c,
                effects: theme.effects,
                corner: PixelCorners.circle(disc),
              ),
              child: Center(
                child: PixelIcon(
                  glyph,
                  color: look.glyph(
                    ramp == null
                        ? c.textMuted
                        : (c.isDark ? ramp.light : ramp.shade),
                  ),
                ),
              ),
            ),
            PixelGapY(compact ? 4 : 6),
          ],
          Semantics(
            header: true,
            child: pixelLabel(
              title,
              style: look.text(
                compact ? theme.textTheme.label : theme.textTheme.title,
              ),
              color: look.words(c.text),
              maxLines: 3,
              alignment: Alignment.center,
            ),
          ),
          if (more != null) ...[
            const PixelGapY(2),
            DefaultTextStyle.merge(
              textAlign: TextAlign.center,
              child: pixelLabel(
                more,
                style: theme.textTheme.body,
                color: c.textMuted,
                maxLines: null,
                alignment: Alignment.center,
              ),
            ),
          ],
          if (actions.isNotEmpty) ...[
            PixelGapY(compact ? 4 : 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: grid.art(3),
              runSpacing: grid.art(3),
              children: actions,
            ),
          ],
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<PixelTone?>('tone', tone, defaultValue: null))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}
