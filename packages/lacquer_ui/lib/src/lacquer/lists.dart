/// Lacquer's lists and cards: rows on the lacquer with hairlines between
/// them, a chosen row's eggshell monogram, section heads in tracked brass
/// capitals with speed lines after them, and the Deco card: its corners
/// stepped alike on all four, its ornament in its border (the theme's
/// frame), the whole frame on a card standing alone and the least of it on
/// a card repeated in a list.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'corners.dart';
import 'border.dart';
import 'paint.dart';
import 'plate.dart';
import 'states.dart';
import 'theme.dart';

/// A section's head: its title in tracked brass capitals with three speed
/// lines running on after it to the end, an optional [trailing] part at
/// its end.
///
/// ```dart
/// const LacquerSectionHeader('Details')
/// ```
class LacquerSectionHeader extends StatelessWidget {
  /// A head reading [title].
  const LacquerSectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.style,
  });

  /// Its words (set in capitals).
  final String title;

  /// A part at its end (a text button).
  final Widget? trailing;

  /// Overrides, over [LacquerThemeData.sectionHeaderStyle]: padding,
  /// foreground (the words), edge (the speed lines).
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final words = title.toUpperCase();
    final text = theme.textTheme.label.copyWith(
      color: layered.foreground ?? c.accent,
    );
    return Semantics(
      header: true,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.only(
              top: LacquerSpacing.large,
              bottom: LacquerSpacing.medium,
            ),
        child: Row(
          children: [
            Expanded(
              child: CustomPaint(
                foregroundPainter: theme.ornament.sectionRules
                    ? _LinesAfterWords(
                        words: words,
                        style: text,
                        scaler: MediaQuery.textScalerOf(context),
                        direction: Directionality.of(context),
                        color: layered.edge ?? c.metal,
                      )
                    : null,
                child: Text(words, semanticsLabel: title, style: text),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: LacquerSpacing.small),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('title', title));
  }
}

// The speed lines run from after the title's last line to the end, centred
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
    required this.color,
  });

  final String words;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final Color color;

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
    lacquerPaintSpeedLines(
      canvas,
      Rect.fromLTRB(from, centre - 5.5, to, centre + 5.5),
      color,
      direction: direction,
    );
  }

  @override
  bool shouldRepaint(_LinesAfterWords old) =>
      old.words != words ||
      old.style != style ||
      old.scaler != scaler ||
      old.direction != direction ||
      old.color != color;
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
  });

  /// The rows.
  final List<Widget> children;

  /// Whether hairlines stand between them (and under the last).
  final bool ruled;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final line = BorderSide(color: theme.colors.line, width: theme.stroke);
    return Column(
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
  }
}

