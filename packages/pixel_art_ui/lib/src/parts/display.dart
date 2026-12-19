import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'containers.dart';
import 'focus.dart';
import 'kit.dart';
import 'localizations.dart';

/// A scroll view with Pixel's scroll bar: a sunken track and a raised
/// thumb that a drag moves; a press on the track pages. The area is a tab
/// stop, so the arrows, Page Up and Page Down scroll it.
///
/// [child] must scroll with [controller].
///
/// ```dart
/// PixelScrollArea(
///   controller: scroll,
///   child: SingleChildScrollView(controller: scroll, child: const Text('Terms')),
/// )
/// ```
///
/// {@category Containers}
class PixelScrollArea extends StatelessWidget {
  /// [child] with a scroll bar along [axis].
  const PixelScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.alwaysShown = true,
    this.focusable = true,
    this.semanticLabel,
    this.style,
  });

  /// The scroll view's controller.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// Whether the bar shows while nothing scrolls. A pixel bar does not
  /// fade: it is there or it is not.
  final bool alwaysShown;

  /// Whether the area is a tab stop.
  final bool focusable;

  /// What a screen reader calls the area.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.scrollAreaStyle], for the thumb's
  /// state: its face (`backgroundColor`, or a whole `PixelStyleSlots.ramp`)
  /// and its outline (`sideColor`).
  ///
  /// Reads only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.scrollAreaStyle];
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: grid.art(6),
      minThumbLength: grid.art(10),
      visibility: alwaysShown
          ? RawScrollbarVisibility.always
          : RawScrollbarVisibility.auto,
      timeToFade: Duration.zero,
      focusable: focusable,
      semanticLabel: semanticLabel,
      step: grid.art(20),
      frameBuilder: (context, states, area) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: area,
      ),
      trackBuilder: (context, thumb) => PixelPaint(
        painter: (canvas) {
          if (!thumb.visible) return;
          canvas.well(
            colors: c,
            effects: theme.effects,
            corner: PixelCorners.small,
          );
        },
      ),
      thumbBuilder: (context, thumb) {
        final look = PixelStyleOf(layers, thumb.states);
        final ramp = look.ramp(c.key);
        final held =
            thumb.states.contains(WidgetState.pressed) ||
            thumb.states.contains(WidgetState.dragged);
        final hovered = thumb.states.contains(WidgetState.hovered);
        return PixelPaint(
          painter: (canvas) {
            if (!thumb.visible) return;
            final s = PixelShape.box(
              canvas.width,
              canvas.height,
              PixelCorners.small,
            );
            canvas.shape(
              s,
              held
                  ? ramp.shade
                  : (hovered
                        ? Color.lerp(ramp.face, ramp.light, 0.5)!
                        : ramp.face),
            );
            if (theme.effects.bevels && !held) {
              final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
              canvas
                ..runs(light, ramp.light)
                ..runs(shade, ramp.shade);
            }
            canvas.runs(s.outline(), look.outline(ramp.edge));
          },
        );
      },
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two panes and a divider a drag moves: a dotted rule with a grip. The
/// divider is a tab stop: the arrows move it, Enter folds the first pane
/// away and brings it back; under a pointer or a drag it turns the fill
/// colour.
///
/// ```dart
/// PixelSplitView(first: const Folders(), second: const Notes())
/// ```
///
/// {@category Containers}
class PixelSplitView extends StatefulWidget {
  /// [first] and [second], split along [axis].
  const PixelSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.style,
  });

  /// The first pane (the start side, or the top).
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Side by side or stacked.
  final Axis axis;

  /// The first pane's share, when the caller keeps it.
  final double? fraction;

  /// Where a view that keeps its own share starts.
  final double initialFraction;

  /// Called with the new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second pane's least extent.
  final double minSecond;

  /// What a screen reader calls the divider.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.splitViewStyle], for the divider's
  /// state: its rule (`sideColor`) and its grip (`foregroundColor`).
  ///
  /// Reads only `sideColor` and `foregroundColor`.
  final PixelStyle? style;

  @override
  State<PixelSplitView> createState() => _PixelSplitViewState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

