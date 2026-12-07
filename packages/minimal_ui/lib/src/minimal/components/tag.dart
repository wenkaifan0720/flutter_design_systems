/// Static status labels and the tone palette they share: the palette is
/// here because status, badge and KPI components speak in it too.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';

import '../helpers/cap_label.dart';
import '../helpers/styled.dart';
import '../helpers/slots.dart';
import '../theme.dart';

/// Semantic colors for statuses, badges, tags and changes in a metric.
enum MinimalTone {
  /// Plain: no meaning beyond the text.
  neutral,

  /// The primary: new, current, chosen.
  primary,

  /// Done or healthy.
  success,

  /// Needs a look.
  warning,

  /// Failed or destructive.
  destructive,
}

/// The colours one [MinimalTone] resolves to in the active theme.
@immutable
class MinimalToneColors {
  /// Creates the resolved colours of a tone.
  const MinimalToneColors({
    required this.foreground,
    required this.background,
    required this.indicator,
  });

  /// Text and thin-glyph colour: the tone's colour role (`successText`, ...),
  /// which clears AA on the page background and on [background].
  final Color foreground;

  /// The quiet fill behind a tinted label or row.
  final Color background;

  /// The status dot, bars and small solid marks: the tone's fill colour.
  final Color indicator;
}

/// Resolves a [MinimalTone] against the theme: `t.tone(MinimalTone.warning).indicator`.
extension MinimalToneTheme on MinimalThemeData {
  /// The colours [tone] resolves to in this theme.
  MinimalToneColors tone(MinimalTone tone) => switch (tone) {
    // The neutral dot is the quiet ink, as its words are: the placeholder
    // ink (textTertiary) read as disabled, and by night all but sank.
    MinimalTone.neutral => MinimalToneColors(
      foreground: mutedForeground,
      background: muted,
      indicator: mutedForeground,
    ),
    MinimalTone.primary => MinimalToneColors(
      foreground: primaryText,
      background: primarySubtle,
      indicator: primary,
    ),
    MinimalTone.success => MinimalToneColors(
      foreground: successText,
      background: successSubtle,
      indicator: success,
    ),
    MinimalTone.warning => MinimalToneColors(
      foreground: warningText,
      background: warningSubtle,
      indicator: warning,
    ),
    MinimalTone.destructive => MinimalToneColors(
      foreground: destructiveText,
      background: destructiveSubtle,
      indicator: destructive,
    ),
  };
}

/// A small static label ("Paid", "New", "Overdue", "v2.4"): 20 px tall on
/// the small radius, its tone's quiet fill behind the tone's colour in the
/// caption register. A tag says what a record IS; it is never a control —
/// a filter is a chip, a status with a dot is a badge.
///
/// The neutral tone carries a hairline so it still reads as an object on
/// the page background, where its fill is nearly the background itself.
///
/// [dot] is the LABEL register — a record's category (`Bug`, `Design`)
/// rather than its state: every label draws the same neutral pill, its
/// words in the text colour, and only a 6 px dot in the named tone tells them
/// apart. A column of labels then reads as one thing; tinted fills stay
/// for states that need the eye.
///
/// ```dart
/// MinimalTag(Text('Overdue'), tone: MinimalTone.destructive)
/// ```
///
/// ```dart
/// MinimalTag(Text('Bug'), dot: MinimalTone.destructive)
/// ```
class MinimalTag extends StatelessWidget {
  /// A tag saying [label].
  const MinimalTag(
    this.label, {
    super.key,
    this.tone = MinimalTone.neutral,
    this.icon,
    this.dot,
    this.style,
  });

  /// What it says.
  final Widget label;

  /// Its tint.
  final MinimalTone tone;

  /// Draw the label register: a neutral pill led by a dot in this tone
  /// ([tone] is then ignored).
  final MinimalTone? dot;

  /// A 12 px glyph before the label, in the tone's colour; it grows with the
  /// reader's text, as the label does.
  final Widget? icon;

  /// The pill's style, over `components.tag`: `fill` is the pill (the
  /// tone's tint unless given), `side` (or `edge`) its border (the neutral
  /// tag's hairline unless given), `shape`, `borderRadius` and `corners`
  /// its outline, `depth` and `shadows` lift it, `padding` is its space,
  /// `minimumSize`, `maximumSize` and `fixedSize` its size, `foreground`
  /// colours the text and glyph, `textStyle` merges over the text, and
  /// `iconColor` and `iconSize` set the glyph. The label register's dot
  /// keeps its tone.
  final MinimalStyle? style;

  /// The tag's height at the default text scale.
  static const double height = 20;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final mark = dot;
    final neutral = mark != null || tone == MinimalTone.neutral;
    final colors = t.tone(mark == null ? tone : MinimalTone.neutral);
    final so = RawStyleOf([style, t.components.tag], const {});
    final ink =
        so.foregroundColor ?? (mark == null ? colors.foreground : t.foreground);
    final glyph = icon;
    final shape = so.outline(t, RawCorner.extraSmall);
    final edge =
        so.side ??
        (so.sideColor != null || neutral
            ? minimalLineSide(so.sideColor ?? t.border, t.hairline)
            : null);
    // The glyph grows with the reader's text, as the words do; the dot is a
    // mark of colour and keeps its 6 px.
    final scale = MediaQuery.textScalerOf(context);
    return Container(
      constraints: so.boxConstraints(const BoxConstraints(minHeight: height)),
      padding:
          so.paddingIn(context) ??
          const EdgeInsets.symmetric(
            horizontal: _padX,
            vertical: MinimalSpacing.s2,
          ),
      decoration: minimalFrame(
        shape,
        fill: so.backgroundColor ?? colors.background,
        shadows: so.lift(t, null),
      ),
      // The neutral tag's hairline, inside its edge, so it stands as tall
      // and as tight as a toned tag.
      foregroundDecoration: edge == null
          ? null
          : minimalFrame(shape, side: edge),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (mark != null) ...[
            Container(
              width: _dot,
              height: _dot,
              decoration: BoxDecoration(
                color: t.tone(mark).indicator,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox.square(dimension: MinimalSpacing.s4 + 1),
          ] else if (glyph != null) ...[
            minimalGlyph(
              glyph,
              size: scale.scale(so.iconSize ?? _glyph),
              color: so.iconColor ?? ink,
            ),
            const SizedBox.square(dimension: MinimalSpacing.s4),
          ],
          Flexible(
            child: minimalCapLabel(
              minimalText(
                label,
                style: so.text(t.caption.medium, ink),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A tag's glyph: a step under the 14 px pill glyph.
  static const double _glyph = 12;

  /// The label register's dot: a badge's.
  static const double _dot = 6;

  /// The space either side of the label.
  static const double _padX = 6;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        EnumProperty<MinimalTone>(
          'tone',
          tone,
          defaultValue: MinimalTone.neutral,
        ),
      )
      ..add(EnumProperty<MinimalTone>('dot', dot, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
