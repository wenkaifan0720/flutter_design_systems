/// Lacquer's lists and cards: rows on the lacquer with hairlines between
/// them, a chosen row's eggshell monogram, section heads in tracked brass
/// capitals with speed lines after them, and the Deco card: its corners
/// stepped alike on all four, its ornament in its border (the theme's
/// frame), the whole frame on a card standing alone and the least of it on
/// a card repeated in a list.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'border.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'theme.dart';
import 'ground.dart';
import 'merge.dart';
import 'wide_focus.dart';

/// A section's head: its title in tracked brass capitals with the theme's
/// rule ([LacquerOrnament.rule], three speed lines as drawn) running on
/// after it to the end, an optional [trailing] part at its end.
///
/// ```dart
/// const LacquerSectionHeader(Text('Details'))
/// ```
class LacquerSectionHeader extends StatelessWidget {
  /// A head reading [title].
  const LacquerSectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.style,
  });

  /// Its text: a [Text] is set in tracked capitals, any other widget as
  /// given.
  final Widget title;

  /// A part at its end (a text button).
  final Widget? trailing;

  /// Overrides, over [LacquerThemeData.sectionHeaderStyle]: padding,
  /// foreground (the text), edge (the rule).
  ///
  /// Also `textStyle` over its text; and `fixedSize`, `minimumSize` or
  /// `maximumSize` its size.
  ///
  /// Reads only `foreground`, `edge`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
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
    return Semantics(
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

/// Rows with hairlines between them, on the lacquer.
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

  /// Whether hairlines stand between them (and under the last).
  final bool ruled;

  /// Overrides: `side` the hairlines (a bare side: none) and `edge` their
  /// colour.
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius` and `corners`.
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

/// A row: an optional [leading] part, its [title] (and [subtitle] under
/// it), a [value] or a [trailing] part at its end. A row that only shows a
/// [value] draws its title as a quiet key; one pressed to change it is a
/// setting, drawn as the switch and check rows are (its title in the body,
/// at least 56 tall), so they stand in one list as one form. With [onTap]
/// the row is a button: a hover lifts the lacquer, a press polishes it toward brass,
/// keyboard focus raises inlaid lines at its ends. The [selected] row
/// stands a step apart (up in dark mode, down in light mode, [LacquerColors.chosen]),
/// and a [LacquerMonogram] at its start turns eggshell.
///
/// ```dart
/// LacquerListTile(title: const Text('Shelf'), value: const Text('Fiction'))
/// ```
class LacquerListTile extends StatelessWidget {
  /// A row.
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
    this.style,
  });

  /// Its text.
  final Widget title;

  /// A line under them.
  final Widget? subtitle;

  /// A part at its start (a cover, a glyph).
  final Widget? leading;

  /// A part at its end (a menu button, a chevron).
  /// On a row that presses, a control there keeps a node of its own: a screen
  /// reader reaches it apart from the row, and its press runs it, not the row.
  final Widget? trailing;

  /// A value at its end, in its own text ("Fiction"). Without [onTap] the
  /// title beside it turns a quiet key (a fact); with it, the row is a
  /// setting pressed to change, its title and height a switch row's.
  final Widget? value;

  /// A part under the text (a tag).
  final Widget? below;

  /// What a press does; null, the row is not a button.
  final VoidCallback? onTap;

  /// Whether it is the chosen row (a list beside its detail); with [onTap], a
  /// screen reader hears it selected.
  final bool selected;

  /// Its name to a screen reader, when not its text.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.listTileStyle].
  ///
  /// Also `shape`, `borderRadius` or `corners` its outline, the lines inside it
  /// concentric; `side` its border; `textStyle` over its text; `iconSize` its
  /// glyphs; and `fixedSize` or `maximumSize` its size.
  ///
  /// Reads only `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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
                                color: off
                                    ? c.textDisabled
                                    : keyed
                                    ? c.textMuted
                                    : c.text,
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
        final tint = selected ? c.chosen : const Color(0x00000000);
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
                  fill: c.chosen.withValues(alpha: v.select.clamp(0.0, 1.0)),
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

/// A monogram tile: one letter (a book's, a person's) at a row's start.
/// At rest it is lacquer (ebony in light mode) with a brass border and a brass
/// letter; in a chosen row it turns eggshell with a double brass border and an
/// ebony letter. It follows its [LacquerListTile]'s choice unless
/// [selected] is given. Decorative: the row says the name.
///
/// ```dart
/// LacquerListTile(leading: const LacquerMonogram(Text('G')), title: const Text('The Great Gatsby'), selected: true)
/// ```
class LacquerMonogram extends StatelessWidget {
  /// A tile showing [letter].
  const LacquerMonogram(
    this.letter, {
    super.key,
    this.size = 40,
    this.selected,
    this.style,
  });

