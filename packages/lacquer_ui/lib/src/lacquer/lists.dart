/// Lists, their rows and headings, and cards.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'border.dart';
import 'ornaments.dart' show LacquerDecoBorder;
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'steps.dart';
import 'theme.dart';
import 'ground.dart';
import 'merge.dart';
import 'wide_focus.dart';

/// A heading above a list or a section, followed by the theme's
/// [LacquerOrnament.rule].
///
/// ```dart
/// const LacquerSectionHeader(Text('Details'))
/// ```
class LacquerSectionHeader extends StatelessWidget {
  /// A heading with [title].
  const LacquerSectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.style,
  });

  /// The title. A [Text] is written in capitals.
  final Widget title;

  /// Something at the end, such as a button.
  final Widget? trailing;

  /// Its style, over [LacquerThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final words = switch (lacquerTextOf(title)) {
      final title? => upperCaseFor(title, Localizations.maybeLocaleOf(context)),
      null => null,
    };
    final text = theme.textTheme.label
        .copyWith(color: layered.foregroundColor ?? c.accent)
        .merge(layered.textStyle);
    final rule = theme.ornament.rule;
    final rules = rule != LacquerRule.none;
    final ruleColors = layered.sideColor == null
        ? c
        : c.copyWith(metal: layered.sideColor);
    final head = lacquerText(title, style: text, caps: true);
    final header = Semantics(
      header: true,
      child: lacquerSized(
        layered,
        Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.only(
                top: LacquerSpacing.large,
                bottom: LacquerSpacing.medium,
              ),
          child: Row(
            children: [
              // Words the head can measure: the lines run on after their
              // last line. Any other widget: after its box, on its middle.
              if (words != null || !rules)
                Expanded(
                  child: CustomPaint(
                    foregroundPainter: rules
                        ? _LinesAfterWords(
                            words: words!,
                            style: text,
                            scaler: MediaQuery.textScalerOf(context),
                            direction: Directionality.of(context),
                            rule: rule,
                            colors: ruleColors,
                            frame: LacquerFrameChoice(
                              frame: theme.ornament.frame,
                              pitch: theme.ornament.pitch,
                              structure: theme.ornament.structure,
                            ),
                          )
                        : null,
                    child: head,
                  ),
                )
              else ...[
                Flexible(child: head),
                Expanded(
                  child: CustomPaint(
                    size: const Size.fromHeight(11),
                    painter: _LinesAfterWords(
                      words: '',
                      style: text,
                      scaler: MediaQuery.textScalerOf(context),
                      direction: Directionality.of(context),
                      rule: rule,
                      colors: ruleColors,
                      frame: LacquerFrameChoice(
                        frame: theme.ornament.frame,
                        pitch: theme.ornament.pitch,
                        structure: theme.ornament.structure,
                      ),
                    ),
                  ),
                ),
              ],
              if (trailing != null) ...[
                const SizedBox(width: LacquerSpacing.small),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
    // For the contents of a page.
    final name = lacquerTextOf(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

// The rule runs from after the title's last line to the end, centred
// on that line, so they never stand behind a word however the title wraps.
// The words are laid out across the whole width, as the title is, so their
// lines' places match it right to left too (where the words stand at the
// right and the lines run to the left edge).
class _LinesAfterWords extends CustomPainter {
  _LinesAfterWords({
    required this.words,
    required this.style,
    required this.scaler,
    required this.direction,
    required this.rule,
    required this.colors,
    required this.frame,
  });

  final String words;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final LacquerRule rule;
  final LacquerColors colors;
  final LacquerFrameChoice frame;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: direction,
      textScaler: scaler,
    )..layout(minWidth: size.width, maxWidth: size.width);
    final lines = painter.computeLineMetrics();
    painter.dispose();
    if (lines.isEmpty) return;
    final last = lines.last;
    const gap = LacquerSpacing.medium;
    final centre =
        last.baseline - last.ascent + (last.ascent + last.descent) / 2;
    final ltr = direction == TextDirection.ltr;
    final from = ltr ? last.left + last.width + gap : 0.0;
    final to = ltr ? size.width : last.left - gap;
    if (to - from < 24) return;
    final brass = Paint()..color = colors.metal;
    switch (rule) {
      case LacquerRule.speedLines:
        lacquerPaintSpeedLines(
          canvas,
          Rect.fromLTRB(from, centre - 5.5, to, centre + 5.5),
          colors.metal,
          direction: direction,
        );
      case LacquerRule.single:
        canvas.drawRect(
          Rect.fromLTRB(from, centre - 0.5, to, centre + 0.5),
          brass,
        );
      case LacquerRule.doubled:
        canvas
          ..drawRect(Rect.fromLTRB(from, centre - 2, to, centre - 1), brass)
          ..drawRect(Rect.fromLTRB(from, centre + 1, to, centre + 2), brass);
      case LacquerRule.fret:
        final half = lacquerFrameBandHeight(frame.frame) / 2;
        lacquerPaintFrameBand(
          canvas,
          Rect.fromLTRB(from, centre - half, to, centre + half),
          colors,
          frame.frame,
          fill: colors.background,
          pitch: frame.pitch,
          structure: frame.structure,
        );
      case LacquerRule.none:
        break;
    }
  }

  @override
  bool shouldRepaint(_LinesAfterWords old) =>
      old.words != words ||
      old.style != style ||
      old.scaler != scaler ||
      old.direction != direction ||
      old.rule != rule ||
      old.colors != colors ||
      old.frame != frame;
}

/// Rows with lines between them.
///
/// ```dart
/// LacquerListGroup(children: [for (final b in books) LacquerListTile(title: b.title)])
/// ```
class LacquerListGroup extends StatelessWidget {
  /// A group of [children].
  const LacquerListGroup({
    super.key,
    required this.children,
    this.ruled = true,
    this.style,
  });

  /// The rows.
  final List<Widget> children;

  /// Whether there is a line below each row.
  final bool ruled;

  /// Its style.
  ///
  /// The theme has none for it, but an outline in
  /// [LacquerThemeData.listTileStyle] is drawn round the whole group. `side` is
  /// the line between the rows. Uses only `sideColor`, `side`, `shape`,
  /// `borderRadius` and `corners`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final look = RawStyleOf([style], const {});
    // An outline the app gives its rows through the theme rounds the group
    // as one: the rows inside draw none of their own (LacquerNest).
    final kind = RawStyleOf([theme.listTileStyle], const {});
    final rowsFramed =
        kind.shape != null ||
        kind.borderRadius != null ||
        kind.corners != null ||
        kind.side != null;
    final line =
        look.side ??
        BorderSide(
          color: look.sideColor ?? theme.colors.line,
          width: theme.stroke,
        );
    final rows = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final child in children)
          ruled
              ? DecoratedBox(
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: child,
                )
              : child,
      ],
    );
    final own =
        look.shape != null || look.borderRadius != null || look.corners != null;
    if (!own && !rowsFramed) return rows;
    // The style's outline round the rows, its rim the rule's line; else the
    // rows' outline from the theme, its rim theirs.
    final from = own ? look : kind;
    final outline = lacquerShape(
      theme,
      RawCorner.medium,
      styleSide: own ? line : (kind.side ?? line),
      corners: from.corners,
      shape: from.shape,
      borderRadius: from.borderRadius,
    );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: ShapeDecoration(shape: outline),
      child: ClipPath(
        clipper: ShapeBorderClipper(
          shape: outline,
          textDirection: Directionality.of(context),
        ),
        child: rowsFramed ? LacquerNest(child: rows) : rows,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('ruled', value: ruled, ifFalse: 'unruled'))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row of a list: a [title], a [subtitle], something [leading], and a [value]
/// or something [trailing] at the end. With [onTap] it can be pressed.
///
/// ```dart
/// LacquerListTile(title: const Text('Shelf'), value: const Text('Fiction'))
/// ```
class LacquerListTile extends StatelessWidget {
  /// A row with [title].
  const LacquerListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.value,
    this.below,
    this.onTap,
    this.selected = false,
    this.semanticLabel,
    this.focusNode,
    this.style,
  });

  /// The label.
  final Widget title;

  /// A second line below the title.
  final Widget? subtitle;

  /// Something before the title, such as an icon or an avatar.
  final Widget? leading;

  /// Something at the end, such as a menu button. It can be pressed separately
  /// from the row.
  final Widget? trailing;

  /// A text at the end, such as the current value of a setting.
  final Widget? value;

  /// A widget below the title and the subtitle, such as a tag.
  final Widget? below;

  /// Called when pressed; null for a row that can't be pressed.
  final VoidCallback? onTap;

  /// Whether it is selected.
  final bool selected;

  /// What a screen reader reads in place of the text. Only a row with [onTap]
  /// uses it.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [LacquerThemeData.listTileStyle]. `foregroundColor` and
  /// `textStyle` are for the title.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final names = [title, ?subtitle, ?value].map(lacquerTextOf).toList();
    final spoken = !names.contains(null);
    // A value only shown is a fact: its title a quiet key. Pressed to
    // change, it is a setting, drawn as a switch or check row is.
    final keyed = value != null && onTap == null;
    final setting = value != null && onTap != null;
    Widget face(Set<WidgetState> states, LacquerStateValues? v) {
      final c = theme.colors;
      final layered = RawStyleOf([style, theme.listTileStyle], states);
      final off = states.contains(WidgetState.disabled);
      final said = v != null && spoken;
      final row = Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            // 14 at the ends: a focused row's end lines (5 in) stand clear
            // of a monogram's frame and of a value's last letter.
            const EdgeInsets.symmetric(
              vertical: LacquerSpacing.medium,
              horizontal: 14,
            ),
        child: Row(
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: LacquerSpacing.medium),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // A row that is a button says its title, subtitle and
                  // value in its own label: they are not said twice.
                  ExcludeSemantics(
                    excluding: said,
                    child: lacquerText(
                      title,
                      style:
                          (keyed
                                  ? theme.textTheme.secondary
                                  : setting
                                  ? theme.textTheme.body
                                  : theme.textTheme.body.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ))
                              .copyWith(
                                color:
                                    layered.foregroundColor ??
                                    (off
                                        ? c.textDisabled
                                        : keyed
                                        ? c.textMuted
                                        : c.text),
                              )
                              .merge(layered.textStyle),
                    ),
                  ),
                  if (subtitle != null)
                    ExcludeSemantics(
                      excluding: said,
                      child: lacquerText(
                        subtitle!,
                        style: theme.textTheme.secondary,
                      ),
                    ),
                  if (below != null) ...[
                    const SizedBox(height: LacquerSpacing.tight + 2),
                    below!,
                  ],
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: LacquerSpacing.regular),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: ExcludeSemantics(
                    excluding: said,
                    child: lacquerText(
                      value!,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.body.copyWith(
                        color: off ? c.textDisabled : c.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[
              const SizedBox(width: LacquerSpacing.small),
              IconTheme.merge(
                data: IconThemeData(
                  color: c.textMuted,
                  size: layered.iconSize ?? 18,
                ),
                child: trailing!,
              ),
            ],
          ],
        ),
      );
      final box = lacquerConstraints(layered, minHeight: setting ? 56 : 52);
      // The row's plate: square and edge to edge, or the style's outline.
      // In a group that draws the rows' outline, only the row's own.
      final drawn =
          LacquerNest.of(context) &&
              LacquerMerge.resolve(context, kind: LacquerListTile) ==
                  LacquerMerge.merge
          ? RawStyleOf([style], states)
          : layered;
      final outline =
          drawn.shape != null ||
              drawn.borderRadius != null ||
              drawn.corners != null ||
              drawn.side != null
          ? lacquerShape(
              theme,
              RawCorner.none,
              styleSide: drawn.side,
              corners: drawn.corners,
              shape: drawn.shape,
              borderRadius: drawn.borderRadius,
            )
          : null;
      if (v == null) {
        final tint =
            layered.backgroundColor ??
            (selected ? c.chosen : const Color(0x00000000));
        return _RowChoice(
          t: selected ? 1 : 0,
          child: ConstrainedBox(
            constraints: box,
            child: DecoratedBox(
              decoration: outline == null
                  ? BoxDecoration(color: tint)
                  : ShapeDecoration(color: tint, shape: outline),
              child: CustomPaint(
                foregroundPainter: selected
                    ? LacquerTrimPainter(
                        theme.trim,
                        c.metal,
                        shape: LacquerTrimShape.rules,
                        stroke: theme.stroke,
                      )
                    : null,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: 1,
                  // Its content's height, not the room's: a row in a loose box
                  // (a swipe row's, a preview's) stands as tall as it reads.
                  heightFactor: 1,
                  child: row,
                ),
              ),
            ),
          ),
        );
      }
      return _RowChoice(
        t: v.select.clamp(0.0, 1.0),
        child: lacquerTarget(
          layered,
          ConstrainedBox(
            constraints: box,
            child: CustomPaint(
              painter: LacquerPlatePainter(
                LacquerPlate(
                  shape: outline ?? const RoundedRectangleBorder(),
                  colors: c,
                  side: drawn.side,
                  fill:
                      layered.backgroundColor ??
                      c.chosen.withValues(alpha: v.select.clamp(0.0, 1.0)),
                  overlay: lacquerPlateOverlay(
                    v,
                    c.text,
                    metal: c.metal,
                    sheen: theme.ornament.polish,
                  ),
                  stroke: theme.stroke,
                  // A chosen row carries its pins on its dividers.
                  trim: theme.trim,
                  trimColor: c.metal.withValues(
                    alpha: v.select.clamp(0.0, 1.0),
                  ),
                  trimShape: LacquerTrimShape.rules,
                ),
                Directionality.of(context),
              ),
              // Keyboard focus: a wide part's end lines.
              foregroundPainter: LacquerWideLines(c.accent, v.focus),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                // Its content's height, not the room's: a row in a loose box
                // (a swipe row's, a preview's) stands as tall as it reads.
                heightFactor: 1,
                child: row,
              ),
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      return MergeSemantics(child: face(const {}, null));
    }
    return RawButton(
      onPressed: onTap,
      focusNode: focusNode,
      selected: selected,
      // The chosen row reads selected, as the family's chosen rows do.
      semanticSelected: selected ? true : null,
      semanticLabel: semanticLabel ?? (spoken ? names.join('\n') : null),
      excludeSemantics: spoken && below == null && trailing == null,
      // A control at the row's end (its menu, a switch) keeps a node of its
      // own, which a screen reader reaches apart from the row; the row's
      // words still name the row.
      mergeSemantics: trailing == null,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        selected: selected,
        builder: (context, v, _) => face(states, v),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('title', title));
  }
}

