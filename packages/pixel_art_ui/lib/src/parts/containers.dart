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

/// A card. With [onTap] it can be pressed.
///
/// ```dart
/// PixelCard(child: Text('3 books this month'))
/// ```
///
/// {@category Containers}
class PixelCard extends StatelessWidget {
  /// A card with [child].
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

  /// Called when pressed; null for a card that can't be pressed.
  final VoidCallback? onTap;

  /// Whether it is the selected one of several.
  final bool selected;

  /// The padding on every side, in art pixels.
  final int padding;

  /// What a screen reader reads for a card that can be pressed.
  final String? semanticLabel;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [PixelThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `corners`, `padding`, `depth`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  Widget _face(BuildContext context, Set<WidgetState> states) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.cardStyle], states);
    final ramp = look.ramp(c.surface);
    final drop = look.band(look.relief(theme.relief).drop);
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
              effects: look.relief(theme.relief),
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
          effects: look.relief(theme.relief),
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

/// A row of a list. With [onTap] it can be pressed.
///
/// ```dart
/// PixelListTile(title: const Text('Piranesi'), subtitle: const Text('Susanna Clarke'), onTap: open)
/// ```
///
/// {@category Containers}
class PixelListTile extends StatelessWidget {
  /// A row with [title].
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
    this.focusNode,
    this.style,
  });

  /// The title.
  final Widget title;

  /// A second line.
  final Widget? subtitle;

  /// Something before the title, such as an icon or an avatar.
  final Widget? leading;

  /// Something at the end, such as an icon, a text or a switch. When there is
  /// no space for it beside the title, it is below.
  ///
  /// On a row with [onTap], a control here still has its own press.
  final Widget? trailing;

  /// Called when pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Whether it is the selected row.
  final bool selected;

  /// Whether it can be used.
  final bool enabled;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its style, over [PixelThemeData.listTileStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `corners`,
  /// `padding`, `minimumSize`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  // The ink of a chosen row's words on its fill.
  Color _inkOn(BuildContext context, Set<WidgetState> states) {
    final theme = PixelTheme.of(context);
    final look = PixelStyleOf([style, theme.listTileStyle], states);
    return look.words(look.ramp(theme.colors.fill).onFace);
  }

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
          if (look.relief(theme.relief).bevels) {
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
      focusNode: focusNode,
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
        // On the chosen row's fill the theme's own colour is lost.
        color: selected ? _inkOn(context, states) : null,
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

/// A person's picture, or their initials.
///
/// An avatar that is too small for two letters shows one.
///
/// ```dart
/// PixelAvatar(initials: 'MR', semanticLabel: 'Maya Ruiz')
/// ```
///
/// {@category Containers}
class PixelAvatar extends StatelessWidget {
  /// An avatar with [initials] or with a picture in [child].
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

  /// The picture, which fills the circle.
  final Widget? child;

  /// The width and height in art pixels. Up to 20 it grows with the user's text
  /// size.
  final int size;

  /// The colour, as a number: 0 is the main colour, then come those of
  /// information, success, warning and danger.
  final int tone;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.avatarStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `textStyle`
  /// and `slots`.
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
    final n = pixelAvatarDisc(grid, size, style);
    final (letters, _) = pixelAvatarLetters(grid, n, initials ?? '', style);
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
            if (look.relief(theme.relief).bevels) {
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

/// A dotted line between rows.
///
/// {@category Containers}
class PixelDivider extends StatelessWidget {
  /// A line.
  const PixelDivider({super.key, this.indent = 0, this.style});

  /// The space before the line, in art pixels.
  final int indent;

  /// Its style, over [PixelThemeData.dividerStyle].
  ///
  /// Uses only `sideColor`.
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
      child: const LimitedBox(
        maxWidth: 0,
        child: SizedBox(width: double.infinity),
      ),
    );
  }
}
