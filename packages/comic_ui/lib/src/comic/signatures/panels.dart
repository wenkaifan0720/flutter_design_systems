// Panels that carry something: an event, a memory, a step, a voice, a chapter. Each is a `ComicPanel` already laid out, on plain
// data; a page stands them in a `ComicTier` and need not write their insides.
import 'package:flutter/foundation.dart';

import '../parts/style_guard.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show upperCaseFor;

import '../glyphs.dart';

import '../balloons.dart';
import '../controls.dart';
import '../frames.dart';
import '../heads.dart';
import '../layout.dart';
import '../people.dart';
import '../print.dart';
import '../component_themes.dart';
import '../parts/lettering.dart' show ComicPrintBackground, comicDisplayFor;
import '../parts/row_frame.dart' show ComicListPosition;
import '../parts/track.dart';
import '../theme.dart';
import '../localizations.dart';
import '../knobs.dart' show ComicSpace;

/// An illustrated band with an optional caption and sound effect.
///
/// [background] selects one of four colours. Supply [leading] for a centred
/// graphic or [child] for a full-size illustration. Lettering has a solid background.
///
/// ```dart
/// ComicArtBand(background: 2, leading: Icon(ComicGlyphs.house), sfx: 'Crunch!')
/// ```
class ComicArtBand extends StatelessWidget {
  /// Creates a [ComicArtBand].
  const ComicArtBand({
    super.key,
    this.style,
    this.background = 1,
    this.leading,
    this.markSize = 104,
    this.sfx,
    this.sfxSize = 22,
    this.caption,
    this.child,
    this.markInset = EdgeInsets.zero,
  });

  /// This art band's style, over [ComicComponentThemes.captionStyle]: handed to its [ComicCaption], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final ComicStyle? style;

  /// The background treatment behind this content.
  final int background;

  /// An optional caller-supplied graphic.
  final Widget? leading;

  /// The height allocated to the mark in logical pixels.
  final double markSize;

  /// The sound-effect text size in logical pixels.
  final double sfxSize;

  /// The optional printed sound effect.
  final String? sfx;

  /// The optional narration caption.
  final String? caption;

  /// Content placed inside this widget.
  final Widget? child;

