// Heads and small words: lettered titles, a section's head on the gutter, a panel's head, labels, tags and the small print.
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'frames.dart';
import 'parts/geometry.dart';
import 'layout.dart';
import 'theme.dart';
import 'localizations.dart';
import 'press.dart';
import 'parts/cap_label.dart';
import 'parts/field_label.dart';
import 'parts/glyph_box.dart';
import 'parts/lettering.dart' show comicDisplayFor, comicMarkedLeading;
import 'component_themes.dart' show ComicStyle;
import 'parts/content.dart';
import 'parts/style_guard.dart';
import 'styled.dart' show comicBorderSide;
import 'knobs.dart' show ComicSpace;
import 'parts/glyph.dart';

import 'parts/corners.dart';

/// Text in Comic's capital letters, for a title of your own.
///
/// ```dart
/// ComicLetters('All six of us!')
/// ```
class ComicLetters extends StatelessWidget {
  /// Creates a [ComicLetters].
  const ComicLetters(
    this.words, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
  }) : assert(
         maxLines == null || maxLines > 0,
         'lettering shows at least one line',
       );

  /// The text. Write it in normal case.
  final String words;

  /// The text style; that of a panel's title when null.
  final TextStyle? style;

  /// How the text is aligned.
  final TextAlign? textAlign;

  /// The most lines; null for no limit.
  final int? maxLines;
  @override
  Widget build(BuildContext context) => Text(
    upperCaseFor(words, Localizations.maybeLocaleOf(context)),
    semanticsLabel: words,
    style: style != null
        ? comicMarkedLeading(
            words,
            style!,
            locale: Localizations.maybeLocaleOf(context),
          )
        : comicDisplayFor(
            words,
            ComicTheme.of(context).type.panel,
            locale: Localizations.maybeLocaleOf(context),
          ),
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('words', words))
      ..add(DiagnosticsProperty<TextStyle>('style', style, defaultValue: null))
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// A heading above a section of a page, with an optional [note].
///
/// ```dart
/// ComicSectionHeader(Text('Coming up'), note: Text('Next three weeks'))
/// ```
class ComicSectionHeader extends StatelessWidget {
  /// A heading with [title].
  const ComicSectionHeader(this.title, {super.key, this.note, this.style});

  /// The heading.
  final Widget title;

  /// A small text after the heading.
  final Widget? note;

  /// Its style, over [ComicComponentThemes.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.sectionHeaderStyle,
    ], const {});
    var lettering = comicDisplayFor(
      comicTextOf(title) ?? '',
      t.type.section,
      locale: Localizations.maybeLocaleOf(context),
    ).merge(look.textStyle);
    if (look.foregroundColor != null) {
      lettering = lettering.copyWith(color: look.foregroundColor);
    }
    final head = comicText(title, lettering, capitals: true);
    // The title alone is the header, so the note after it reads as words of
    // its own.
    final heading = Semantics(container: true, header: true, child: head);
    final small = note == null
        ? null
        : comicText(
            note!,
            t.type.label.copyWith(color: t.colors.textSecondary),
            capitals: true,
          );
    final header = comicSized(
      look,
      Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsets.fromLTRB(
              ComicSpace.fine,
              t.desk ? ComicSpace.room : ComicSpace.gap,
              ComicSpace.fine,
              0,
            ),
        child: small == null
            ? heading
            : LayoutBuilder(
                builder: (context, box) {
                  // Words other than a Text are not measured: the note goes under.
                  double wide(Widget x) {
                    if (x is! Text || x.data == null) return double.infinity;
                    final tp = TextPainter(
                      text: TextSpan(text: x.data, style: x.style),
                      textDirection: Directionality.of(context),
                      maxLines: 1,
                      textScaler: MediaQuery.textScalerOf(context),
                    )..layout();
                    final w = tp.width;
                    tp.dispose();
                    return w;
                  }

                  final fits =
                      !box.hasBoundedWidth ||
                      wide(head) + 12 + wide(small) <= box.maxWidth;
                  return fits
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            heading,
                            const SizedBox(width: ComicSpace.near),
                            Flexible(child: small),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            heading,
                            const SizedBox(height: ComicSpace.tight),
                            small,
                          ],
                        );
                },
              ),
      ),
    );
    // For the contents of a page.
    final name = comicTextOf(title);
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
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The heading of a panel, with a text below it and a link or a widget at its
/// end.
///
/// ```dart
/// ComicPanelHead(Text('Who owes who'), sub: Text('Since the last settle-up'), more: Text('See all'), onMore: () {})
/// ```
class ComicPanelHead extends StatelessWidget {
  /// A heading with [title].
  const ComicPanelHead(
    this.title, {
    super.key,
    this.sub,
    this.more,
    this.onMore,
    this.trailing,
    this.style,
    this.gapBelow = 12,
  });