class _PixelSplitViewState extends State<PixelSplitView> {
  late double _fraction = widget.initialFraction;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [widget.style, theme.splitViewStyle];
    final thick = grid.art(5);
    return LayoutBuilder(
      builder: (context, box) {
        // The first pane takes a whole number of art pixels.
        final room =
            (widget.axis == Axis.horizontal ? box.maxWidth : box.maxHeight) -
            thick;
        final share = widget.fraction ?? _fraction;
        final snapped = room.isFinite && room > 0
            ? (grid.art(grid.round(room * share)) / room).clamp(0.0, 1.0)
            : share;
        return RawSplitView(
          first: widget.first,
          second: widget.second,
          axis: widget.axis,
          fraction: snapped,
          onChanged: (value) {
            if (widget.fraction == null) setState(() => _fraction = value);
            widget.onChanged?.call(value);
          },
          minFirst: widget.minFirst,
          minSecond: widget.minSecond,
          semanticLabel: widget.semanticLabel,
          dividerThickness: thick,
          hitExtent: grid.art(12),
          dividerBuilder: (context, states, axis) {
            final look = PixelStyleOf(layers, states);
            final lit =
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged);
            final rule = look.outline(lit ? c.linkText : c.textFaint);
            final grip = look.words(lit ? c.linkText : c.textMuted);
            return PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              gap: 0,
              child: PixelPaint(
                painter: (canvas) {
                  final w = canvas.width, h = canvas.height;
                  if (axis == Axis.horizontal) {
                    final y = h ~/ 2 - 5;
                    canvas
                      ..dotsDown(w ~/ 2, 0, y - 1, rule)
                      ..dotsDown(
                        w ~/ 2,
                        y + 12 + (y.isEven ? 0 : 1),
                        h - y - 12 - (y.isEven ? 0 : 1),
                        rule,
                      );
                    for (var i = 0; i < 3; i++) {
                      canvas.rect(w ~/ 2 - 1, y + 1 + i * 4, 3, 1, grip);
                    }
                  } else {
                    final x = w ~/ 2 - 5;
                    canvas
                      ..dots(0, h ~/ 2, x - 1, rule)
                      ..dots(
                        x + 12 + (x.isEven ? 0 : 1),
                        h ~/ 2,
                        w - x - 12 - (x.isEven ? 0 : 1),
                        rule,
                      );
                    for (var i = 0; i < 3; i++) {
                      canvas.rect(x + 1 + i * 4, h ~/ 2 - 1, 1, 3, grip);
                    }
                  }
                },
                child: const SizedBox.expand(),
              ),
            );
          },
        );
      },
    );
  }
}

/// Turns a [PixelCarousel] from outside.
///
/// {@category Containers}
typedef PixelCarouselController = RawCarouselController;