  /// Space around the supplied mark.
  final EdgeInsetsGeometry markInset;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final (slantStart, slantEnd) = comicSlantInset(context);
    final artColor = c.artBackground(background);
    return ColoredBox(
      color: artColor,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          if (child == null)
            ComicBenDay(
              color: background == 4 ? c.art4Dot : c.artDot,
              pitch: 10,
              radius: 2,
            ),
          ?child,
          if (leading != null)
            Center(
              child: Padding(
                padding: markInset,
                child: SizedBox(
                  height: markSize,
                  child: FittedBox(
                    child: ComicPrintBackground(
                      artColor,
                      child: DefaultTextStyle.merge(
                        style: TextStyle(backgroundColor: artColor),
                        child: leading!,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (caption != null)
            PositionedDirectional(
              top: 0,
              start: slantStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: ComicCaption(style: style, Text(caption!), tight: true),
              ),
            ),
          if (sfx != null)
            PositionedDirectional(
              end: (t.desk ? 12 : 7) + slantEnd,
              bottom: t.desk ? 10 : 6,
              child: ComicPrintBackground(
                artColor,
                child: ComicSfx(sfx!, size: sfxSize, fill: c.sfxOn(background)),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('background', background, defaultValue: 1))
      ..add(DoubleProperty('markSize', markSize, defaultValue: 104))
      ..add(DoubleProperty('sfxSize', sfxSize, defaultValue: 22))
      ..add(StringProperty('sfx', sfx, defaultValue: null))
      ..add(StringProperty('caption', caption, defaultValue: null))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'markInset',
          markInset,
          defaultValue: EdgeInsets.zero,
        ),
      );
  }
}

/// Something coming up: a date in its caption, a title, where, who's in, a count. Its drawing or picture stands in a cell at its
/// end on a phone and a band on top on a desktop. [big] is the one that's the star of the row: it counts down with [count] in
/// the lettering, on a tinted background. Lay them in `ComicTier(phone: ComicTierLayout.stack)`.
///
/// ```dart
/// ComicEventPanel(when: 'Sat 14 Nov', title: 'Morning walk', where: 'From the station', leading: Icon(ComicGlyphs.house), people: const [ComicPerson(initials: 'AB', size: 24)], tally: '5 in')
/// ```
class ComicEventPanel extends StatelessWidget {
  /// Creates a [ComicEventPanel].
  const ComicEventPanel({
    super.key,
    this.style,
    required this.when,
    required this.title,
    this.whenIcon,
    this.where,
    this.leading,
    this.art,
    this.background = 1,
    this.people = const [],
    this.tally,
    this.big = false,
    this.count,
    this.countWord,
    this.trailing,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// This event panel's style, over [ComicComponentThemes.panelStyle]: handed to its [ComicPanel], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The date or time label of the event.
  final String when;

  /// The primary heading.
  final String title;

  /// An optional glyph beside the event's date or time.
  final Widget? whenIcon;

  /// The place or location label.
  final String? where;

  /// The count label printed with this content.
  final String? tally;

  /// The count printed in the main figure.
  final String? count;

  /// The unit or caption printed beside the count.
  final String? countWord;

  /// An optional caller-supplied graphic.
  final Widget? leading;

  /// A picture or a drawing, in place of a [leading].
  final Widget? art;

  /// The background treatment behind this content.
  final int background;

  /// People displayed beside this content.
  final List<ComicPerson> people;

  /// Uses the emphasized, larger presentation.
  final bool big;

  /// Content after the main words.
  final Widget? trailing;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final desk = t.desk;
    final markSize = desk ? (big ? 96.0 : 82.0) : (big ? 78.0 : 70.0);
    final cnt = tally == null
        ? null
        : Text(
            upperCaseFor(tally!, Localizations.maybeLocaleOf(context)),
            semanticsLabel: tally!,
            style: t.type.text(
              12,
              1.3,
              weight: FontWeight.w800,
              tracking: .05,
              color: c.text,
            ),
          );
    final foot = people.isEmpty && cnt == null && trailing == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: ComicSpace.tight),
            child: big && desk
                ? ComicSplit(
                    start: ComicPeople(people, max: 6),
                    end: trailing ?? cnt ?? const SizedBox.shrink(),
                    gap: 10,
                    runGap: 6,
                  )
                : ComicColumn(
                    gap: 6,
                    children: [
                      if (people.isNotEmpty) ComicPeople(people, max: 6),
                      ?cnt,
                      ?trailing,
                    ],
                  ),
          );
    final words = Padding(
      padding: desk
          ? const EdgeInsets.fromLTRB(
              ComicSpace.gap,
              ComicSpace.gap,
              ComicSpace.gap,
              ComicSpace.gap,
            )
          : const EdgeInsets.fromLTRB(
              ComicSpace.gap,
              ComicSpace.near,
              ComicSpace.gap,
              ComicSpace.gap,
            ),
      child: ComicColumn(
        gap: 6,
        children: [
          if (count != null)
            Wrap(
              spacing: ComicSpace.close,
              runSpacing: ComicSpace.fine,
              crossAxisAlignment: WrapCrossAlignment.end,
              children: [
                Text(
                  count!,
                  style: t.type.letter(46, lineHeight: .8, tracking: .03),
                ),
                if (countWord != null)
                  Text(
                    upperCaseFor(
                      countWord!,
                      Localizations.maybeLocaleOf(context),
                    ),
                    semanticsLabel: countWord!,
                    style: t.type.letter(20, lineHeight: 1, tracking: .05),
                  ),
              ],
            ),
          ComicLetters(
            title,
            style: comicDisplayFor(
              title,
              t.type.item,
              locale: Localizations.maybeLocaleOf(context),
            ).copyWith(fontSize: big ? 28 : null),
          ),
          if (where != null) Text(where!, style: t.type.meta),
          if (foot != null)
            ComicGrow(
              child: Align(
                alignment: AlignmentDirectional.bottomStart,
                heightFactor: 1,
                child: foot,
              ),
            ),
        ],
      ),
    );
    final picture = art != null || leading != null
        ? ComicArtBand(
            background: background,
            leading: leading,
            markSize: markSize,
            markInset: desk
                ? const EdgeInsets.only(top: ComicSpace.gap)
                : EdgeInsets.zero,
            child: art,
          )
        : null;
    final line = BorderSide(color: c.nightLine, width: t.borderWidth(3));
    final caption = ComicCaption(Text(when), icon: whenIcon);
    final Widget body;
    if (picture == null) {
      body = ComicColumn(
        children: [
          caption,
          ComicGrow(child: words),
        ],
      );
    } else if (desk) {
      body = ComicColumn(
        children: [
          SizedBox(
            height: 112,
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: picture,
                ),
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: caption,
                  ),
                ),
              ],
            ),
          ),
          ComicGrow(child: words),
        ],
      );
    } else {
      body = _CellAtEnd(
        cell: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(border: BorderDirectional(start: line)),
          child: picture,
        ),
        cellWidth: 92,
        child: ComicColumn(
          children: [
            caption,
            ComicGrow(child: words),
          ],
        ),
      );
    }
    return ComicPanel(
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      bleed: true,
      fill: big ? ComicPanelFill.dots : ComicPanelFill.plain,
      onPressed: onPressed,
      semanticLabel: title,
      child: body,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('when', when))
      ..add(StringProperty('title', title))
      ..add(
        DiagnosticsProperty<Widget>('whenIcon', whenIcon, defaultValue: null),
      )
      ..add(StringProperty('where', where, defaultValue: null))
      ..add(StringProperty('tally', tally, defaultValue: null))
      ..add(StringProperty('count', count, defaultValue: null))
      ..add(StringProperty('countWord', countWord, defaultValue: null))
      ..add(IntProperty('background', background, defaultValue: 1))
      ..add(
        IterableProperty<ComicPerson>('people', people, defaultValue: const []),
      )
      ..add(FlagProperty('big', value: big, ifTrue: 'big', defaultValue: false))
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