  /// The heading.
  final Widget title;

  /// The text below the heading.
  final Widget? sub;

  /// The label of the link at the end.
  final Widget? more;

  /// Called when the link is pressed.
  final VoidCallback? onMore;

  /// Something at the end, in place of the link.
  final Widget? trailing;

  /// Its style, over [ComicComponentThemes.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The space below, in logical pixels.
  final double gapBelow;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.sectionHeaderStyle,
    ], const {});
    final Widget head;
    if (title case Text(data: final words?, style: final own)) {
      var lettering = own == null && look.textStyle == null
          ? null
          : comicDisplayFor(
              words,
              t.type.panel,
              locale: Localizations.maybeLocaleOf(context),
            ).merge(own).merge(look.textStyle);
      if (look.foregroundColor != null) {
        lettering =
            (lettering ??
                    comicDisplayFor(
                      words,
                      t.type.panel,
                      locale: Localizations.maybeLocaleOf(context),
                    ))
                .copyWith(color: look.foregroundColor);
      }
      head = ComicLetters(
        words,
        style: lettering,
        textAlign: (title as Text).textAlign,
        maxLines: (title as Text).maxLines,
      );
    } else {
      head = DefaultTextStyle.merge(
        style: t.type.panel
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor),
        child: title,
      );
    }
    return comicSized(
      look,
      Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsets.only(bottom: gapBelow),
        // The title keeps most of the row: a long note beside it wraps, it doesn't crush it.
        child: ComicFitRow(
          fill: 0,
          fillShare: .58,
          gap: 10,
          align: ComicFitAlign.bottom,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                head,
                if (sub != null) ...[
                  const SizedBox(height: ComicSpace.tight),
                  comicText(sub!, t.type.small),
                ],
              ],
            ),
            if (trailing != null)
              trailing!
            else if (more != null)
              ComicMoreLink(more!, onPressed: onMore),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('sub', sub, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('more', more, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onMore', onMore))
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DoubleProperty('gapBelow', gapBelow, defaultValue: 12));
  }
}

/// A rating with stars, only to show.
///
/// For one that the user gives, use [ComicRating].
///
/// ```dart
/// ComicStars(4)
/// ```
class ComicStars extends StatelessWidget {
  /// A rating of [count] out of [of] stars.
  const ComicStars(
    this.count, {
    super.key,
    this.of = 5,
    this.size = 13,
    this.onPaper = false,
    this.semanticLabel,
    this.style,
  });

  /// The rating for a screen reader; when null, "4 of 5" in the app's language.
  final String? semanticLabel;

  /// Its style, over [ComicComponentThemes.ratingStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `side`.
  final ComicStyle? style;

  /// The number of filled stars.
  final int count;

  /// The number of all stars.
  final int of;

  /// The size of a star, in logical pixels.
  final double size;

