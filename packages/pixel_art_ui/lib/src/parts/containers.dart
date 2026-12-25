import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';

/// A card: a window with a stepped frame, its light falling from the top, on
/// a drop. With [onTap] it is pressable: a hover lifts its face a step, a
/// press sinks it into its drop. [selected] doubles its frame in the fill
/// colour and sets a gem in its top end corner.
///
/// ```dart
/// PixelCard(child: Text('3 books this month'))
/// ```
///
/// {@category Containers}
class PixelCard extends StatelessWidget {
  /// A card round [child].
  const PixelCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = 6,
    this.semanticLabel,
    this.statesController,
    this.style,
  });

  /// The content.
  final Widget child;

  /// Called when pressed; null for a card that is no button.
  final VoidCallback? onTap;

  /// Whether it is the chosen one of a set.
  final bool selected;

  /// The art pixels of room inside its frame, the same on every side.
  final int padding;

  /// What a screen reader calls it, when pressable.
  final String? semanticLabel;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.cardStyle], for each state: the face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), the frame
  /// (`sideColor`), the corners (`corners`), the room inside (`padding`,
  /// over [padding]), the drop under it (`depth`) and the cursor
  /// (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `corners`, `padding`,
  /// `depth`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.cardStyle], states);
    final ramp = look.ramp(c.surface);
    final drop = look.band(theme.effects.light ? 2 : 0);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: padding, top: padding, right: padding, bottom: padding);
    final state = pixelKeyState(states);
    final sink = state == PixelKeyState.pressed ? drop : 0;
    final disabled = state == PixelKeyState.disabled;
    return PixelPaint(
      painter: (canvas) {
        final corner = look.cornerSteps(
          PixelCorners.large,
          height: canvas.height - drop,
        );
        if (disabled) {
          canvas
            ..window(
              colors: c,
              effects: theme.effects,
              ramp: ramp,
              corner: corner,
              raised: false,
              edge: c.textFaint,
            )
            ..ditherShape(
              PixelShape.box(canvas.width, canvas.height, corner),
              c.background,
              8,
            );
          return;
        }
        canvas.window(
          colors: c,
          effects: theme.effects,
          ramp: ramp,
          corner: corner,
          raised: drop > 0,
          state: state == PixelKeyState.latched ? PixelKeyState.rest : state,
          edge: selected ? c.linkText : look.sideColor,
          double: selected,
        );
        if (selected) {
          final gx = canvas.rtl ? 5 : canvas.width - 10;
          final gem = PixelShape.box(5, 5, PixelCorners.medium);
          canvas
            ..shape(gem, c.fill.face, dx: gx, dy: 5 + sink)
            ..runs(gem.outline(), c.fill.edge, dx: gx, dy: 5 + sink)
            ..rect(gx + 2, 6 + sink, 1, 1, c.fill.light);
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          room.left * u,
          (room.top + sink) * u,
          room.right * u,
          (room.bottom + drop - sink) * u,
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null) {
      return _face(context, {if (selected) WidgetState.selected});
    }
    return RawButton(
      onPressed: tap,
      selected: selected,
      semanticLabel: semanticLabel,
      statesController: statesController,
      mouseCursor: pixelPressCursor([style, PixelTheme.of(context).cardStyle]),
      builder: (context, states, _) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        child: _face(context, states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(IntProperty('padding', padding, defaultValue: 6));
  }
}

/// A list row: [leading], [title] over [subtitle], [trailing], with the
/// same room on every side. Pressable with [onTap]: a hover lifts it a step,
/// a press sinks it into a well; [selected] lights it in the fill colour.
///
/// ```dart
/// PixelListTile(title: const Text('Piranesi'), subtitle: const Text('Susanna Clarke'), onTap: open)
/// ```
///
/// {@category Containers}
class PixelListTile extends StatelessWidget {
  /// A row reading [title].
  const PixelListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.statesController,
    this.style,
  });

  /// Its main words.
  final Widget title;

  /// Words under the title.
  final Widget? subtitle;

  /// A glyph, an avatar or a control at the start.
  final Widget? leading;

  /// A glyph, words or a control at the end, or under the title where it
  /// leaves the title no room for its longest word.
  /// On a row that presses, a control there keeps a node of its own: a screen
  /// reader reaches it apart from the row, and its press runs it, not the row.
  final Widget? trailing;

  /// Called when pressed; null for a row that is no button.
  final VoidCallback? onTap;

  /// Whether it is the chosen row.
  final bool selected;

  /// Whether it is on.
  final bool enabled;

  /// Its states, to read them or hold one on.
  final WidgetStatesController? statesController;

  /// Overrides, over [PixelThemeData.listTileStyle], for each state (chosen
  /// is `WidgetState.selected`): the face when chosen (`backgroundColor`,
  /// or a whole `PixelStyleSlots.ramp`), the title and the words under it
  /// (`foregroundColor`, `iconColor`), the corners (`corners`), the room
  /// inside (`padding`, 3 art pixels a side of its own), the least size
  /// (`minimumSize`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `corners`, `padding`, `minimumSize`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.listTileStyle], states);
    final disabled = states.contains(WidgetState.disabled);
    final hovered = states.contains(WidgetState.hovered);
    final pressed = states.contains(WidgetState.pressed);
    final fill = look.ramp(c.fill);
    final ink = disabled
        ? c.textFaint
        : look.words(selected ? fill.onFace : c.text);
    final sub = disabled
        ? c.textFaint
        : look.glyph(selected ? fill.onFace : c.textMuted);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 3, top: 3, right: 3, bottom: 3);
    final lead = leading;
    final end = trailing;
    return PixelPaint(
      minSize: look.artMinimumSize(grid) ?? (0, 20),
      painter: (canvas) {
        final s = PixelShape.box(
          canvas.width,
          canvas.height,
          look.cornerSteps(PixelCorners.small, height: canvas.height),
        );
        if (selected) {
          final r = fill;
          canvas.shape(s, pressed ? r.shade : r.face);
          if (theme.effects.bevels) {
            final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
            canvas
              ..runs(light, r.light)
              ..runs(shade, r.shade);
          }
        } else if (pressed) {
          canvas.shape(s, c.well.face);
          final (light, _) = s.bevel(rtl: canvas.rtl);
          canvas.runs(light, c.well.band);
        } else if (hovered) {
          canvas.shape(s, Color.lerp(c.surface.face, c.surface.light, 0.5)!);
        }
        if (disabled) {
          canvas.dither(0, 0, canvas.width, canvas.height, c.background, 8);
        }
      },
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          room.left * u,
          room.top * u,
          room.right * u,
          room.bottom * u,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: sub),
          child: Row(
            children: [
              if (lead != null) ...[lead, const PixelGapX(4)],
              Expanded(
                child: RawBesideOrUnder(
                  spacing: 3 * u,
                  underSpacing: u,
                  end: end == null
                      ? null
                      : DefaultTextStyle.merge(
                          style: theme.textTheme.caption.copyWith(color: sub),
                          // A flat key at rest on the chosen fill takes its
                          // words' ink: in the key's own it vanished on the
                          // fill.
                          child: selected && !disabled
                              ? PixelOnFill(ink: fill.onFace, child: end)
                              : end,
                        ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      pixelLabel(
                        title,
                        style: theme.textTheme.body,
                        color: ink,
                        maxLines: 2,
                      ),
                      if (subtitle case final words?)
                        pixelLabel(
                          words,
                          style: theme.textTheme.caption,
                          color: sub,
                          maxLines: 3,
                        ),
                    ],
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
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null) {
      return _face(context, {
        if (!enabled) WidgetState.disabled,
        if (selected) WidgetState.selected,
      });
    }
    return RawButton(
      onPressed: enabled ? tap : null,
      selected: selected,
      // The chosen row says so, as it shows it.
      semanticSelected: selected ? true : null,
      // A control at the row's end (its menu, a switch) keeps a node of its
      // own, which a screen reader reaches apart from the row; the row's
      // words still name the row.
      mergeSemantics: trailing == null,
      statesController: statesController,
      mouseCursor: pixelPressCursor([
        style,
        PixelTheme.of(context).listTileStyle,
      ]),
      builder: (context, states, _) => PixelFocusMark(
        shown: states.contains(WidgetState.focused),
        gap: -2,
        child: _face(context, states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// A round avatar: [initials] on a pixel disc of a palette colour, or a
/// [child] (an image) inside it. The disc grows to hold its initials at any
/// text size, and two letters that would crowd it show as one: initials
/// never cross its edge.
///
/// ```dart
/// PixelAvatar(initials: 'MR', semanticLabel: 'Maya Ruiz')
/// ```
///
/// {@category Containers}
class PixelAvatar extends StatelessWidget {
  /// An avatar of [initials] or [child].
  const PixelAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 20,
    this.tone = 0,
    this.semanticLabel,
    this.style,
  }) : assert(initials != null || child != null);

  /// One or two letters.
  final String? initials;

  /// An image inside the disc, in place of [initials].
  final Widget? child;

  /// Its least width in art pixels.
  final int size;

  /// Which palette colour it takes: fill, info, success, warning, danger.
  final int tone;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.avatarStyle]: the disc
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`, over [tone]),
  /// its rim (`sideColor`) and the initials (`foregroundColor`,
  /// `textStyle`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `textStyle` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final ramps = <PixelRamp>[c.fill, c.info, c.success, c.warning, c.danger];
    final look = PixelStyleOf([this.style, theme.avatarStyle], const {});
    final r = look.ramp(ramps[tone % ramps.length]);
    final style = look.text(theme.textTheme.label).copyWith(color: r.onFace);
    var letters = initials ?? '';
    var n = size;
    if (letters.isNotEmpty) {
      double widthOf(String s) {
        final painter = TextPainter(
          text: TextSpan(text: s, style: style),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        final w = painter.width;
        painter.dispose();
        return w;
      }

      // Words keep a ring of 4 pixels clear each side, so they never touch
      // the disc's stepped edge. Two letters may grow the disc by up to 4
      // pixels; past that they show as one.
      const ring = 4;
      var width = grid.ceil(widthOf(letters));
      if (width + 2 * ring > n + 4 && letters.characters.length > 1) {
        letters = letters.characters.first;
        width = grid.ceil(widthOf(letters));
      }
      final line = grid.ceil(style.fontSize ?? 20);
      n = math.max(n, math.max(width, line) + 2 * ring);
      if (n.isOdd != size.isOdd) n += 1;
    }
    final corner = PixelCorners.circle(n);
    final inside = child;
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: ExcludeSemantics(
        child: PixelPaint(
          size: (n, n),
          painter: (canvas) {
            final s = PixelShape.box(n, n, corner);
            canvas.shape(s, r.face);
            if (theme.effects.bevels) {
              final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
              canvas
                ..runs(light, r.light)
                ..runs(shade, r.shade);
            }
            canvas.runs(s.outline(), r.edge);
          },
          child: inside != null
              ? ClipPath(clipper: _Disc(corner, n, grid), child: inside)
              : Center(
                  child: PixelDeviceBox(
                    child: Text(
                      letters,
                      style: style,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _Disc extends CustomClipper<Path> {
  _Disc(this.corner, this.n, this.grid);

  final List<int> corner;
  final int n;
  final PixelGrid grid;

  @override
  Path getClip(Size size) {
    final path = Path();
    for (final (x, y, w, h) in PixelShape.box(
      n,
      n,
      corner,
    ).erode().fill().rects()) {
      path.addRect(
        Rect.fromLTWH(grid.art(x), grid.art(y), grid.art(w), grid.art(h)),
      );
    }
    return path;
  }

  @override
  bool shouldReclip(_Disc oldClipper) =>
      oldClipper.n != n || oldClipper.grid != grid;
}

/// A dotted rule across the box (every other art pixel), [indent] art
/// pixels in from the start.
///
/// {@category Containers}
class PixelDivider extends StatelessWidget {
  /// A rule [indent] pixels in.
  const PixelDivider({super.key, this.indent = 0, this.style});

  /// Art pixels in from the start.
  final int indent;

  /// Overrides, over [PixelThemeData.dividerStyle]: the dots' colour
  /// (`sideColor`).
  ///
  /// Reads only `sideColor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final ink = PixelStyleOf([
      style,
      theme.dividerStyle,
    ], const {}).outline(theme.colors.textFaint);
    return PixelPaint(
      minSize: (0, 1),
      painter: (canvas) => canvas.dots(indent, 0, canvas.width - indent, ink),
    );
  }
}