/// Words with a cell at their end, the cell taking the text's height.
class _CellAtEnd extends StatelessWidget {
  const _CellAtEnd({
    required this.child,
    required this.cell,
    required this.cellWidth,
    this.atStart = false,
  });
  final Widget child, cell;
  final double cellWidth;
  final bool atStart;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.hasBoundedWidth ? box.maxWidth : 320.0;
      final cellW = math.min(cellWidth, w * .45);
      final total = w.round();
      final wide = math.max(1, cellW.round());
      // The row first measures each cell with no height: an art cell fills, so it says how tall it would like to be.
      final art = LimitedBox(maxHeight: cellW, child: cell);
      return ComicEqualRow(
        flex: atStart ? [wide, total - wide] : [total - wide, wide],
        columns: total,
        children: atStart ? [art, child] : [child, art],
      );
    },
  );
}

/// A memory or a past thing: a band of colour with a drawn object and a sound effect, then a lettered line and a few words on
/// paper. [background] is 1 to 4. Keep the text short: this is a panel of a strip. In a `ComicTier(phone: ComicTierLayout.strip)` these
/// make a wall; give two in a `ComicTier(slanted: true)` the page's one lean.
///
/// ```dart
/// ComicMarkPanel(date: 'Sun 8 Nov', leading: Icon(ComicGlyphs.house), sfx: 'Munch!', title: 'Brunch', words: 'Two breakfasts. Both for one.')
/// ```
class ComicMarkPanel extends StatelessWidget {
  /// Creates a [ComicMarkPanel].
  const ComicMarkPanel({
    super.key,
    this.style,
    required this.title,
    this.date,
    this.leading,
    this.background = 1,
    this.sfx,
    this.words,
    this.art,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
  });

  /// This mark panel's style, over [ComicComponentThemes.panelStyle]: handed to its [ComicPanel], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The primary heading.
  final String title;

  /// The date printed with this content.
  final String? date;

  /// The optional printed sound effect.
  final String? sfx;

  /// The text displayed in this composition.
  final String? words;

  /// An optional caller-supplied graphic.
  final Widget? leading;

  /// The background treatment behind this content.
  final int background;

  /// A picture or a scene behind the mark.
  final Widget? art;