/// Slides in a sunken frame, turned by a swipe, the arrow keys, or the two
/// arrow keys under it; square pips between them show which slide is up
/// and go to one on a press. Slides step across in four frames (at once
/// under Reduce Motion).
///
/// ```dart
/// PixelCarousel(
///   itemCount: 3,
///   itemBuilder: (context, index) => Center(child: Text('Slide ${index + 1}')),
/// )
/// ```
///
/// {@category Containers}
class PixelCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const PixelCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.controller,
    this.initialPage = 0,
    this.aspectRatio = 16 / 9,
    this.loop = false,
    this.autoplayInterval,
    this.onPageChanged,
    this.semanticLabel,
    this.showControls = true,
    this.style,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Turns it from outside.
  final PixelCarouselController? controller;

  /// The slide it starts on.
  final int initialPage;

  /// The frame's width over its height.
  final double aspectRatio;

  /// Whether the last slide turns on to the first.
  final bool loop;

  /// How long each slide stays when it plays by itself; null: it does not.
  final Duration? autoplayInterval;

  /// Called with the slide shown.
  final ValueChanged<int>? onPageChanged;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Whether the arrows and pips show under the frame.
  final bool showControls;

  /// Overrides, over [PixelThemeData.carouselStyle]: the frame's outline
  /// (`sideColor`), its corners (`corners`) and the lit pip
  /// (`foregroundColor`).
  ///
  /// Reads only `sideColor`, `corners` and `foregroundColor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.carouselStyle], const {});
    final words = RawWidgetsLocalizations.of(context);
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      controller: controller,
      initialPage: initialPage,
      loop: loop,
      autoplayInterval: autoplayInterval,
      onPageChanged: onPageChanged,
      semanticLabel: semanticLabel,
      motion: theme.motion.travel(4),
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelFocusMark(
            shown: controls.focused,
            child: PixelPaint(
              painter: (canvas) => canvas.well(
                colors: c,
                effects: theme.effects,
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                edge: look.sideColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(2 * u),
                child: _ArtAspect(ratio: aspectRatio, child: viewport),
              ),
            ),
          ),
          if (showControls) ...[
            const PixelGapY(3),
            // The keys and dots wrap where a narrow width can't hold them.
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PixelIconButton(
                  icon: const PixelIcon(PixelIcons.chevronStart),
                  semanticLabel: words.previousPageTooltip,
                  onPressed: controls.previous,
                ),
                const PixelGapX(4),
                for (var i = 0; i < controls.count; i++)
                  RawButton(
                    onPressed: () => controls.goToPage(i),
                    semanticLabel: words.carouselSlideLabel(i, controls.count),
                    selected: i == controls.page,
                    mouseCursor: const WidgetStateMouseCursor.resolveWith(
                      pixelClickCursor,
                    ),
                    builder: (context, states, _) {
                      final on = i == controls.page;
                      final lit = states.contains(WidgetState.hovered);
                      return RawTapTargetPadding(
                        child: PixelFocusMark(
                          shown: states.contains(WidgetState.focused),
                          gap: -1,
                          child: PixelPaint(
                            size: (10, 12),
                            painter: (canvas) {
                              final s = PixelShape.box(
                                6,
                                6,
                                PixelCorners.small,
                              );
                              canvas.shape(
                                s,
                                on
                                    ? look.words(c.fill.face)
                                    : (lit ? c.well.light : c.well.face),
                                dx: 2,
                                dy: 3,
                              );
                              canvas.runs(
                                s.outline(),
                                on ? c.fill.edge : c.well.edge,
                                dx: 2,
                                dy: 3,
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                const PixelGapX(4),
                PixelIconButton(
                  icon: const PixelIcon(PixelIcons.chevronEnd),
                  semanticLabel: words.nextPageTooltip,
                  onPressed: controls.next,
                ),
                if (controls.togglePlay case final toggle?) ...[
                  const PixelGapX(4),
                  PixelIconButton(
                    icon: PixelIcon(
                      controls.playing ? PixelIcons.pause : PixelIcons.play,
                    ),
                    semanticLabel: controls.playing
                        ? PixelLocalizations.of(context).pauseLabel
                        : PixelLocalizations.of(context).playLabel,
                    onPressed: toggle,
                  ),
                ],
              ],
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
      ..add(IntProperty('itemCount', itemCount))
      ..add(FlagProperty('loop', value: loop, ifTrue: 'loops'));
  }
}

// [child] at [ratio] (width over height), its height a whole number of art
// pixels.
class _ArtAspect extends StatelessWidget {
  const _ArtAspect({required this.ratio, required this.child});

  final double ratio;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        height: grid.art(grid.round(constraints.maxWidth / ratio)),
        child: child,
      ),
    );
  }
}

/// How far an entry of a [PixelTimeline] has come.
///
/// {@category Containers}
enum PixelTimelineStatus {
  /// Over: its gem is filled, its line whole.
  done,

  /// Now: its gem is in the fill colour.
  current,

  /// To come: an empty socket on a dotted line.
  upcoming,
}

/// One entry of a [PixelTimeline].
///
/// {@category Containers}
@immutable
class PixelTimelineEntry {
  /// An entry reading [title].
  const PixelTimelineEntry({
    required this.title,
    this.subtitle,
    this.time,
    this.status = PixelTimelineStatus.done,
    this.child,
  });

  /// Its words.
  final String title;

  /// Words under the title.
  final String? subtitle;

  /// When, at the title's end, or under the title where both do not fit on
  /// its line.
  final String? time;

  /// How far it has come.
  final PixelTimelineStatus status;

  /// More under its words (a card, a picture).
  final Widget? child;
}

/// Events down a line: a gem for each, whole line between those that are
/// over, dotted toward those to come. A screen reader hears a list.
///
/// ```dart
/// PixelTimeline(entries: const [
///   PixelTimelineEntry(title: 'Sketch', time: '09:00'),
///   PixelTimelineEntry(title: 'Ink', status: PixelTimelineStatus.current),
///   PixelTimelineEntry(title: 'Print', status: PixelTimelineStatus.upcoming),
/// ])
/// ```
///
/// {@category Containers}
class PixelTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const PixelTimeline({super.key, required this.entries, this.style});

  /// The events, first to last.
  final List<PixelTimelineEntry> entries;

  /// Overrides, over [PixelThemeData.timelineStyle]: the gems' face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the line
  /// (`sideColor`) and the titles (`foregroundColor`, `textStyle`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final look = PixelStyleOf([style, theme.timelineStyle], const {});
    final ramp = look.ramp(c.fill);
    final line = look.outline(c.edge);
    return Semantics(
      role: SemanticsRole.list,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            Semantics(
              role: SemanticsRole.listItem,
              container: true,
              child: PixelPaint(
                painter: (canvas) {
                  // The gem sits 3 pixels down, 9 across; the line runs
                  // from under it to the next entry's gem.
                  const x = 4;
                  if (i < entries.length - 1) {
                    final next = entries[i + 1].status;
                    if (next == PixelTimelineStatus.upcoming) {
                      canvas.dotsDown(
                        canvas.rtl ? canvas.width - x - 1 : x,
                        13,
                        canvas.height - 10,
                        c.textFaint,
                      );
                    } else {
                      canvas.startRect(x, 12, 1, canvas.height - 9, line);
                    }
                  }
                  final gem = PixelShape.box(9, 9, PixelCorners.medium);
                  final gx = canvas.rtl ? canvas.width - 9 : 0;
                  switch (entry.status) {
                    case PixelTimelineStatus.upcoming:
                      canvas
                        ..shape(gem, c.well.face, dx: gx, dy: 3)
                        ..runs(gem.outline(), c.textFaint, dx: gx, dy: 3);
                    case PixelTimelineStatus.current:
                      canvas
                        ..shape(gem, ramp.face, dx: gx, dy: 3)
                        ..runs(gem.outline(), ramp.edge, dx: gx, dy: 3)
                        ..rect(gx + 3, 5, 2, 1, ramp.light)
                        ..rect(gx + 2, 6, 1, 2, ramp.light);
                    case PixelTimelineStatus.done:
                      canvas
                        ..shape(gem, c.key.shade, dx: gx, dy: 3)
                        ..runs(gem.outline(), line, dx: gx, dy: 3);
                      canvas.bitmap(_tick, gx + 2, 6, line);
                  }
                },
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    14 * u,
                    u,
                    0,
                    (i < entries.length - 1 ? 6 : 1) * u,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // The time at the title's end while both fit on its line,
                      // else on a line of its own under it.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: PixelGrid.of(context).art(3),
                        children: [
                          pixelLabel(
                            Text(entry.title),
                            style: look.text(theme.textTheme.label),
                            color: entry.status == PixelTimelineStatus.upcoming
                                ? c.textMuted
                                : look.words(c.text),
                            maxLines: 2,
                          ),
                          if (entry.time case final time?)
                            pixelLabel(
                              Text(time),
                              style: theme.textTheme.caption,
                              color: c.textMuted,
                              // Read whole: on a line of its own it wraps,
                              // where a title is cut.
                              maxLines: null,
                            ),
                        ],
                      ),
                      if (entry.subtitle case final sub?)
                        pixelLabel(
                          Text(sub),
                          style: theme.textTheme.caption,
                          color: c.textMuted,
                          maxLines: 3,
                        ),
                      if (entry.child case final more?) ...[
                        const PixelGapY(3),
                        more,
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static final PixelBitmap _tick = PixelBitmap(const [
    '....#',
    '#..#.',
    '.##..',
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// Avatars overlapping in a row, the first on top; past [max], a disc that
/// counts the rest.
///
/// ```dart
/// PixelAvatarGroup(max: 3, semanticLabel: 'Five people', children: const [
///   PixelAvatar(initials: 'MR'), PixelAvatar(initials: 'JO', tone: 1),
/// ])
/// ```
///
/// {@category Containers}
class PixelAvatarGroup extends StatelessWidget {
  /// [children] overlapping by [overlap] art pixels.
  const PixelAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.overlap = 4,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// The avatars: usually [PixelAvatar]s of one size.
  final List<Widget> children;

  /// The most shown before a count stands for the rest; null: all.
  final int? max;

  /// The art pixels each covers of the one before.
  final int overlap;

  /// The count disc's size in art pixels: the avatars'.
  final int size;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.avatarStyle]: the count disc's face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`) and its figure
  /// (`foregroundColor`, `textStyle`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `textStyle` and
  /// `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.avatarStyle], const {});
    final most = max;
    final shown = most == null || children.length <= most
        ? children
        : children.sublist(0, most);
    final rest = children.length - shown.length;
    final ramp = look.ramp(c.key);
    final items = <Widget>[
      ...shown,
      if (rest > 0)
        PixelPaint(
          size: (size, size),
          painter: (canvas) {
            final s = PixelShape.box(size, size, PixelCorners.circle(size));
            canvas
              ..shape(s, ramp.face)
              ..runs(s.outline(), ramp.edge);
          },
          child: Center(
            child: pixelLabel(
              Text('+$rest'),
              style: look.text(theme.textTheme.caption),
              color: look.words(ramp.onFace),
              alignment: Alignment.center,
            ),
          ),
        ),
    ];
    // Laid out last to first so the first paints on top.
    return Semantics(
      label: semanticLabel,
      container: true,
      child: ExcludeSemantics(
        excluding: semanticLabel != null,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: Directionality.of(context) == TextDirection.rtl
              ? TextDirection.ltr
              : TextDirection.rtl,
          children: [
            for (final (i, item) in items.reversed.indexed)
              if (i == 0)
                item
              else
                _Overlap(by: grid.art(overlap), child: item),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('max', max, defaultValue: null));
  }
}

// A box [by] narrower than its child, which paints over what comes after
// it in the row.
class _Overlap extends SingleChildRenderObjectWidget {
  const _Overlap({required this.by, super.child});

  final double by;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOverlap(by, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderOverlap renderObject) {
    renderObject
      ..by = by
      ..direction = Directionality.of(context);
  }
}

class _RenderOverlap extends RenderShiftedBox {
  _RenderOverlap(this._by, this._direction) : super(null);

  double _by;
  set by(double value) {
    if (value == _by) return;
    _by = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final box = child;
    if (box == null) {
      size = constraints.smallest;
      return;
    }
    box.layout(constraints.loosen(), parentUsesSize: true);
    final cut = _by.clamp(0.0, box.size.width);
    size = constraints.constrain(Size(box.size.width - cut, box.size.height));
    // The row runs against the reading direction, so the part that
    // overlaps hangs over the end the row started from.
    (box.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? -cut : 0,
      0,
    );
  }
}

/// The colour a [PixelBadge] takes.
///
/// {@category Containers}
enum PixelBadgeTone {
  /// The fill colour.
  fill,

  /// The key colour: quiet.
  neutral,

  /// Good news.
  success,

  /// Take care.
  warning,

  /// Something is wrong, or a count that wants attention.
  danger,

  /// For your information.
  info,
}

/// A small label or count: a stepped tag in a palette colour. Alone it is
/// a status tag (New, 12, Beta); round a [child] it pins to the child's
/// top end corner (a bell's unread count), and with no [label] it is a dot.
///
/// ```dart
/// PixelBadge(label: '3', semanticLabel: '3 unread', child: const PixelIcon(PixelIcons.bell))
/// ```
///
/// {@category Containers}
class PixelBadge extends StatelessWidget {
  /// A badge reading [label].
  const PixelBadge({
    super.key,
    this.label,
    this.child,
    this.tone = PixelBadgeTone.danger,
    this.icon,
    this.semanticLabel,
    this.style,
  });

  /// Its words or count; null for a dot.
  final String? label;

  /// What it pins to; null for a badge alone.
  final Widget? child;

  /// Its colour.
  final PixelBadgeTone tone;

  /// A glyph before its words.
  final PixelIconData? icon;

  /// What a screen reader says for it.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.badgeStyle]: its face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its words
  /// (`foregroundColor`, `textStyle`), its outline (`sideColor`) and its
  /// corners (`corners`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `corners`, `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.badgeStyle], const {});
    final ramp = look.ramp(switch (tone) {
      PixelBadgeTone.fill => c.fill,
      PixelBadgeTone.neutral => c.key,
      PixelBadgeTone.success => c.success,
      PixelBadgeTone.warning => c.warning,
      PixelBadgeTone.danger => c.danger,
      PixelBadgeTone.info => c.info,
    });
    final words = label;
    final glyph = icon;
    void face(PixelCanvas canvas) {
      final s = PixelShape.box(
        canvas.width,
        canvas.height,
        look.cornerSteps(
          words == null ? PixelCorners.small : PixelCorners.medium,
          height: canvas.height,
        ),
      );
      canvas.shape(s, ramp.face);
      if (theme.effects.bevels && words != null) {
        final (light, _) = s.erode().bevel(rtl: canvas.rtl);
        canvas.runs(light, ramp.light);
      }
      canvas.runs(s.outline(), ramp.edge);
    }

    final Widget tag = words == null
        ? PixelPaint(size: (6, 6), painter: face)
        : PixelPaint(
            minSize: (10, 10),
            painter: face,
            child: Padding(
              padding: EdgeInsets.fromLTRB(3 * u, u, 3 * u, u),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (glyph != null) ...[
                    PixelIcon(glyph, color: look.glyph(ramp.onFace)),
                    const PixelGapX(2),
                  ],
                  Flexible(
                    child: pixelLabel(
                      Text(words),
                      style: look.text(theme.textTheme.caption),
                      color: look.words(ramp.onFace),
                      alignment: Alignment.center,
                    ),
                  ),
                ],
              ),
            ),
          );
    final said = Semantics(
      label: semanticLabel ?? words,
      child: ExcludeSemantics(child: tag),
    );
    final host = child;
    if (host == null) return said;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        host,
        PositionedDirectional(
          top: -grid.art(words == null ? 2 : 6),
          end: -grid.art(words == null ? 2 : 8),
          child: said,
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<PixelBadgeTone>('tone', tone));
  }
}

/// A picture in a frame: a sunken well round [child], cut to its stepped
/// corners, with a caption under it. With no [child] it is a dithered
/// placeholder with a glyph (the picture is still loading, or there is
/// none).
///
/// ```dart
/// PixelMedia(aspectRatio: 4 / 3, caption: const Text('The studio, May'), semanticLabel: 'A desk by a window', child: photo)
/// ```
///
/// {@category Containers}
class PixelMedia extends StatelessWidget {
  /// [child] framed.
  const PixelMedia({
    super.key,
    this.child,
    this.aspectRatio,
    this.caption,
    this.placeholderIcon = PixelIcons.file,
    this.semanticLabel,
    this.style,
  });

  /// The picture; null for the placeholder.
  final Widget? child;

  /// The frame's width over its height; null: the child's own.
  final double? aspectRatio;

  /// Words under the frame.
  final Widget? caption;

  /// The placeholder's glyph.
  final PixelIconData placeholderIcon;

  /// What a screen reader says the picture shows.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.mediaStyle]: the frame's outline
  /// (`sideColor`) and corners (`corners`) and the caption
  /// (`foregroundColor`, `textStyle`).
  ///
  /// Reads only `sideColor`, `corners`, `foregroundColor` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.mediaStyle], const {});
    final picture = child;
    final ratio = aspectRatio;
    Widget inner =
        picture ??
        PixelPaint(
          painter: (canvas) =>
              canvas.dither(0, 0, canvas.width, canvas.height, c.well.band, 5),
          child: Center(
            child: PixelIcon(placeholderIcon, color: c.textMuted, scale: 2),
          ),
        );
    if (ratio != null) inner = _ArtAspect(ratio: ratio, child: inner);
    final words = caption;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: semanticLabel,
          image: true,
          child: ExcludeSemantics(
            excluding: semanticLabel != null,
            child: PixelPaint(
              painter: (canvas) => canvas.well(
                colors: c,
                effects: theme.effects,
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                edge: look.sideColor,
              ),
              child: Padding(
                padding: EdgeInsets.all(2 * u),
                child: ClipRect(child: inner),
              ),
            ),
          ),
        ),
        if (words != null) ...[
          const PixelGapY(2),
          pixelLabel(
            words,
            style: look.text(theme.textTheme.caption),
            color: look.words(c.textMuted),
            maxLines: 3,
          ),
        ],
      ],
    );
  }
}