  /// Its letter: a [Text]'s first character is shown; any other widget is
  /// laid out as given, in the letter's style.
  final Widget letter;

  /// Its width and height.
  final double size;

  /// Whether it shows chosen; its row's choice when null.
  final bool? selected;

  /// Overrides at its states (selected once chosen): `fill` the tile,
  /// `foreground` the letter, `edge` the brass borders and `textStyle` over the
  /// letter's typeface; `side` the outer border, `shape`, `borderRadius` or
  /// `corners` its outline (the inner border concentric) and `fixedSize`,
  /// `minimumSize` or `maximumSize` its size. `depth` and `shadows` don't
  /// apply: a monogram is inlaid flat and casts no shadow.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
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

  /// The style's border, over [edge] and the 1 hairline.
  final BorderSide? side;

  /// The style's outline; null, square.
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

/// How much of the theme's frame a [LacquerCard] draws.
///
/// Not the theme's [LacquerOrnament], which picks the layers the whole look
/// wears (the frame's pattern, the trim, the polish): this picks how much of
/// that frame one card draws, less for a card repeated down a list.
enum LacquerCardOrnament {
  /// The least of the theme's frame: a card repeated in a list or a grid,
  /// so a long list stays light (two crosscuts at a corner instead of
  /// three; the chevron's and the pearl's strings with their keystones
  /// only, the run between them left out).
  quiet,

  /// The whole frame: a card standing on its own. Nothing rises above its
  /// top edge or stands at its foot; the ornament is in its border.
  full,

  /// One string and no pattern: a tile beside a showpiece card, so one
  /// frame leads the screen. A card inside another frame draws this
  /// whatever it asks for.
  single,
}

/// A Deco card: its corners stepped twice, alike on all four, its border
/// the theme's [LacquerFrame] (ribbed stringing, a chevron fret rail or
/// perle et bâton, each set between two strings). Standing on its own
/// ([ornament] full, the default) it wears the whole frame; repeated in a
/// list or a grid it takes [LacquerCardOrnament.quiet], the least of it. The [hero] card is the
/// screen's showpiece, with more space inside. With [onTap] the card is a
/// button.
///
/// ```dart
/// LacquerCard(child: Text('17 of 24 books'))
/// ```
class LacquerCard extends StatelessWidget {
  /// A card round [child].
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

  /// What it holds.
  final Widget child;

  /// How much ornament it wears.
  final LacquerCardOrnament ornament;

  /// Whether it is the screen's showpiece.
  final bool hero;

  /// The space round [child] inside the frame; 24 (28 on a hero) when null.
  final EdgeInsetsGeometry? padding;

  /// What a press does; null, not a button.
  final VoidCallback? onTap;

  /// Its name to a screen reader, as a button.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.cardStyle]: `fill`, `edge` (the
  /// stringing), `side` (a border round the outline, its own width), `shape`
  /// (any outline: the frame's two strings follow one that is not a
  /// [LacquerDecoBorder]), `borderRadius` or `corners` (each corner's cut,
  /// cut as [LacquerOrnament.step] says; square leaves none), `padding` and
  /// the frame's own slots ([LacquerFrameSlots]: its band, pitch, corner
  /// mount and structure).
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding` and the frame's slots. A card standing alone makes room for
  /// a corner mount inside when its padding is its own; given less padding
  /// than the mount needs, it goes without the mount.
  final LacquerStyle? style;

  /// How far above its edge a card keeps space: none, since the ornament
  /// lives in the border.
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
      // The frame is drawn once for its size and kept as a picture; a full
      // card also stands on its own layer, so a scroll or a neighbour's
      // repaint never redraws it.
      return full ? RepaintBoundary(child: card) : card;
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
    canvas.drawPath(face, Paint()..color = fill);
    // The glint across its top.
    canvas.drawPath(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.sheen, c.sheen.withValues(alpha: 0)],
          stops: const [0, 0.46],
        ).createShader(frame),
    );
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

/// A [LacquerMonogram] tile's surface at rest: lacquer in dark mode, ebony in light mode.
Color lacquerMonogramBackground(LacquerColors c) =>
    c.brightness == Brightness.dark ? c.raised : c.ebony;

/// A [LacquerMonogram] tile's letter at rest: brass that reads on its surface.
Color lacquerMonogramForeground(LacquerColors c) =>
    c.brightness == Brightness.dark
    ? c.accent
    : Color.lerp(c.metal, const Color(0xFFFFFFFF), 0.3)!;