  /// {@macro comic.onPressed}
  final VoidCallback? onPressed;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final (slantStart, slantEnd) = comicSlantInset(context);
    final desk = t.desk;
    return ComicPanel(
      style: style,
      focusNode: focusNode,
      autofocus: autofocus,
      bleed: true,
      onPressed: onPressed,
      semanticLabel: title,
      child: ComicColumn(
        children: [
          SizedBox(
            height: desk ? 158 : 128,
            child: ComicArtBand(
              background: background,
              leading: leading,
              markSize: desk ? 130 : 104,
              sfx: sfx,
              sfxSize: desk ? 32 : 22,
              caption: date,
              markInset: EdgeInsetsDirectional.only(
                start: slantStart > 0 ? (desk ? 30 : 12) : 0,
              ),
              child: art,
            ),
          ),
          ComicGrow(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.paper,
                border: Border(
                  top: BorderSide(color: c.outline, width: t.borderWidth(3)),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  slantStart > 0 ? (desk ? 22 : 14) : 9,
                  10,
                  slantEnd > 0 ? (desk ? 56 : 22) : 9,
                  9,
                ),
                child: ComicColumn(
                  children: [
                    Text(
                      upperCaseFor(title, Localizations.maybeLocaleOf(context)),
                      semanticsLabel: title,
                      style: t.type.letter(
                        16,
                        lineHeight: 1.05,
                        color: c.onPaper,
                        tracking: .05,
                      ),
                    ),
                    if (words != null)
                      Padding(
                        padding: const EdgeInsets.only(top: ComicSpace.fine),
                        child: Text(
                          words!,
                          style: t.type.text(
                            12,
                            1.3,
                            weight: FontWeight.w700,
                            color: c.onPaper,
                          ),
                        ),
                      ),
                  ],
                ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('title', title))
      ..add(StringProperty('date', date, defaultValue: null))
      ..add(StringProperty('sfx', sfx, defaultValue: null))
      ..add(StringProperty('words', words, defaultValue: null))
      ..add(IntProperty('background', background, defaultValue: 1))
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

/// A numbered step: its number in a lamp's corner, a drawn cell with a sound effect, then a sentence and an action. The cell stands
/// at its start on a phone and on top on a desktop. [long] is the slow step of a method: on a phone its picture goes over its
/// words, wide. Lay them in a `ComicTier`.
///
/// ```dart
/// ComicStepPanel(number: '1', leading: Icon(ComicGlyphs.house), sfx: 'Sizzle!', words: 'Soften the onions.', action: ComicButton(size: ComicButtonSize.small, child: Text('8 min')))
/// ```
class ComicStepPanel extends StatelessWidget {
  /// Creates a [ComicStepPanel].
  const ComicStepPanel({
    super.key,
    this.style,
    required this.number,
    required this.words,
    this.leading,
    this.background = 1,
    this.sfx,
    this.action,
    this.long = false,
  });

  /// This step panel's style, over [ComicComponentThemes.panelStyle]: handed to its [ComicPanel], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The number printed in the figure.
  final String number;

  /// The text displayed in this composition.
  final String words;

  /// An optional caller-supplied graphic.
  final Widget? leading;

  /// The background treatment behind this content.
  final int background;

  /// The optional printed sound effect.
  final String? sfx;

  /// The optional action beside this content.
  final Widget? action;

  /// Uses the wider form of the composition.
  final bool long;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final desk = t.desk;
    final line = BorderSide(color: c.outline, width: t.borderWidth(3));
    final corner = Container(
      width: 30,
      height: 30,
      padding: const EdgeInsets.all(ComicSpace.close),
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: c.caption,
        shape: t.shapes.small.copyWith(
          side: BorderSide(color: c.outline, width: t.borderWidth(2.5)),
        ),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          number,
          style: t.type.letter(22, lineHeight: 1, color: c.onCaption),
        ),
      ),
    );
    final top = desk || long;
    final artCell = Stack(
      fit: StackFit.expand,
      children: [
        ComicArtBand(
          background: background,
          leading: leading,
          markSize: desk ? 100 : (long ? 100 : 92),
          markInset: const EdgeInsets.only(top: ComicSpace.near),
        ),
        PositionedDirectional(top: 0, start: 0, child: corner),
        if (sfx != null)
          PositionedDirectional(
            top: long ? null : (desk ? 8 : 5),
            bottom: long ? 8 : null,
            start: long ? 12 : null,
            end: long ? null : (desk ? 10 : 6),
            child: ComicPrintBackground(
              c.artBackground(background),
              child: ComicSfx(
                sfx!,
                size: long ? (desk ? 34 : 26) : (desk ? 26 : 20),
                fill: c.sfxOn(background),
              ),
            ),
          ),
      ],
    );
    final body = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ComicSpace.near,
        ComicSpace.close,
        ComicSpace.close,
        ComicSpace.near,
      ),
      child: ComicColumn(
        children: [
          ComicGrow(
            child: Text(
              words,
              style: t.type.text(16, 1.4, weight: FontWeight.w600),
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: ComicSpace.close),
            Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              heightFactor: 1,
              child: action,
            ),
          ],
        ],
      ),
    );
    return ComicPanel(
      style: style,
      bleed: true,
      child: top
          ? ComicColumn(
              children: [
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(border: Border(bottom: line)),
                  child: SizedBox(height: desk ? 132 : 116, child: artCell),
                ),
                ComicGrow(child: body),
              ],
            )
          : _StepRow(line: line, art: artCell, body: body),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('number', number))
      ..add(StringProperty('words', words))
      ..add(IntProperty('background', background, defaultValue: 1))
      ..add(StringProperty('sfx', sfx, defaultValue: null))
      ..add(
        FlagProperty('long', value: long, ifTrue: 'long', defaultValue: false),
      );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.line, required this.art, required this.body});
  final BorderSide line;
  final Widget art, body;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 118),
    child: _CellAtEnd(
      atStart: true,
      cellWidth: 136,
      cell: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(border: BorderDirectional(end: line)),
        child: art,
      ),
      child: body,
    ),
  );
}

/// Someone speaking in a panel of a strip: the time in a caption, what they said in a balloon, their portrait under it, their name
/// on a plate. Four of these make a thread read as a strip, on alternating dots, [warm] on every other one.
///
/// ```dart
/// ComicVoicePanel(time: 'Tue 21:16', words: 'Booked for the fourth.', name: 'Sam')
/// ```
class ComicVoicePanel extends StatelessWidget {
  /// Creates a [ComicVoicePanel].
  const ComicVoicePanel({
    super.key,
    this.style,
    required this.words,
    required this.name,
    this.time,
    this.portrait,
    this.image,
    this.warm = false,
  });

  /// This voice panel's style, over [ComicComponentThemes.panelStyle]: handed to its [ComicPanel], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The text displayed in this composition.
  final String words;

  /// The displayed name of this record or person.
  final String name;

  /// The time printed with this content.
  final String? time;

  /// The speaker's picture, such as an `AssetImage` or a `NetworkImage`, in place of [portrait].
  final ImageProvider? image;

  /// An optional caller-supplied portrait widget.
  final Widget? portrait;