/// One term of a [PixelDescriptionList] and what it comes to.
///
/// {@category Containers}
@immutable
class PixelDescription {
  /// [term] and its [details].
  const PixelDescription(this.term, this.details);

  /// The name (Status, Owner).
  final String term;

  /// What it comes to: usually a [Text].
  final Widget details;
}

/// Terms and what they come to (Status: Open; Owner: Maya), each pair on a
/// dotted rule: side by side while there is room, the term over its
/// details when [stacked] or when the list is narrow.
///
/// ```dart
/// PixelDescriptionList(items: const [
///   PixelDescription('Status', Text('Open')),
///   PixelDescription('Owner', Text('Maya Ruiz')),
/// ])
/// ```
///
/// {@category Containers}
class PixelDescriptionList extends StatelessWidget {
  /// A list of [items].
  const PixelDescriptionList({
    super.key,
    required this.items,
    this.stacked,
    this.termFlex = 2,
    this.detailsFlex = 3,
    this.style,
  });

  /// The pairs, in order.
  final List<PixelDescription> items;

  /// Whether each term sits over its details; null: when the list is
  /// narrower than 120 art pixels.
  final bool? stacked;

  /// The terms' share of the width, side by side.
  final int termFlex;

  /// The details' share of the width, side by side.
  final int detailsFlex;

