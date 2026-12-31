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

/// What a [PixelBanner] or a [PixelStatusView] means, which gives it its colour
/// and its icon.
///
/// {@category Feedback}
enum PixelTone {
  /// Information.
  info,

  /// A success; green.
  success,

  /// A warning.
  warning,

  /// An error.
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

/// A message that stays on the page until it is dismissed, with an icon for its
/// tone and [actions].
///
/// A screen reader reads it when it appears.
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
  /// A banner with [message].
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

  /// The text.
  final Widget message;

  /// The title.
  final Widget? title;

  /// What it means, which gives it its colour and its icon.
  final PixelTone tone;

  /// The icon; the tone's when null.
  final PixelIconData? icon;

  /// Buttons at the end, or below the text when there is little space.
  final List<Widget> actions;

  /// Called when its close button is pressed; null shows no button.
  final VoidCallback? onDismiss;

  /// Its style, over [PixelThemeData.bannerStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `corners`,
  /// `padding`, `textStyle` and `slots`.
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
              effects: look.relief(theme.relief),
              ramp: ramp,
              corner: look.cornerSteps(
                PixelCorners.small,
                height: canvas.height,
              ),
              raised: false,
              edge: look.sideColor,
            )
            ..startRect(2, 2, 3, canvas.height - 4, toneRamp.face);
          if (look.relief(theme.relief).bevels) {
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
                  Expanded(child: words),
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
                      semanticLabel: RawWidgetsLocalizations.of(context)
                          .closeButtonLabel,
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

/// A placeholder for content that is loading. With Reduce Motion on, it stands
/// still.
///
/// ```dart
/// const PixelSkeleton(width: 80, height: 8, semanticLabel: 'Loading')
/// ```
///
/// {@category Feedback}
class PixelSkeleton extends StatelessWidget {
  /// A placeholder of [width] by [height] art pixels.
  const PixelSkeleton({
    super.key,
    this.width,
    this.height = 8,
    this.semanticLabel,
    this.style,
  }) : circle = false;

  /// A placeholder for a line of text.
  const PixelSkeleton.text({
    super.key,
    this.width,
    this.semanticLabel,
    this.style,
  }) : height = 6,
       circle = false;

  /// A placeholder for an avatar: a circle [size] art pixels wide.
  const PixelSkeleton.circle({
    super.key,
    int size = 20,
    this.semanticLabel,
    this.style,
  }) : width = size,
       height = size,
       circle = true;

  /// The width in art pixels; null fills the space, or is 80 in a [Row].
  final int? width;

  /// The height in art pixels.
  final int height;

  /// Whether it is a circle.
  final bool circle;

  /// The name for a screen reader, such as "Loading tasks"; null for none. In a
  /// group, name only one.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor` and `corners`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.skeletonStyle], const {});
    final base =
        look.backgroundColor ??
        Color.lerp(c.background, c.textFaint, c.isDark ? 0.5 : 0.35)!;
    final band = look.words(c.surface.light);
    final wide = width;
    final moves = !PixelMotion.reducedIn(context);
    Widget block = RawLoopBuilder(
      time: PixelMotion.standard.frames(8) * 2,
      steps: 8,
      running: moves,
      builder: (context, run, child) => PixelPaint(
        painter: (canvas) {
          final shape = PixelShape.box(
            canvas.width,
            canvas.height,
            circle
                ? PixelCorners.circle(canvas.height)
                : look.cornerSteps(PixelCorners.small, height: canvas.height),
          );
          canvas.shape(shape, base);
          if (moves) {
            final frame = (run * 8).round();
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
        child: child,
      ),
      child: LimitedBox(
        maxWidth: grid.art(wide ?? 80),
        child: SizedBox(
          width: wide == null ? double.infinity : grid.art(wide),
          height: grid.art(height),
        ),
      ),
    );
    final said = semanticLabel;
    block = said == null
        ? ExcludeSemantics(child: block)
        : Semantics(label: said, container: true, child: block);
    return block;
  }
}

/// A page or a panel without content: it says why, and what the user can do.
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
  /// A view with [title].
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

  /// The title.
  final Widget title;

  /// What to do about it.
  final Widget? message;

  /// The icon; that of the [tone] when null. Without both there is none.
  final PixelIconData? icon;

  /// What it means, which gives the icon its colour; null for grey.
  final PixelTone? tone;

  /// The buttons, in order.
  final List<Widget> actions;

  /// Whether it is smaller, such as for a card.
  final bool compact;

  /// Its style, over [PixelThemeData.statusViewStyle].
  ///
  /// Uses only `foregroundColor`, `iconColor`, `padding`, `textStyle` and
  /// `slots`.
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
                effects: look.relief(theme.relief),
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