  /// The alternate background for this panel in a strip.
  final bool warm;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final desk = t.desk;
    final figure = desk ? 150.0 : 116.0;
    return ComicPanel(
      style: style,
      bleed: true,
      fill: warm ? ComicPanelFill.currentUserDots : ComicPanelFill.dots,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: desk ? 334 : 294),
        child: ComicColumn(
          children: [
            if (time != null) ComicCaption(Text(time!), tight: true),
            Padding(
              padding: EdgeInsets.fromLTRB(
                desk ? 16 : 10,
                time == null ? (desk ? 40 : 36) : (desk ? 16 : 12),
                desk ? 16 : 10,
                0,
              ),
              child: ComicBalloon(
                Text(words),
                small: !desk,
                fill: true,
                tailAt: .5,
              ),
            ),
            const ComicGrow(child: SizedBox(height: ComicSpace.tight)),
            Center(
              heightFactor: 1,
              child: comicOwnSize(
                width: figure,
                height: figure,
                alignment: AlignmentDirectional.center,
                child: image != null
                    ? ComicPerson(
                        image: image,
                        size: figure,
                        semanticLabel: name,
                      )
                    : portrait ?? ComicPerson.seeded(name, size: figure),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.paper,
                border: Border(
                  top: BorderSide(color: c.outline, width: t.borderWidth(3)),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  ComicSpace.tight,
                  ComicSpace.close,
                  ComicSpace.tight,
                  ComicSpace.close,
                ),
                child: Text(
                  upperCaseFor(name, Localizations.maybeLocaleOf(context)),
                  semanticsLabel: name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.type.letter(
                    desk ? 20 : 18,
                    lineHeight: .95,
                    color: c.onPaper,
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('words', words))
      ..add(StringProperty('name', name))
      ..add(StringProperty('time', time, defaultValue: null))
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(
        FlagProperty('warm', value: warm, ifTrue: 'warm', defaultValue: false),
      );
  }
}

/// A chapter: a band of art with a caption, a lettered head on a well, then its rows, usually `ComicTimedRow`s with `inset: 14`.
/// Three of these side by side read as a book of days.
///
/// ```dart
/// ComicChapterPanel(caption: 'Chapter 1', title: 'The drive', art: ComicArtBand(background: 2, leading: Icon(ComicGlyphs.house)), children: [ComicTimedRow(Text('16:00'), title: Text('Leave'), inset: 14)])
/// ```
class ComicChapterPanel extends StatelessWidget {
  /// Creates a [ComicChapterPanel].
  const ComicChapterPanel({
    super.key,
    this.style,
    required this.title,
    required this.children,
    this.caption,
    this.art,
  });

  /// This chapter panel's style, over [ComicComponentThemes.panelStyle]: handed to its [ComicPanel], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The primary heading.
  final String title;

  /// The optional narration caption.
  final String? caption;

  /// A caller-supplied illustration or image widget.
  final Widget? art;

  /// Child widgets in their display order.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final desk = t.desk;
    final line = BorderSide(color: c.nightLine, width: t.borderWidth(3));
    return ComicPanel(
      style: style,
      bleed: true,
      child: ComicColumn(
        children: [
          if (art != null)
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(border: Border(bottom: line)),
              child: SizedBox(
                height: desk ? 128 : 112,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    art!,
                    if (caption != null)
                      PositionedDirectional(
                        top: 0,
                        start: 0,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: ComicCaption(Text(caption!)),
                        ),
                      ),
                  ],
                ),
              ),
            )
          else if (caption != null)
            ComicCaption(Text(caption!)),
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.inset,
              border: Border(bottom: line),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                desk ? 18 : 14,
                desk ? 12 : 10,
                desk ? 18 : 14,
                (desk ? 10 : 8) + 3,
              ),
              child: ComicLetters(title),
            ),
          ),
          for (final (i, row) in children.indexed)
            ComicGrow(
              child: ComicListPosition(first: i == 0, child: row),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('title', title))
      ..add(StringProperty('caption', caption, defaultValue: null));
  }
}

/// One person speaking in a thread: a head, then a balloon whose tail reaches back at them. It keeps the head's size and lets the
/// balloon wrap, at any width.
///
/// ```dart
/// ComicSpeech(person: const ComicPerson(initials: 'AB', size: 48), text: 'Chili is on me.', author: 'Sam · 21:20')
/// ```
class ComicSpeech extends StatelessWidget {
  /// Creates a [ComicSpeech].
  const ComicSpeech({
    super.key,
    this.style,
    required this.person,
    this.text,
    this.author,
    this.fill = false,
    this.child,
    this.rating,
    this.when,
  }) : assert(
         rating == null || (rating >= 0 && rating <= 5),
         'stars run from none to five',
       );

  /// This speech's style, over [ComicComponentThemes.balloonStyle]: handed to its [ComicBalloon], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// Stars out of five, for a review: [author], the stars and [when] then stand over the text.
  final int? rating;

  /// The date or time label of the event.
  final String? when;

  /// The person associated with this content.
  final ComicPerson person;

