/// Sketch's other actions: keys drawn side by side in one box (a button
/// group), the split key, the link and a key's cap.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'icons.dart';
import 'parts/hand_clip.dart';
import 'parts/menu.dart';
import 'pencil.dart';
import 'theme.dart';

/// One key of a [SketchButtonGroup].
///
/// {@category Forms}
@immutable
class SketchButtonGroupItem {
  /// A key reading [label] that does [onPressed]; null turns it off.
  const SketchButtonGroupItem({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  /// Its words; with [SketchButtonGroup.iconsOnly], its name to a screen
  /// reader.
  final String label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// A glyph before its words.
  final IconData? icon;
}

/// Keys drawn side by side in one pencil box, a straight rule between each:
/// a toolbar. Each key washes under a pointer and scribbles its zigzag
/// under its words after a key on its own. Keys too wide for the row scroll
/// along it.
///
/// ```dart
/// SketchButtonGroup(items: [SketchButtonGroupItem(label: 'Copy', onPressed: copy), SketchButtonGroupItem(label: 'Share', onPressed: share)])
/// ```
///
/// {@category Forms}
class SketchButtonGroup extends StatelessWidget {
  /// A box of [items].
  const SketchButtonGroup({
    super.key,
    required this.items,
    this.iconsOnly = false,
    this.style,
  });

  /// The keys, in order.
  final List<SketchButtonGroupItem> items;

  /// Whether the keys show their glyphs alone (each item needs an icon).
  final bool iconsOnly;

  /// Overrides, over [SketchThemeData.buttonStyle]: [RawStyle.fill] the
  /// paper, [RawStyle.edge] the line, [RawStyle.foreground] the words,
  /// [RawStyle.corners] the box's corners.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.buttonStyle], const {});
    final height = theme.controlHeight;
    final outer = theme.radiiFor(
      const RawCorners.all(RawCorner.small),
      Size(160, height),
      override: layered.corners,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: SketchFrame(
        seed: sketchSeed(items.map((i) => i.label).join()),
        ink: SketchInk(
          fill: layered.fill ?? c.surface,
          edge: layered.edge ?? c.pencil,
          stroke: theme.stroke,
          radii: outer,
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.stroke / 2 + 1),
          child: SketchHandClip(
            seed: sketchSeed(items.map((i) => i.label).join()) ^ 0x636c,
            radii: outer,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: SketchRule(
                            color: c.pencil,
                            width: 1,
                            side: AxisDirection.left,
                            seed: i,
                            child: const SizedBox(width: 1),
                          ),
                        ),
                      _GroupKey(
                        item: item,
                        iconOnly: iconsOnly && item.icon != null,
                        height: height,
                        style: style,
                      ),
                    ],
                  ],
                ),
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
      ..add(IntProperty('items', items.length))
      ..add(FlagProperty('iconsOnly', value: iconsOnly, ifTrue: 'icons only'));
  }
}

class _GroupKey extends StatelessWidget {
  const _GroupKey({
    required this.item,
    required this.iconOnly,
    required this.height,
    required this.style,
  });