// How far the row round a monogram is chosen, 0 to 1 (springing).
class _RowChoice extends InheritedWidget {
  const _RowChoice({required this.t, required super.child});

  final double t;

  static double? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RowChoice>()?.t;

  @override
  bool updateShouldNotify(_RowChoice old) => old.t != t;
}

/// The first letter of a name in a square, at the start of a row.
///
/// It changes its colours in a selected [LacquerListTile]. A screen reader
/// skips it, so the text beside it must say the name.
///
/// ```dart
/// LacquerListTile(leading: const LacquerMonogram(Text('G')), title: const Text('The Great Gatsby'), selected: true)
/// ```
class LacquerMonogram extends StatelessWidget {
  /// A square with [letter].
  const LacquerMonogram(
    this.letter, {
    super.key,
    this.size = 40,
    this.selected,
    this.style,
  });

  /// The letter. Of a [Text], only the first character is shown.
  final Widget letter;

  /// Its width and height.
  final double size;

  /// Whether it is shown as selected; when null, as its row is.
  final bool? selected;

  /// Its style. The theme has none for it.
  ///
  /// Doesn't use `padding` and `iconSize`. Also uses `sideColor`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final t = selected == null
        ? (_RowChoice.of(context) ?? 0.0)
        : (selected! ? 1.0 : 0.0);
    final look = RawStyleOf([style], {if (t >= 0.5) WidgetState.selected});
    final words = lacquerTextOf(letter);
    final box = lacquerSizeOf(look, Size.square(size));
    final face = theme.textTheme.title
        .copyWith(
          fontSize: box.shortestSide * 0.5,
          height: 1,
          color:
              look.foregroundColor ??
              Color.lerp(lacquerMonogramForeground(c), c.ebony, t),
        )
        .merge(look.textStyle);
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _MonogramPainter(
          c,
          t,
          fill: look.backgroundColor,
          edge: look.sideColor,
          side: look.side,
          outline:
              look.shape != null ||
                  look.borderRadius != null ||
                  look.corners != null
              ? lacquerShape(
                  theme,
                  RawCorner.none,
                  corners: look.corners,
                  shape: look.shape,
                  borderRadius: look.borderRadius,
                )
              : null,
          direction: Directionality.of(context),
        ),
        child: SizedBox.fromSize(
          size: box,
          child: Center(
            child: words != null
                ? Text(
                    words.characters.isEmpty ? '' : words.characters.first,
                    textScaler: TextScaler.noScaling,
                    style: face,
                  )
                : MediaQuery.withNoTextScaling(
                    child: lacquerText(letter, style: face),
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
      ..add(DiagnosticsProperty<Widget>('letter', letter))
      ..add(DiagnosticsProperty<bool?>('selected', selected))
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}

class _MonogramPainter extends CustomPainter {
  const _MonogramPainter(
    this.colors,
    this.t, {
    this.fill,
    this.edge,
    this.side,
    this.outline,
    this.direction = TextDirection.ltr,
  });

  final LacquerColors colors;
  final double t;
  final Color? fill;
  final Color? edge;

  /// The border from the style, in place of [edge].
  final BorderSide? side;

  /// The outline from the style; square when null.
  final ShapeBorder? outline;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final r = Offset.zero & size;
    final face = Paint()
      ..color =
          fill ?? Color.lerp(lacquerMonogramBackground(c), c.eggshell, t)!;
    final metal = side?.color ?? edge ?? c.metal;
    final width = switch (side) {
      null => 1.0,
      final s when s.style == BorderStyle.none => 0.0,
      final s => s.width,
    };
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = metal;
    final shape = outline;
    if (shape == null) {
      canvas.drawRect(r, face);
      if (width > 0) canvas.drawRect(r.deflate(width / 2), rim);
      if (t > 0.01) {
        canvas.drawRect(
          r.deflate(3.5),
          rim
            ..strokeWidth = 1
            ..color = metal.withValues(alpha: t),
        );
      }
      return;
    }
    // The style's outline: the inner rim concentric with it.
    canvas.drawPath(shape.getOuterPath(r, textDirection: direction), face);
    if (width > 0) {
      canvas.drawPath(
        lacquerInside(shape, r, width / 2, textDirection: direction),
        rim,
      );
    }
    if (t > 0.01) {
      canvas.drawPath(
        lacquerInside(shape, r, 3.5, textDirection: direction),
        rim
          ..strokeWidth = 1
          ..color = metal.withValues(alpha: t),
      );
    }
  }

  @override
  bool shouldRepaint(_MonogramPainter old) =>
      old.colors != colors ||
      old.t != t ||
      old.fill != fill ||
      old.edge != edge ||
      old.side != side ||
      old.outline != outline ||
      old.direction != direction;
}

/// How much of the theme's frame a [LacquerCard] has.
enum LacquerCardOrnament {
  /// Less of it, for cards in a list or a grid.
  quiet,

  /// All of it, for a card that stands alone. This is the default.
  full,

  /// Only one line, as a card inside another frame has.
  single,
}

/// A card. With [onTap] it can be pressed.
///
/// In a list or a grid, use [LacquerCardOrnament.quiet].
///
/// ```dart
/// LacquerCard(child: Text('17 of 24 books'))
/// ```
class LacquerCard extends StatelessWidget {
  /// A card with [child].
  const LacquerCard({
    super.key,
    required this.child,
    this.ornament = LacquerCardOrnament.full,
    this.hero = false,
    this.padding,
    this.onTap,
    this.semanticLabel,
    this.style,
  });

  /// The content.
  final Widget child;

  /// How much of the theme's frame it has.
  final LacquerCardOrnament ornament;

  /// Whether it is the main card of a page. It then has more space inside.
  final bool hero;

  /// The space inside its border; when null, that of the style, or else 24, or
  /// 28 for a [hero].
  final EdgeInsetsGeometry? padding;

  /// Called when pressed; null for a card that can't be pressed.
  final VoidCallback? onTap;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [LacquerThemeData.cardStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `shadows`.
  final LacquerStyle? style;

  /// The space a card needs above it: none.
  static const double crownRise = 0;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    // Inside another frame a card steps down to one string: the frame
    // round it leads.
    final inner =
        ornament == LacquerCardOrnament.single ||
        LacquerGroundScope.of(context) == LacquerGround.framed &&
            LacquerMerge.resolve(context, kind: LacquerCard) ==
                LacquerMerge.merge;
    final full = ornament == LacquerCardOrnament.full && !inner;
    Widget face(Set<WidgetState> states, LacquerStateValues? v) {
      final c = theme.colors;
      final layered = RawStyleOf([style, theme.cardStyle], states);
      final outline = lacquerOutline(
        theme,
        RawCorner.medium,
        corners: layered.corners,
        shape: layered.shape,
        borderRadius: layered.borderRadius,
      );
      final dir = Directionality.of(context);
      var frame = LacquerFrameChoice.of(theme.ornament, layered);
      final (cut, step) = lacquerOutlineCut(outline, dir);
      final mountRoom = full
          ? LacquerFrameMetrics.mountRoom(frame.mount, cut, step)
          : 0.0;
      final given = (padding ?? layered.padding(dir))?.resolve(dir);
      if (given != null &&
          mountRoom >
              [
                given.left,
                given.top,
                given.right,
                given.bottom,
              ].reduce(math.min)) {
        // Too little room inside for the mount: the corners go bare.
        frame = frame.unmounted;
      }
      final room =
          given ?? EdgeInsets.all(math.max(hero ? 28.0 : 24.0, mountRoom));
      final card = CustomPaint(
        isComplex: full,
        painter: _CardPainter(
          colors: c,
          outline: outline,
          side: layered.side,
          full: full,
          inner: inner,
          frame: frame,
          fill: layered.backgroundColor ?? c.surface,
          edge: layered.sideColor ?? c.metal,
          lift: v == null
              ? const Color(0x00000000)
              : lacquerPlateOverlay(
                  v,
                  c.text,
                  metal: c.metal,
                  sheen: theme.ornament.polish,
                ),
          lines: v == null ? 0 : v.focus,
          stroke: theme.stroke,
          direction: Directionality.of(context),
        ),
        child: Padding(
          padding: room,
          child: LacquerGroundScope(ground: LacquerGround.framed, child: child),
        ),
      );
      // Inside another frame only the card's own style lifts it: the frame
      // round it has the theme's.
      final shadows =
          (inner ? RawStyleOf([style], states) : layered).shadows ?? const [];
      final lifted = shadows.isEmpty
          ? card
          : DecoratedBox(
              decoration: RawShapeDecoration(
                shape: outline.copyWith(side: BorderSide.none),
                shadows: shadows,
              ),
              child: card,
            );
      // The frame is drawn once for its size and kept as a picture; a full
      // card also stands on its own layer, so a scroll or a neighbour's
      // repaint never redraws it.
      return full ? RepaintBoundary(child: lifted) : lifted;
    }

    if (onTap == null) return face(const {}, null);
    return RawButton(
      onPressed: onTap,
      semanticLabel: semanticLabel,
      builder: (context, states, _) => LacquerStateSprings(
        states: states,
        builder: (context, v, _) => face(states, v),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LacquerCardOrnament>('ornament', ornament))
      ..add(FlagProperty('hero', value: hero, ifTrue: 'hero'));
  }
}

class _CardPainter extends CustomPainter {
  const _CardPainter({
    required this.colors,
    required this.outline,
    required this.side,
    required this.full,
    required this.inner,
    required this.frame,
    required this.fill,
    required this.edge,
    required this.lift,
    required this.lines,
    required this.stroke,
    required this.direction,
  });

  final LacquerColors colors;
  final OutlinedBorder outline;
  final BorderSide? side;
  final bool full;
  final bool inner;
  final LacquerFrameChoice frame;
  final Color fill;
  final Color edge;
  final Color lift;
  final double lines;
  final double stroke;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final frame = Offset.zero & size;
    final face = outline.getOuterPath(frame, textDirection: direction);
    // The glint across its top.
    Paint glint(Color from, Color to) => Paint()
      ..shader = RawLinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [from, to],
        stops: const [0, 0.46],
      ).createShader(frame);
    if (_steps(frame) case final steps? when fill.a == 1) {
      final lit = glint(Color.alphaBlend(c.sheen, fill), fill);
      for (final step in steps) {
        canvas.drawRect(step, lit);
      }
    } else {
      canvas
        ..drawPath(face, Paint()..color = fill)
        ..drawPath(face, glint(c.sheen, c.sheen.withValues(alpha: 0)));
    }
    if (lift.a > 0) canvas.drawPath(face, Paint()..color = lift);
    lacquerPaintOutlineFrame(
      canvas,
      frame,
      outline,
      c,
      this.frame.frame,
      fill: fill,
      edge: edge,
      quiet: !full,
      single: inner,
      stroke: stroke,
      side: side,
      direction: direction,
      pitch: this.frame.pitch,
      mount: this.frame.mount,
      structure: this.frame.structure,
    );
    lacquerPaintEndLines(
      canvas,
      frame,
      c.accent,
      lines,
      inset: 10,
      stroke: 1.5,
    );
  }

  // The rectangles its stepped face is made of; null for another outline.
  List<Rect>? _steps(Rect frame) => switch (outline) {
    final LacquerDecoBorder deco => lacquerFillRects(
      lacquerCutCorners(
        frame,
        deco.cutsFor(frame, textDirection: direction),
        step: deco.step,
        foot: deco.foot,
      ),
    ),
    _ => null,
  };

  @override
  bool shouldRepaint(_CardPainter old) =>
      old.colors != colors ||
      old.outline != outline ||
      old.side != side ||
      old.full != full ||
      old.inner != inner ||
      old.frame != frame ||
      old.fill != fill ||
      old.edge != edge ||
      old.lift != lift ||
      old.lines != lines ||
      old.stroke != stroke ||
      old.direction != direction;
}

/// The background of a [LacquerMonogram] that isn't selected.
Color lacquerMonogramBackground(LacquerColors c) =>
    c.brightness == Brightness.dark ? c.raised : c.ebony;

/// The colour of the letter in a [LacquerMonogram] that isn't selected.
Color lacquerMonogramForeground(LacquerColors c) =>
    c.brightness == Brightness.dark
    ? c.accent
    : Color.lerp(c.metal, const Color(0xFFFFFFFF), 0.3)!;