  /// The text displayed in this composition.
  final String? text;

  /// The attribution printed with the text.
  final String? author;

  /// The balloon takes the row, not just its text's width.
  final bool fill;

  /// Content placed inside this widget.
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final inside = rating == null
        ? child
        : _review(context, ComicTheme.of(context));
    final who = rating == null ? author : null;
    final said = rating == null ? text : null;
    return comicSized(
      comicStyleOf([
        style,
        ComicTheme.of(context).components.balloonStyle,
      ], const {}),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          person,
          const SizedBox(width: ComicSpace.near),
          fill
              ? Expanded(
                  child: ComicBalloon(
                    style: style,
                    said == null ? null : Text(said),
                    by: who == null ? null : Text(who),
                    tail: ComicTail.side,
                    reserveTailSpace: false,
                    fill: true,
                    child: inside,
                  ),
                )
              : Flexible(
                  child: ComicBalloon(
                    style: style,
                    said == null ? null : Text(said),
                    by: who == null ? null : Text(who),
                    tail: ComicTail.side,
                    reserveTailSpace: false,
                    child: inside,
                  ),
                ),
        ],
      ),
    );
  }

  Widget _review(BuildContext context, ComicThemeData t) {
    final head = t.type.text(
      12,
      1.25,
      weight: FontWeight.w800,
      color: t.colors.onPaperSecondary,
      tracking: .05,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: ComicSpace.close,
          runSpacing: ComicSpace.fine,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (author != null)
              Text(
                upperCaseFor(author!, Localizations.maybeLocaleOf(context)),
                semanticsLabel: author!,
                style: head,
              ),
            ComicStars(rating!, onPaper: true),
            if (when != null)
              Text(
                upperCaseFor(when!, Localizations.maybeLocaleOf(context)),
                semanticsLabel: when!,
                style: head,
              ),
          ],
        ),
        const SizedBox(height: ComicSpace.tight),
        if (text != null)
          Text(
            upperCaseFor(text!, Localizations.maybeLocaleOf(context)),
            semanticsLabel: text!,
            style: t.type.balloon.copyWith(color: t.colors.onPaper),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IntProperty('rating', rating, defaultValue: null))
      ..add(StringProperty('when', when, defaultValue: null))
      ..add(DiagnosticsProperty<ComicPerson>('person', person))
      ..add(StringProperty('text', text, defaultValue: null))
      ..add(StringProperty('author', author, defaultValue: null))
      ..add(
        FlagProperty('fill', value: fill, ifTrue: 'fill', defaultValue: false),
      );
  }
}

/// What you'd say back: your head, a reply field, and its action. The act is a label on a desktop and an icon on a phone.
/// Stands under a thread.
///
/// ```dart
/// ComicReply(person: const ComicPerson(initials: 'Me', size: 44), hintText: 'Say something…', onSend: () {})
/// ```
class ComicReply extends StatelessWidget {
  /// Creates a [ComicReply].
  const ComicReply({
    super.key,
    this.style,
    required this.person,
    this.hintText,
    this.label,
    this.icon,
    this.controller,
    this.onSend,
    this.onSubmitted,
    this.plain = false,
  });

  /// This reply's style, over [ComicComponentThemes.textFieldStyle]: handed to its [ComicTextField], which reads it over its part theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle` and `iconSize`.
  final ComicStyle? style;

  /// The person associated with this content.
  final ComicPerson person;

  /// Placeholder text shown when the field is empty.
  final String? hintText;

  /// {@macro comic.label}
  final String? label;

  /// The optional glyph beside the text.
  final Widget? icon;

  /// The caller-owned editing controller.
  final TextEditingController? controller;

  /// Submits the composed message.
  final VoidCallback? onSend;

  /// Reports text submitted from the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// The act stands quiet: a plain square, for a reply nobody is waiting on.
  final bool plain;
  @override
  Widget build(BuildContext context) {
    final desk = ComicTheme.of(context).desk;
    final label = this.label ?? ComicLocalizations.of(context).send;
    final glyph = icon ?? const Icon(ComicGlyphs.send);
    // On a phone the send is a square as tall as the field beside it, at every density.
    final square = WidgetStatePropertyAll<Size?>(
      Size.square(ComicTrack.fieldHeight(context)),
    );
    final act = plain
        ? desk
              ? ComicButton(icon: glyph, onPressed: onSend, child: Text(label))
              : ComicIconButton(
                  glyph,
                  semanticLabel: label,
                  onPressed: onSend,
                  style: ComicStyle(minimumSize: square),
                )
        : desk
        ? ComicButton.filled(icon: glyph, onPressed: onSend, child: Text(label))
        : ComicIconButton(
            glyph,
            semanticLabel: label,
            onPressed: onSend,
            style: ComicStyle(
              minimumSize: square,
              backgroundColor: WidgetStatePropertyAll(
                ComicTheme.of(context).colors.primary,
              ),
              foregroundColor: WidgetStatePropertyAll(
                ComicTheme.of(context).colors.onPrimary,
              ),
            ),
          );
    final row = Row(
      children: [
        person,
        const SizedBox(width: ComicSpace.close),
        Expanded(
          child: ComicTextField(
            style: style,
            onPaper: true,
            hintText: hintText,
            controller: controller,
            onSubmitted: onSubmitted,
          ),
        ),
        const SizedBox(width: ComicSpace.close),
        act,
      ],
    );
    return desk
        ? Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: row,
            ),
          )
        : row;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<ComicPerson>('person', person))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onSend', onSend))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        FlagProperty(
          'plain',
          value: plain,
          ifTrue: 'plain',
          defaultValue: false,
        ),
      );
  }
}