/// A row: an optional [leading] part, its [title] (and [subtitle] under
/// it), a [value] or a [trailing] part at its end. With [onTap] the row is
/// a button: a hover lifts the lacquer, a press polishes it toward brass,
/// keyboard focus raises inlaid lines at its ends. The [selected] row
/// stands a step apart (up by night, down by day, [LacquerColors.chosen]),
/// and a [LacquerMonogram] at its start turns eggshell.
///
/// ```dart
/// LacquerListTile(title: 'Shelf', value: 'Fiction')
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

  /// Its words.
  final String title;

  /// A line under them.
  final String? subtitle;

  /// A part at its start (a cover, a glyph).
  final Widget? leading;

  /// A part at its end (a menu button, a chevron).
  final Widget? trailing;

  /// A value at its end, in its own words ("Fiction").
  final String? value;

  /// A part under the words (a tag).
  final Widget? below;

  /// What a press does; null, the row is not a button.
  final VoidCallback? onTap;

  /// Whether it is the chosen row (a list beside its detail).
  final bool selected;

  /// Its name to a screen reader, when not its words.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.listTileStyle].
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    Widget face(Set<WidgetState> states, LacquerStateValues? v) {
      final c = theme.colors;
      final layered = RawStyleOf([style, theme.listTileStyle], states);
      final off = states.contains(WidgetState.disabled);
      final said = v != null;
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
                    child: Text(
                      title,
                      style:
                          (value != null
                                  ? theme.textTheme.secondary
                                  : theme.textTheme.body.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ))
                              .copyWith(
                                color: off
                                    ? c.inkDisabled
                                    : value != null
                                    ? c.inkMuted
                                    : c.ink,
                              ),
                    ),
                  ),
                  if (subtitle != null)
                    ExcludeSemantics(
                      excluding: said,
                      child: Text(subtitle!, style: theme.textTheme.secondary),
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
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.body.copyWith(
                        color: off ? c.inkDisabled : c.ink,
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
                data: IconThemeData(color: c.inkMuted, size: 18),
                child: trailing!,
              ),
            ],
          ],
        ),
      );
      final minHeight = layered.minimumSize?.height ?? 52.0;
      if (v == null) {
        return _RowChoice(
          t: selected ? 1 : 0,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? c.chosen : const Color(0x00000000),
              ),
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
                  child: row,
                ),
              ),
            ),
          ),
        );
      }
      return _RowChoice(
        t: v.select.clamp(0.0, 1.0),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: CustomPaint(
            painter: LacquerPlatePainter(
              LacquerPlate(
                shape: const RoundedRectangleBorder(),
                colors: c,
                fill: c.chosen.withValues(alpha: v.select.clamp(0.0, 1.0)),
                overlay: lacquerPlateOverlay(
                  v,
                  c.ink,
                  metal: c.metal,
                  sheen: theme.ornament.polish,
                ),
                lines: c.accent,
                linesT: v.focus,
                linesInset: 5,
                stroke: theme.stroke,
                // A chosen row carries its pins on its dividers.
                trim: theme.trim,
                trimColor: c.metal.withValues(alpha: v.select.clamp(0.0, 1.0)),
                trimShape: LacquerTrimShape.rules,
              ),
              Directionality.of(context),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              child: row,
            ),
          ),
        ),
      );
    }

    final names = [title, ?subtitle, ?value].join('\n');
    if (onTap == null) {
      return MergeSemantics(child: face(const {}, null));
    }
    return RawButton(
      onPressed: onTap,
      selected: selected,
      semanticLabel: semanticLabel ?? names,
      excludeSemantics: below == null && trailing == null,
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
    properties.add(StringProperty('title', title));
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
/// At rest it is lacquer (ebony by day) with a brass rim and a brass
/// letter; in a chosen row it turns eggshell with a double brass rim and an
/// ebony letter. It follows its [LacquerListTile]'s choice unless
/// [selected] is given. Decorative: the row says the name.
///
/// ```dart
/// LacquerListTile(leading: const LacquerMonogram('G'), title: 'The Great Gatsby', selected: true)
/// ```
class LacquerMonogram extends StatelessWidget {
  /// A tile showing [letter].
  const LacquerMonogram(
    this.letter, {
    super.key,
    this.size = 40,
    this.selected,
  });

  /// Its letter (the first character is shown).
  final String letter;

  /// Its width and height.
  final double size;

  /// Whether it shows chosen; its row's choice when null.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final t = selected == null
        ? (_RowChoice.of(context) ?? 0.0)
        : (selected! ? 1.0 : 0.0);
    final glyph = letter.characters.isEmpty ? '' : letter.characters.first;
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _MonogramPainter(c, t),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Text(
              glyph,
              textScaler: TextScaler.noScaling,
              style: theme.textTheme.title.copyWith(
                fontSize: size * 0.5,
                height: 1,
                color: Color.lerp(lacquerMonogramInk(c), c.ebony, t),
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
      ..add(StringProperty('letter', letter))
      ..add(DiagnosticsProperty<bool?>('selected', selected));
  }
}

class _MonogramPainter extends CustomPainter {
  const _MonogramPainter(this.colors, this.t);

  final LacquerColors colors;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors;
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()..color = Color.lerp(lacquerMonogramFace(c), c.eggshell, t)!,
    );
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = c.metal;
    canvas.drawRect(r.deflate(0.5), rim);
    if (t > 0.01) {
      canvas.drawRect(
        r.deflate(3.5),
        rim..color = c.metal.withValues(alpha: t),
      );
    }
  }

  @override
  bool shouldRepaint(_MonogramPainter old) =>
      old.colors != colors || old.t != t;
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
}