  /// Whether it is in a balloon, which is light in dark mode too.
  final bool onPaper;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.ratingStyle], const {});
    return Semantics(
      label: semanticLabel ?? ComicLocalizations.of(context).rating(count, of),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < of; i++)
            comicOwnSize(
              // A sixth of a star between neighbours: at 1 px the arm tips meet and the row reads as one strip.
              width: size + math.max(1, size / 6),
              height: size,
              child: CustomPaint(
                painter: _StarPainter(
                  i < count
                      ? look.backgroundColor ?? c.caption
                      : (onPaper ? c.paper : c.card),
                  look.sideColor ??
                      look.side?.color ??
                      (onPaper ? c.onPaper : c.text),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('count', count))
      ..add(IntProperty('of', of, defaultValue: 5))
      ..add(DoubleProperty('size', size, defaultValue: 13))
      ..add(
        FlagProperty(
          'onPaper',
          value: onPaper,
          ifTrue: 'onPaper',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.fill, this.line, [this.width = 1.1]);
  final double width;
  final Color fill, line;
  @override
  void paint(Canvas canvas, Size s) {
    final r = s.height / 2 - .6;
    final star = comicPolyPath([
      for (var i = 0; i < 10; i++)
        comicPolar(
          s.width / 2,
          s.height / 2 + .4,
          i.isEven ? r : r * .48,
          90.0 + i * 36,
        ),
    ]);
    canvas.drawPath(star, comicFillPaint(fill));
    if (width > 0) canvas.drawPath(star, comicStrokePaint(line, width));
  }

  @override
  bool shouldRepaint(_StarPainter o) =>
      o.fill != fill || o.line != line || o.width != width;
}

/// A link with an arrow, such as "Show all".
///
/// ```dart
/// ComicMoreLink(Text('See all'), onPressed: () {})
/// ```
class ComicMoreLink extends StatelessWidget {
  /// A link with [label].
  const ComicMoreLink(
    this.label, {
    super.key,
    this.style,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// Its style.
  ///
  /// Uses only `foregroundColor`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final ComicStyle? style;

  /// {@macro comic.label}
  final Widget label;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style], const {});
    final ink = look.foregroundColor ?? t.colors.shadeText;
    return comicSized(
      look,
      ComicPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        semanticLabel: comicTextOf(label),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: comicText(
                label,
                t.type
                    .text(14, 1.3, weight: FontWeight.w700, color: ink)
                    .merge(look.textStyle),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: ComicSpace.fine),
            ComicGlyph(RawGlyph.chevronEnd, size: 16, color: ink),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// A small label in capitals, such as above a column.
///
/// ```dart
/// ComicLabel(Text('How many'))
/// ```
class ComicLabel extends StatelessWidget {
  /// A label with a text.
  const ComicLabel(this.label, {super.key, this.quiet = false, this.style});

  /// The label.
  final Widget label;

  /// Whether it has the quieter colour.
  final bool quiet;

  /// Its style, over [ComicComponentThemes.tagStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.tagStyle], const {});
    return comicText(
      label,
      t.type.label
          .copyWith(
            color:
                look.foregroundColor ??
                (quiet ? t.colors.textSecondary : t.colors.text),
          )
          .merge(look.textStyle),
      capitals: true,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty(
          'quiet',
          value: quiet,
          ifTrue: 'quiet',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// A small label for a fact about something, such as a status or a kind.
///
/// [tone] gives it a colour. For a status, use none while something waits,
/// [ComicSpeaker.currentUser] while it is under way, and [ComicSpeaker.fact]
/// when it is done.
///
/// ```dart
/// ComicTag(Text('Booked'), tone: ComicSpeaker.narrator, icon: Icon(ComicGlyphs.check))
/// ```
class ComicTag extends StatelessWidget {
  /// A tag with [label].
  const ComicTag(
    this.label, {
    super.key,
    this.tone,
    this.icon,
    this.iconEnd = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Its colour; null for none.
  final ComicSpeaker? tone;

  /// An icon beside the label.
  final Widget? icon;

  /// Whether the icon is after the label.
  final bool iconEnd;

  /// Its style, over [ComicComponentThemes.tagStyle].
  ///
  /// Also uses `iconSize`.
  final ComicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.tagStyle], const {});
    final plain = c.dark ? c.inset : c.card;
    final (toneFill, toneLetters) = tone == null
        ? (plain, c.text)
        : comicToneColors(tone!, c);
    final fill = look.backgroundColor ?? toneFill,
        letters = look.foregroundColor ?? toneLetters;
    final iconSize = look.iconSize ?? 14;
    final words = comicTextOf(label);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: Container(
        // The words keep 4 px inside the rim, past a capsule's curve.
        constraints: comicSizeBox(
          look,
          Size(look.minimumSize?.width ?? 0, look.minimumSize?.height ?? 30),
        ),
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: ComicSpace.gap,
              vertical: ComicSpace.close,
            ),
        decoration: ShapeDecoration(
          color: fill,
          shape: (comicShapeOr(
            look,
            t.shapes.capsule,
            t,
            RawCorner.extraSmall,
          )).copyWith(side: comicBorderSide(t, look, c.darkModeLine, 2)),
        ),
        // Read as written: the capitals are only its lettering.
        child: Semantics(
          label: words,
          excludeSemantics: words != null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null && !iconEnd) ...[
                ComicGlyphBox(
                  icon!,
                  size: iconSize,
                  color: letters,
                  applyTextScaling: true,
                ),
                const SizedBox(width: ComicSpace.tight),
              ],
              Flexible(
                child: ComicCapLabel(
                  child: comicText(
                    label,
                    t.type
                        .text(
                          12,
                          1,
                          weight: FontWeight.w800,
                          color: letters,
                          tracking: .05,
                        )
                        .merge(look.textStyle),
                    capitals: true,
                  ),
                ),
              ),
              if (icon != null && iconEnd) ...[
                const SizedBox(width: ComicSpace.tight),
                ComicGlyphBox(
                  icon!,
                  size: iconSize,
                  color: letters,
                  applyTextScaling: true,
                ),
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
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<ComicSpeaker>('tone', tone, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'iconEnd',
          value: iconEnd,
          ifTrue: 'iconEnd',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}

/// The small text at the bottom of a page, such as who made it.
///
/// ```dart
/// ComicIndicia(Text('Published on every first Friday. No refunds on the cake.'), lead: Text('Volume 1, number 27.'))
/// ```
class ComicIndicia extends StatelessWidget {
  /// Small text with [child].
  const ComicIndicia(this.child, {super.key, this.style, this.lead});

  /// Its style.
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// The text.
  final Widget child;

  /// Bold words before the text.
  final Widget? lead;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([this.style], const {});
    final style = t.type
        .text(
          12,
          1.45,
          weight: FontWeight.w600,
          color: look.foregroundColor ?? t.colors.textSecondary,
        )
        .merge(look.textStyle);
    return Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.fromLTRB(
            ComicSpace.fine,
            ComicSpace.close,
            ComicSpace.fine,
            ComicSpace.near,
          ),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            if (lead != null)
              _span(
                lead!,
                style.copyWith(
                  fontWeight: FontWeight.w800,
                  color: t.colors.text,
                ),
                style,
                ' ',
              ),
            _span(child, null, style, ''),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(DiagnosticsProperty<Widget>('lead', lead, defaultValue: null));
  }
}

// A Text's words run on in the paragraph in [span] (the paragraph's own when null); any other widget stands on its
// baseline.
InlineSpan _span(Widget slot, TextStyle? span, TextStyle base, String after) =>
    switch (slot) {
      Text(data: final words?, style: final own) => TextSpan(
        text: '$words$after',
        style: own == null ? span : (span ?? base).merge(own),
      ),
      _ => WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: DefaultTextStyle.merge(style: span ?? base, child: slot),
      ),
    };

/// A rating with stars that the user presses.
///
/// To only show one, use [ComicStars].
///
/// ```dart
/// ComicRating(semanticLabel: 'Rate this issue', value: 3, onChanged: (v) => setState(() => rating = v))
/// ```
class ComicRating extends StatelessWidget {
  /// A rating of [value] out of [of] stars.
  const ComicRating({
    super.key,
    this.semanticLabel,
    required this.value,
    this.of = 5,
    this.onChanged,
    this.size = 28,
    this.clearable = true,
    this.style,
  }) : assert(value >= 0 && value <= of);

  /// Its style, over [ComicComponentThemes.ratingStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding` and `textStyle`. Also uses
  /// `overlayColor` and `tapTargetSize`.
  final ComicStyle? style;

  /// The name for a screen reader; "Rating" in the app's language when null.
  ///
  /// Leave it out in a `ComicFormField`, whose label is read.
  final String? semanticLabel;

  /// The number of filled stars; 0 for none.
  final int value;

  /// The number of all stars.
  final int of;

  /// Called with the new rating; null only shows it.
  final ValueChanged<int>? onChanged;

  /// The width of a star.
  final double size;

  /// Whether a press on the chosen star removes the rating.
  final bool clearable;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf(
      [style, t.components.ratingStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final rim = comicBorderSide(t, look, c.text);
    final words = ComicLocalizations.of(context);
    // A rating always has a name: its own, the labelled field's around it, or the reader's word for one.
    final inField =
        context.dependOnInheritedWidgetOfExactType<ComicFieldLabel>() != null;
    final name =
        semanticLabel ??
        (inField ? null : RawWidgetsLocalizations.of(context).ratingLabel);
    // Each star's press stands at its floor (ui_core's tap target), the star itself on its slot's start, so the
    // first inks on the column's keyline as the read-only stars do; the stars sit a floor apart. The marks of a press
    // (the dots under the pointer, the chosen disc) fill the star's own round face, which pops under the keyboard.
    return comicSized(
      look,
      Semantics(
        label: ComicFieldLabel.unsaid(context, name),
        value: words.rating(value, of),
        container: true,
        explicitChildNodes: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < of; i++)
              ComicPressable(
                look: look,
                semanticLabel: words.rate(i + 1, of),
                selected: i + 1 == value,
                targetAlignment: AlignmentDirectional.centerStart,
                outline: WidgetStatePropertyAll(
                  comicShapeOr(look, t.shapes.full, t, RawCorner.full),
                ),
                overlay: look.overlayColor,
                onPressed: onChanged == null
                    ? null
                    : () => onChanged!(clearable && i + 1 == value ? 0 : i + 1),
                child: SizedBox.square(
                  dimension: size,
                  child: CustomPaint(
                    painter: _StarPainter(
                      i < value ? look.backgroundColor ?? c.caption : c.card,
                      rim.color,
                      look.side?.style == BorderStyle.none
                          ? 0
                          : look.side?.width ?? 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(IntProperty('value', value))
      ..add(IntProperty('of', of, defaultValue: 5))
      ..add(ObjectFlagProperty<ValueChanged<int>>.has('onChanged', onChanged))
      ..add(DoubleProperty('size', size, defaultValue: 28))
      ..add(
        FlagProperty(
          'clearable',
          value: clearable,
          ifFalse: 'clearable: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