/// A sentence with its one figure highlighted: "You owe Sam €19." A head or a mark at its start, the text in the lettering, a quiet line
/// under them. For the panel that tells someone where they stand.
///
/// ```dart
/// ComicClaim(before: 'You owe Sam', figure: '€19', note: 'Your share of Saturday.', person: const ComicPerson(initials: 'SD', size: 56))
/// ```
class ComicClaim extends StatelessWidget {
  /// Creates a [ComicClaim].
  const ComicClaim({
    super.key,
    this.style,
    this.before,
    required this.figure,
    this.after,
    this.note,
    this.person,
  });

  /// This claim's style, over [ComicComponentThemes.chartStyle]: text style and foreground (its text).
  ///
  /// Reads only `foreground` and `textStyle`.
  final ComicStyle? style;

  /// Content preceding the main figure.
  final String? before;

  /// Content following the main figure.
  final String? after;

  /// Secondary explanatory text.
  final String? note;

  /// The primary printed figure.
  final String figure;

  /// The person associated with this content.
  final Widget? person;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.chartStyle], const {});
    final words = comicTextStyle(t.type.letter(t.desk ? 36 : 28), look);
    final locale = Localizations.maybeLocaleOf(context);
    return ComicBeside(
      object: person ?? const SizedBox.shrink(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text.rich(
            TextSpan(
              style: words,
              children: [
                if (before != null)
                  TextSpan(text: '${upperCaseFor(before!, locale)} '),
                TextSpan(
                  text: upperCaseFor(figure, locale),
                  style: TextStyle(color: t.colors.primaryLargeText),
                ),
                if (after != null)
                  TextSpan(text: ' ${upperCaseFor(after!, locale)}'),
              ],
            ),
            semanticsLabel: [before, figure, after].nonNulls.join(' '),
          ),
          if (note != null)
            Text(note!, style: comicTextStyle(t.type.small, look)),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('before', before, defaultValue: null))
      ..add(StringProperty('after', after, defaultValue: null))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(StringProperty('figure', figure));
  }
}

/// A row of two to four figures in wells, the last on the lamp if [highlightLast]: a recipe's times, a booking's nights. ComicLettered numbers,
/// quiet words under them.
///
/// ```dart
/// ComicFigures(const [('20 min', 'Prep'), ('1 h 10', 'Cook'), ('1 h 30', 'Total')], highlightLast: true)
/// ```
class ComicFigures extends StatelessWidget {
  /// Creates a [ComicFigures].
  const ComicFigures(
    this.items, {
    super.key,
    this.style,
    this.highlightLast = false,
  });

  /// This figures's style, over [ComicComponentThemes.chartStyle]: text style and foreground (each figure and its name).
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// Items displayed in their supplied order.
  final List<(String, String)> items;

  /// Emphasizes the final figure in the group.
  final bool highlightLast;
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final look = comicStyleOf([
      style,
      ComicTheme.of(context).components.chartStyle,
    ], const {});
    return comicSized(
      look,
      ComicEqualRow(
        flex: List.filled(items.length, 1),
        gap: 8,
        children: [
          for (var i = 0; i < items.length; i++)
            ComicWell(
              lamp: highlightLast && i == items.length - 1,
              padding:
                  look.padding(Directionality.of(context)) ??
                  const EdgeInsets.fromLTRB(
                    ComicSpace.close,
                    ComicSpace.close,
                    ComicSpace.close,
                    ComicSpace.near,
                  ),
              child: Builder(
                builder: (context) {
                  final t = ComicTheme.of(context);
                  final look = comicStyleOf([
                    style,
                    t.components.chartStyle,
                  ], const {});
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          upperCaseFor(
                            items[i].$1,
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: items[i].$1,
                          maxLines: 1,
                          style: comicTextStyle(
                            t.type.letter(24, lineHeight: 1, tracking: .03),
                            look,
                          ),
                        ),
                      ),
                      const SizedBox(height: ComicSpace.tight),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          upperCaseFor(
                            items[i].$2,
                            Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: items[i].$2,
                          maxLines: 1,
                          style: comicTextStyle(
                            t.type.text(
                              12,
                              1.25,
                              weight: FontWeight.w800,
                              color: t.colors.textSecondary,
                              tracking: .05,
                            ),
                            look,
                          ),
                        ),
                      ),
                    ],
                  );
                },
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<(String, String)>('items', items))
      ..add(
        FlagProperty(
          'highlightLast',
          value: highlightLast,
          ifTrue: 'highlightLast',
          defaultValue: false,
        ),
      );
  }
}