  final SketchButtonGroupItem item;
  final bool iconOnly;
  final double height;
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: item.onPressed,
      semanticLabel: iconOnly ? item.label : null,
      excludeSemantics: iconOnly,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.buttonStyle], states);
        final off = states.contains(WidgetState.disabled);
        final ink = layered.foreground ?? (off ? c.inkDisabled : c.ink);
        final wash = off
            ? null
            : states.contains(WidgetState.pressed)
            ? c.pressWash
            : states.contains(WidgetState.hovered)
            ? c.hoverWash
            : null;
        return RawTapTargetPadding(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: height - 4,
              minWidth: iconOnly ? 40 : 56,
            ),
            child: ColoredBox(
              color: wash ?? const Color(0x00000000),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: iconOnly
                      ? 8
                      : 16 + theme.density.paddingDelta / 2,
                ),
                child: Center(
                  widthFactor: 1,
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed('group${item.label}'),
                    gap: 0.5,
                    band: 3,
                    child: iconOnly
                        ? SketchIcon(item.icon, size: 20, color: ink)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.icon != null) ...[
                                SketchIcon(item.icon, size: 18, color: ink),
                                const SizedBox(width: SketchSpacing.small),
                              ],
                              RawCapCenter(
                                capHeightFactor:
                                    theme.textTheme.handCapHeightFactor,
                                child: Text(
                                  item.label,
                                  maxLines: 1,
                                  style: theme.textTheme.label
                                      .copyWith(color: ink)
                                      .merge(layered.textStyle),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// One action in a [SketchSplitButton]'s menu.
///
/// {@category Forms}
typedef SketchSplitAction = RawSplitAction;

/// A key with its menu beside it, in one pencil box: the main action, a
/// rule, then a narrow part with a chevron that opens the other actions on
/// a sheet of paper. Each part washes and shows its focus on its own.
/// [SketchSplitButton.primary] is the screen's main action, filled with the
/// ink and drawn twice.
///
/// ```dart
/// SketchSplitButton(label: 'Save', onPressed: save, actions: [SketchSplitAction(label: 'Save a copy', onPressed: saveCopy)])
/// ```
///
/// {@category Forms}
class SketchSplitButton extends StatelessWidget {
  /// A split key drawn on the paper.
  const SketchSplitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _primary = false;

  /// The screen's main action, filled with the ink.
  const SketchSplitButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    required this.actions,
    this.menuLabel,
    this.style,
  }) : _primary = true;

  final bool _primary;

  /// The main action's words.
  final String label;

  /// The main action; null turns the main part off (the menu stays).
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<SketchSplitAction> actions;

  /// The menu part's name to a screen reader.
  final String? menuLabel;

  /// Overrides, over the theme's style for its kind: [RawStyle.fill],
  /// [RawStyle.edge], [RawStyle.foreground], [RawStyle.corners].
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final themed = _primary ? theme.primaryButtonStyle : theme.buttonStyle;
    final layered = RawStyleOf([style, themed], const {});
    final height = theme.controlHeight;
    final fill = layered.fill ?? (_primary ? c.accent : c.surface);
    final edge = layered.edge ?? (_primary ? c.accent : c.pencil);
    final words = layered.foreground ?? (_primary ? c.onAccent : c.ink);
    final outer = theme.radiiFor(
      const RawCorners.all(RawCorner.small),
      Size(140, height),
      override: layered.corners,
    );
    return SketchFrame(
      seed: sketchSeed('split$label'),
      ink: SketchInk(
        fill: fill,
        edge: edge,
        stroke: theme.stroke,
        emphasis: _primary ? 1 : 0,
        radii: outer,
      ),
      child: RawSplitButton(
        label: label,
        onPressed: onPressed,
        actions: actions,
        menuLabel: menuLabel,
        minimumSize: Size(40, height),
        layoutBuilder: (context, main, toggle) => IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              main,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: SketchRule(
                  color: _primary ? c.onAccent : c.pencil,
                  side: AxisDirection.left,
                  seed: 0x7370,
                  child: const SizedBox(width: 1.2),
                ),
              ),
              toggle,
            ],
          ),
        ),
        buttonBuilder: (context, details) {
          final RawSplitButtonDetails(:part, :states, isOpen: open) = details;
          final main = part == RawSplitPart.main;
          final off = states.contains(WidgetState.disabled);
          final ink = off ? (_primary ? c.onAccent : c.inkDisabled) : words;
          final wash = off
              ? null
              : states.contains(WidgetState.pressed) || (!main && open)
              ? (_primary ? c.onAccent.withValues(alpha: 0.18) : c.pressWash)
              : states.contains(WidgetState.hovered)
              ? (_primary ? c.onAccent.withValues(alpha: 0.1) : c.hoverWash)
              : null;
          return RawTapTargetPadding(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height, minWidth: 40),
              child: ColoredBox(
                color: wash ?? const Color(0x00000000),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: main ? 18 : 8),
                  child: Center(
                    widthFactor: 1,
                    child: SketchScribble(
                      shown: states.contains(WidgetState.focused),
                      seed: sketchSeed('split$label$main'),
                      color: _primary ? c.onAccent : null,
                      gap: 0.5,
                      band: 3,
                      child: main
                          ? RawCapCenter(
                              capHeightFactor:
                                  theme.textTheme.handCapHeightFactor,
                              child: Text(
                                label,
                                maxLines: 1,
                                style: theme.textTheme.label
                                    .copyWith(color: ink)
                                    .merge(layered.textStyle),
                              ),
                            )
                          : AnimatedRotation(
                              turns: open ? 0.5 : 0,
                              duration: const Duration(milliseconds: 180),
                              child: SketchIcon(
                                LucideIcons.chevronDown,
                                size: 18,
                                color: ink,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        itemBuilder: (context, action, states) => SketchMenuRow(
          label: action.label,
          enabled: !states.contains(WidgetState.disabled),
          lit:
              states.contains(WidgetState.focused) ||
              states.contains(WidgetState.hovered),
        ),
        surfaceBuilder: (context, info, items) => SketchPanelReveal(
          animation: info.animation,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: sketchMenuMinWidth,
              maxWidth: sketchMenuMaxWidth,
            ),
            child: IntrinsicWidth(
              child: SketchPanel(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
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
      ..add(StringProperty('label', label))
      ..add(FlagProperty('primary', value: _primary, ifTrue: 'primary'))
      ..add(IntProperty('actions', actions.length));
  }
}

/// A link: words in the ink with a pencil line under them, for a way
/// somewhere else in running words or under a form. A pointer washes them;
/// after a key the zigzag runs under them in place of the line.
///
/// ```dart
/// SketchLink('Forgot your password?', onPressed: recover)
/// ```
///
/// {@category Forms}
class SketchLink extends StatelessWidget {
  /// A link reading [label] that does [onPressed]; null turns it off.
  const SketchLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The words.
  final String label;

  /// What a press does; null turns it off.
  final VoidCallback? onPressed;

  /// Its focus node.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [SketchThemeData.textButtonStyle]: [RawStyle.foreground]
  /// the words, [RawStyle.textStyle] their style.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      button: false,
      link: true,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.textButtonStyle], states);
        final off = states.contains(WidgetState.disabled);
        final focused = states.contains(WidgetState.focused);
        final ink = layered.foreground ?? (off ? c.inkDisabled : c.accent);
        final wash = off
            ? null
            : states.contains(WidgetState.pressed)
            ? c.pressWash
            : states.contains(WidgetState.hovered)
            ? c.hoverWash
            : null;
        return RawTapTargetPadding(
          child: ColoredBox(
            color: wash ?? const Color(0x00000000),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: SketchScribble(
                shown: focused,
                seed: sketchSeed('link$label'),
                // Underlined by hand: one pencil stroke under the words.
                child: CustomPaint(
                  foregroundPainter: off || focused
                      ? null
                      : _UnderlinePainter(
                          color: ink,
                          seed: sketchSeed('link$label'),
                          roughness: theme.effects.line,
                        ),
                  child: Text(
                    label,
                    style: theme.textTheme.body
                        .copyWith(color: ink)
                        .merge(layered.textStyle),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

// A link's underline: one stroke a little under the words' baseline,
// running a hair past each end.
class _UnderlinePainter extends CustomPainter {
  const _UnderlinePainter({
    required this.color,
    required this.seed,
    required this.roughness,
  });

  final Color color;
  final int seed;
  final double roughness;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height - math.max(2.0, size.height * 0.14);
    final p = Path();
    SketchPencil.stroke(
      p,
      SketchRandom(seed ^ 0x756c),
      Offset(0.5, y),
      Offset(size.width - 0.5, y + 0.4 * roughness),
      1.2 * roughness,
      1.2 * roughness,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_UnderlinePainter old) =>
      old.color != color || old.seed != seed || old.roughness != roughness;
}

/// A key's cap that names a key on the keyboard (⌘, K, Esc), as a shortcut
/// is written beside a menu row or in help: a small pencil box, its figure
/// in print, a heavier line along its foot.
///
/// ```dart
/// Row(children: const [SketchKbd('⌘'), SizedBox(width: 4), SketchKbd('K')])
/// ```
///
/// {@category Forms}
class SketchKbd extends StatelessWidget {
  /// A cap reading [label].
  const SketchKbd(this.label, {super.key, this.semanticLabel});

  /// What is printed on the cap.
  final String label;

  /// What a screen reader says for it; null, [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return Semantics(
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 26, minHeight: 26),
        child: SketchRule(
          color: c.pencil,
          width: 2.2,
          seed: sketchSeed('kbd$label'),
          child: SketchFrame(
            seed: sketchSeed('cap$label'),
            ink: SketchInk(
              fill: c.surface,
              edge: c.pencil,
              stroke: 1.2,
              wobbleScale: 0.6,
              radii: theme.radiiFor(
                const RawCorners.all(RawCorner.extraSmall),
                const Size.square(26),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(7, 3, 7, 5),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall.copyWith(
                    color: c.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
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
    properties.add(StringProperty('label', label));
  }
}