  /// Overrides, over [PixelThemeData.descriptionListStyle]: the details'
  /// words (`foregroundColor`, `textStyle`), the rules (`sideColor`) and
  /// each pair's room (`padding`, 3 by 2 art pixels of its own).
  ///
  /// Reads only `foregroundColor`, `sideColor`, `padding` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.descriptionListStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 2, right: 3, bottom: 2);
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = stacked ?? constraints.maxWidth < grid.art(120);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              MergeSemantics(
                child: PixelPaint(
                  foregroundPainter: (canvas) {
                    if (i < items.length - 1) {
                      canvas.dots(
                        0,
                        canvas.height - 1,
                        canvas.width,
                        look.outline(c.textFaint),
                      );
                    }
                  },
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      room.left * u,
                      room.top * u,
                      room.right * u,
                      (room.bottom + 1) * u,
                    ),
                    child: Builder(
                      builder: (context) {
                        final term = pixelLabel(
                          Text(item.term),
                          style: theme.textTheme.caption,
                          color: c.textMuted,
                          maxLines: 2,
                        );
                        final details = pixelLabel(
                          item.details,
                          style: look.text(theme.textTheme.body),
                          color: look.words(c.text),
                          maxLines: null,
                        );
                        return stack
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [term, details],
                              )
                            // The term on its details' first line: smaller
                            // type, on the same baseline.
                            : Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Expanded(flex: termFlex, child: term),
                                  const PixelGapX(4),
                                  Expanded(flex: detailsFlex, child: details),
                                ],
                              );
                      },
                    ),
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