/// A row of a measured list: an amount in a fixed column, then what it's of, a small note after. Ingredients, parts, a kit list.
///
/// ```dart
/// ComicAmountRow('2 tsp', 'smoked paprika', note: 'or sweet', isFirst: true)
/// ```
class ComicAmountRow extends StatelessWidget {
  /// Creates a [ComicAmountRow].
  const ComicAmountRow(
    this.amount,
    this.name, {
    super.key,
    this.style,
    this.note,
    this.isFirst,
  });

  /// This amount row's style, over [ComicComponentThemes.listTileStyle]: side or edge (the rule above), text style and foreground (its text).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: its rows stand between rules, with no outline.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The amount represented by this entry.
  final String amount;

  /// The displayed name of this record or person.
  final String name;

  /// Secondary explanatory text.
  final String? note;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;
  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.listTileStyle], const {});
    final c = t.colors;
    return comicSized(
      look,
      DecoratedBox(
        decoration: BoxDecoration(
          border: first
              ? null
              : Border(
                  top:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.divider,
                        width: t.rule(2),
                      ),
                ),
        ),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(vertical: ComicSpace.close),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              SizedBox(
                width: 84,
                child: Text(
                  amount,
                  style: comicTextStyle(
                    t.type.text(16, 1.4, weight: FontWeight.w800).tabular,
                    look,
                  ),
                ),
              ),
              const SizedBox(width: ComicSpace.close),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: comicTextStyle(
                      t.type.text(16, 1.4, weight: FontWeight.w600),
                      look,
                    ),
                    children: [
                      TextSpan(text: name),
                      if (note != null)
                        TextSpan(
                          text: ' $note',
                          style: comicTextStyle(t.type.small, look),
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
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('amount', amount))
      ..add(StringProperty('name', name))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      );
  }
}

/// A dated line of a ledger: a small date, a title and its meta, a lettered value at its end.
///
/// ```dart
/// ComicLedgerRow(date: 'Tue 10 Nov', title: 'Birch Cabin', subtitle: '€90 each', value: '€540', isFirst: true)
/// ```
class ComicLedgerRow extends StatelessWidget {
  /// Creates a [ComicLedgerRow].
  const ComicLedgerRow({
    super.key,
    this.style,
    required this.title,
    required this.value,
    this.date,
    this.subtitle,
    this.isFirst,
    this.isCurrentUser = false,
  });

  /// This ledger row's style, over [ComicComponentThemes.listTileStyle]: side or edge (the rule above), text style and foreground (its text).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: its rows stand between rules, with no outline.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The primary heading.
  final String title;

  /// The current value represented by the control or record.
  final String value;

  /// The date printed with this content.
  final String? date;

  /// Secondary information printed with the entry.
  final String? subtitle;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;

  /// Its meta is about you, in the act's words.
  final bool isCurrentUser;
  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.listTileStyle], const {});
    final c = t.colors;
    return comicSized(
      look,
      DecoratedBox(
        decoration: BoxDecoration(
          border: first
              ? null
              : Border(
                  top:
                      look.side ??
                      BorderSide(
                        color: look.sideColor ?? c.divider,
                        width: t.rule(2),
                      ),
                ),
        ),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              EdgeInsets.only(
                top: first ? ComicSpace.nib : ComicSpace.near,
                bottom: ComicSpace.near,
              ),
          child: Row(
            children: [
              if (date != null) ...[
                SizedBox(
                  width: 62,
                  child: Text(
                    upperCaseFor(date!, Localizations.maybeLocaleOf(context)),
                    semanticsLabel: date!,
                    style: comicTextStyle(
                      t.type.text(
                        12,
                        1.25,
                        weight: FontWeight.w800,
                        color: c.textSecondary,
                        tracking: .04,
                      ),
                      look,
                    ),
                  ),
                ),
                const SizedBox(width: ComicSpace.close),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: comicTextStyle(t.type.title, look)),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: comicTextStyle(
                          t.type.meta.copyWith(
                            color: isCurrentUser ? c.primaryText : null,
                          ),
                          look,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: ComicSpace.close),
              Text(
                upperCaseFor(value, Localizations.maybeLocaleOf(context)),
                semanticsLabel: value,
                style: comicTextStyle(
                  t.type.letter(24, lineHeight: .95, tracking: .03),
                  look,
                ),
              ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(StringProperty('title', title))
      ..add(StringProperty('value', value))
      ..add(StringProperty('date', date, defaultValue: null))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'isCurrentUser',
          value: isCurrentUser,
          ifTrue: 'isCurrentUser',
          defaultValue: false,
        ),
      );
  }
}