/// A Deco card: its corners stepped twice, alike on all four, its border
/// the theme's [LacquerFrame] (ribbed stringing, a chevron fret rail or
/// perle et bâton, each set between two strings). Standing on its own
/// ([ornament] full, the default) it wears the whole frame; repeated in a
/// list or a grid it takes [LacquerCardOrnament.quiet], the least of it. The [hero] card is the
/// screen's showpiece, with more room inside. With [onTap] the card is a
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

  /// The room round [child] inside the frame; 24 (28 on a hero) when null.
  final EdgeInsetsGeometry? padding;

  /// What a press does; null, not a button.
  final VoidCallback? onTap;

  /// Its name to a screen reader, as a button.
  final String? semanticLabel;

  /// Overrides, over [LacquerThemeData.cardStyle]: fill, edge (the
  /// stringing), padding, and `corners`: one step on all four, square to
  /// medium (the default), sizes the stepped cut; square leaves none.
  final LacquerStyle? style;

  /// How far above its edge a card keeps room: none, since the ornament
  /// lives in the border.
  static const double crownRise = 0;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final full = ornament == LacquerCardOrnament.full;
    Widget face(Set<WidgetState> states, LacquerStateValues? v) {
      final c = theme.colors;
      final layered = RawStyleOf([style, theme.cardStyle], states);
      final cut = lacquerCut(
        theme,
        lacquerCorners(RawCorner.medium, layered.corners).topStart ??
            RawCorner.medium,
      );
      final room =
          (padding ??
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsets.all(hero ? 28 : 24))
              .resolve(Directionality.of(context));
      final card = CustomPaint(
        isComplex: full,
        painter: _CardPainter(
          colors: c,
          cut: cut,
          full: full,
          frame: theme.frame,
          fill: layered.fill ?? c.surface,
          edge: layered.edge ?? c.metal,
          lift: v == null
              ? const Color(0x00000000)
              : lacquerPlateOverlay(
                  v,
                  c.ink,
                  metal: c.metal,
                  sheen: theme.ornament.polish,
                ),
          lines: v == null ? 0 : v.focus,
          stroke: theme.stroke,
          direction: Directionality.of(context),
        ),
        child: Padding(padding: room, child: child),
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
    required this.cut,
    required this.full,
    required this.frame,
    required this.fill,
    required this.edge,
    required this.lift,
    required this.lines,
    required this.stroke,
    required this.direction,
  });

  final LacquerColors colors;
  final double cut;
  final bool full;
  final LacquerFrame frame;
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
    final face = lacquerDecoPath(frame, cut);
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
    lacquerPaintFrame(
      canvas,
      frame,
      cut,
      c,
      this.frame,
      fill: fill,
      edge: edge,
      quiet: !full,
      stroke: stroke,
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
      old.cut != cut ||
      old.full != full ||
      old.frame != frame ||
      old.fill != fill ||
      old.edge != edge ||
      old.lift != lift ||
      old.lines != lines ||
      old.stroke != stroke ||
      old.direction != direction;
}

/// A [LacquerMonogram] tile's face at rest: lacquer by night, ebony by day.
Color lacquerMonogramFace(LacquerColors c) =>
    c.brightness == Brightness.dark ? c.raised : c.ebony;

/// A [LacquerMonogram] tile's letter at rest: brass that reads 4.5:1 on its
/// face.
Color lacquerMonogramInk(LacquerColors c) => c.brightness == Brightness.dark
    ? c.accent
    : Color.lerp(c.metal, const Color(0xFFFFFFFF), 0.3)!;
