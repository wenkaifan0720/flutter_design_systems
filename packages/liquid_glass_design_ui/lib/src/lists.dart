import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'app.dart' show PageOver, SidewaysBar;
import 'badge_said.dart';
import 'built_in_words.dart';
import 'card_shape.dart';
import 'check_circle.dart' show CheckFace;
import 'check_mark.dart';
import 'choice.dart' show OverLens;
import 'concentric.dart';
import 'cut_words.dart' show CutWords;
import 'faint.dart';
import 'field_error.dart' show RowError;
import 'fields.dart' show GlassNumberField, GlassTextField, firstLetterWay;
import 'float.dart' show GlassContextMenu, MenuByClick, MenuChevron, openMenuIn;
import 'fold_section.dart';
import 'glass.dart';
import 'list_index.dart';
import 'ground.dart';
import 'margin.dart';
import 'menu.dart' show GlassMenu;
import 'menu_item.dart' show GlassMenuItem;
import 'menu_picker.dart' show GlassMenuPicker;
import 'bar.dart' show ColumnRows, RenderBadgeRoom, inGlassBar;
import 'fonts.dart';
import 'nav.dart'
    show GlassSplitView, GlassSwipeRow, columnIdle, columnRule, useColumn;
import 'on_glass.dart';
import 'pickers.dart' show GlassDatePicker;
import 'press_reach.dart';
import 'reader.dart';
import 'ring.dart';
import 'row_exit.dart';
import 'run.dart';
import 'sizes.dart';
import 'squircle.dart';
import 'plain_rows.dart';
import 'stuck_heads.dart'
    show HeadRoom, HeadRule, HeadedBox, HeadedSection, headRule;
import 'tab_bar.dart' show GlassTabBar;
import 'thumb.dart';
import 'tone.dart';
import 'tones.dart';
import 'tree.dart' show GlassTree;
import 'under_keyboard.dart';
import 'window_active.dart' show calmAt, calmChosen;

// Apple's inset grouped list, as iOS 26 draws it (every number is measured on Apple's).

// The card: white, #1C1C1E in the dark, #242426 in the dark with more contrast.
const _card = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
  Color(0xFFFFFFFF),
  Color(0xFF242426),
);

// It lies on the page, on a sheet's glass or on a column's.
Color _cardColor(BuildContext context, double dark, double strong) =>
    OnGlass.of(context)
    ? OnGlass.card.at(dark, strong)
    : OnSheet.of(context)
    ? OnSheet.cardOf(context, dark, strong)
    : macCard(context, dark) ?? _card.at(dark, strong);

// How a card on glass stands off from it: [levels] from what lies under it, a share of black or white, [tint], where it can't be a step from the
// glass, and [over] that the opaque card, as far as its sheet has turned opaque.
typedef _CardStep = ({double levels, Color tint, Color? over});

// None on the page, and on a sheet that is no glass any more.
_CardStep? _cardStep(BuildContext context, double dark, double strong) {
  final solid = OnGlass.of(context)
      ? 0.0
      : OnSheet.of(context)
      ? OnSheet.solidOf(context)
      : 1.0;
  if (solid >= 1) return null;
  double between(double a, double b, double t) => a + (b - a) * t;
  final (light, night, strongLight, strongNight) = OnGlass.cardStep;
  final over = OnSheet.card.at(dark, strong);
  return (
    levels: between(
      between(light, night, dark),
      between(strongLight, strongNight, dark),
      strong,
    ),
    tint: OnGlass.card.at(dark, strong),
    over: solid <= 0 ? null : over.withValues(alpha: over.a * solid),
  );
}

// Paints the card, or a slice of it, as a step from the glass under it.
class _StepCard extends GlassStep {
  const _StepCard(
    this.step,
    this.corners,
    this.way, {
    this.strength = 1,
    this.tinted = false,
  });

  final _CardStep step;
  final BorderRadius corners;
  final TextDirection? way;
  final double strength;

  // Whether it is the tint in place of the step.
  final bool tinted;

  @override
  GlassStep at(double strength) => _StepCard(
    step,
    corners,
    way,
    strength: this.strength * strength,
    tinted: tinted,
  );

  @override
  GlassStep get apart =>
      _StepCard(step, corners, way, strength: strength, tinted: true);

  @override
  void paint(Canvas canvas, Size size) {
    final path = CardShape.border(corners)
        .getOuterPath(Offset.zero & size, textDirection: way);
    Paint share(Color color) =>
        Paint()..color = color.withValues(alpha: color.a * strength);
    if (tinted) {
      canvas.drawPath(path, share(step.tint));
    } else {
      final levels = step.levels * strength;
      canvas.drawPath(
        path,
        glassStepPaint((levels, levels, levels, levels), 0, 0),
      );
    }
    if (step.over case final over?) canvas.drawPath(path, share(over));
  }

  @override
  bool shouldRepaint(_StepCard old) =>
      old.step != step ||
      old.corners != corners ||
      old.way != way ||
      old.strength != strength ||
      old.tinted != tinted;
}

// A Mac's separators, on its light grey card as on a white one. The others are [OnSheet.line].
const _deskRule = Tones(
  Color(0xFFEBEBEB),
  Color(0xFF2F2F2F),
  Color(0xFFEBEBEB),
  Color(0xFF2F2F2F),
);

// What black or white makes the greys [line] of [card], for a line that lets a row's own colour through.
Color _tintOn(Color card, Color line) => line.r <= card.r
    ? Color.from(
        alpha: card.r == 0 ? 0 : 1 - line.r / card.r,
        red: 0,
        green: 0,
        blue: 0,
      )
    : Color.from(
        alpha: (line.r - card.r) / (1 - card.r),
        red: 1,
        green: 1,
        blue: 1,
      );

// A row held down: at once, and back on a spring of 0.28 s when let go.
const _held = Tones(
  Color(0xFFD1D1D6),
  Color(0xFF3A3A3C),
  Color(0xFFBEBEC3),
  Color(0xFF343438),
);

// A Mac's row held down: a shade over its card.
const _deskRow = Tones(
  Color(0x07000000),
  Color(0x0EFFFFFF),
  Color(0x14000000),
  Color(0x24FFFFFF),
);

// Values, headers and footers: the secondary label.
const _second = Tones(
  Color(0x993C3C43),
  Color(0x99EBEBF5),
  Color(0xCC3C3C43),
  Color(0xB3EBEBF5),
);

// A link's chevron: the tertiary label.
const _third = Tones(
  Color(0x4D3C3C43),
  Color(0x4DEBEBF5),
  Color(0xB33C3C43),
  Color(0x8CEBEBF5),
);

// Subtitles: the words' own ink at half, as SwiftUI's .secondary draws them in a list, also with more contrast.
// With more contrast, darker in the light and lighter in the dark, to read well on a row.
const _half = Tones(
  Color(0x80000000),
  Color(0x80FFFFFF),
  Color(0xB3000000),
  Color(0xB3FFFFFF),
);

// On a column of glass (see OnGlass) what is in grey takes a tone, a step from the glass under it; on a card, the grey. A [value] on a
// grouped sheet that is glass takes the step too, and the grey as soon as the sheet turns opaque.
TextStyle _grey(
  BuildContext context,
  GlassTextTone tone,
  Color grey,
  double dark,
  double strong, {
  bool value = false,
}) => OnGlass.of(context) || value && OnSheet.glassOf(context)
    ? glassTextStyle(tone, dark, strong)
    : TextStyle(color: joinedInk(context, grey));

const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);

// Under white words (a badge's): with more contrast Apple's darker red of the light in the dark too, on which they read well.
const _redUnderWhite = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);

// Apple's line pitch for SwiftUI's text: 22 points at 17, 34.5 at 28, 62.5 at 53.
double _line(double size) => 1.12 * size + 3.1;

// Words of [size] points, scaled to [scaled], whose lines stand as far apart as Apple's: on a Mac [size] and 3 more (13 on 16, 11 on 14; the
// rest as [macLineHeight]'s).
TextStyle _lines(double size, double scaled, {bool desk = false}) => TextStyle(
  fontSize: size,
  height: desk ? (size + 3.13) / size : _line(scaled) / scaled,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.none,
);

// Apple's subheadline beside body text of [body] points: as much smaller as at the default size (15 to 17) up to accessibility size 3, then
// growing faster, to 49 at 53 (Apple's rows at accessibility 3 and 5).
class _Subheadline extends TextScaler {
  const _Subheadline(this.body);

  final double body;

  double get _factor =>
      (body <= 40
          ? body * 15 / 17
          : 40 * 15 / 17 + (body - 40) * (49 - 40 * 15 / 17) / 13) /
      15;

  @override
  double scale(double fontSize) => fontSize * _factor;

  @override
  double get textScaleFactor => _factor;

  @override
  bool operator ==(Object other) => other is _Subheadline && other.body == body;

  @override
  int get hashCode => body.hashCode;
}

// Apple's lines of a description in title 3 of [scaled] points stand further apart than other text's as it grows: 44 points at 35 and 65
// at 52.5 (the description's two lines 44 and 65 apart), the line's 25.5 at 20.
TextStyle _paragraph(double scaled) {
  final line = scaled <= 35
      ? _line(20) + (scaled - 20) * (44 - _line(20)) / 15
      : 44 + (scaled - 35) * 21 / 17.5;
  return TextStyle(
    fontSize: 20,
    height: line / scaled,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );
}

// Apple's title 3 beside body text of [body] points: 20 at 17, 35 at 33 (accessibility size 2), 52.5 at 53 (size 5): it grows less than
// the body text (the title's ink 1.74 and 2.6 times its own at the default size).
class _Title3 extends TextScaler {
  const _Title3(this.body);

  final double body;

  double get _factor =>
      (body <= 33 ? 20 + (body - 17) * 15 / 16 : 35 + (body - 33) * 17.5 / 20) /
      20;

  @override
  double scale(double fontSize) => fontSize * _factor;

  @override
  double get textScaleFactor => _factor;

  @override
  bool operator ==(Object other) => other is _Title3 && other.body == body;

  @override
  int get hashCode => body.hashCode;
}

/// What a row of a card says about how its card's rows are cut.
enum GlassRowAccessory {
  /// Nothing after the words.
  none,

  /// A chevron: the row leads to another page.
  chevron,

  /// A checkmark in the accent colour: the row is the one chosen.
  checkmark,
}

/// What a row does when it is tapped, and so the colour of its words.
enum GlassRowRole {
  /// Words in the ink.
  plain,

  /// An action: words in the accent colour, as a button in a list.
  action,

  /// An action that removes or ends something: words in red.
  destructive,
}

// The grouped page under the cards: #F2F2F7, #EBEBF0 with more contrast, black in the dark.
const _page = Tones(
  Color(0xFFF2F2F7),
  Color(0xFF000000),
  Color(0xFFEBEBF0),
  Color(0xFF000000),
);

// On a sheet: raised in the dark, as its cards are.
const _sheetPage = Tones(
  Color(0xFFF2F2F7),
  Color(0xFF1C1C1E),
  Color(0xFFEBEBF0),
  Color(0xFF1C1C1E),
);

/// An inset grouped list, as iOS draws SwiftUI's List: [GlassListSection]s one under another on the grouped page colour, scrolling.
///
/// The list keeps clear of the system's bars (the [MediaQuery]'s padding), as a [ListView] does. With [background] false the page shows
/// through, as SwiftUI's `.scrollContentBackground(.hidden)` lets a picture show behind the cards.
///
/// It is the list for a form, too, on a page and in a [GlassSheet]. Where it ends at an on-screen keyboard, the field one types in and the
/// last row come over that, and the rows go on under it and shine through, as an iPhone's do. In a sheet that is no higher than the form,
/// take [shrinkWrap].
///
/// With a [GlassListSection.indexLabel] on its sections an index of letters stands at its side, as beside an iPhone's contacts.
///
/// ```dart
/// GlassList(
///   children: [
///     GlassListSection(
///       header: const Text('Account'),
///       children: [
///         GlassListRow(title: const Text('Name'), additionalInfo: const Text('Robin')),
///         GlassListRow(title: const Text('Notifications'), accessory: GlassRowAccessory.chevron, onTap: openNotifications),
///       ],
///     ),
///   ],
/// )
/// ```
class GlassList extends StatelessWidget {
  /// Creates a list of [children], usually [GlassListSection]s.
  const GlassList({
    super.key,
    required this.children,
    this.style = GlassListStyle.grouped,
    this.background = true,
    this.controller,
    this.padding,
    this.shrinkWrap = false,
    this.brightness,
  });

  /// The sections.
  final List<Widget> children;

  /// Sections on cards, or rows from one side of the page to the other. A [GlassListSection] and a [GlassReorderableSection] in it take it on;
  /// a [GlassListSection.column] stays as it is.
  final GlassListStyle style;

  /// Whether it paints the page's colour, the grouped one under cards. On a sheet that is [GlassSheet.grouped] it never does: that has the colour
  /// itself.
  final bool background;

  /// Scrolls it from outside.
  final ScrollController? controller;

  /// Room round the sections; the system bars' when null.
  final EdgeInsetsGeometry? padding;

  /// Whether it is as high as its sections, up to the room there is, as a [ListView.shrinkWrap]: for a [GlassSheet] that is no higher than
  /// the form on it.
  final bool shrinkWrap;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final labels = {
      for (final (i, child) in children.indexed)
        if (child case GlassListSection(indexLabel: final label?)) i: label,
    };
    final plain = style == GlassListStyle.plain;
    Widget list([Color? ground]) {
      final Widget list = KeyboardList(
        controller: controller,
        padding: padding,
        shrinkWrap: shrinkWrap,
        ground: ground,
        indexLabels: labels,
        // A head that sticks is painted anew at each step of the page; the rows under it have layers of their own.
        addRepaintBoundaries: !plain,
        children: children,
      );
      return labels.isEmpty
          ? list
          : GlassListIndex(
              padding: padding,
              brightness: brightness,
              child: list,
            );
    }

    // A grouped sheet has that colour itself, and is glass short of its full height.
    final bare = !background || OnSheet.groundOf(context) != null;
    final page = bare
        ? list()
        : TonesChange(
            brightness: brightness,
            builder: (context, dark, strong) {
              final ground = switch ((plain, OnSheet.of(context))) {
                (true, final sheet) => _plainGround(sheet),
                (_, true) => _sheetPage,
                _ => _page,
              }.at(dark, strong);
              return ColoredBox(color: ground, child: list(ground));
            },
          );
    return plain ? PlainRows(ground: !bare, child: page) : page;
  }
}

/// A group of rows on a card of the page, as iOS's inset grouped list draws a section: a header above the card, words under it.
///
/// The rows ([GlassListRow], [GlassDisclosure], or any widget) lie one under another, a separator between two of them; a row that is held
/// down turns grey. A row on a colour or a picture of its own, such as a [ColoredBox] round a [GlassListRow], is cut to the card's round
/// corners. Sections follow each other in a scroll view on the grouped page (`Color(0xFFF2F2F7)`, black in the dark), as in
/// `ListView(children: [GlassListSection(...), GlassListSection(...)])`. All of its rows are built at once: from about 200 on, a
/// [GlassSliverListSection] opens faster.
///
/// Rows that each have a key of their own come and go as Apple's do. A row taken out stays where it was and fades while the rows after it
/// slide up over it; a row put in fades in under them as they slide down; the corners and the separator next to a first or last row follow
/// it. A row deleted with a destructive [GlassSwipeAction] is covered without fading. A row without a key comes or goes at once, while the
/// rows with keys around it still move; when nothing may move, every row changes at once.
///
/// ```dart
/// GlassListSection(
///   header: const Text('Display'),
///   footer: const Text('Text follows the size set for the system.'),
///   children: [
///     GlassListRow(title: const Text('Dark Mode'), trailing: GlassSwitch(value: dark, onChanged: setDark)),
///     GlassListRow(title: const Text('Text Size'), additionalInfo: const Text('Large'), accessory: GlassRowAccessory.chevron, onTap: openTextSize),
///   ],
/// )
/// ```
class GlassListSection extends StatelessWidget {
  /// Creates a section of [children].
  const GlassListSection({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.expanded = true,
    this.onExpansionChanged,
    this.indexLabel,
    this.margin,
    this.brightness,
  }) : assert(
         expanded || onExpansionChanged != null,
         'Nobody could open a section that is not expanded and has no onExpansionChanged.',
       ),
       assert(
         onExpansionChanged == null || header != null,
         'A section folds by its header.',
       ),
       _onCard = true;

  /// Creates a section whose [children] lie on the page itself with no card, as iPadOS draws a list in the middle column of a
  /// [GlassSplitView]: hairlines between them, and a row that is [GlassListRow.selected] on a rounded card of its own. For rows that fold
  /// under a [GlassDisclosure] or stand under headers; a [GlassColumnList] is simpler where they do neither.
  const GlassListSection.column({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.expanded = true,
    this.onExpansionChanged,
    this.indexLabel,
    this.margin,
    this.brightness,
  }) : assert(
         expanded || onExpansionChanged != null,
         'Nobody could open a section that is not expanded and has no onExpansionChanged.',
       ),
       assert(
         onExpansionChanged == null || header != null,
         'A section folds by its header.',
       ),
       _onCard = false;

  final bool _onCard;

  /// A short title above the rows, in semibold grey; a screen reader hears it as a heading.
  final Widget? header;

  /// Words under the rows, in small grey.
  final Widget? footer;

  /// The rows.
  final List<Widget> children;

  /// Whether its rows and its [footer] show, where [onExpansionChanged] lets a person fold them.
  final bool expanded;

  /// Called with the new state when a person folds the section or opens it: by a press anywhere on the [header], which has a chevron at its
  /// end then, by the arrow keys on it or by a screen reader. Set [expanded] to it. Null: the section doesn't fold.
  ///
  /// The app keeps which sections are shut, as SwiftUI's `isExpanded` does. To have them so at the next start, store a name for each section
  /// that is shut.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its letter in the index at the side of the [GlassList] that has it among its [GlassList.children]: 'A', or a few letters such as 'Jan'. The
  /// index is there as soon as one section has a letter. With a Mac's sizes ([GlassDevice.desktop]) there is none, as on a Mac.
  ///
  /// For several hundred rows take a [GlassListIndex] with a [GlassSliverListSection] for each letter.
  final String? indexLabel;

  /// The room beside the rows. When null, [marginOf] beside a card, and in a column 16 points on each side or, where its rows stand as a
  /// Mac's, 10. Within a page that has its own room, less.
  final EdgeInsetsGeometry? margin;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// The room a phone keeps beside a section's card, a large title and the bar's buttons, for a page's other parts to stand in line with
  /// them: 16 points on each side of a screen under 414 points wide, 20 on a wider one.
  ///
  /// ```dart
  /// Padding(
  ///   padding: GlassListSection.marginOf(context).copyWith(bottom: 12),
  ///   child: const GlassSearchField(),
  /// )
  /// ```
  static EdgeInsets marginOf(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: sideMargin(context));

  @override
  Widget build(BuildContext context) {
    final column = _onCard ? null : ColumnRows.of(context),
        plain = _onCard && PlainRows.of(context),
        edge = column?.words ?? PlainRows.insetOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ground = plain
            ? _plainColor(context, dark, strong)
            : column == null
            ? _cardColor(context, dark, strong)
            : null;
        // Whatever lies in its rows lies as it does in a list: a menu picker there opens over itself, stacked under its name or not.
        final rows = RowEnd(
          child: RowGround(
            color: ground,
            child: FormRows(
              form: _onCard && !plain,
              child: _Card(
                column: column,
                color: ground,
                step: column == null && !plain
                    ? _cardStep(context, dark, strong)
                    : null,
                children: children,
              ),
            ),
          ),
        );
        final under = switch (footer) {
          final footer? => _Footer(
            edge: edge,
            dark: dark,
            strong: strong,
            child: footer,
          ),
          null => null,
        };
        if (plain && onExpansionChanged == null) {
          return _plainSection(
            context,
            margin: margin,
            header: switch (header) {
              final header? => _Header(
                edge: edge,
                plain: true,
                dark: dark,
                strong: strong,
                child: header,
              ),
              null => null,
            },
            rows: rows,
            under: under,
            rule: _FirstRule(edge: edge),
            line: headRule(context, dark),
          );
        }
        return Padding(
          padding:
              margin ??
              (plain
                  ? EdgeInsets.zero
                  : _marginOf(context, column?.inset ?? sideMargin(context))),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (onExpansionChanged case final fold? when header != null) ...[
                FoldSection(
                  expanded: expanded,
                  onExpansionChanged: fold,
                  heading:
                      (
                        context, {
                        required turn,
                        required chevron,
                        required focused,
                      }) => _Header(
                        edge: edge,
                        onCard: _onCard,
                        plain: plain,
                        dark: dark,
                        strong: strong,
                        turn: turn,
                        chevron: chevron,
                        focused: focused,
                        child: header!,
                      ),
                  body: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [rows, ?under],
                  ),
                ),
                // The room to what comes next stays; a footer brings its own, so it comes as that goes.
                if (plain)
                  const SizedBox(height: _plainGap)
                else if (_onCard)
                  Eased(
                    to: under != null && expanded ? 0 : _cardGap(context),
                    seconds: Moves.of(context) == Moves.all ? .3 : 0,
                    curve: Curves.easeOut,
                    builder: (context, room, _) => SizedBox(height: room),
                  ),
              ] else ...[
                if (header case final header?)
                  _Header(
                    edge: edge,
                    onCard: _onCard,
                    dark: dark,
                    strong: strong,
                    child: header,
                  )
                else if (_onCard)
                  SizedBox(height: _cardGap(context)),
                rows,
                if (under != null)
                  under
                else if (_onCard)
                  SizedBox(height: _cardGap(context)),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// How a list is drawn, as SwiftUI's `listStyle`.
enum GlassListStyle {
  /// Sections on cards, on the grouped page colour.
  grouped,

  /// Rows from one side of the page to the other on a white ground, black in the dark, as in iOS's Mail and Contacts.
  ///
  /// Under the bar of a [GlassBarRoom] the header of the section that shows there stays, until the next one pushes it out; the bar's edge
  /// reaches round it. With a Mac's sizes ([GlassDevice.desktop]) it stays without a bar too, at the top of the list over a hairline, and the
  /// next one goes in under it, as on a Mac. A header that folds its section goes along with the rows, as all do elsewhere without a
  /// [GlassBarRoom]. Of two such lists side by side under one bar, the bar's edge is as deep as the higher header over both.
  ///
  /// A chosen row ([GlassListRow.selected]) is grey on a phone and in the accent on an iPad.
  plain,
}

/// The parts of a plain list's section, one under another, with a [header] that stays under a bar.
Widget _plainSection(
  BuildContext context, {
  required EdgeInsetsGeometry? margin,
  required Widget? header,
  required Widget rows,
  required Widget? under,
  required Widget rule,
  required HeadRule? line,
}) {
  final body = Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (header == null) rule,
      rows,
      ?under,
      const SizedBox(height: _plainGap),
    ],
  );
  final section = header == null
      ? body
      : HeadedBox(rule: line, head: header, body: body);
  return margin == null ? section : Padding(padding: margin, child: section);
}

// Between two sections of a plain list.
const _plainGap = 22.0;

// A plain list's page: white, black in the dark, and there on a sheet raised as that is.
Tones _plainGround(bool sheet) => sheet
    ? const Tones(
        Color(0xFFFFFFFF),
        Color(0xFF1C1C1E),
        Color(0xFFFFFFFF),
        Color(0xFF242426),
      )
    : const Tones(
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFFFFFFFF),
        Color(0xFF000000),
      );

// The same under its rows, null where something else shows through them.
Color? _plainColor(BuildContext context, double dark, double strong) =>
    PlainRows.groundOf(context) &&
        !OnGlass.of(context) &&
        OnSheet.groundOf(context) == null
    ? _plainGround(OnSheet.of(context)).at(dark, strong)
    : null;

// The line over a plain list's rows that have no header above them.
class _FirstRule extends StatelessWidget {
  const _FirstRule({required this.edge});

  final double edge;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: null,
    builder: (context, dark, strong) => CustomPaint(
      size: const Size(double.infinity, 1),
      painter: _RulePainter(
        _Place.of(context).rules(context, dark, strong),
        _WordsAt(edge),
        edge,
        Directionality.of(context),
      ),
    ),
  );
}

/// A [GlassListSection] for a [CustomScrollView] that builds only the rows on the screen: the one to take from about 200 rows on, where a
/// [GlassListSection], which builds all of its rows, takes long to open.
///
/// It looks as a [GlassListSection] does, and its rows come and go in the same way as long as they are on the screen; those outside it are
/// there or gone at once, as are more than 50 new ones together. [keyOf] tells the items apart for that, and no two may have the same key.
///
/// A row that is scrolled out of sight is taken down and built anew when it returns, as a [ListView.builder]'s: a [GlassSwipeRow] is closed
/// then, as it is from the moment the list scrolls, and what a row has to remember, such as whether a switch in it is on, belongs in the
/// app. A row with the text cursor in it stays.
///
/// For a screen reader to say which of how many rows are on the screen, give the scroll view the number of items as its
/// `semanticChildCount`.
///
/// ```dart
/// CustomScrollView(
///   semanticChildCount: mails.length,
///   slivers: [
///     GlassSliverListSection<Mail>(
///       header: const Text('Inbox'),
///       items: mails,
///       keyOf: (mail) => mail.id,
///       itemBuilder: (context, mail) => GlassListRow(title: Text(mail.from), subtitle: Text(mail.subject), onTap: () => open(mail)),
///     ),
///   ],
/// )
/// ```
class GlassSliverListSection<T extends Object> extends StatelessWidget {
  /// Creates a section of [items] in the order given.
  const GlassSliverListSection({
    super.key,
    this.header,
    this.footer,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.indexLabel,
    this.style = GlassListStyle.grouped,
    this.margin,
    this.brightness,
  });

  /// Cards, or rows from one side of the page to the other; the page's colour is yours then: white, black in the dark.
  final GlassListStyle style;

  /// A short title above the rows, as a [GlassListSection]'s.
  final Widget? header;

  /// Words under the rows, as a [GlassListSection]'s.
  final Widget? footer;

  /// The items, in order.
  final List<T> items;

  /// Builds an item's row, mostly a [GlassListRow].
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Tells items apart as they come and go; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Its letter in the [GlassListIndex] around the scroll view, as a [GlassListSection.indexLabel].
  final String? indexLabel;

  /// The room beside the rows, as a [GlassListSection]'s.
  final EdgeInsetsGeometry? margin;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    if (style == GlassListStyle.plain || PlainRows.of(context)) {
      return PlainRows(
        ground: PlainRows.groundOf(context),
        child: Builder(builder: _buildPlain),
      );
    }
    final edge = Sizes.of(context).inset;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => SliverPadding(
        padding: margin ?? _marginOf(context, sideMargin(context)),
        sliver: RowGround(
          color: _cardColor(context, dark, strong),
          child: _SliverCard<T>(
            section: this,
            color: _cardColor(context, dark, strong),
            step: _cardStep(context, dark, strong),
            above: switch (header) {
              final header? => _Header(
                edge: edge,
                dark: dark,
                strong: strong,
                child: header,
              ),
              null => SizedBox(height: _cardGap(context)),
            },
            under: switch (footer) {
              final footer? => _Footer(
                edge: edge,
                dark: dark,
                strong: strong,
                child: footer,
              ),
              null => SizedBox(height: _cardGap(context)),
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlain(BuildContext context) {
    final edge = PlainRows.insetOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final ground = _plainColor(context, dark, strong),
            head = switch (header) {
              final header? => _Header(
                edge: edge,
                plain: true,
                dark: dark,
                strong: strong,
                child: header,
              ),
              null => null,
            };
        final rows = RowGround(
          color: ground,
          child: _SliverCard<T>(
            section: this,
            color: ground,
            step: null,
            above: head == null ? _FirstRule(edge: edge) : const HeadRoom(),
            under: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (footer case final footer?)
                  _Footer(
                    edge: edge,
                    dark: dark,
                    strong: strong,
                    child: footer,
                  ),
                const SizedBox(height: _plainGap),
              ],
            ),
          ),
        );
        final section = head == null
            ? rows
            : HeadedSection(
                rule: headRule(context, dark),
                head: head,
                body: rows,
              );
        return margin == null
            ? section
            : SliverPadding(padding: margin!, sliver: section);
      },
    );
  }
}

// The room beside a section's rows: [side], and more at the end where an index of letters is wider.
EdgeInsetsGeometry _marginOf(BuildContext context, double side) =>
    BesideIndex.keepOff(
      context,
      EdgeInsetsDirectional.symmetric(horizontal: side),
    );

/// A [GlassListSection] whose rows the reader puts in order, as SwiftUI's List with `onMove`: each row has a grabber of three lines at its
/// end to drag it by, a finger that rests on a row lifts it too, a mouse drags it from anywhere on it, and Alt with the up or down arrow moves
/// the row the keyboard is in.
///
/// The section looks as a [GlassListSection] does: a header, the rows on a card with separators between them, words under it. A lifted row
/// lies over the others on a soft shadow; where it will land the card opens a gap. [onReorder] gets the row's place `from` and its new place
/// `to`, counted after it left; the app moves its item and builds the section again. A screen reader hears each row's grabber named
/// [grabberLabel] and each row with actions to move it up or down, and is told where a row has gone.
///
/// [itemBuilder] builds a row, mostly a [GlassListRow], and puts the `grabber` it is given at its end, as its trailing.
///
/// ```dart
/// GlassReorderableSection<String>(
///   header: const Text('Today'),
///   items: plan,
///   labelOf: (task) => task,
///   onReorder: (from, to) => setState(() => plan.insert(to, plan.removeAt(from))),
///   itemBuilder: (context, task, grabber) => GlassListRow(title: Text(task), trailing: grabber),
/// )
/// ```
class GlassReorderableSection<T extends Object> extends StatelessWidget {
  /// Creates a section of [items] in the order given.
  const GlassReorderableSection({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.keyOf,
    this.header,
    this.footer,
    this.grabberLabel,
    this.margin,
    this.brightness,
  });

  /// The items, in order.
  final List<T> items;

  /// Moves the item at `from` to `to`, counted after it left.
  final void Function(int from, int to) onReorder;

  /// Builds an item's row, with the `grabber` to put at its end.
  final Widget Function(BuildContext context, T item, Widget grabber)
  itemBuilder;

  /// What a screen reader calls an item, when it is told where the item has gone.
  final String Function(T item) labelOf;

  /// Tells items apart as they move; the item itself when null.
  final Object Function(T item)? keyOf;

  /// A short title above the card, as a [GlassListSection]'s.
  final Widget? header;

  /// Words under the card, as a [GlassListSection]'s.
  final Widget? footer;

  /// What a screen reader calls each grabber; the word of the app's language when null.
  final String? grabberLabel;

  /// The room beside the card, as a [GlassListSection]'s.
  final EdgeInsetsGeometry? margin;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final plain = PlainRows.of(context),
        corner = PlainRows.cornerOf(context),
        edge = PlainRows.insetOf(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final card = plain
                ? _plainColor(context, dark, strong) ??
                      _plainGround(OnSheet.of(context)).at(dark, strong)
                : _cardColor(context, dark, strong),
            step = plain ? null : _cardStep(context, dark, strong);
        final corners = BorderRadius.circular(corner);
        // A list on glass or over a picture has no ground of its own.
        final bare = plain && _plainColor(context, dark, strong) == null;
        final rows = GlassStepFill(
          toned: step != null,
          painter: _StepCard(
            step ??
                (
                  levels: 0,
                  tint: bare ? const Color(0x00000000) : card,
                  over: null,
                ),
            corners,
            null,
            tinted: step == null,
          ),
          child: ShapeCut(
            shape: CardShape(GlassShape.rounded(corner)),
            child: _Noted(
              places: items.length,
              builder: (context, notes) => RawReorderableList<T>(
                items: items,
                onReorder: onReorder,
                labelOf: labelOf,
                keyOf: keyOf,
                dragWithMouse: true,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                proxyDecorator: (child, index, animation) {
                  final lifted = _Lifted(
                    animation: animation,
                    // A Mac's pointer carries a row at its own size.
                    grows: !plain && !macSizesAt(context),
                    color: Color.lerp(
                      card,
                      const Color(0xFF000000),
                      .21 * dark,
                    )!,
                    child: child,
                  );
                  return plain ? PlainRows(child: lifted) : lifted;
                },
                itemBuilder: (context, item, reorder) => _Standing(
                  first: reorder.index == 0,
                  last: reorder.index == reorder.count - 1,
                  note: notes.elementAtOrNull(reorder.index),
                  next: notes.elementAtOrNull(reorder.index + 1),
                  child: itemBuilder(
                    context,
                    item,
                    reorder.buildHandle(
                      (context, states, _) => _Grabber(
                        label: grabberLabel ?? BuiltInWords.of(context).reorder,
                        item: labelOf(item),
                        focused: states.contains(WidgetState.focused),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final head = switch (header) {
              final header? => _Header(
                edge: edge,
                plain: plain,
                dark: dark,
                strong: strong,
                child: header,
              ),
              null => null,
            },
            under = switch (footer) {
              final footer? => _Footer(
                edge: edge,
                dark: dark,
                strong: strong,
                child: footer,
              ),
              null => null,
            };
        if (plain) {
          return _plainSection(
            context,
            margin: margin,
            header: head,
            rows: rows,
            under: under,
            rule: _FirstRule(edge: edge),
            line: headRule(context, dark),
          );
        }
        return Padding(
          padding: margin ?? _marginOf(context, sideMargin(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head ?? SizedBox(height: _cardGap(context)),
              rows,
              under ?? SizedBox(height: _cardGap(context)),
            ],
          ),
        );
      },
    );
  }
}

// The three lines at the end of a row that drag it: the tertiary grey, 18 points wide at the usual size of text, in a 44-point square.
class _Grabber extends StatefulWidget {
  const _Grabber({
    required this.label,
    required this.item,
    required this.focused,
  });

  final String label, item;
  final bool focused;

  @override
  State<_Grabber> createState() => _GrabberState();
}

class _GrabberState extends State<_Grabber> {
  // It is a part of its row's node, where a screen reader stays as the keys go on from the row to the grabber: it says so itself.
  @override
  void didUpdateWidget(_Grabber old) {
    super.didUpdateWidget(old);
    if (widget.focused && !old.focused) {
      tellReader(context, '${widget.label}, ${widget.item}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        s = MediaQuery.textScalerOf(context).scale(sizes.body),
        side = math.max(sizes.checkRoom, s * 1.6);
    // As on iPhone, the lines end 21.7 points from the card's edge, inside the row's end margin, so the grabber stands 9.8 points out of it.
    // On a Mac they end where the row's words do.
    final out = macSizesAt(context) ? 4.0 : 9.8;
    return Transform.translate(
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl ? -out : out,
        0,
      ),
      child: Semantics(
        label: widget.label,
        child: TonesChange(
          brightness: null,
          builder: (context, dark, strong) => Ring(
            shown: widget.focused,
            shape: const GlassShape.rounded(10),
            child: SizedBox(
              width: side,
              height: side,
              child: CustomPaint(
                painter: _GrabberPainter(_third.at(dark, strong), s),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GrabberPainter extends CustomPainter {
  const _GrabberPainter(this.color, this.s);

  final Color color;
  final double s;

  @override
  void paint(Canvas canvas, Size size) {
    // Measured on iPhone at 17-point text: lines 21 points long and 1.35 thick, 4.75 apart.
    final w = 21 / 17 * s,
        gap = 4.75 / 17 * s,
        t = 1.35 / 17 * s,
        middle = size.center(Offset.zero);
    final line = Paint()
      ..color = color
      ..strokeWidth = t
      ..strokeCap = StrokeCap.round;
    for (final dy in [-gap, 0.0, gap]) {
      canvas.drawLine(
        middle + Offset(-w / 2 + t / 2, dy),
        middle + Offset(w / 2 - t / 2, dy),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_GrabberPainter old) => old.color != color || old.s != s;
}

// A row's place on its card; the row being dragged stands alone, with no separator under it.
class _Standing extends StatelessWidget {
  const _Standing({
    required this.first,
    required this.last,
    required this.note,
    required this.next,
    required this.child,
  });

  final bool first, last;
  final _RowNote? note, next;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lifted =
            context.dependOnInheritedWidgetOfExactType<_LiftedMark>() != null,
        corner = PlainRows.cornerOf(context);
    return _Place(
      first: first || lifted,
      last: last || lifted,
      rule: PlainRows.of(context) && !lifted ? 1 : null,
      note: lifted ? null : note,
      next: lifted ? null : next,
      child: ShapeHolder(
        shape: GlassShape.rounded(
          first || lifted ? corner : 0,
          bottom: last || lifted ? corner : 0,
        ),
        child: child,
      ),
    );
  }
}

class _LiftedMark extends InheritedWidget {
  const _LiftedMark({required super.child});

  @override
  bool updateShouldNotify(_LiftedMark old) => false;
}

// A row as it is dragged, as measured on iPhone: on the card's colour (a fifth darker in dark), square, grown 3.4 % about its grabber,
// where the finger holds it, in a plain list as wide as that, its words at 81 %, over a wide soft shadow and a close one, which come as it lifts.
class _Lifted extends StatelessWidget {
  const _Lifted({
    required this.animation,
    required this.grows,
    required this.color,
    required this.child,
  });

  final Animation<double> animation;
  final bool grows;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    builder: (context, child) {
      final t = Curves.easeOut.transform(clampDouble(animation.value, 0, 1));
      final rtl = Directionality.of(context) == TextDirection.rtl;
      return LayoutBuilder(
        builder: (context, box) {
          // The grabber's middle lies 32.3 points in from the row's end.
          final x = box.maxWidth.isFinite && box.maxWidth > 0
              ? 1 - 2 * 32.3 / box.maxWidth
              : 1.0;
          return Transform.scale(
            scale: grows ? 1 + .034 * t : 1,
            alignment: Alignment(rtl ? -x : x, 0),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: .22 * t),
                    blurRadius: 24 * t,
                    offset: Offset(0, 1.5 * t),
                  ),
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: .06 * t),
                    blurRadius: 2 * t,
                  ),
                ],
              ),
              child: Opacity(
                opacity: 1 - .19 * t,
                child: _LiftedMark(child: child!),
              ),
            ),
          );
        },
      );
    },
    child: child,
  );
}

/// The colour of the card that a row lies on, which goes along under it when it is lifted off.
class RowGround extends InheritedWidget {
  /// Creates it.
  const RowGround({super.key, required this.color, required super.child});

  /// Null where rows lie on no card.
  final Color? color;

  /// The colour under a row at [context]; null outside a card.
  static Color? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RowGround>()?.color;

  @override
  bool updateShouldNotify(RowGround old) => color != old.color;
}

/// Draws a [RowGround] under a row.
class RowGroundPainter extends CustomPainter {
  /// Draws [color], or nothing.
  const RowGroundPainter(this.color);

  /// Null while the row lies on its card.
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    if (color case final color?) {
      canvas.drawRect(Offset.zero & size, Paint()..color = color);
    }
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(RowGroundPainter old) => color != old.color;
}

/// Around a list's rows and what stands at the end of a [GlassListRow], so that a part there can lie as it does in a row: a [GlassMenuPicker]
/// opens its menu over itself there, as iPhone's does in a list (at a row's end, or under its name at the larger text sizes), and under its
/// words standing alone on a page.
// Measured on an iPhone at accessibility size 2.
class RowEnd extends InheritedWidget {
  /// Marks [child] as in a row.
  const RowEnd({super.key, this.error = false, required super.child});

  /// Whether the row shows what is wrong with the control, which then doesn't.
  final bool error;

  /// Whether [context] is in a list's row or at the end of a [GlassListRow].
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowEnd>() != null;

  /// Whether [context] is at the end of a row that shows what is wrong there.
  static bool showsError(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RowEnd>()?.error ?? false;

  @override
  bool updateShouldNotify(RowEnd old) => error != old.error;
}

// The words over a section and under it: its rows' [edge] in.
class _Header extends StatelessWidget {
  const _Header({
    required this.edge,
    this.onCard = true,
    this.plain = false,
    required this.dark,
    required this.strong,
    this.turn,
    this.chevron = true,
    this.focused = false,
    required this.child,
  });

  final double edge, dark, strong;
  final bool onCard, plain;

  // Where it folds its section: how far that is open, whether its chevron shows, and whether the keyboard is on it.
  final Animation<double>? turn;
  final bool chevron, focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        desk = macSizesAt(context),
        body = MediaQuery.textScalerOf(context).scale(sizes.body),
        lift = clampDouble(.1 * (body - 17), 0, 1.67);
    // Apple's: the header's line 9.4 points under what is above it, 8.9 over the card; at the larger sizes up to 1.7 points of the first go
    // to the second. In a column 39 over the line and 17.5 under it. A Mac's stands 24 under the card above it, 8 over its own: ours.
    // A plain list's 10 and 8 at every size.
    final (above, under) = switch ((desk, onCard)) {
      _ when plain => (10.0, desk ? 4.0 : 8.0),
      (true, true) => (_deskGap + 4, 8.0),
      (true, false) => (20.0, 6.0),
      (false, true) => (
        9.35 + .08 * (body - 17) - lift,
        8.9 + .015 * (body - 17) + lift,
      ),
      (false, false) => (39.0, 17.5),
    };
    final style = _lines(sizes.body, body, desk: desk),
        ink = pageInk(context).at(dark, strong);
    final words = DefaultTextStyle.merge(
      // A Mac's Headline: bold, in the ink.
      style: desk
          ? style.copyWith(
              fontWeight: FontWeight.w700,
              color: joinedInk(context, ink),
            )
          : style
                .copyWith(fontWeight: FontWeight.w600)
                .merge(
                  _grey(
                    context,
                    GlassTextTone.secondary,
                    _second.at(dark, strong),
                    dark,
                    strong,
                  ),
                ),
      child: _Own(child),
    );
    final turn = this.turn;
    if (turn == null) {
      return Padding(
        padding: EdgeInsetsDirectional.fromSTEB(edge, above, edge, under),
        // Its own, or a screen reader would take the whole section for the heading.
        child: Semantics(container: true, header: true, child: words),
      );
    }
    // A Mac's chevron is 10 by 6 beside words of 11, an iPhone's 12 by 7 beside words of 17, where a disclosure's is.
    final side = desk ? body * 14.2 / 13 : body;
    return Ring(
      shown: focused,
      lap: Ring.wide,
      shape: GlassShape.rounded(desk ? 6 : 10),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          edge,
          above,
          edge - .197 * side,
          under,
        ),
        child: FoldChevron.beside(
          words,
          FoldChevron(
            side: side,
            line: style.height! * body,
            turn: turn,
            shown: chevron,
            color: desk ? _second.at(dark, strong) : ink,
          ),
        ),
      ),
    );
  }
}

/// The chevron of a heading that folds its section: a disclosure's, on the middle of the words' first line.
class FoldChevron extends StatelessWidget {
  /// Creates it.
  const FoldChevron({
    super.key,
    required this.side,
    required this.line,
    required this.turn,
    this.shown = true,
    required this.color,
    this.tone,
  });

  /// The [words] of the heading with the [chevron] after them at the line's end, which leaves them as high as they are.
  static Widget beside(Widget words, FoldChevron chevron) => SizedBox(
    width: double.infinity,
    child: Stack(
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(end: chevron.side + 8),
          child: words,
        ),
        PositionedDirectional(top: 0, end: 0, child: chevron),
      ],
    ),
  );

  /// The size of the words it goes with, which is its width too, and the height of their line.
  final double side, line;

  /// How far the section is open: 0 points along the line, 1 down.
  final Animation<double> turn;

  /// Whether it shows; its room stays.
  final bool shown;

  /// Its colour.
  final Color color;

  /// A step from the glass it lies on, in place of the [color].
  final Paint? tone;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: side,
    height: line,
    child: shown
        ? CustomPaint(
            painter: _ChevronPainter(
              color,
              side,
              Directionality.of(context),
              turn: turn,
              tone: tone,
              // Apple's in a heading: on the middle of the words' line (a Mac's half a point over it), .7 of a point after the one it turns
              // round at 17.
              low: macSizesAt(context) ? -.045 : 0,
              after: .04,
            ),
          )
        : null,
  );
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.edge,
    required this.dark,
    required this.strong,
    required this.child,
  });

  final double edge, dark, strong;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        desk = macSizesAt(context),
        scaler = MediaQuery.textScalerOf(context);
    return Padding(
      // Apple's: the footer's line 6.2 points under the card (10.2 at 53), 5.5 over what follows.
      padding: EdgeInsetsDirectional.fromSTEB(
        edge,
        desk ? 6 : 6.2 + .11 * (scaler.scale(17) - 17),
        edge,
        5.5,
      ),
      child: DefaultTextStyle.merge(
        style: _lines(sizes.note, scaler.scale(sizes.note), desk: desk).merge(
          _grey(
            context,
            GlassTextTone.secondary,
            _second.at(dark, strong),
            dark,
            strong,
          ),
        ),
        // A node of its own: taken into the one round it, it would be the name of all the rows.
        child: Semantics(container: true, child: _Own(child)),
      ),
    );
  }
}

// The room over a card without a header and under one without a footer: Apple's 17.5 on a phone, and half of a Mac page's 20 between two.
const _deskGap = 10.0;
double _cardGap(BuildContext context) => macSizesAt(context) ? _deskGap : 17.5;

/// The room a Mac's tree leaves over and under itself on a section's card, as much as beside its rows; none where another row is, or no card.
EdgeInsets treeRoomOf(BuildContext context) {
  final place = context.dependOnInheritedWidgetOfExactType<_Place>();
  return place == null || !place.onCard
      ? EdgeInsets.zero
      : EdgeInsets.only(top: place.first ? 10 : 0, bottom: place.last ? 10 : 0);
}

// Where a row stands on its card, or in a list's [column]: whether it is the first or the last, how far its words are set in
// (a disclosure's rows), and how strong the separator under it is: none under a card's last, and between while the rows after it come or go.
class _Place extends InheritedWidget {
  const _Place({
    required this.first,
    required this.last,
    this.column,
    this.indent = 0,
    double? rule,
    this.round = (top: 0, bottom: 0),
    this.note,
    this.next,
    required super.child,
  }) : rule = rule ?? (last && column == null ? 0.0 : 1.0);

  final bool first, last;

  // How round the card is at its top and bottom now, in points: less while rows beyond it come or go.
  final ({double top, double bottom}) round;

  // How its rows stand in a column; null on a card.
  final ColumnRows? column;
  final double indent, rule;

  // What its row tells, and the row after it.
  final _RowNote? note, next;

  bool get onCard => column == null;

  // How far a row's words stand in from its sides.
  double edge(BuildContext context) =>
      column?.words ?? PlainRows.insetOf(context);

  // The separators' colour, a tint of the card wherever that is known, so that a row on a colour of its own shows through. On a grouped
  // sheet's glass it turns into the opaque card's as that comes.
  Color rules(BuildContext context, double dark, double strong) {
    if (!onCard) return columnRule.at(dark, strong);
    if (OnGlass.of(context)) return OnGlass.rule.at(dark, strong);
    final desk = !OnSheet.of(context) && macSizesAt(context),
        line = (desk ? _deskRule : OnSheet.line).at(dark, strong),
        card = desk ? RowExit.groundOf(context)?.color : null;
    return OnSheet.overGlass(
      context,
      OnSheet.rule.at(dark, strong),
      card == null ? line : _tintOn(card, line),
    );
  }

  static _Place of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Place>() ??
      const _Place(first: true, last: true, child: SizedBox());

  // The same place with the words [by] further in.
  _Place further(double by, {required Widget child}) => _Place(
    first: first,
    last: last,
    column: column,
    indent: indent + by,
    rule: rule,
    round: round,
    note: note,
    next: next,
    child: child,
  );

  // The outline of the row: the card's round corners where it has them, and in a column corners of its own.
  GlassShape shape(BuildContext context) {
    final corner = PlainRows.cornerOf(context);
    return CardShape(switch (column) {
      final column? => GlassShape.rounded(column.round),
      null => GlassShape.rounded(first ? corner : 0, bottom: last ? corner : 0),
    });
  }

  @override
  bool updateShouldNotify(_Place old) =>
      old.first != first ||
      old.last != last ||
      old.column != column ||
      old.indent != indent ||
      old.rule != rule ||
      old.round != round ||
      old.note != note ||
      old.next != next;
}

// Whether [row] keeps within the card's round corners by itself, as the list's own rows do. Any other is cut to them.
bool _keepsWithin(Widget row) => switch (row) {
  GlassListRow() || GlassTree() || GlassTextField() || _Lazy() => true,
  GlassSwipeRow(:final child) => _keepsWithin(child),
  GlassDisclosure(:final children) => children.every(_keepsWithin),
  _ => false,
};

Widget _cut(Widget row) => _keepsWithin(row) ? row : _Cut(child: row);

// Around a row that isn't the list's own, such as one on a colour or a picture: Apple cuts it to the card's round corners. One swiped aside
// is cut by its card.
class _Cut extends SingleChildRenderObjectWidget {
  const _Cut({super.child});

  @override
  _RenderCut createRenderObject(BuildContext context) {
    final place = _Place.of(context);
    return _RenderCut(place.round, place.note);
  }

  @override
  void updateRenderObject(BuildContext context, _RenderCut renderObject) {
    final place = _Place.of(context);
    renderObject
      ..round = place.round
      ..note = place.note;
  }
}

class _RenderCut extends RenderProxyBox {
  _RenderCut(this._round, this._note);

  ({double top, double bottom}) _round;
  set round(({double top, double bottom}) value) {
    if (value == _round) return;
    _round = value;
    markNeedsPaint();
  }

  RowExitNote? _note;
  set note(RowExitNote? value) {
    if (value == _note) return;
    if (attached) {
      _note?.removeListener(markNeedsPaint);
      value?.addListener(markNeedsPaint);
    }
    _note = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _note?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _note?.removeListener(markNeedsPaint);
    super.detach();
  }

  final _clip = LayerHandle<ClipPathLayer>();
  final _cut = RoundCut();

  @override
  void paint(PaintingContext context, Offset offset) {
    final (:top, :bottom) = _round;
    if (top == 0 && bottom == 0 || _note?.aside != null) {
      _clip.layer = null;
      _cut.clear();
      return super.paint(context, offset);
    }
    // Where the card goes on, what reaches over the next row isn't cut.
    final area = Rect.fromLTRB(
      0,
      top == 0 ? -size.height : 0,
      size.width,
      bottom == 0 ? 2 * size.height : size.height,
    );
    final corners = BorderRadius.vertical(
      top: Radius.circular(top),
      bottom: Radius.circular(bottom),
    );
    if (Squircle.round) {
      return _cut.paint(
        context,
        offset,
        corners.toRRect(area).scaleRadii(),
        super.paint,
        composited: needsCompositing,
      );
    }
    _clip.layer = context.pushClipPath(
      needsCompositing,
      offset,
      area,
      CardShape.border(corners).getOuterPath(area),
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    _cut.clear();
    super.dispose();
  }
}

// What the row in a place tells its list, however the app has wrapped it: that it is one of the list's own, which draws its separator
// itself, and whether it is the chosen one, which has none beside it, as one swiped aside. Read as the separators are painted, when every
// row has been built.
class _RowNote extends RowExitNote {
  Object? _row;
  bool _chosen = false;

  bool get hasRow => _row != null;
  bool get chosen => _chosen;
  bool get bare => _chosen || !lined;

  void tell(Object row, {required bool chosen}) {
    if (_row == row && _chosen == chosen) return;
    _row = row;
    _chosen = chosen;
    notifyListeners();
  }

  void leave(Object row) {
    if (_row != row) return;
    _row = null;
    _chosen = false;
    notifyListeners();
  }
}

// Around a row of the list's own: writes the note of the place it stands in.
class _Told extends StatefulWidget {
  const _Told({this.chosen = false, required this.child});

  final bool chosen;
  final Widget child;

  @override
  State<_Told> createState() => _ToldState();
}

class _ToldState extends State<_Told> {
  _RowNote? _note;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final note = _Place.of(context).note;
    if (note != _note) _note?.leave(this);
    _note = note?..tell(this, chosen: widget.chosen);
  }

  @override
  void didUpdateWidget(_Told old) {
    super.didUpdateWidget(old);
    _note?.tell(this, chosen: widget.chosen);
  }

  @override
  void deactivate() {
    _note?.leave(this);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// Keeps a note for each of a list's places.
class _Noted extends StatefulWidget {
  const _Noted({required this.places, required this.builder});

  final int places;
  final Widget Function(BuildContext context, List<_RowNote> notes) builder;

  @override
  State<_Noted> createState() => _NotedState();
}

class _NotedState extends State<_Noted> {
  final _notes = <_RowNote>[];

  @override
  Widget build(BuildContext context) {
    while (_notes.length < widget.places) {
      _notes.add(_RowNote());
    }
    return widget.builder(context, _notes);
  }

  @override
  void dispose() {
    for (final note in _notes) {
      note.dispose();
    }
    super.dispose();
  }
}

class _Card extends StatefulWidget {
  const _Card({
    required this.color,
    required this.step,
    required this.column,
    required this.children,
  });

  // None in a column's list, whose rows lie on the page.
  final Color? color;
  final _CardStep? step;
  final ColumnRows? column;
  final List<Widget> children;

  @override
  State<_Card> createState() => _CardState();
}

// A row of the card: one that stands, comes or goes.
class _Entry {
  _Entry(this.key);

  // What tells it from the others; null for a row without a key.
  final Object? key;

  // Its row; null while a list that builds only the rows on the screen hasn't built it.
  Widget? widget;
  late final note = _RowNote();

  // How much of it shows, from 0 to 1, while it comes or goes; null while it stands.
  AnimationController? motion;
  bool going = false, faded = true;

  // Its place on the card, kept as it was when it began to go.
  bool first = false, last = false;
  double rule = 1;

  // Its place among all entries, and among those that stay: counted only where not every row is built.
  int index = 0, at = 0;

  double get shown => motion?.value ?? 1;
  bool get coming => !going && motion != null;
  bool get passing => motion != null;
}

// How a card ends beyond one of its rows: whether a row that stands lies there, and else how round the corners are, as a share: less by
// what the rows that come or go there show.
typedef _Beyond = ({bool stands, double round});

// What a card is drawn with; no colour in a column's list, whose rows lie on the page, and a step where it lies on glass.
typedef _CardLook = ({
  Color? color,
  _CardStep? step,
  double radius,
  TextDirection? way,
});

// Apple's, iOS 27.2. A row taken out stays where it was and fades, its own slice of the card with it, while
// the rows after it slide up over it; a row put in fades in under them as they slide down. One critically damped spring for both, 20.8 to
// 21.2 a second over seven takes (rms .04 to .19 pt); the row's opacity is the share of the way still to go (in), or gone (out), within a
// frame. After a destructive swipe action (full or tapped) 22.9 and 23.0 a second, and the row is not faded: the red action stays whole
// until covered. The corners next to a first or last row that comes or goes grow or shrink with it (26 points times the share, within .3
// pt), and so does the separator over a last one. The same with Reduce Motion; at once only when nothing may move, and for a row with no
// key to tell whether it went or came.
mixin _Passing<W extends StatefulWidget>
    on State<W>, TickerProviderStateMixin<W> {
  static final _spring = spring(300, 0), _swept = spring(274, 0);

  List<_Entry> _entries = [];

  // Called when a row is there or gone for good.
  void _counted() {}

  @override
  void dispose() {
    for (final e in _entries) {
      e.motion?.dispose();
      e.note.dispose();
    }
    super.dispose();
  }

  // Once its row is taken down with this frame, which still writes on its note.
  void _forget(_Entry e) =>
      SchedulerBinding.instance.addPostFrameCallback((_) => e.note.dispose());

  AnimationController _motion(_Entry e, double from) =>
      e.motion ??= AnimationController(vsync: this, value: from)
        ..addListener(
          () => setState(() {
            if (e.going && !e.faded) e.note.gone = 1 - e.shown;
          }),
        );

  void _run(_Entry e, double to) {
    final motion = e.motion!, going = e.going;
    motion
        .animateWith(
          SpringSimulation(
            going && !e.faded ? _swept : _spring,
            motion.value,
            to,
            motion.velocity,
          ),
        )
        .then((_) {
          if (!mounted || e.going != going) return;
          setState(() {
            if (going && _entries.remove(e)) _forget(e);
            e.motion?.dispose();
            e.motion = null;
            _counted();
          });
        });
  }

  // The most new rows that slide in together where only those on the screen are built, more than a screen shows: they have no height at first,
  // so every one of them would be built.
  static const _most = 50;

  // Makes the entries those of [keys], a row's each and null for one without. [lazily], where only the rows on the screen are built, a row
  // that isn't goes at once, and new ones are there at once unless they lie next to one that is.
  void _merge(List<Object?> keys, {required bool moving, bool lazily = false}) {
    final was = _entries;
    _entries = _merged(keys, moving: moving, lazily: lazily);
    was.toSet().difference(_entries.toSet()).forEach(_forget);
    _counted();
  }

  List<_Entry> _merged(
    List<Object?> keys, {
    required bool moving,
    required bool lazily,
  }) {
    final wanted = {...keys.nonNulls},
        some = keys.where((key) => key != null).length;
    if (!moving && !lazily || wanted.length != some) {
      // By place, as a column matches its children; those still going are gone at once.
      final standing = <_Entry>[];
      for (final e in _entries) {
        if (e.going || standing.length >= keys.length) {
          e.motion?.dispose();
        } else {
          standing.add(e);
        }
      }
      for (final e in standing) {
        e.motion?.dispose();
        e.motion = null;
      }
      return [
        for (final (i, key) in keys.indexed)
          i < standing.length && (!lazily || standing[i].key == key)
              ? standing[i]
              : _Entry(key),
      ];
    }
    // Rows with keys are found by them. Those without are taken in their order among the others without, and come and go at once.
    final byKey = {for (final e in _entries) ?e.key: e},
        after = <_Entry?, List<_Entry>>{},
        empty = _entries.isEmpty;
    final loose = _entries
        .where((e) => e.key == null)
        .take(keys.length - some)
        .toList();
    // A row that goes stays after the row it followed.
    _Entry? anchor;
    for (final e in _entries) {
      if (e.key == null ? loose.contains(e) : wanted.contains(e.key)) {
        anchor = e;
        continue;
      }
      if (e.key == null || !moving || e.widget == null) {
        e.motion?.dispose();
        continue;
      }
      if (!e.going) {
        e
          ..going = true
          ..faded = !e.note.swiped;
        if (!e.faded) e.note.gone = 0;
        _motion(e, 1);
        _run(e, 0);
      }
      (after[anchor] ??= []).add(e);
    }
    final next = <_Entry>[...?after[null]], fresh = <_Entry>{};
    var free = 0;
    for (final key in keys) {
      var e = key == null
          ? (free < loose.length ? loose[free++] : _Entry(null))
          : byKey[key];
      if (e == null) {
        fresh.add(e = _Entry(key));
      } else if (e.going) {
        // Back before it was gone: it comes again from where it is.
        e.going = false;
        _run(e, 1);
      }
      if (e.widget != null) {
        e.note
          ..swiped = false
          ..gone = null;
      }
      next.add(e);
      next.addAll(after[e] ?? const []);
    }
    for (var i = 0; moving && i < next.length; i++) {
      if (!fresh.contains(next[i])) continue;
      final from = i;
      while (i + 1 < next.length && fresh.contains(next[i + 1])) {
        i++;
      }
      final beside =
          empty ||
          from > 0 && next[from - 1].widget != null ||
          i + 1 < next.length && next[i + 1].widget != null;
      if (lazily && (!beside || i - from >= _most)) continue;
      for (final e in next.sublist(from, i + 1)) {
        _motion(e, 0);
        _run(e, 1);
      }
    }
    return next;
  }

  _Beyond _past(int from, int step) {
    var round = 1.0;
    for (var i = from + step; i >= 0 && i < _entries.length; i += step) {
      final e = _entries[i];
      if (!e.passing) return (stands: true, round: 0);
      round = math.min(round, 1 - e.shown);
    }
    return (stands: false, round: round);
  }

  // Entry [i]'s [row] in its place; [wrap] goes round it, within what tells the card of it.
  Widget _slot(
    int i,
    Widget row,
    _CardLook look, {
    ColumnRows? column,
    Widget Function(Widget child)? wrap,
  }) {
    final e = _entries[i],
        above = _past(i, -1),
        below = _past(i, 1),
            // A plain list has a separator under its last row too.
            lined =
            column != null || PlainRows.of(context);
    if (!e.going) {
      e
        ..first = i == _entries.indexWhere((e) => !e.going)
        ..last = i == _entries.lastIndexWhere((e) => !e.going)
        // The separator under it: whole when a row that stands follows it, none under a card's last, as strong as the rows after it show
        // while they come or go.
        ..rule = lined || below.stands ? 1 : 1 - below.round;
    }
    // As the card is drawn there: a row that comes or goes has its own slice of it.
    double round(_Beyond beyond) => beyond.stands || column != null
        ? 0
        : look.radius * (e.passing ? 1 : beyond.round);
    final place = _Place(
      column: column,
      first: e.first,
      last: e.last,
      rule: e.rule,
      round: (top: round(above), bottom: round(below)),
      note: e.note,
      next: i + 1 < _entries.length ? _entries[i + 1].note : null,
      child: RowExit(
        exit: e.note,
        ground: switch (look.color) {
          final color? => (
            color: color,
            top: e.first ? look.radius : 0,
            bottom: e.last ? look.radius : 0,
          ),
          null => null,
        },
        // On its way out it is out of reach, for the keyboard too.
        child: ExcludeFocus(
          excluding: e.going,
          child: IgnorePointer(
            ignoring: e.going,
            child: ExcludeSemantics(
              excluding: e.going,
              child: _Ruled(
                child: column != null
                    ? row
                    : ShapeHolder(
                        shape: GlassShape.rounded(
                          e.first ? look.radius : 0,
                          bottom: e.last ? look.radius : 0,
                        ),
                        child: Ground(color: look.color, child: _cut(row)),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
    return _Slot(
      key: ObjectKey(e),
      shown: e.shown,
      going: e.going,
      coming: e.coming,
      faded: e.faded,
      above: above,
      below: below,
      note: e.note,
      child: wrap == null ? place : wrap(place),
    );
  }
}

class _CardState extends State<_Card>
    with TickerProviderStateMixin, _Passing<_Card> {
  List<Widget>? _was;

  @override
  Widget build(BuildContext context) {
    final children = widget.children;
    if (!identical(children, _was)) {
      if (_was == null) {
        _entries = [for (final c in children) _Entry(c.key)];
      } else {
        _merge([
          for (final c in children) c.key,
        ], moving: Moves.of(context) != Moves.none);
      }
      _was = children;
      var i = 0;
      for (final e in _entries) {
        if (!e.going) e.widget = children[i++];
      }
    }
    final look = (
      color: widget.color,
      step: widget.step,
      radius: PlainRows.cornerOf(context),
      way: Directionality.maybeOf(context),
    );
    final plain = widget.column == null && PlainRows.of(context);
    return _CardBody(
      look: look,
      children: [
        for (final (i, e) in _entries.indexed)
          _slot(
            i,
            e.widget!,
            look,
            column: widget.column,
            wrap: plain ? (row) => RepaintBoundary(child: row) : null,
          ),
      ],
    );
  }
}

// A section that builds only the rows on the screen, and what stands above and under its card.
class _SliverCard<T extends Object> extends StatefulWidget {
  const _SliverCard({
    required this.section,
    required this.color,
    required this.step,
    required this.above,
    required this.under,
  });

  final GlassSliverListSection<T> section;
  final Color? color;
  final _CardStep? step;
  final Widget above, under;

  List<Object> get keys {
    final keys = [
      for (final item in section.items) section.keyOf?.call(item) ?? item,
    ];
    assert(
      keys.toSet().length == keys.length,
      'Two items of a GlassSliverListSection have the same key: give each its own with keyOf.',
    );
    return keys;
  }

  @override
  State<_SliverCard<T>> createState() => _SliverCardState<T>();
}

class _SliverCardState<T extends Object> extends State<_SliverCard<T>>
    with TickerProviderStateMixin, _Passing<_SliverCard<T>> {
  @override
  void initState() {
    super.initState();
    _entries = [for (final key in widget.keys) _Entry(key)];
    _counted();
  }

  @override
  void didUpdateWidget(_SliverCard<T> old) {
    super.didUpdateWidget(old);
    if (identical(widget.section, old.section)) return;
    _merge(widget.keys, moving: Moves.of(context) != Moves.none, lazily: true);
    for (final e in _entries) {
      if (!e.going) e.widget = null;
    }
  }

  @override
  void _counted() {
    var at = 0;
    for (final (i, e) in _entries.indexed) {
      e
        ..index = i
        ..at = at;
      if (!e.going) at++;
    }
  }

  // What stands above the card is the first child and what stands under it the last, the rows are those between.
  static const _above = ValueKey('above'), _under = ValueKey('under');

  int? _indexOf(Key key) {
    if (key == _above) return 0;
    if (key == _under) return _entries.length + 1;
    final e = (key as ObjectKey).value! as _Entry;
    return identical(_entries.elementAtOrNull(e.index), e) ? e.index + 1 : null;
  }

  Widget _row(_Entry e) {
    if (e.going) return const SizedBox.shrink();
    final item = widget.section.items[e.at];
    return _Lazy(
      entry: e,
      builder: (context) => widget.section.itemBuilder(context, item),
    );
  }

  @override
  Widget build(BuildContext context) {
    final look = (
      color: widget.color,
      step: widget.step,
      radius: PlainRows.cornerOf(context),
      way: Directionality.maybeOf(context),
    );
    return _SliverCardBody(
      look: look,
      indexLabel: widget.section.indexLabel,
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          if (i == 0) return KeyedSubtree(key: _above, child: widget.above);
          if (i > _entries.length) {
            return KeyedSubtree(key: _under, child: widget.under);
          }
          final e = _entries[i - 1];
          return _slot(
            i - 1,
            e.widget ??= _row(e),
            look,
            wrap: (row) => IndexedSemantics(
              index: e.at,
              child: RepaintBoundary(
                child: RowEnd(
                  child: PlainRows.of(context) ? row : FormRows(child: row),
                ),
              ),
            ),
          );
        },
        childCount: _entries.length + 2,
        findChildIndexCallback: _indexOf,
        addRepaintBoundaries: false,
        addSemanticIndexes: false,
      ),
    );
  }
}

// A row that is built when it comes on the screen, and forgotten when it leaves it.
class _Lazy extends StatefulWidget {
  const _Lazy({required this.entry, required this.builder});

  final _Entry entry;
  final WidgetBuilder builder;

  @override
  State<_Lazy> createState() => _LazyState();
}

class _LazyState extends State<_Lazy> {
  @override
  void dispose() {
    widget.entry.widget = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _cut(widget.builder(context));
}

// The card and its rows, one under another on the card's colour. While rows come or go, each of them is drawn first, at its place and
// whole height with its own slice of the card, as strong as it shows; the rows after it take only that share of its height, so they lie
// over the rest of it. The card's corners next to it grow or shrink with it. In a column's list, which has no colour, nothing would cover
// the rest of it, so it is cut off there.
class _CardBody extends MultiChildRenderObjectWidget {
  const _CardBody({required this.look, required super.children});

  final _CardLook look;

  @override
  _RenderCardBody createRenderObject(BuildContext context) =>
      _RenderCardBody()..look = look;

  @override
  void updateRenderObject(BuildContext context, _RenderCardBody renderObject) =>
      renderObject.look = look;
}

// The same of which only the rows on the screen are built, between what stands above the card and what stands under it.
class _SliverCardBody extends SliverMultiBoxAdaptorWidget {
  const _SliverCardBody({
    required this.look,
    required this.indexLabel,
    required super.delegate,
  });

  final _CardLook look;
  final String? indexLabel;

  Map<int, String> get _labels => {0: ?indexLabel};

  @override
  SliverMultiBoxAdaptorElement createElement() =>
      SliverMultiBoxAdaptorElement(this, replaceMovedChildren: true);

  @override
  _RenderSliverCard createRenderObject(BuildContext context) =>
      _RenderSliverCard(childManager: context as SliverMultiBoxAdaptorElement)
        ..look = look
        ..join(context, _labels);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverCard renderObject,
  ) => renderObject
    ..look = look
    ..join(context, _labels);
}

mixin _SlotData on ParentData {
  // Whether it is a row, and not what stands above the card or under it.
  bool row = false;
  double shown = 1;
  bool going = false, coming = false, faded = true;
  _Beyond above = (stands: false, round: 1), below = (stands: false, round: 1);
  RowExitNote? note;

  // Swiped aside: the page shows in its place, not the card.
  bool get aside => note?.aside != null;
  bool get passing => going || coming;

  // The share of its height that it takes.
  double get share => passing ? shown : 1;

  // How strong it and its slice of the card are drawn.
  double get strength => going && !faded ? 1 : shown;

  static _SlotData of(RenderObject row) => row.parentData! as _SlotData;
}

class _BoxSlotData = ContainerBoxParentData<RenderBox> with _SlotData;
class _SliverSlotData = SliverMultiBoxAdaptorParentData with _SlotData;

class _Slot extends ParentDataWidget<_SlotData> {
  const _Slot({
    super.key,
    required this.shown,
    required this.going,
    required this.coming,
    required this.faded,
    required this.above,
    required this.below,
    required this.note,
    required super.child,
  });

  final double shown;
  final bool going, coming, faded;
  final _Beyond above, below;
  final RowExitNote note;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = _SlotData.of(renderObject)..row = true,
        card = renderObject.parent! as _CardPaint;
    if (data.note != note) card._follow(data, note);
    if (data.above != above || data.below != below) {
      data
        ..above = above
        ..below = below;
      card.markNeedsPaint();
    }
    if (data.shown == shown &&
        data.going == going &&
        data.coming == coming &&
        data.faded == faded) {
      return;
    }
    data
      ..shown = shown
      ..going = going
      ..coming = coming
      ..faded = faded;
    card.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _CardBody;
}

// A row of the card, and where it is drawn.
typedef _Laid = ({RenderBox box, _SlotData data, Offset at});

mixin _CardPaint on RenderObject {
  _CardLook _look = (color: null, step: null, radius: 0, way: null);
  set look(_CardLook value) {
    if (value == _look) return;
    final stepped = _look.step != null;
    _look = value;
    if (attached && stepped != (value.step != null)) {
      stepped ? _unmark() : _mark();
      markNeedsCompositingBitsUpdate();
    }
    markNeedsPaint();
  }

  // The glass it lies on, which hears of a card that is a step from it.
  RenderObject? _pane;

  void _mark() => _pane = markToned(this);

  void _unmark() {
    unmarkToned(_pane);
    _pane = null;
  }

  @override
  bool get alwaysNeedsCompositing => _look.step != null;

  final _fades = <RenderBox, LayerHandle<OpacityLayer>>{};

  // The rows that are laid out, in order.
  Iterable<RenderBox> get _rows;

  void _follow(_SlotData data, RowExitNote? note) {
    if (attached) {
      data.note?.removeListener(markNeedsPaint);
      note?.addListener(markNeedsPaint);
    }
    data.note = note;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (_look.step != null) _mark();
    for (final row in _rows) {
      _SlotData.of(row).note?.addListener(markNeedsPaint);
    }
  }

  @override
  void detach() {
    _unmark();
    super.detach();
    for (final row in _rows) {
      _SlotData.of(row).note?.removeListener(markNeedsPaint);
    }
  }

  @override
  void adoptChild(RenderObject child) {
    super.adoptChild(child);
    if (attached) _SlotData.of(child).note?.addListener(markNeedsPaint);
  }

  @override
  void dropChild(RenderObject child) {
    _SlotData.of(child).note?.removeListener(markNeedsPaint);
    _fades.remove(child)?.layer = null;
    super.dropChild(child);
  }

  // Whether a row takes a touch: those that stand lie over those that come, and those that go take nothing.
  bool _hit(bool Function(RenderBox row) hits) {
    final rows = _rows.toList().reversed;
    for (final coming in const [false, true]) {
      for (final row in rows) {
        final data = _SlotData.of(row);
        if (!data.going && data.coming == coming && hits(row)) return true;
      }
    }
    return false;
  }

  void _slice(
    PaintingContext context,
    Rect rect,
    double top,
    double bottom, [
    double strength = 1,
  ]) {
    final corners = top == bottom
        ? BorderRadius.all(Radius.circular(top))
        : BorderRadius.vertical(
            top: Radius.circular(top),
            bottom: Radius.circular(bottom),
          );
    if (_look.step case final step?) {
      context.addLayer(
        GlassStepLayer()
          ..painter = _StepCard(step, corners, _look.way, strength: strength)
          ..size = rect.size
          ..offset = rect.topLeft,
      );
      return;
    }
    final color = _look.color!,
        painter = ShapeDecoration(
          color: color.withValues(alpha: color.a * strength),
          shape: CardShape.border(corners),
        ).createBoxPainter(markNeedsPaint);
    painter.paint(
      context.canvas,
      rect.topLeft,
      ImageConfiguration(size: rect.size, textDirection: _look.way),
    );
    painter.dispose();
  }

  void _paintRows(PaintingContext context, List<_Laid> rows) {
    final (:color, step: _, :radius, way: _) = _look;
    if (color == null) {
      _paintBare(context, rows);
      return;
    }
    final faded = <RenderBox>{};
    for (final (:box, :data, :at) in rows) {
      if (!data.passing || data.strength <= 0) continue;
      final covered = data.below.stands,
          top = data.above.stands ? 0.0 : radius,
          bottom = covered ? 0.0 : radius;
      if (data.strength >= 1) {
        void whole(PaintingContext context, Offset at) {
          if (data.aside) return _paintAside(context, box, at, top, bottom);
          _slice(context, at & box.size, top, bottom);
          context.paintChild(box, at);
        }

        // The rows after it cover it. Where none does, or their card lets it show through, it is cut off at its place.
        if (data.shown >= 1 || covered && color.a == 1) {
          whole(context, at);
        } else {
          context.pushClipRect(
            needsCompositing,
            at,
            Offset.zero & Size(box.size.width, box.size.height * data.shown),
            whole,
            clipBehavior: Clip.antiAlias,
          );
        }
        continue;
      }
      if (!data.aside) {
        _slice(context, at & box.size, top, bottom, data.strength);
      }
      faded.add(box);
      final fade = _fades.putIfAbsent(box, LayerHandle<OpacityLayer>.new);
      fade.layer = context.pushOpacity(
        at,
        (data.strength * 255).round(),
        (context, at) => context.paintChild(box, at),
        oldLayer: fade.layer,
      );
    }
    for (final box
        in _fades.keys.where((box) => !faded.contains(box)).toList()) {
      _fades.remove(box)!.layer = null;
    }
    // Round where nothing stands beyond a row, and as much less round as the rows that come or go beyond it show.
    for (var a = 0; a < rows.length; a++) {
      if (rows[a].data.passing || rows[a].data.aside) continue;
      var b = a;
      while (b + 1 < rows.length &&
          !rows[b + 1].data.passing &&
          !rows[b + 1].data.aside) {
        b++;
      }
      _slice(
        context,
        rows[a].at &
            Size(
              rows[a].box.size.width,
              rows[b].at.dy + rows[b].box.size.height - rows[a].at.dy,
            ),
        radius * rows[a].data.above.round,
        radius * rows[b].data.below.round,
      );
      a = b;
    }
    for (final (:box, :data, :at) in rows) {
      if (data.passing) continue;
      if (data.aside) {
        _paintAside(
          context,
          box,
          at,
          radius * data.above.round,
          radius * data.below.round,
        );
      } else {
        context.paintChild(box, at);
      }
    }
  }

  // A row swiped aside, cut at the side it slides out at by the card's own corners, [top] and [bottom]. At its other end, where its actions
  // are, nothing is cut, so that the keyboard's ring round one of them shows whole.
  void _paintAside(
    PaintingContext context,
    RenderBox child,
    Offset at,
    double top,
    double bottom,
  ) {
    if (top == 0 && bottom == 0) {
      context.paintChild(child, at);
      return;
    }
    final left = _SlotData.of(child).note!.aside == AxisDirection.left,
        reach = math.min(_look.radius * 2, child.size.width / 2),
        size = child.size,
        a = Radius.circular(top),
        b = Radius.circular(bottom);
    final end = Rect.fromLTWH(
      left ? 0 : size.width - reach,
      0,
      reach,
      size.height,
    );
    final corners = left
        ? BorderRadius.only(topLeft: a, bottomLeft: b)
        : BorderRadius.only(topRight: a, bottomRight: b);
    context.pushClipPath(
      needsCompositing,
      at,
      Rect.fromLTRB(0, -size.height, size.width, 2 * size.height),
      Path()
        ..addPath(CardShape.border(corners).getOuterPath(end), Offset.zero)
        ..addRect(
          Rect.fromLTRB(
            left ? reach : 0,
            -size.height,
            left ? size.width : size.width - reach,
            2 * size.height,
          ),
        ),
      (context, at) => context.paintChild(child, at),
    );
  }

  void _paintBare(PaintingContext context, List<_Laid> rows) {
    for (final (:box, :data, :at) in rows) {
      if (!data.passing) {
        context.paintChild(box, at);
      } else if (data.strength > 0) {
        context.pushClipRect(
          needsCompositing,
          at,
          Offset.zero & Size(box.size.width, box.size.height * data.shown),
          (context, at) => context.pushOpacity(
            at,
            (data.strength * 255).round(),
            (context, at) => context.paintChild(box, at),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final fade in _fades.values) {
      fade.layer = null;
    }
    super.dispose();
  }
}

class _RenderCardBody extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BoxSlotData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BoxSlotData>,
        _CardPaint {
  @override
  Iterable<RenderBox> get _rows => getChildrenAsList();

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BoxSlotData) child.parentData = _BoxSlotData();
  }

  double _height(double Function(RenderBox child) of) {
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height += of(child) * _SlotData.of(child).share;
    }
    return height;
  }

  double _width(double Function(RenderBox child) of) {
    var width = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      width = math.max(width, of(child));
    }
    return width;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _width((child) => child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _width((child) => child.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height((child) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height((child) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    Size(
      constraints.maxWidth,
      _height(
        (child) => child
            .getDryLayout(BoxConstraints.tightFor(width: constraints.maxWidth))
            .height,
      ),
    ),
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final data = child.parentData! as _BoxSlotData;
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      data.offset = Offset(0, y);
      y += child.size.height * data.share;
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) => _paintRows(context, [
    for (final row in _rows)
      if (row.parentData! as _BoxSlotData case final data)
        (box: row, data: data, at: offset + data.offset),
  ]);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _hit(
        (row) => result.addWithPaintOffset(
          offset: (row.parentData! as _BoxSlotData).offset,
          position: position,
          hitTest: (result, at) => row.hitTest(result, position: at),
        ),
      );
}

class _RenderSliverCard extends RenderRawSliverList with _CardPaint {
  _RenderSliverCard({required super.childManager});

  @override
  Iterable<RenderBox> get _rows sync* {
    for (var row = firstChild; row != null; row = childAfter(row)) {
      yield row;
    }
  }

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! _SliverSlotData) {
      child.parentData = _SliverSlotData();
    }
  }

  @override
  double paintExtentOf(RenderBox child) =>
      super.paintExtentOf(child) * _SlotData.of(child).share;

  @override
  void performLayout() {
    assert(
      applyGrowthDirectionToAxisDirection(
            constraints.axisDirection,
            constraints.growthDirection,
          ) ==
          AxisDirection.down,
      'A GlassSliverListSection stands in a scroll view that goes down.',
    );
    super.performLayout();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final end = geometry!.paintExtent, rows = <_Laid>[];
    _Laid? under;
    for (final box in _rows) {
      final y = childMainAxisPosition(box);
      if (y >= constraints.remainingPaintExtent || y + box.size.height <= 0) {
        continue;
      }
      final laid = (
        box: box,
        data: _SlotData.of(box),
        at: offset + Offset(0, y),
      );
      if (laid.data.row) {
        rows.add(laid);
      } else if (indexOf(box) == 0) {
        context.paintChild(box, laid.at);
      } else {
        under = laid;
      }
    }
    // A last row that comes or goes is higher than its place. What follows the section is drawn before it, so it is cut off at its end.
    if (rows.any(
      (row) =>
          row.data.passing && row.at.dy + row.box.size.height > offset.dy + end,
    )) {
      context.pushClipRect(
        needsCompositing,
        offset,
        Rect.fromLTRB(
          0,
          -constraints.viewportMainAxisExtent,
          constraints.crossAxisExtent,
          end,
        ),
        (context, _) => _paintRows(context, rows),
        clipBehavior: Clip.antiAlias,
      );
    } else {
      _paintRows(context, rows);
    }
    if (under case final under?) context.paintChild(under.box, under.at);
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    final box = BoxHitTestResult.wrap(result);
    return _hit(
      (row) => hitTestBoxChild(
        box,
        row,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      ),
    );
  }
}

// A separator under [child], from the card's inset, unless it holds a row of the list's own, which draws one from where its words start.
class _Ruled extends StatelessWidget {
  const _Ruled({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: null,
    builder: (context, dark, strong) {
      final place = _Place.of(context),
          rule = place.rule,
          ink = place.rules(context, dark, strong);
      return CustomPaint(
        foregroundPainter: rule == 0
            ? null
            : _RulePainter(
                rule < 1 ? ink.withValues(alpha: ink.a * rule) : ink,
                _WordsAt(place.edge(context)),
                place.edge(context),
                Directionality.of(context),
                next: place.next,
                note: place.note,
              ),
        child: child,
      );
    },
  );
}

class _RulePainter extends CustomPainter {
  _RulePainter(
    this.color,
    this.start,
    this.end,
    this.way, {
    this.next,
    this.note,
    this.own = false,
  }) : super(repaint: Listenable.merge([next, note]));

  final Color color;
  final _WordsAt start;
  final double end;
  final TextDirection way;

  // The row it lies under and the one after: there is no separator over a chosen row, nor beside one swiped aside. The list's own rows draw
  // their [own], and a place that holds one no second.
  final _RowNote? next, note;
  final bool own;

  @override
  void paint(Canvas canvas, Size size) {
    if (next?.bare ?? false) return;
    if (note case final note? when !note.lined || !own && note.hasRow) {
      return;
    }
    final (left, right) = way == TextDirection.ltr
        ? (start.value, size.width - end)
        : (end, size.width - start.value);
    if (right > left) {
      canvas.drawRect(
        Rect.fromLTRB(left, size.height - 1, right, size.height),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color ||
      old.start != start ||
      old.end != end ||
      old.way != way ||
      old.next != next ||
      old.note != note ||
      old.own != own;
}

/// A row of a [GlassListSection]'s card: words, and what iOS's list puts beside them.
///
/// At the start an optional [leading] picture (an icon in a coloured square, for one); then the [title] and, under it, a [subtitle]; at the
/// end [additionalInfo] in grey, a [trailing] control (a [GlassSwitch], for one) and an [accessory]. With [onTap] the whole row is a button: grey
/// while held, a ring for the keyboard. At the accessibility text sizes [additionalInfo] goes under the title, as Apple's does.
///
/// In a [RawListSelectionItem] whose list is edited ([RawListSelection.editing]) the row makes room for a circle, which says whether it is
/// chosen, and a finger drawn along the circles chooses the rows it comes to:
///
/// ```dart
/// RawListSelectionItem<String>(
///   value: mail.id,
///   builder: (context, row) => GlassListRow(
///     title: Text(mail.subject),
///     focusNode: row.focusNode,
///     onTap: row.editing ? row.press : () => open(mail),
///   ),
/// )
/// ```
///
/// ```dart
/// GlassListRow(
///   leading: const Icon(Symbols.wifi),
///   title: const Text('Wi-Fi'),
///   additionalInfo: const Text('Home'),
///   accessory: GlassRowAccessory.chevron,
///   onTap: openWifi,
/// )
/// ```
class GlassListRow extends StatefulWidget {
  /// Creates a row.
  const GlassListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.additionalInfo,
    this.badge,
    this.trailing,
    this.accessory = GlassRowAccessory.none,
    this.role = GlassRowRole.plain,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.brightness,
  });

  /// A picture before the words, centred in a column of its own: 30 points wide, say. One wider than 40 points, such as a few faces side by
  /// side, keeps its width, and the words start after it.
  final Widget? leading;

  /// What the row is.
  final Widget title;

  /// More about it, under the title in smaller grey words.
  final Widget? subtitle;

  /// More about it at the end in grey, such as a setting's value (under the title at the accessibility text sizes), as
  /// CupertinoListTile's additionalInfo.
  final Widget? additionalInfo;

  /// A count or a short word at the end in grey, as SwiftUI's `.badge` on a list row: unlike [additionalInfo] it stays on the title's line at
  /// the accessibility text sizes too, and goes under the title only where one of the title's words would break in two beside it. Leave it
  /// null for a count of 0, as Apple shows none.
  final Widget? badge;

  /// A control at the end, before the [accessory]. A wide one, such as a [GlassDatePicker], goes under the title where one of the title's
  /// words would break in two beside it, as Apple's does at the accessibility text sizes; a switch stays at the end.
  final Widget? trailing;

  /// A chevron or a checkmark at the end.
  final GlassRowAccessory accessory;

  /// The colour of the title: the ink, the accent colour for an action, red for one that removes.
  final GlassRowRole role;

  /// Called when the row is tapped; the row is a button when it is set.
  final VoidCallback? onTap;

  /// Whether it is the list's choice, whose page shows beside it: in the accent with white words while its column is the one in use
  /// ([GlassSplitView.activeOf]), grey while another is, and no separator beside it.
  final bool selected;

  /// Whether it can be used: at half its strength when not, as Apple's.
  final bool enabled;

  /// What a screen reader reads instead of the text.
  final String? semanticLabel;

  /// Its focus, while [onTap] is set. In a list whose rows the arrow keys choose, give it the one of its [RawListSelectionItem].
  final FocusNode? focusNode;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<GlassListRow> createState() => _GlassListRowState();
}

class _GlassListRowState extends State<GlassListRow>
    with SingleTickerProviderStateMixin {
  static final _fade = SpringDescription(
    mass: 1,
    stiffness: math.pow(2 * math.pi / .28, 2).toDouble(),
    damping: 2 * 2 * math.pi / .28,
  );

  // How grey it is: 1 while a finger holds the row down, and while the page it has opened lies over it.
  late final _held = AnimationController(vsync: this);
  bool _focused = false, _pressed = false;

  // Apple's: a finger greys the row once it has rested so long, or as it is let go. A mouse does at once.
  static const _rest = Duration(milliseconds: 150);
  Timer? _resting;
  // The finger on it; whether the last one left before it had rested; whether a finger or a mouse was let go here since the last tap.
  int? _finger;
  bool _quick = false, _lifted = false;

  // The page a tap on the row opens; how much of its way it has gone, once it has set off; and once it goes back, how grey the row was then,
  // as a share of what it is by [_left].
  PageOver? _page;
  double? _there, _back;

  // Apple's: how grey a row is whose page has gone back [gone] of its way, under a finger or not.
  static double _left(double gone) => (1 + 7.5 * gone) * math.exp(-7.5 * gone);
  static final _greys = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 18 * 18,
  );

  @override
  void dispose() {
    _resting?.cancel();
    _page?.dispose();
    _held.dispose();
    super.dispose();
  }

  void _down(PointerDownEvent e) {
    _lifted = false;
    if (_finger != null || isMouse(e.kind)) return;
    _finger = e.pointer;
    _quick = false;
    _resting?.cancel();
    _resting = Timer(_rest, () {
      _resting = null;
      if (_pressed) _held.value = 1;
    });
  }

  void _up(PointerEvent e) {
    if (!mounted) return;
    _lifted = e is PointerUpEvent;
    if (e.pointer != _finger) return;
    _finger = null;
    final resting = _resting;
    if (resting == null) return;
    resting.cancel();
    _resting = null;
    _quick = true;
    if (_pressed) _held.value = 1;
  }

  void _changed(Set<WidgetState> states) {
    final pressed = states.contains(WidgetState.pressed);
    if (pressed != _pressed) {
      _pressed = pressed;
      if (pressed) {
        if (_resting == null) _held.value = 1;
      } else if (_finger != null) {
        // The finger moves away: Apple's is gone at once.
        _held.value = 0;
      } else if (_there == null) {
        _fades();
      }
    }
    final focused = states.contains(WidgetState.focused);
    if (focused != _focused) setState(() => _focused = focused);
  }

  // Apple's goes back on a critically damped spring of 0.28 s (two runs: rms 0.016 and 0.041).
  void _fades() {
    if (Moves.of(context) == Moves.none || _held.value == 0) {
      _held.value = 0;
      return _leavePage();
    }
    _held
        .animateWith(
          SpringSimulation(
            _fade,
            _held.value,
            0,
            0,
            tolerance: const Tolerance(distance: .002, velocity: .02),
          ),
        )
        .whenCompleteOrCancel(() {
          // A page that opens later is another's.
          if (mounted && _there == null) _leavePage();
        });
  }

  void _leavePage() {
    _page?.dispose();
    _page = null;
    _there = _back = null;
  }

  void _tap() {
    final tap = widget.onTap!, touched = _lifted;
    _lifted = false;
    useColumn(context);
    // On a Mac a row that opens a page shows its press alone.
    if (!touched || macSizesAt(context)) return tap();
    _leavePage();
    _page = PageOver(context, _pageMoved);
    tap();
    // What it opens later it follows from as grey as it is then.
    _quick = false;
  }

  void _pageMoved() {
    final page = _page!;
    if (!page.comes) {
      if (_there == null) return;
      _held.value = 0;
      return _leavePage();
    }
    var was = _there;
    if (was == null) {
      // Apple's: after a quick tap the row isn't grey before the page sets off, and under one that grows out of it it doesn't turn grey.
      if (_quick) _held.value = 0;
      if (page.zooms) {
        _leavePage();
        return _fades();
      }
      if (Moves.of(context) == Moves.none) {
        _held.value = 1;
      } else {
        _held.animateWith(
          SpringSimulation(
            _greys,
            _held.value,
            1,
            0,
            tolerance: const Tolerance(distance: .002, velocity: .02),
          ),
        );
      }
      was = 0;
    }
    final there = _there = page.there;
    if (there == 1) {
      _back = null;
      _held.value = 1;
    } else if (_back != null || there < was) {
      final back = _back ??= _held.value / _left(1 - was);
      // With Reduce Motion Apple's is gone as the page sets off.
      _held.value = Moves.of(context) == Moves.all
          ? math.min(back * _left(1 - there), 1)
          : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget, tap = widget.enabled ? widget.onTap : null;
    final item = RawListSelectionItem.maybeOf(context),
        editing = item?.editing ?? false,
        chosen = widget.selected || editing && item!.selected,
        lit = PlainRows.litOf(context);
    Widget row = _Row(
      off: !widget.enabled,
      leading: widget.leading,
      title: widget.title,
      subtitle: widget.subtitle,
      value: widget.additionalInfo,
      badge: widget.badge,
      said: widget.semanticLabel == null,
      trailing: widget.trailing,
      accessory: widget.accessory,
      role: widget.role,
      selected: chosen,
      // While a list is edited the circle has the accent, and the row is grey; in an iPad's plain list the row has the accent.
      choice: editing && !lit ? _Choice.grey : _Choice.list,
      held: switch (context
          .dependOnInheritedWidgetOfExactType<RowHeld>()
          ?.held) {
        final outer? => AnimationMax<double>(_held, outer),
        null => _held,
      },
      focused: _focused,
      brightness: widget.brightness,
    );
    if (item != null) {
      row = _Edited(item: item, brightness: widget.brightness, child: row);
    }
    final selected = chosen || widget.accessory == GlassRowAccessory.checkmark;
    final body = widget.onTap == null
        ? MergeSemantics(
            child: Semantics(
              label: widget.semanticLabel,
              selected: selected ? true : null,
              child: RawSwipeActionsSemantics(child: NameFirst(child: row)),
            ),
          )
        : RawButton(
            reach: rowReach,
            onPressed: tap == null ? null : _tap,
            focusNode: widget.focusNode,
            selected: selected,
            semanticSelected: selected,
            semanticLabel: widget.semanticLabel,
            onStatesChanged: _changed,
            // Within the button, so that it hears a finger before the button does.
            builder: (context, states, _) => Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: _down,
              onPointerUp: _up,
              onPointerCancel: _up,
              child: NameFirst(child: row),
            ),
          );
    // Apple's: a link or a plain row at half its strength; an action's words in a faint grey, the rest as it is.
    return _Told(
      // UIKit's: in a list that is edited the line under a clear row stays over a grey one.
      chosen: chosen && !(editing ? !lit : PlainRows.greyOf(context)),
      child: Faint(
        off: !widget.enabled && widget.role == GlassRowRole.plain,
        child: body,
      ),
    );
  }
}

// A row of a list that can be edited: while it is, the words stand further in and a circle before them says whether the row is chosen.
class _Edited extends StatefulWidget {
  const _Edited({
    required this.item,
    required this.brightness,
    required this.child,
  });

  final RawListSelectionItemDetails item;
  final Brightness? brightness;
  final Widget child;

  // Measured on Apple's (iOS and iPadOS 27.2, a finger along the circles of UIKit's table): one 80 points across the screen chooses, at 90 the
  // list scrolls. The card begins at 16.
  static const _handle = 64.0;

  @override
  State<_Edited> createState() => _EditedState();
}

class _EditedState extends State<_Edited> {
  // As its circle goes the row shows what it was, as UIKit's does, though the app has let all go.
  late bool _checked = widget.item.selected;

  @override
  void didUpdateWidget(_Edited old) {
    super.didUpdateWidget(old);
    if (widget.item.editing) _checked = widget.item.selected;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final place = _Place.of(context),
        desk = macSizesAt(context),
        across = CheckFace.acrossOf(context),
            // Apple's: a circle of 22 stands 21 in, and the words move 40 to make room. A Mac's list has none; there it's ours.
            room =
            across + (desk ? 9 : 18);
    return Eased(
      to: item.editing ? 1 : 0,
      seconds: Moves.of(context) == Moves.none ? 0 : _Folds.seconds,
      curve: const _Folds(),
      builder: (context, there, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          place.further(room * there, child: child!),
          if (there > 0) ...[
            // It comes from the card's edge with the words.
            PositionedDirectional(
              start:
                  place.indent + place.edge(context) + 1 - room * (1 - there),
              top: 0,
              bottom: 0,
              width: across,
              child: IgnorePointer(
                child: Opacity(
                  opacity: clampDouble(there, 0, 1),
                  child: Center(
                    child: CheckFace(
                      value: _checked,
                      onAccent:
                          item.selected &&
                          PlainRows.litOf(context) &&
                          GlassSplitView.activeOf(context),
                      brightness: widget.brightness,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _Edited._handle,
              child: item.handle(const SizedBox.expand()),
            ),
          ],
        ],
      ),
      child: widget.child,
    );
  }
}

// [foldSpring] as a curve.
class _Folds extends Curve {
  const _Folds();

  static const seconds = .5;
  static final _run = SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: foldStiffness,
      ratio: 1,
    ),
    0,
    1,
    0,
  );

  @override
  double transformInternal(double t) => _run.x(t * seconds);
}

// Words keep the direction of their first letter, as Apple's do ('Stops show on the map in this order.' stays so on a right-to-left
// page, its full stop at the end), and still stand at the page's start, as SwiftUI's leading alignment sets them.
class _Own extends StatelessWidget {
  const _Own(this.child, {this.said = true});

  final Widget child;

  // Whether a screen reader hears them.
  final bool said;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    excluding: !said,
    child: CutWords(child: _words(context)),
  );

  Widget _words(BuildContext context) {
    final child = this.child;
    final words = switch (child) {
      Text(textDirection: null, :final data?) => data,
      Text(textDirection: null, :final textSpan?) => textSpan.toPlainText(),
      _ => null,
    };
    final page = Directionality.of(context),
        way = words == null ? null : firstLetterWay(words);
    if (way == null || way == page) return child;
    return DefaultTextStyle.merge(
      textAlign: page == TextDirection.rtl ? TextAlign.right : TextAlign.left,
      child: Directionality(textDirection: way, child: child),
    );
  }
}

enum _Side { title, value }

// A row's title and its value on one line, as UIKit's value1 cell lays them out: each as wide as it wants where both fit; where they don't,
// the title keeps its width (it wraps only past 60 % of the line) and the value wraps in what is left, at the end. Both stand in the middle
// of the row's height.
class _TitleValue
    extends SlottedMultiChildRenderObjectWidget<_Side, RenderBox> {
  const _TitleValue({required this.title, required this.value});

  final Widget title, value;

  @override
  Iterable<_Side> get slots => _Side.values;

  @override
  Widget childForSlot(_Side slot) => slot == _Side.title ? title : value;

  @override
  _RenderTitleValue createRenderObject(BuildContext context) =>
      _RenderTitleValue(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderTitleValue renderObject,
  ) => renderObject.way = Directionality.of(context);
}

class _RenderTitleValue extends RenderBox
    with SlottedContainerRenderObjectMixin<_Side, RenderBox> {
  _RenderTitleValue(this._way);

  TextDirection _way;
  set way(TextDirection value) {
    if (value == _way) return;
    _way = value;
    markNeedsLayout();
  }

  RenderBox get _title => childForSlot(_Side.title)!;
  RenderBox get _value => childForSlot(_Side.value)!;

  // How wide the title and the value may be on a line [room] wide.
  (double, double) _widths(double room) {
    final title = _title.getMaxIntrinsicWidth(double.infinity),
        value = _value.getMaxIntrinsicWidth(double.infinity);
    if (!room.isFinite || title + value <= room) return (title, value);
    final kept = math.min(title, math.max(room * .6, room - value));
    return (kept, room - kept);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _title.getMinIntrinsicWidth(height) + _value.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _title.getMaxIntrinsicWidth(height) + _value.getMaxIntrinsicWidth(height);

  double _height(
    double width,
    double Function(RenderBox box, double width) of,
  ) {
    final (title, value) = _widths(width);
    return math.max(of(_title, title), of(_value, value));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (box, w) => box.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (box, w) => box.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (title, value) = _widths(constraints.maxWidth);
    final height = math.max(
      _title.getDryLayout(BoxConstraints(maxWidth: title)).height,
      _value.getDryLayout(BoxConstraints(maxWidth: value)).height,
    );
    return constraints.constrain(
      Size(
        constraints.maxWidth.isFinite ? constraints.maxWidth : title + value,
        height,
      ),
    );
  }

  @override
  void performLayout() {
    final (title, value) = _widths(constraints.maxWidth);
    _title.layout(BoxConstraints(maxWidth: title), parentUsesSize: true);
    _value.layout(BoxConstraints(maxWidth: value), parentUsesSize: true);
    final height = math.max(_title.size.height, _value.size.height);
    size = constraints.constrain(
      Size(
        constraints.maxWidth.isFinite ? constraints.maxWidth : title + value,
        height,
      ),
    );
    final rtl = _way == TextDirection.rtl;
    (_title.parentData! as BoxParentData).offset = Offset(
      rtl ? size.width - _title.size.width : 0,
      (size.height - _title.size.height) / 2,
    );
    (_value.parentData! as BoxParentData).offset = Offset(
      rtl ? 0 : size.width - _value.size.width,
      (size.height - _value.size.height) / 2,
    );
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = _title.getDistanceToActualBaseline(baseline);
    return at == null
        ? null
        : at + (_title.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      final at = (child.parentData! as BoxParentData).offset;
      if (result.addWithPaintOffset(
        offset: at,
        position: position,
        hitTest: (result, local) => child.hitTest(result, position: local),
      )) {
        return true;
      }
    }
    return false;
  }
}

enum _FirstPart { picture, words }

// A row's picture at the accessibility text sizes: in the middle of the title's first line, [line] high, with the title beside it. Where that
// leaves a word of the title too little room it stands over the title, which then starts [inset] in, as what comes under the two does. In
// Apple's the title's further lines go on under the picture too.
class _OnFirstLine
    extends SlottedMultiChildRenderObjectWidget<_FirstPart, RenderBox> {
  const _OnFirstLine({
    required this.line,
    required this.inset,
    required this.picture,
    required this.words,
  });

  final double line, inset;
  final Widget picture, words;

  @override
  Iterable<_FirstPart> get slots => _FirstPart.values;

  @override
  Widget childForSlot(_FirstPart slot) =>
      slot == _FirstPart.picture ? picture : words;

  @override
  _RenderOnFirstLine createRenderObject(BuildContext context) =>
      _RenderOnFirstLine()..update(line, inset, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOnFirstLine renderObject,
  ) => renderObject.update(line, inset, Directionality.of(context));
}

class _RenderOnFirstLine extends RenderBox
    with SlottedContainerRenderObjectMixin<_FirstPart, RenderBox> {
  double _line = 0, _inset = 0;
  TextDirection _way = TextDirection.ltr;

  void update(double line, double inset, TextDirection way) {
    if (line == _line && inset == _inset && way == _way) return;
    _line = line;
    _inset = inset;
    _way = way;
    markNeedsLayout();
  }

  RenderBox get _picture => childForSlot(_FirstPart.picture)!;
  RenderBox get _words => childForSlot(_FirstPart.words)!;

  // A title that builds to the room beside the picture can't say how wide it wants to be beforehand.
  bool _breaks(double room) {
    if (room <= 0) return true;
    RenderBox? words = _words;
    while (words is RenderProxyBox) {
      words = words.child;
    }
    return words is RenderParagraph &&
        words.childCount == 0 &&
        room < words.getMinIntrinsicWidth(double.infinity);
  }

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_FirstPart.picture),
    ?childForSlot(_FirstPart.words),
  ];

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) lay,
    void Function(RenderBox child, Offset at)? put,
  ) {
    final width = constraints.maxWidth,
        picture = lay(_picture, BoxConstraints(maxWidth: width)),
        over = width.isFinite && _breaks(width - picture.width),
        start = over ? _inset : picture.width,
        room = math.max(0.0, width - start),
        words = lay(
          _words,
          BoxConstraints(minWidth: room.isFinite ? room : 0, maxWidth: room),
        ),
            // The taller of the picture and the line has the other in its middle.
            down =
            (picture.height - _line) / 2,
        wordsDown = over
            ? math.max(picture.height, _line)
            : math.max(0.0, down),
        pictureDown = math.max(0.0, -down),
        size = constraints.constrain(
          Size(
            width.isFinite ? width : start + words.width,
            math.max(pictureDown + picture.height, wordsDown + words.height),
          ),
        );
    if (put != null) {
      void place(RenderBox child, Size its, double start, double down) => put(
        child,
        Offset(
          _way == TextDirection.ltr ? start : size.width - start - its.width,
          down,
        ),
      );
      place(_picture, picture, 0, pictureDown);
      place(_words, words, start, wordsDown);
    }
    return size;
  }

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _picture.getMinIntrinsicWidth(height),
    _inset + _words.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _picture.getMaxIntrinsicWidth(height) +
      _words.getMaxIntrinsicWidth(height);

  double _height(double width) => _lay(
    BoxConstraints(maxWidth: width),
    (child, c) => child.getDryLayout(c),
    null,
  ).height;

  @override
  double computeMinIntrinsicHeight(double width) => _height(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, (child, c) => child.getDryLayout(c), null);

  @override
  void performLayout() => size = _lay(
    constraints,
    (child, c) => (child..layout(c, parentUsesSize: true)).size,
    (child, at) => (child.parentData! as BoxParentData).offset = at,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      children.any(
        (child) => result.addWithPaintOffset(
          offset: (child.parentData! as BoxParentData).offset,
          position: position,
          hitTest: (result, at) => child.hitTest(result, position: at),
        ),
      );
}

enum _RowPart { title, badge, control }

// A row's words, and at their end a [badge] and a [control], each in the middle of the row's height. Where a wide control leaves the words so
// little that one of them would break in two, it goes under them, at their start, as Apple's does at the accessibility text sizes. So does the
// badge where it still doesn't fit then, as Apple's value of a row; Apple's own badge stays, and the word breaks.
class _RowLine
    extends SlottedMultiChildRenderObjectWidget<_RowPart, RenderBox> {
  const _RowLine({
    required this.title,
    this.badge,
    this.control,
    this.inset = 0,
    required this.foot,
    required this.gap,
    required this.slack,
    required this.head,
    required this.lead,
    required this.badgeGap,
    this.under,
  });

  final Widget title;
  final Widget? badge, control;

  // Where what goes under the title starts.
  final double inset;

  // The room under the title's last line; how far under that line the control stands, and how much of its height is empty over and under
  // what one sees of it.
  final double foot, gap, slack;

  // The room over the badge's words and before them, and how far under the title's last line they stand.
  final double head, lead, badgeGap;

  // Told whether the control stands under the title.
  final _IsUnder? under;

  @override
  Iterable<_RowPart> get slots => _RowPart.values;

  @override
  Widget? childForSlot(_RowPart slot) => switch (slot) {
    _RowPart.title => title,
    _RowPart.badge => badge,
    _RowPart.control => control,
  };

  @override
  _RenderRowLine createRenderObject(BuildContext context) =>
      _RenderRowLine()..update(this, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderRowLine renderObject) =>
      renderObject.update(this, Directionality.of(context));
}

// Whether a row's control stands under its title: known once the row is laid out.
class _IsUnder {
  bool value = false;
}

class _RenderRowLine extends RenderBox
    with SlottedContainerRenderObjectMixin<_RowPart, RenderBox> {
  // Between the words, or the badge, and the control.
  static const _between = 8.0;

  // A switch, a checkbox or a button with an icon stays at the row's end at every text size.
  static const _wide = 70.0;

  double _foot = 0, _gap = 0, _slack = 0, _head = 0, _lead = 0, _badgeGap = 0;
  double _inset = 0;
  _IsUnder? _under;
  TextDirection _way = TextDirection.ltr;

  void update(_RowLine from, TextDirection way) {
    if (from.foot == _foot &&
        from.gap == _gap &&
        from.slack == _slack &&
        from.head == _head &&
        from.lead == _lead &&
        from.badgeGap == _badgeGap &&
        from.under == _under &&
        from.inset == _inset &&
        way == _way) {
      return;
    }
    _inset = from.inset;
    _foot = from.foot;
    _gap = from.gap;
    _slack = from.slack;
    _head = from.head;
    _lead = from.lead;
    _badgeGap = from.badgeGap;
    _under = from.under;
    _way = way;
    markNeedsLayout();
  }

  RenderBox get _title => childForSlot(_RowPart.title)!;
  RenderBox? get _badge => childForSlot(_RowPart.badge);
  RenderBox? get _control => childForSlot(_RowPart.control);

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_RowPart.title),
    ?_badge,
    ?_control,
  ];

  static final _noSpaces = RegExp(
    r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}]',
    unicode: true,
  );

  // The width under which one of the title's words breaks. Chinese and Japanese may break anywhere: four letters stay together.
  double _longestWord() {
    var longest = 0.0;
    void look(RenderObject node) {
      if (node is RenderParagraph) {
        var word = node.getMinIntrinsicWidth(double.infinity);
        if (_noSpaces.hasMatch(node.text.toPlainText())) {
          word = math.max(
            word,
            math.min(
              node.getMaxIntrinsicWidth(double.infinity),
              4 * node.textScaler.scale(node.text.style?.fontSize ?? 14),
            ),
          );
        }
        longest = math.max(longest, word);
      }
      // What is in the picture before the title is none of its words, and they have the whole width under it.
      if (node is _RenderOnFirstLine) return look(node._words);
      node.visitChildren(look);
    }

    look(_title);
    return longest;
  }

  // Whether a word of the title breaks where what stands beside it takes [beside] of [width].
  bool _breaks(double width, double beside) =>
      width.isFinite && width - beside < _longestWord();

  Size _lay(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) lay,
    void Function(RenderBox child, Offset at)? put,
  ) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final badge = _badge, control = _control, title = _title;
    final width = constraints.maxWidth;
    var badgeSize = badge == null ? Size.zero : lay(badge, loose);
    var controlSize = control == null ? Size.zero : lay(control, loose);
    final under =
        control != null &&
        controlSize.width > _wide &&
        _breaks(width, badgeSize.width + controlSize.width + _between);
    if (under && controlSize.width > width - _inset) {
      controlSize = lay(
        control,
        loose.copyWith(maxWidth: math.max(0, width - _inset)),
      );
    }
    final ends = control == null || under ? 0.0 : controlSize.width + _between,
        badgeUnder = badge != null && _breaks(width, badgeSize.width + ends),
        beside = ends + (badgeUnder ? 0 : badgeSize.width),
        room = math.max(0.0, width - beside);
    if (badgeUnder && badgeSize.width > room + _lead - _inset) {
      badgeSize = lay(
        badge,
        loose.copyWith(maxWidth: math.max(0, room + _lead - _inset)),
      );
    }
    final titleSize = lay(
      title,
      width.isFinite ? loose.copyWith(minWidth: room, maxWidth: room) : loose,
    );
    final badgeDown = titleSize.height - _foot + _badgeGap - _head,
        words = badgeUnder
            ? badgeDown + badgeSize.height
            : math.max(titleSize.height, badgeSize.height);
    final line = math.max(words, under ? 0.0 : controlSize.height);
    final down = line - _foot + _gap - _slack,
        size = constraints.constrain(
          Size(
            width.isFinite ? width : titleSize.width + beside,
            under ? down + controlSize.height - _slack + _foot : line,
          ),
        );
    if (put != null) {
      _under?.value = under;
      final height = under ? line : size.height;
      void place(RenderBox child, Size its, double start, [double? top]) => put(
        child,
        Offset(
          _way == TextDirection.ltr ? start : size.width - start - its.width,
          top ?? (height - its.height) / 2,
        ),
      );
      if (badgeUnder) {
        final top = (height - words) / 2;
        place(title, titleSize, 0, top);
        place(badge, badgeSize, _inset - _lead, top + badgeDown);
      } else {
        place(title, titleSize, 0);
        if (badge != null) place(badge, badgeSize, size.width - beside);
      }
      if (control != null) {
        place(
          control,
          controlSize,
          under ? _inset : size.width - controlSize.width,
          under ? down : null,
        );
      }
    }
    return size;
  }

  double _widths(double Function(RenderBox child) of) => children.fold(
    _control == null ? 0.0 : _between,
    (sum, child) => sum + of(child),
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      _widths((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _widths((child) => child.getMaxIntrinsicWidth(height));

  // As high as it is laid out at [width], each child as high as [of] says.
  double _height(double width, double Function(RenderBox child, double w) of) =>
      _lay(BoxConstraints(maxWidth: width), (child, constraints) {
        final wide = constraints.hasTightWidth
            ? constraints.maxWidth
            : math.min(
                child.getMaxIntrinsicWidth(double.infinity),
                constraints.maxWidth,
              );
        return Size(wide, of(child, wide));
      }, null).height;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, w) => child.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _lay(constraints, (child, c) => child.getDryLayout(c), null);

  @override
  void performLayout() => size = _lay(
    constraints,
    (child, c) => (child..layout(c, parentUsesSize: true)).size,
    (child, at) => (child.parentData! as BoxParentData).offset = at,
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final at = _title.getDistanceToActualBaseline(baseline);
    return at == null
        ? null
        : at + (_title.parentData! as BoxParentData).offset.dy;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      if (result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, local) => child.hitTest(result, position: local),
      )) {
        return true;
      }
    }
    return false;
  }
}

enum _ErrorPart { row, error }

// A row, and under it what is wrong with its control: at the row's end as the control is, or at the words' start where that stands under them.
class _WithError
    extends SlottedMultiChildRenderObjectWidget<_ErrorPart, RenderBox> {
  const _WithError({
    required this.row,
    required this.error,
    required this.start,
    required this.end,
    required this.wordsAt,
    required this.under,
  });

  final Widget row;
  final Widget? error;

  // The room beside the words of a row without a picture.
  final double start, end;
  final _WordsAt wordsAt;
  final _IsUnder under;

  @override
  Iterable<_ErrorPart> get slots => _ErrorPart.values;

  @override
  Widget? childForSlot(_ErrorPart slot) => slot == _ErrorPart.row ? row : error;

  @override
  _RenderWithError createRenderObject(BuildContext context) =>
      _RenderWithError()
        ..update(start, end, wordsAt, under, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderWithError renderObject,
  ) => renderObject.update(
    start,
    end,
    wordsAt,
    under,
    Directionality.of(context),
  );
}

class _RenderWithError extends RenderBox
    with SlottedContainerRenderObjectMixin<_ErrorPart, RenderBox> {
  double _start = 0, _end = 0;
  late _WordsAt _wordsAt;
  late _IsUnder _under;
  TextDirection _way = TextDirection.ltr;

  void update(
    double start,
    double end,
    _WordsAt wordsAt,
    _IsUnder under,
    TextDirection way,
  ) {
    _start = start;
    _end = end;
    _wordsAt = wordsAt;
    _under = under;
    _way = way;
    markNeedsLayout();
  }

  RenderBox get _row => childForSlot(_ErrorPart.row)!;
  RenderBox? get _error => childForSlot(_ErrorPart.error);

  @override
  Iterable<RenderBox> get children => [?childForSlot(_ErrorPart.row), ?_error];

  double _wide(double width, double start) => math.max(0, width - start - _end);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _row.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _row.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _row.getMinIntrinsicHeight(width) +
      (_error?.getMinIntrinsicHeight(_wide(width, _start)) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _row.getMaxIntrinsicHeight(width) +
      (_error?.getMaxIntrinsicHeight(_wide(width, _start)) ?? 0);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final row = _row.getDryLayout(constraints),
        error = _error?.getDryLayout(
          BoxConstraints.tightFor(width: _wide(row.width, _start)),
        );
    return constraints.constrain(
      Size(row.width, row.height + (error?.height ?? 0)),
    );
  }

  @override
  void performLayout() {
    final row = _row..layout(constraints, parentUsesSize: true), error = _error;
    var height = row.size.height;
    (row.parentData! as BoxParentData).offset = Offset.zero;
    if (error != null) {
      final under = _under.value, start = under ? _wordsAt.value : _start;
      invokeLayoutCallback<BoxConstraints>((_) {
        void look(RenderObject node) => node is RenderParagraph
            ? node.textAlign = under ? TextAlign.start : TextAlign.end
            : node.visitChildren(look);
        look(error);
      });
      error.layout(
        BoxConstraints.tightFor(width: _wide(row.size.width, start)),
        parentUsesSize: true,
      );
      (error.parentData! as BoxParentData).offset = Offset(
        _way == TextDirection.ltr ? start : _end,
        height,
      );
      height += error.size.height;
    }
    size = constraints.constrain(Size(row.size.width, height));
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _row.getDistanceToActualBaseline(baseline);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in children) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _row.hitTest(result, position: position);
}

// The layout and painting a [GlassListRow] and a [GlassDisclosure]'s header share.
class _Row extends StatelessWidget {
  const _Row({
    this.leading,
    required this.title,
    this.subtitle,
    this.value,
    this.badge,
    this.said = true,
    this.trailing,
    this.accessory = GlassRowAccessory.none,
    this.role = GlassRowRole.plain,
    this.turn,
    this.held,
    this.selected = false,
    this.choice = _Choice.list,
    this.focused = false,
    this.off = false,
    this.brightness,
  });

  final Widget? leading, subtitle, value, badge, trailing;
  final Widget title;

  // Whether a screen reader hears its words: not where the row has a label of its own, which is said in their place.
  final bool said;
  final GlassRowAccessory accessory;
  final GlassRowRole role;

  // A disclosure's chevron: how far it has turned, from pointing along the line (0) to pointing down (1).
  final Animation<double>? turn;

  final Animation<double>? held;
  final bool selected, focused;

  // How it shows that it is chosen.
  final _Choice choice;

  // Whether it can't be used: an action's words go a faint grey.
  final bool off;
  final Brightness? brightness;

  // Whether it stands in a list whose rows the arrow keys choose.
  static bool _byArrows(BuildContext context) {
    var found = false;
    context.visitAncestorElements(
      (e) => !(found = e.widget is RawListSelectionItem),
    );
    return found;
  }

  @override
  Widget build(BuildContext context) {
    final place = _Place.of(context),
        way = Directionality.of(context),
        sizes = Sizes.of(context),
        desk = macSizesAt(context),
        s = MediaQuery.textScalerOf(context).scale(sizes.body);
    // At the accessibility sizes (28 points and more) a value goes under the title, and a separator under a picture runs from the card's inset.
    final big = s >= 28 * sizes.body / 17;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        // On the accent all its words are white, as in UIKit's own list. A phone's plain list has a chosen row grey, with its separators.
        final grey = PlainRows.greyOf(context),
            lit =
                selected &&
                choice != _Choice.grey &&
                !grey &&
                GlassSplitView.activeOf(context),
            onLit = lit ? _white : null,
            // What is grey elsewhere (a subtitle, a value, a badge, the chevron) is white at .8 on the accent, as in UIKit's lists on an iPad
            // (204, 230, 253 on 0, 129, 246; SwiftUI's has it at half); with more contrast all white: ours.
            pale = _white.withValues(
              alpha: .8 + .2 * strong,
            ),
            chosen = !selected
                ? null
                : lit
                ? accentRow(context, dark, strong)
                // On a card as grey as a row held down; a Mac has one grey for all.
                : (desk
                          ? calmChosen
                          : place.onCard
                          ? _held
                          : columnIdle)
                      .at(dark, strong);
        final ink = onLit ?? pageInk(context).at(dark, strong);
        final words = switch (role) {
          _ when lit => ink,
          GlassRowRole.plain => ink,
          // Apple's: a disabled button in a list, the ink at a quarter (191 on white, 85 on #1C1C1E).
          _ when off => ink.withValues(alpha: .25),
          GlassRowRole.action => onPane(
            context,
            accentWords(context, dark, strong),
            dark,
          ),
          GlassRowRole.destructive => onPane(
            context,
            _red.at(dark, strong),
            dark,
          ),
        };
        // Apple's: a picture's column is 40 points wide at 17, 12 points in, centred 32 in; the words 8 after it (60 in at 17, 106 at 53).
        // In a column's list all of it stands nearer the side. On a Mac the column is 28 wide and the words 6 after it (40 in): ours.
        final edge = place.edge(context),
            gap = desk ? 6.0 : 8.0,
            before = place.indent + (leading == null ? edge : edge - gap),
            wordsAt = _WordsAt(before);
        final glyph = switch ((accessory, turn)) {
          (_, final Animation<double> turn) => _Glyph.disclosure(
            s,
            ink,
            turn,
            way,
          ),
          (GlassRowAccessory.chevron, _) => _Glyph.chevron(
            s,
            lit ? pale : _third.at(dark, strong),
            way,
            tone: (OnGlass.of(context) || OnSheet.glassOf(context)) && !lit
                ? glassStepPaint(glassTertiaryStep, dark, strong)
                : null,
          ),
          (GlassRowAccessory.checkmark, _) => _Glyph.checkmark(
            s,
            onLit ?? onPane(context, accentWords(context, dark, strong), dark),
          ),
          _ => null,
        };
        TextStyle greyed(Color grey, {bool value = false}) => lit
            ? TextStyle(color: pale)
            : _grey(
                context,
                GlassTextTone.secondary,
                grey,
                dark,
                strong,
                value: value,
              );
        Widget second(
          Widget child,
          double size,
          double scaled,
          Color color,
          double over, {
          bool value = false,
        }) => Padding(
          padding: EdgeInsetsDirectional.only(
            start: leading != null && big ? gap : 0,
            top: over,
          ),
          child: DefaultTextStyle.merge(
            style: _lines(
              size,
              scaled,
              desk: desk,
            ).merge(greyed(color, value: value)),
            child: _Own(child, said: said),
          ),
        );
        final value = this.value,
            under = desk ? TextScaler.linear(s / sizes.body) : _Subheadline(s);
        // Apple's: a line's box 15.1 points under the row's top and 14.6 over its foot (16.4 and 13.9 at 53); with a subtitle 14.5 and 14.3
        // (16 at 53). A value at the end stands as the title does, on its line. In a column's list a row with a subtitle is 62.5 high and not
        // 70.5: 4 less over it and under it.
        final less = place.onCard ? 0.0 : 4.0;
        // A Mac's: a line of 16 in the middle of 32, or of 38 on a card, two of 16 and 14 in the middle of 40.
        final pads = desk
            ? EdgeInsets.symmetric(vertical: subtitle == null ? 8 : 5)
            : subtitle == null
            ? EdgeInsets.only(
                top: 15.08 + .037 * (s - 17) - less,
                bottom: 14.55 - .0195 * (s - 17) - less,
              )
            : EdgeInsets.only(
                top: 14.5 + .04 * (s - 17) - less,
                bottom: 14.3 - less,
              );
        // What is wrong with the control at the end stands under the whole row.
        final (
          bool mayBeWrong,
          String? error,
          Brightness? errorIn,
        ) = switch (trailing) {
          GlassMenuPicker(:final errorText, :final brightness) ||
          GlassDatePicker(:final errorText, :final brightness) ||
          GlassNumberField(
            label: null,
            :final errorText,
            :final brightness,
          ) => (true, errorText, brightness),
          _ => (false, null, null),
        };
        // A menu picker's words stand under the title as a value does, and a finger's room lies round them.
        final plain = switch (trailing) {
              GlassMenuPicker(glass: false) => !desk,
              _ => false,
            },
            slack = plain ? math.max(0.0, (44 - 1.194 * s) / 2) : 0.0,
            isUnder = _IsUnder();
        final picture = leading == null
                ? null
                : _Picture(
                    column: desk ? 28 + 1.2 * (s - 13) : 40 + 1.2 * (s - 17),
                    gap: gap,
                    before: before,
                    wordsAt: wordsAt,
                    child: leading!,
                  ),
                // Then it stands on the title's first line, and all that comes under that starts at the card's inset.
                onLine =
                big && picture != null,
            inset = onLine ? gap : 0.0,
            underAt = onLine ? _WordsAt(place.indent + edge) : wordsAt;
        Widget content = ConstrainedBox(
          // Apple's rows: 52 points at 17, the line and 29.9 above that (59 at 23, 93.3 at 53).
          constraints: BoxConstraints(
            minHeight: subtitle == null ? sizes.row : sizes.rowTwo,
          ),
          child: Padding(
            // Apple's switch in a list reaches 2 points past the words' end.
            padding: EdgeInsetsDirectional.only(
              start: before,
              end:
                  edge -
                  (glyph?.overhang ??
                      (trailing is GlassSwitch && !desk ? 2 : 0)),
            ),
            child: Row(
              children: [
                if (!onLine) ?picture,
                Expanded(
                  child: _RowLine(
                    foot: pads.bottom,
                    gap: plain ? 3.16 + .064 * (s - 28) : 8,
                    slack: slack,
                    head: pads.top,
                    lead: 8,
                    badgeGap: desk ? 2 : 3.16 + .064 * (s - 28),
                    under: mayBeWrong ? isUnder : null,
                    inset: inset,
                    title: Builder(
                      builder: (context) {
                        final called = DefaultTextStyle.merge(
                          style: _lines(
                            sizes.body,
                            s,
                            desk: desk,
                          ).copyWith(color: words),
                          child: _Own(title, said: said),
                        );
                        final named = Padding(
                          padding: pads,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              onLine
                                  ? _OnFirstLine(
                                      line: 1.194 * s,
                                      inset: gap,
                                      picture: picture,
                                      words: called,
                                    )
                                  : called,
                              if (subtitle case final subtitle?)
                                MediaQuery(
                                  data: MediaQuery.of(context)
                                      .copyWith(textScaler: under),
                                  child: second(
                                    subtitle,
                                    sizes.second,
                                    under.scale(sizes.second),
                                    _half.at(dark, strong),
                                    desk ? 0 : .13 * (s - 17),
                                  ),
                                ),
                              // Apple's: a value under its title 3.2 points further than the line (4.8 at 53).
                              if (value != null && big)
                                second(
                                  value,
                                  sizes.body,
                                  s,
                                  _second.at(dark, strong),
                                  desk ? 2 : 3.16 + .064 * (s - 28),
                                  value: true,
                                ),
                            ],
                          ),
                        );
                        if (value == null || big) return named;
                        return _TitleValue(
                          title: named,
                          value: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: 8,
                              top: pads.top,
                              bottom: pads.bottom,
                            ),
                            child: DefaultTextStyle.merge(
                              style: _lines(sizes.body, s, desk: desk).merge(
                                greyed(_second.at(dark, strong), value: true),
                              ),
                              textAlign: TextAlign.end,
                              child: _Own(value, said: said),
                            ),
                          ),
                        );
                      },
                    ),
                    // Apple's badge on a row: the subtitle's grey on the title's line, there at accessibility size 2 too where it fits.
                    badge: badge == null
                        ? null
                        : Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: 8,
                              top: pads.top,
                              bottom: pads.bottom,
                            ),
                            child: DefaultTextStyle.merge(
                              style: _lines(
                                sizes.body,
                                s,
                                desk: desk,
                              ).merge(greyed(_half.at(dark, strong))),
                              child: _Own(badge!, said: said),
                            ),
                          ),
                    control: trailing == null
                        ? null
                        : RowEnd(error: error != null, child: trailing!),
                  ),
                ),
                if (glyph != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 10),
                    child: glyph,
                  ),
              ],
            ),
          ),
        );
        // It is there without an error too, so that the control stays the same one as it comes.
        if (mayBeWrong) {
          content = _WithError(
            row: content,
            error: error == null
                ? null
                : RowError(error, brightness: errorIn ?? brightness),
            start: before,
            end: edge,
            wordsAt: underAt,
            under: isUnder,
          );
        }
        final line = place.rules(context, dark, strong);
        final rule = selected && !grey || place.rule == 0
            ? null
            : _RulePainter(
                place.rule < 1
                    ? line.withValues(alpha: line.a * place.rule)
                    : line,
                underAt,
                edge,
                way,
                next: place.next,
                note: place.note,
                own: true,
              );
        final held = this.held, asked = MenuAsked._ofRow(context);
        return Ring(
          // In a list whose rows the arrow keys choose, the accent says it, as in a sidebar.
          shown: focused && !(lit && _byArrows(context)),
          shape: place.shape(context),
          // Within the row: round it, it would lie on the rows beside it, or under a ground of theirs.
          lap: Ring.wide,
          child: CustomPaint(
            painter: held == null && chosen == null
                ? rule
                : _HeldPainter(
                    held ?? kAlwaysDismissedAnimation,
                    (macSizesAt(context) ? _deskRow : _held).at(dark, strong),
                    rule,
                    place.shape(context),
                    chosen: chosen,
                    over: place.onCard && !place.first,
                    within: asked && lit ? _AskedPainter.apart : 0,
                  ),
            foregroundPainter: asked
                ? _AskedPainter(
                    accentRow(context, dark, strong),
                    place.shape(context),
                    width: lit ? 1 : 2,
                  )
                : null,
            child: content,
          ),
        );
      },
    );
  }
}

/// Around what a context menu belongs to: whether it is open by a right click on a Mac. A [GlassListRow] that is all of that has a ring in the
/// accent meanwhile, chosen or not. Not exported.
class MenuAsked extends InheritedWidget {
  /// Tells [child] whether the menu is open.
  const MenuAsked({super.key, required this.asked, required super.child});

  /// Whether it is open by a right click.
  final bool asked;

  // A row in a card whose menu is open isn't what the menu is for.
  static bool _ofRow(BuildContext context) {
    final menu = context.getElementForInheritedWidgetOfExactType<MenuAsked>();
    if (menu == null) return false;
    context.dependOnInheritedElement(menu);
    // Where its list has it stand: in one that can be edited it gives itself another place, for its circle.
    final row = context.findAncestorStateOfType<_GlassListRowState>()?.context,
        place = (row ?? context)
            .getElementForInheritedWidgetOfExactType<_Place>();
    return (menu.widget as MenuAsked).asked &&
        (place == null || place.depth < menu.depth);
  }

  @override
  bool updateShouldNotify(MenuAsked old) => asked != old.asked;
}

// The ring of a row whose context menu is open, along its edge within it: 2 points wide as AppKit's, and 1 round a row that is chosen in the
// accent, which begins 2 clear points further in.
class _AskedPainter extends CustomPainter {
  const _AskedPainter(this.color, this.shape, {required this.width});

  static const apart = 3.0;

  final Color color;
  final GlassShape shape;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final path = shape.path(Offset.zero & size);
    // Half of the stroke lies outside and is cut off.
    canvas
      ..save()
      ..clipPath(path)
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * width
          ..color = color,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_AskedPainter old) =>
      color != old.color || shape != old.shape || width != old.width;
}

/// Holds the [GlassListRow]s under it grey as far as [held] goes, beside a finger's own hold: the place whose page a narrow split view has
/// brought up over it. Not exported.
class RowHeld extends InheritedWidget {
  /// Holds the rows in [child] grey by [held].
  const RowHeld({super.key, required this.held, required super.child});

  /// How grey: none at 0, as a row held down at 1.
  final Animation<double> held;

  @override
  bool updateShouldNotify(RowHeld old) => old.held != held;
}

// Where a row's words start, from its start side: known once the picture before them has its width, and read as the row is painted.
class _WordsAt {
  _WordsAt(this.value);

  double value;
}

// A picture before a row's words, [before] in from the row's start: in the middle of a column [column] wide, or, where it is wider than that,
// at its own width from where the words of a row without a picture start. The words come [gap] after it.
class _Picture extends SingleChildRenderObjectWidget {
  const _Picture({
    required this.column,
    required this.gap,
    required this.before,
    required this.wordsAt,
    required super.child,
  });

  final double column, gap, before;
  final _WordsAt wordsAt;

  @override
  _RenderPicture createRenderObject(BuildContext context) =>
      _RenderPicture(column, gap, before, wordsAt, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderPicture renderObject) =>
      renderObject.update(
        column,
        gap,
        before,
        wordsAt,
        Directionality.of(context),
      );
}

class _RenderPicture extends RenderShiftedBox {
  _RenderPicture(
    this._column,
    this._gap,
    this._before,
    this._wordsAt,
    this._way,
  ) : super(null);

  double _column, _gap, _before;
  _WordsAt _wordsAt;
  TextDirection _way;

  void update(
    double column,
    double gap,
    double before,
    _WordsAt wordsAt,
    TextDirection way,
  ) {
    _column = column;
    _gap = gap;
    _before = before;
    _wordsAt = wordsAt;
    _way = way;
    markNeedsLayout();
  }

  // The width of all of it, for a picture [picture] wide.
  double _wide(double picture) =>
      (_taken(picture) > _column ? _gap + picture : _column) + _gap;

  // How much of its width counts: the room a control such as a [GlassCheckCircle] keeps for a finger lies over the column's edges, so that
  // the words after it begin where they do after a picture.
  double _taken(double picture) {
    RenderObject? node = child;
    while (node != null) {
      if (node is RenderTapTargetPadding) {
        return picture <= node.minSize.width
            ? math.min(picture, _column)
            : picture;
      }
      RenderObject? next;
      var count = 0;
      node.visitChildren((child) {
        next = child;
        count++;
      });
      node = count == 1 ? next : null;
    }
    return picture;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _wide(child!.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _wide(child!.getMaxIntrinsicWidth(height));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final picture = child!.getDryLayout(constraints.loosen());
    return constraints.constrain(Size(_wide(picture.width), picture.height));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => child!.getDryBaseline(constraints.loosen(), baseline);

  @override
  void performLayout() {
    final child = this.child!
      ..layout(constraints.loosen(), parentUsesSize: true);
    final picture = child.size.width, wide = _wide(picture);
    size = constraints.constrain(Size(wide, child.size.height));
    _wordsAt.value = _before + wide;
    final start = _taken(picture) > _column ? _gap : (_column - picture) / 2;
    (child.parentData! as BoxParentData).offset = Offset(
      _way == TextDirection.ltr ? start : size.width - start - picture,
      0,
    );
  }
}

// A held row's grey over the whole row, and [over] the separator above it; its own separator under that. A chosen row keeps the colour of its
// choice, held or not, and leaves as much clear along its edge as [within].
class _HeldPainter extends CustomPainter {
  _HeldPainter(
    this.held,
    this.color,
    this.rule,
    this.shape, {
    required this.chosen,
    required this.over,
    this.within = 0,
  }) : super(repaint: Listenable.merge([held, rule]));

  final Animation<double> held;
  final Color color;
  final _RulePainter? rule;

  // The row's outline: the card's corners where it has them.
  final GlassShape shape;
  final Color? chosen;
  final bool over;
  final double within;

  @override
  void paint(Canvas canvas, Size size) {
    if (within == 0) return _fill(canvas, size);
    final all = Offset.zero & size;
    canvas.saveLayer(all, Paint());
    _fill(canvas, size);
    canvas
      ..drawPath(
        shape.path(all),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * within
          ..blendMode = BlendMode.clear,
      )
      ..restore();
  }

  void _fill(Canvas canvas, Size size) {
    final t = clampDouble(held.value, 0, 1), chosen = this.chosen;
    if (chosen == null) rule?.paint(canvas, size);
    if (t == 0 && chosen == null) return;
    final grey = Paint()
      ..color = chosen ?? color.withValues(alpha: color.a * t);
    final area = Rect.fromLTRB(
      0,
      over && chosen == null ? -1 : 0,
      size.width,
      size.height,
    );
    // Where a row ends between two pixels, the ground of each goes to the same one, so that no line shows between two: the straight sides are
    // cut there, the round ones are soft.
    final head = shape.radius == 0, foot = shape.bottom == 0;
    if (head && foot) {
      canvas.drawRect(area, grey..isAntiAlias = false);
    } else if (head || foot) {
      canvas
        ..save()
        ..clipRect(area, doAntiAlias: false)
        ..drawPath(
          shape.path(
            Rect.fromLTRB(
              area.left,
              area.top - (head ? 1 : 0),
              area.right,
              area.bottom + (foot ? 1 : 0),
            ),
          ),
          grey,
        )
        ..restore();
    } else {
      canvas.drawPath(shape.path(area), grey);
    }
    if (chosen != null) rule?.paint(canvas, size);
  }

  @override
  bool shouldRepaint(_HeldPainter old) =>
      old.held != held ||
      old.color != color ||
      old.shape != shape ||
      old.chosen != chosen ||
      old.over != over ||
      old.within != within ||
      (old.rule == null) != (rule == null) ||
      (rule != null && rule!.shouldRepaint(old.rule!));
}

// The chevron or checkmark at the end of a row, as the system draws its symbols: lines with round ends, as wide as the words grow.
class _Glyph extends StatelessWidget {
  const _Glyph._(this.painter, this.size, this.end, this.overhang);

  // Apple's chevron: 0.41 by 0.70 of the text size, its line 0.111 of it, in the tertiary grey; its end 2.3 points before the words' end at
  // 17 and 8.7 at 53.
  factory _Glyph.chevron(
    double s,
    Color color,
    TextDirection way, {
    Paint? tone,
  }) => _Glyph._(
    _ChevronPainter(color, s, way, tone: tone),
    Size(.41 * s, .706 * s),
    2.33 + .17 * (s - 17),
    0,
  );

  // A disclosure's chevron is the same, in the ink, its end 0.67 point before the words' end; it turns a quarter round a point a point before
  // its middle, so that pointing down it reaches a point past the words' end.
  factory _Glyph.disclosure(
    double s,
    Color color,
    Animation<double> turn,
    TextDirection way,
  ) {
    final side = .706 * s, chevron = .41 * s;
    // How far the square that holds it in both ways reaches past the words' end: 0.85 point at 17.
    final overhang = side / 2 - chevron / 2 - s / 17 - .039 * s;
    return _Glyph._(
      _ChevronPainter(color, s, way, turn: turn),
      Size.square(side),
      0,
      overhang,
    );
  }

  // Apple's checkmark: 0.84 of the text size square, its line 0.089 of it, its corner 0.35 along; 0.12 of the size before the words' end.
  factory _Glyph.checkmark(double s, Color color) =>
      _Glyph._(CheckMarkPainter(color, s), Size.square(.843 * s), .118 * s, 0);

  final CustomPainter painter;
  final Size size;
  final double end;

  // How far the glyph's box reaches past the row's inset for its words.
  final double overhang;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsetsDirectional.only(end: end),
    child: CustomPaint(size: size, painter: painter),
  );
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(
    this.color,
    this.s,
    this.way, {
    this.turn,
    this.tone,
    this.low = 1 / 34,
    this.after = 1 / 17,
  }) : super(repaint: turn);

  final Color color;

  // A step from the glass under it, in place of the colour; see glassStepPaint.
  final Paint? tone;
  final double s;
  final TextDirection way;
  final Animation<double>? turn;

  // How far under the middle it stands, and how far after the point it turns round, in shares of [s]: Apple's in a row, half a point and a
  // point at 17.
  final double low, after;

  @override
  void paint(Canvas canvas, Size size) {
    final w = .41 * s, h = .706 * s, t = .111 * s;
    final line = Paint()
      ..color = tone?.color ?? color
      ..blendMode = tone?.blendMode ?? BlendMode.srcOver
      ..style = PaintingStyle.stroke
      ..strokeWidth = t
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..save()
      ..translate(0, low * s);
    if (way == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final Offset middle;
    if (turn case final turn?) {
      // Round the middle of the square, the chevron's own middle a little after it.
      final pivot = size.center(Offset.zero);
      canvas
        ..translate(pivot.dx, pivot.dy)
        ..rotate(clampDouble(turn.value, 0, 1.2) * math.pi / 2)
        ..translate(-pivot.dx, -pivot.dy);
      middle = pivot + Offset(after * s, 0);
    } else {
      middle = size.center(Offset.zero);
    }
    final box = Rect.fromCenter(
      center: middle,
      width: w,
      height: h,
    ).deflate(t / 2);
    canvas
      ..drawPath(
        Path()
          ..moveTo(box.left, box.top)
          ..lineTo(box.right, box.center.dy)
          ..lineTo(box.left, box.bottom),
        line,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_ChevronPainter old) =>
      old.color != color ||
      old.s != s ||
      old.way != way ||
      old.turn != turn ||
      old.low != low ||
      old.after != after ||
      old.tone?.color != tone?.color ||
      old.tone?.blendMode != tone?.blendMode;
}

/// A row of a [GlassListSection] that opens to show more rows under it, as SwiftUI's DisclosureGroup in a list.
///
/// The [title] has a chevron at the end, in the ink, that turns to point down as it opens. Its rows ([children], [GlassListRow]s) are set in
/// 20 points; they come into place as the rows under them move down, and fade in, on a spring of 0.3 s (also with Reduce Motion, as Apple's;
/// at once where the device shows no animations). A tap anywhere on the title opens and shuts it; so do Enter and Space, and the arrow
/// keys: the one towards the end opens it, the one towards the start shuts it. A [controller] opens and shuts it from code.
///
/// ```dart
/// GlassDisclosure(
///   title: const Text('Advanced'),
///   children: [
///     GlassListRow(title: const Text('Proxy'), additionalInfo: const Text('Off')),
///     GlassListRow(title: const Text('DNS'), additionalInfo: const Text('Automatic')),
///   ],
/// )
/// ```
class GlassDisclosure extends StatelessWidget {
  /// Creates a disclosure of [children].
  const GlassDisclosure({
    super.key,
    required this.title,
    required this.children,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.controller,
    this.enabled = true,
    this.brightness,
  });

  /// What it holds.
  final Widget title;

  /// The rows that show while it is open.
  final List<Widget> children;

  /// Whether it starts open, while [controller] is null.
  final bool initiallyExpanded;

  /// Called with the new state when a person opens or shuts it.
  final ValueChanged<bool>? onExpansionChanged;

  /// Opens and shuts it from outside.
  final ExpansibleController? controller;

  /// Whether it can be used.
  final bool enabled;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  // Its motion repaints only itself: the page around it, which glass elsewhere sees, stays as it is.
  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: _Told(
      child: _Noted(places: children.length, builder: _build),
    ),
  );

  Widget _build(BuildContext context, List<_RowNote> notes) {
    final place = _Place.of(context);
    return Faint(
      off: !enabled,
      child: RawDisclosure(
        initiallyExpanded: initiallyExpanded,
        onExpansionChanged: onExpansionChanged,
        controller: controller,
        enabled: enabled,
        // Without animations it is at once as it will be; with Reduce Motion it moves, as Apple's.
        motion: Moves.of(context) == Moves.none ? RawMotion.none : foldSpring,
        followsReduceMotion: false,
        headerBuilder: (context, details) => RawButton(
          reach: rowReach,
          onPressed: details.toggle,
          onKeyEvent: (_, event) => foldByArrow(context, event, details),
          builder: (context, states, _) {
            final open = details.isExpanded || details.animation.value > 0;
            return _Place(
              column: place.column,
              first: place.first,
              last: place.last,
              indent: place.indent,
              rule: open ? 1 : place.rule,
              next: open && children.isNotEmpty ? notes.first : place.next,
              child: _Row(
                title: title,
                turn: details.animation,
                focused: states.contains(WidgetState.focused),
                brightness: brightness,
              ),
            );
          },
        ),
        bodyBuilder: (context, details) => AnimatedBuilder(
          animation: details.animation,
          builder: (context, child) {
            final shown = clampDouble(details.animation.value, 0, 1);
            return ClipRect(
              child: Align(
                alignment: Alignment.topCenter,
                heightFactor: shown,
                child: Strength(strength: shown, child: child),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed)
                _Place(
                  column: place.column,
                  first: false,
                  last: place.last && i == children.length - 1,
                  indent: place.indent + Sizes.of(context).inset,
                  rule: i == children.length - 1 ? place.rule : 1,
                  note: notes[i],
                  next: i == children.length - 1 ? place.next : notes[i + 1],
                  child: child,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Apple's subheadline at each text size (the Human Interface Guidelines' type table): 12, 13, 14, 15, 17, 19, 21 points where the body is
// 14 to 23, and 25, 30, 36, 42, 49 at the accessibility sizes (body 28, 33, 40, 47, 53); straight between them.
double _subheadline(double body) {
  const points = [
    (14.0, 12.0),
    (15.0, 13.0),
    (16.0, 14.0),
    (17.0, 15.0),
    (19.0, 17.0),
    (21.0, 19.0),
    (23.0, 21.0),
    (28.0, 25.0),
    (33.0, 30.0),
    (40.0, 36.0),
    (47.0, 42.0),
    (53.0, 49.0),
  ];
  if (body <= points.first.$1) return body * points.first.$2 / points.first.$1;
  for (var i = 1; i < points.length; i++) {
    final (b0, s0) = points[i - 1];
    final (b1, s1) = points[i];
    if (body <= b1) return s0 + (s1 - s0) * (body - b0) / (b1 - b0);
  }
  return body * points.last.$2 / points.last.$1;
}

// The table's own tones: its page (white or black), separators, and the header's titles where it can't be used.
const _sheet = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
);
// A Mac's page under a table, as AppKit's table draws its own.
const _deskSheet = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF1E1E1E),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
);
const _tableRule = Tones(
  Color(0xFFE8E8E8),
  Color(0xFF2A2A2C),
  Color(0xFFE8E8E8),
  Color(0xFF2A2A2C),
);
const _titleOff = Tones(
  Color(0x263C3C43),
  Color(0x26EBEBF5),
  Color(0x263C3C43),
  Color(0x26EBEBF5),
);
const _white = Color(0xFFFFFFFF), _onCapsule = Color(0x99EBEBF5);

// A Mac's table: the grey of a title held down, the chevron of the sorted one, and how far the chosen row's fill is from
// the table's sides.
const _deskHeld = Tones(
  Color(0x0C000000),
  Color(0x16FFFFFF),
  Color(0x0C000000),
  Color(0x16FFFFFF),
);
const _deskSort = Tones(
  Color(0x80000000),
  Color(0x91FFFFFF),
  Color(0xB3000000),
  Color(0xB3FFFFFF),
);
const _deskSide = 10.0;

/// How a [GlassTableColumn] sorts: called with the column's index and whether the rows should now go up.
typedef GlassTableSort = void Function(int columnIndex, bool ascending);

/// The widths and the order that people gave the columns of a [GlassTable], and which of them they hid. The app keeps it, and can write it
/// down with `toJson`.
typedef GlassTableLayout = RawTableLayout;

/// A column of a [GlassTable]: its title in the header and what a tap on the title does.
///
/// ```dart
/// GlassTableColumn(label: const Text('Name'), onSort: (index, ascending) => setState(() => sortBy(index, ascending)))
/// ```
@immutable
class GlassTableColumn {
  /// Creates a column titled [label].
  const GlassTableColumn({
    this.id,
    required this.label,
    this.onSort,
    this.width,
    this.minWidth = 40,
    this.maxWidth = double.infinity,
    this.resizable = true,
    this.movable = true,
    this.hideable = true,
    this.startsHidden = false,
  }) : assert(minWidth >= 0 && minWidth <= maxWidth);

  /// Its name in a [GlassTableLayout], for a table with [GlassTable.onLayoutChanged]. Keep it from one version of the app to the next, so
  /// that a layout someone saved still fits.
  final String? id;

  /// The title, usually a [Text]; in the accent colour, semibold.
  final Widget label;

  /// Called when the title is tapped: with this column's index and true, or the other way round when the table is already sorted by it.
  /// Null when the column doesn't sort.
  final GlassTableSort? onSort;

  /// The width it has at first. The columns without one share what the others leave, all the same width.
  final double? width;

  /// The least and the greatest width.
  final double minWidth;

  /// See [minWidth].
  final double maxWidth;

  /// Whether people can change its width, in a table with [GlassTable.onLayoutChanged].
  final bool resizable;

  /// Whether people can move it, in a table with [GlassTable.onLayoutChanged]. One that they can't keeps its place: no other goes past it.
  final bool movable;

  /// Whether people can hide it, in a table with [GlassTable.onLayoutChanged]. The app still can, in the [GlassTable.layout].
  final bool hideable;

  /// Whether it is hidden until somebody shows it: people in the table's menu, or the app with the `withColumn` of the [GlassTable.layout].
  final bool startsHidden;
}

/// A row of a [GlassTable]: a cell for each column.
///
/// ```dart
/// GlassTableRow(cells: const [Text('Report.pdf'), Text('2 MB')], selected: chosen == 'Report.pdf', onSelectChanged: (_) => choose('Report.pdf'))
/// ```
@immutable
class GlassTableRow {
  /// Creates a row of [cells], one for each column.
  const GlassTableRow({
    this.key,
    required this.cells,
    this.selected = false,
    this.onSelectChanged,
    this.onActivate,
    this.detail,
    this.expanded = false,
    this.onExpansionChanged,
  });

  /// Keeps the row's state with its data when the rows change order.
  final LocalKey? key;

  /// One widget a column, usually [Text]s; the first in the ink, the others in grey, each on one line.
  final List<Widget> cells;

  /// Whether the row is chosen: on an accent capsule, or grey where only the first column shows. A table with [GlassTable.selected] goes by that.
  final bool selected;

  /// Called with the new state when the row is tapped, pressed with Enter or Space, or reached by an arrow key; null when it can't be chosen. A
  /// table with [GlassTable.onSelectionChanged] calls that.
  final ValueChanged<bool>? onSelectChanged;

  /// Opens what the row stands for: called by Return and a double click, and by a click where the row can't be chosen.
  final VoidCallback? onActivate;

  /// What is inside the row, anything at all: it shows under it over the table's width while the row is [expanded]. Null: nothing is.
  final Widget? detail;

  /// Whether the row is open.
  final bool expanded;

  /// Called with the new state when the row's arrow is pressed, or the arrow key that opens or closes it, and in a row that can't be chosen
  /// when the row is; null when it doesn't open, and then it has no arrow.
  final ValueChanged<bool>? onExpansionChanged;
}

/// A table, as iPadOS draws SwiftUI's Table: titles in the accent colour over columns of equal width, rows of words with a separator under
/// each, the chosen row on an accent capsule. The header stays while the rows scroll.
///
/// Narrower than 600 points (an iPhone, a narrow window) it shows what SwiftUI's does there: only the first column, as a list without
/// the header, the chosen row grey, and no separator under the last row. Nothing of the other columns shows then: put what people need of
/// them under the name, as a second line in the first cell.
///
/// With a Mac's sizes ([GlassDevice]) it is a Mac's table at any width: titles in the ink with a line between them, the one the rows are
/// sorted by semibold with its chevron at the column's end, a title grey while it is held down, and rows without separators.
///
/// Given a height, the rows scroll within it. Given none, as in a [Column] or straight on a page that scrolls, it is as tall as its rows.
///
/// The table sorts nothing itself: a tap on a sorting title calls its [GlassTableColumn.onSort], and the app gives the rows in their new
/// order with [sortColumnIndex] and [sortAscending] set; a chevron by that title points up or down.
///
/// To let people choose rows, give each a [GlassTableRow.key] and set [selected] and [onSelectionChanged]. Tab comes to the rows once, at the
/// chosen one. Up and Down choose the row above and below, Option with them the first and the last, and a letter one whose first cell starts
/// with it. With [multipleSelection] Shift with an arrow or a click chooses all rows up to there, Command with a click (on Windows and Linux
/// Control) adds a row or takes it away, and Command-A chooses all. Return and a double click open a row ([GlassTableRow.onActivate]). Where the
/// rows can only be opened a click does that, and the arrows only move the keyboard.
///
/// An app that keeps one chosen row itself can set [GlassTableRow.selected] and [GlassTableRow.onSelectChanged] on the rows instead.
///
/// A row with a [GlassTableRow.detail] opens: an arrow stands before its words, or on a phone at its end, and what is inside comes out under
/// it, a little further in, as the rows under it move down. The right arrow key opens the row that has the keyboard and the left one closes
/// it, the other way round where the page runs right to left. The app keeps which are open, as it keeps which is chosen.
///
/// With [onLayoutChanged] people make columns wider and narrower and move them. With a Mac's sizes they drag the line after a title, or the
/// title itself, and a double click on the line fits the column to its words. With a finger's sizes a grip stands after each title, and a
/// title is held before it moves. On a title that has the keyboard, Option with the left or right arrow moves its column and Shift with them
/// makes it 10 wider or narrower; a screen reader has the same as actions. The other columns keep their widths: where there is no room for
/// all, the table scrolls sideways. The app hears once, when the pointer lets go, and gives the table what it heard as its [layout]. Escape
/// puts back what is held, and the app hears nothing.
///
/// They hide and show columns in a menu, too, but those with `hideable: false`: with a Mac's sizes a right click on the titles opens it, as in
/// Apple's tables, with an iPad's sizes the ··· after them, and on a title that has the keyboard Shift+F10 or the menu key. The others share the
/// room of a column that goes and give it back. The last one that shows stays, and where the rows open, the first. Where only one column shows,
/// it is the first that isn't hidden.
///
/// ```dart
/// GlassTable(
///   columns: const [
///     GlassTableColumn(id: 'name', label: Text('Name'), movable: false, hideable: false),
///     GlassTableColumn(id: 'size', label: Text('Size'), width: 90),
///     GlassTableColumn(id: 'tags', label: Text('Tags'), width: 120, startsHidden: true),
///   ],
///   rows: rows,
///   layout: layout,
///   onLayoutChanged: (now) => setState(() => layout = now),
/// )
/// ```
///
/// ```dart
/// GlassTable(
///   columns: [
///     GlassTableColumn(label: const Text('Name'), onSort: sortFiles),
///     const GlassTableColumn(label: Text('Size')),
///   ],
///   rows: [
///     for (final file in files)
///       GlassTableRow(cells: [Text(file.name), Text(file.size)], selected: file == chosen, onSelectChanged: (_) => choose(file)),
///   ],
///   sortColumnIndex: 0,
///   sortAscending: ascending,
/// )
/// ```
class GlassTable extends StatelessWidget {
  /// Creates a table of [rows] under the titles of [columns].
  const GlassTable({
    super.key,
    required this.columns,
    required this.rows,
    this.sortColumnIndex,
    this.sortAscending = true,
    this.selected,
    this.onSelectionChanged,
    this.multipleSelection = false,
    this.layout = const GlassTableLayout(),
    this.onLayoutChanged,
    this.enabled = true,
    this.background,
    this.controller,
    this.brightness,
  }) : assert(sortColumnIndex == null || sortColumnIndex < columns.length);

  /// The columns, left to right (right to left on a right-to-left page).
  final List<GlassTableColumn> columns;

  /// The rows, in the order they show.
  final List<GlassTableRow> rows;

  /// The column the rows are sorted by, which shows a chevron; none when null.
  final int? sortColumnIndex;

  /// Whether the rows go up (the chevron points up) or down.
  final bool sortAscending;

  /// The keys of the chosen rows; null where the rows say it themselves ([GlassTableRow.selected]).
  final Set<LocalKey>? selected;

  /// Called with the keys of the rows chosen by a click or a key.
  final ValueChanged<Set<LocalKey>>? onSelectionChanged;

  /// Whether several rows can be chosen.
  final bool multipleSelection;

  /// The widths and the order people gave the columns, and which they hid, as [onLayoutChanged] told them; none at first. A new one that comes
  /// while a column is held waits until it is let go. The cells of a row and [sortColumnIndex] stay in the order of [columns].
  final GlassTableLayout layout;

  /// Called with the new layout when someone has changed a column's width or place, or has hidden or shown one. Null: they can't. In a table
  /// whose rows open, the first column stays first, with the arrows.
  final ValueChanged<GlassTableLayout>? onLayoutChanged;

  /// Whether titles and rows take taps. Where it can't be used the titles turn a faint grey; the rows look as they do.
  final bool enabled;

  /// Whether it paints its page under the rows, white or black, dark grey with a Mac's sizes ([GlassDevice]). Null: it does, but not with a
  /// Mac's sizes, where it lies on the page's own ground, as AppKit's; over a picture ask for it.
  final bool? background;

  /// Scrolls the rows from outside.
  final ScrollController? controller;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => FormRows(
    // On a list's card its rows stay a table's.
    form: false,
    child: TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => LayoutBuilder(
        builder: (context, box) {
          final desk = macSizesAt(context),
              compact = !desk && box.maxWidth < 600,
              sizes = Sizes.of(context),
              s = MediaQuery.textScalerOf(context).scale(sizes.body);
          final tint = accentTone(context, dark, strong),
              calm = calmAt(context),
              chosen = calm
                  ? calmChosen.at(dark, strong)
                  : accentRow(context, dark, strong);
          // Where one row opens, the words of all stand clear of its arrow.
          final opens = rows.any((row) => row.onExpansionChanged != null);
          // Columns of their own width, which people can change; else all are as wide.
          final change = enabled ? onLayoutChanged : null;
          final laid =
              !compact &&
              (onLayoutChanged != null ||
                  layout != const GlassTableLayout() ||
                  columns.any(
                    (column) => column.width != null || column.startsHidden,
                  ));
          assert(
            !laid ||
                onLayoutChanged == null ||
                columns.every((column) => column.id != null),
            'The columns of a table with onLayoutChanged have ids.',
          );
          String idOf(int i) => columns[i].id ?? '$i';
          // The first column that shows, in the app's order.
          final lead = opens
              ? 0
              : math.max(
                  0,
                  [
                    for (final (i, column) in columns.indexed)
                      layout.shown[idOf(i)] ?? !column.startsHidden,
                  ].indexOf(true),
                );
          bool hideable(int i) => columns[i].hideable && !(opens && i == 0);
          // A menu hides and shows columns. With an iPad's sizes a button for it ends the titles, where the table can't be used too.
          final arranged =
              laid &&
              onLayoutChanged != null &&
              columns.length > 1 &&
              Iterable<int>.generate(columns.length).any(hideable);
          final choose = arranged && enabled, dots = arranged && !desk;
          final sides = _columnsSide(sizes, desk: desk, dots: dots);
          final names = {
            for (final (i, column) in columns.indexed)
              idOf(i): switch (_words(column.label)) {
                '' => idOf(i),
                final words => words,
              },
          };
          final own = selected != null || onSelectionChanged != null;
          assert(
            !own || rows.every((row) => row.key != null),
            'The rows of a table with selected or onSelectionChanged have keys.',
          );
          Object valueOf(int i) => rows[i].key ?? i;
          bool chosenAt(int i) =>
              own ? selected?.contains(rows[i].key) ?? false : rows[i].selected;
          // The accent says where the keyboard is, unless it is on several rows.
          final alone =
              Iterable<int>.generate(rows.length).where(chosenAt).length == 1;
          bool choosable(int i) =>
              enabled &&
              (own
                  ? onSelectionChanged != null
                  : rows[i].onSelectChanged != null);
          final values = [
            for (var i = 0; i < rows.length; i++)
              if (choosable(i)) valueOf(i),
          ];

          Widget row(int i) {
            final key = rows[i].key;
            _TableRow face({VoidCallback? press, FocusNode? node}) => _TableRow(
              row: rows[i],
              chosen: chosenAt(i),
              ringed: !(alone && chosenAt(i)),
              chooses: own || rows[i].onSelectChanged != null,
              press: press,
              node: node,
              compact: compact,
              lead: lead,
              laid: laid ? sides : null,
              s: s,
              // A chosen row hides the separator above it too; a list has none under its last row.
              ruled:
                  !desk &&
                  !(chosenAt(i) ||
                      (i + 1 < rows.length && chosenAt(i + 1)) ||
                      (compact && i == rows.length - 1)),
              enabled: enabled,
              opens: opens,
              tint: chosen,
              dark: dark,
              strong: strong,
            );
            final open = rows[i].onActivate;
            if (!choosable(i)) {
              return KeyedSubtree(
                key: key,
                child: open == null || !enabled || own
                    ? face()
                    : _Stop(
                        builder: (node) => face(press: open, node: node),
                      ),
              );
            }
            final change = rows[i].onSelectChanged;
            return RawListSelectionItem<Object>(
              key: key,
              value: valueOf(i),
              builder: (context, on) => face(
                press: own || open != null
                    ? on.press
                    : () => change!(!rows[i].selected),
                node: on.focusNode,
              ),
            );
          }

          // Within a page that scrolls, the page keeps the primary controller, so rows that fit leave a swipe to the page.
          final nested =
              controller == null && Scrollable.maybeOf(context) != null;
          // Given no height, it is as tall as its rows.
          final fits = !box.hasBoundedHeight;
          Widget list = KeyboardList.builder(
            controller: controller,
            primary: nested || fits ? false : null,
            shrinkWrap: fits,
            physics: fits ? const NeverScrollableScrollPhysics() : null,
            padding: EdgeInsets.zero,
            itemCount: rows.length,
            itemBuilder: (context, i) => row(i),
          );
          if (values.isNotEmpty) {
            int at(Object value) => value is int
                ? value
                : rows.indexWhere((row) => row.key == value);
            list = RawListSelection<Object>(
              values: values,
              selected: {
                for (var i = 0; i < rows.length; i++)
                  if (chosenAt(i)) valueOf(i),
              },
              multiple: own && multipleSelection,
              onChanged: (now) {
                if (own) {
                  onSelectionChanged!({for (final key in now) key as LocalKey});
                } else if (rows[at(now.single)] case GlassTableRow(
                  selected: false,
                  :final onSelectChanged,
                )) {
                  onSelectChanged!(true);
                }
              },
              labelOf: (value) =>
                  _words(rows[at(value)].cells.elementAtOrNull(lead)),
              onActivate: rows.any((row) => row.onActivate != null)
                  ? (value) => rows[at(value)].onActivate?.call()
                  : null,
              child: list,
            );
          } else if (enabled && rows.any((row) => row.onActivate != null)) {
            list = RawRovingFocusGroup(
              orientation: Axis.vertical,
              loop: false,
              child: list,
            );
          }
          Widget title(int i) => _TableTitle(
            column: columns[i],
            index: i,
            last: i == columns.length - 1,
            sorted: sortColumnIndex == i,
            ascending: sortAscending,
            enabled: enabled,
            laid: laid ? idOf(i) : null,
            changes:
                change != null &&
                (columns[i].resizable || columns[i].movable || choose),
            s: s,
            color: !enabled
                ? _titleOff.at(dark, strong)
                : desk
                ? macInk.at(dark, strong)
                : tint,
            dark: dark,
            strong: strong,
          );
          final sheet = (desk ? _deskSheet : _sheet).at(dark, strong),
              rule = _tableRule.at(dark, strong);
          Widget menu({String? of, required Widget child}) => choose
              ? _ColumnsMenu(
                  names: names,
                  of: of,
                  brightness: brightness,
                  child: child,
                )
              : child;
          Widget titles() => RawTableLine(
            child: Padding(
              padding: sides,
              child: RawTableHeadings(
                onChooseColumns: choose
                    ? (heading, _) => openMenuIn(heading)
                    : null,
                crossAxisAlignment: CrossAxisAlignment.start,
                // A Mac's takes the pointer from 3 before the line to 2 after it. Files' on an iPad is a grip 4 by 29, grey, and in the
                // accent while it is dragged; its area is 44 wide, ours ends where the next words begin.
                edgeBefore: desk ? 3 : 22,
                edgeAfter: desk ? 2 : 14,
                edgeBuilder: desk
                    ? null
                    : (context, states) => SizedBox(
                        width: 4,
                        height: 29,
                        child: ColoredBox(
                          color: states.contains(WidgetState.dragged)
                              ? tint
                              : rule,
                        ),
                      ),
                children: [
                  for (var i = 0; i < columns.length; i++)
                    menu(of: idOf(i), child: title(i)),
                ],
              ),
            ),
          );
          Widget table = compact
              ? list
              : Column(
                  mainAxisSize: fits ? MainAxisSize.min : MainAxisSize.max,
                  children: [
                    if (dots)
                      Row(
                        children: [
                          Expanded(
                            child: ClipRect(
                              clipper: _BeforeDots(Directionality.of(context)),
                              child: MenuByClick(child: menu(child: titles())),
                            ),
                          ),
                          _ColumnsDots(
                            names: enabled ? names : null,
                            brightness: brightness,
                            width: sizes.inset + _dotsAfter - 2,
                            s: s,
                            color: enabled ? tint : _titleOff.at(dark, strong),
                          ),
                        ],
                      )
                    else if (laid)
                      MenuByClick(child: menu(child: titles()))
                    else
                      Padding(
                        // Apple's words take 400 of a phone's 440 points at most (a line 399.3 wide).
                        padding: EdgeInsets.symmetric(
                          horizontal: desk ? _deskSide : sizes.inset,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = 0; i < columns.length; i++)
                              Expanded(child: title(i)),
                          ],
                        ),
                      ),
                    if (desk)
                      SizedBox(
                        height: 1,
                        width: double.infinity,
                        child: ColoredBox(color: rule),
                      ),
                    if (fits) list else Expanded(child: list),
                  ],
                );
          if (laid) {
            table = RawTableColumns(
              columns: [
                for (final (i, column) in columns.indexed)
                  RawTableColumn(
                    id: idOf(i),
                    label: _words(column.label),
                    width: column.width,
                    minWidth: column.minWidth,
                    maxWidth: column.maxWidth,
                    resizable: column.resizable,
                    movable: column.movable && !(opens && i == 0),
                    hideable: hideable(i),
                    startsHidden: column.startsHidden && !(opens && i == 0),
                  ),
              ],
              layout: opens && layout != const GlassTableLayout()
                  ? GlassTableLayout(
                      order: [
                        if (layout.order.isNotEmpty) ...[
                          idOf(0),
                          ...layout.order,
                        ],
                      ],
                      widths: layout.widths,
                      room: layout.room,
                      shown: {
                        for (final MapEntry(:key, :value)
                            in layout.shown.entries)
                          if (key != idOf(0)) key: value,
                      },
                    )
                  : layout,
              onLayoutChanged: change,
              padding: sides,
              // A Mac's goes at half strength between two lines, the others showing through; Files' is lifted as a card.
              moveAfterHold: !desk,
              heldOpacity: desk ? .5 : 1,
              heldOffset: desk ? Offset.zero : const Offset(0, -8),
              heldDecoration: BoxDecoration(
                color: desk ? null : sheet,
                border: Border.symmetric(vertical: BorderSide(color: rule)),
              ),
              child: table,
            );
            table = SidewaysBar(child: table);
          }
          if (!(background ?? !desk)) return table;
          return ColoredBox(color: sheet, child: table);
        },
      ),
    ),
  );
}

// Where the columns that people can change begin and end: their lines stand 3 before a Mac's next cell, and Files' grips so that the words after
// one begin 14 from its middle. The words of the first column stay where they are in a table of equal columns.
EdgeInsetsDirectional _columnsSide(
  Sizes sizes, {
  required bool desk,
  required bool dots,
}) {
  final side = desk ? _deskSide : sizes.inset, by = _before(desk: desk);
  return EdgeInsetsDirectional.only(
    start: side - by,
    end: side + (dots ? _dotsAfter : by),
  );
}

// Files' ··· on an iPad: three dots of 4, 19 wide in all, that end where the lines under the rows do, 34 after the middle of the last grip. They
// answer a press from that grip on, 44 wide.
const _dotsAfter = 34.0;

class _ColumnsDots extends StatelessWidget {
  const _ColumnsDots({
    required this.names,
    required this.brightness,
    required this.width,
    required this.s,
    required this.color,
  });

  // The columns' names by their ids; null where the table can't be used.
  final Map<String, String>? names;
  final Brightness? brightness;
  final double width, s;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final dots = SizedBox(
      width: 44,
      height: _line(_subheadline(s)) + 22,
      child: CustomPaint(painter: _DotsPainter(color, math.min(s / 17, 1.5))),
    );
    return SizedBox(
      width: width,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: switch (names) {
          null => dots,
          final names => GlassMenu.internal(
            glass: false,
            brightness: brightness,
            semanticLabel: RawWidgetsLocalizations.of(context).tableMenuLabel,
            items: _columnRows(context, names),
            child: dots,
          ),
        },
      ),
    );
  }
}

class _DotsPainter extends CustomPainter {
  const _DotsPainter(this.color, this.scale);

  final Color color;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final at in [-7.5, 0.0, 7.5]) {
      canvas.drawCircle(size.center(Offset(at * scale, 0)), 2 * scale, paint);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) =>
      old.color != color || old.scale != scale;
}

// Scrolled sideways, the titles end before the ···; a lifted one still stands out over them.
class _BeforeDots extends CustomClipper<Rect> {
  const _BeforeDots(this.way);

  final TextDirection way;

  @override
  Rect getClip(Size size) => way == TextDirection.ltr
      ? Rect.fromLTRB(-100, -100, size.width, size.height + 100)
      : Rect.fromLTRB(0, -100, size.width + 100, size.height + 100);

  @override
  bool shouldReclip(_BeforeDots old) => old.way != way;
}

// The menu that hides and shows a table's columns, as Apple's Table has it on a Mac: first the column [of], whose title was clicked, then all in
// the order they stand, with ticks, and Show All. With an iPad's sizes it is Files': the columns that can go.
List<GlassMenuItem> _columnRows(
  BuildContext context,
  Map<String, String> names, {
  String? of,
}) {
  final words = RawWidgetsLocalizations.of(context),
      desk = macSizesAt(context),
      choices = RawTableColumns.choicesOf(context);
  return [
    if (desk)
      for (final one in choices)
        if (one.column.id == of && one.shown && one.onPressed != null) ...[
          GlassMenuItem(
            label: words.tableMenuHideLabel(names[of]!),
            onPressed: one.onPressed,
          ),
          const GlassMenuItem.divider(),
        ],
    for (final one in choices)
      if (desk || one.column.hideable)
        GlassMenuItem(
          label: names[one.column.id]!,
          checked: one.shown,
          onPressed: one.onPressed,
        ),
    const GlassMenuItem.divider(),
    GlassMenuItem(
      label: words.tableMenuShowAllLabel,
      onPressed: RawTableColumns.showAllOf(context),
    ),
  ];
}

class _ColumnsMenu extends StatelessWidget {
  const _ColumnsMenu({
    required this.names,
    required this.of,
    required this.brightness,
    required this.child,
  });

  final Map<String, String> names;
  final String? of;
  final Brightness? brightness;
  final Widget child;

  @override
  Widget build(BuildContext context) => GlassContextMenu(
    brightness: brightness,
    items: _columnRows(context, names, of: of),
    child: child,
  );
}

double _before({required bool desk}) => desk ? 3 : 6;

// A column's title: semibold in the accent colour, a chevron after it where the rows are sorted by it. Apple's: 15 points at 17 (the
// subheadline), its line at the top of a header 30 points high, 4 points into a cell as wide as a quarter of the row (20 to 814 on the
// iPad's 834), the chevron 10 points after the words, a quarter turned up or down, half a point under the capitals' middle.
//
// A Mac's: 11 points in the ink, in the middle of a header 28 high with its line, from 8 into its cell; an upright line 16 high 3 before the
// next cell; the sorted title semibold, its grey chevron 7 wide and 7 from that line. Held down, all between the lines is grey and the words
// semibold, at once; let go, at once as it was.
//
// Of a column that people can change: a Mac's line stands at its end, after the last too; Files' words are in the middle of a header 42 high,
// beside its grips.
class _TableTitle extends StatefulWidget {
  const _TableTitle({
    required this.column,
    required this.index,
    required this.last,
    required this.sorted,
    required this.ascending,
    required this.enabled,
    required this.laid,
    required this.changes,
    required this.s,
    required this.color,
    required this.dark,
    required this.strong,
  });

  final GlassTableColumn column;
  // Its name where columns have their own width; whether people can change it.
  final String? laid;
  final bool changes;
  final int index;
  final bool last, sorted, ascending, enabled;
  final double s, dark, strong;
  final Color color;

  @override
  State<_TableTitle> createState() => _TableTitleState();
}

class _TableTitleState extends State<_TableTitle>
    with SingleTickerProviderStateMixin {
  // Apple's title goes to 0.216 of its ink while held, and back on a critically damped spring of 0.44 s when let go, with Reduce Motion
  // too (four runs, responses 0.42 to 0.465, rms 0.009 to 0.024). Without animations it is whole at once.
  static final _back = SpringDescription(
    mass: 1,
    stiffness: math.pow(2 * math.pi / .44, 2).toDouble(),
    damping: 2 * 2 * math.pi / .44,
  );
  late final _down = AnimationController(vsync: this);
  late final _ink = _down.drive(Tween(begin: 1.0, end: .216));
  bool _focused = false;

  @override
  void dispose() {
    _down.dispose();
    super.dispose();
  }

  void _changed(Set<WidgetState> states) {
    if (states.contains(WidgetState.pressed)) {
      _down.value = 1;
    } else if (Moves.of(context) == Moves.none) {
      _down.value = 0;
    } else if (_down.value > 0 && !_down.isAnimating) {
      _down.animateWith(
        SpringSimulation(
          _back,
          _down.value,
          0,
          0,
          tolerance: const Tolerance(distance: .002, velocity: .02),
        ),
      );
    }
    final focused = states.contains(WidgetState.focused);
    if (focused != _focused) setState(() => _focused = focused);
  }

  // The title's words, [h] high.
  Widget _words(double h, {required bool desk, bool heavy = true}) {
    final second = Sizes.of(context).second;
    return Flexible(
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(h / second)),
        child: DefaultTextStyle.merge(
          style: _lines(second, h, desk: desk).copyWith(
            color: widget.color,
            fontWeight: heavy ? FontWeight.w600 : FontWeight.w400,
          ),
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          child: _Own(widget.column.label),
        ),
      ),
    );
  }

  Widget _touch() {
    final s = widget.s, h = _subheadline(s);
    // Apple's: the title's line 0.2 points under the header's top at 17, 1.65 from accessibility size 3; the header 10.1 + .07 (size - 17)
    // higher than the line.
    final laid = widget.laid != null;
    return Container(
      height: laid ? _line(h) + 22 : _line(h) + 10.1 + .07 * (s - 17),
      alignment: laid
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.topStart,
      padding: EdgeInsetsDirectional.only(
        start: laid ? 8 + _before(desk: false) : 4,
        end: laid ? 8 : 4,
        top: laid ? 0 : math.min(1.65, .2 + .06 * (s - 17)),
      ),
      child: FadeTransition(
        opacity: _ink,
        child: Row(
          children: [
            _words(h, desk: false),
            if (widget.sorted) ...[
              SizedBox(width: 7.5 + .15 * h),
              CustomPaint(
                size: Size(.706 * h, _line(h) * .782 - .33 * h),
                painter: _SortPainter(widget.color, h, widget.ascending),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _desk({required bool pressed}) {
    final _TableTitle(:s, :dark, :strong) = widget;
    final sizes = Sizes.of(context), h = s * sizes.second / sizes.body;
    final laid = widget.laid != null, by = laid ? _before(desk: true) : 0.0;
    return CustomPaint(
      painter: _DeskTitlePainter(
        laid: laid,
        fill: pressed ? _deskHeld.at(dark, strong) : null,
        rule: _tableRule.at(dark, strong),
        first: widget.index == 0,
        last: widget.last,
        rtl: Directionality.of(context) == TextDirection.rtl,
      ),
      child: Container(
        height: h * 14 / 11 + 13,
        padding: EdgeInsetsDirectional.only(start: 8 + by, end: 10 - by),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _words(h, desk: true, heavy: pressed || widget.sorted),
            if (widget.sorted)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 6),
                child: MenuChevron(
                  way: widget.ascending ? AxisDirection.up : AxisDirection.down,
                  color: _deskSort.at(dark, strong),
                  height: 5.8 * h / 11,
                  weight: 1.2 * h / 11,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.laid case final id?) {
      final moving = RawTableColumns.movingOf(context);
      return ListenableBuilder(
        listenable: moving,
        builder: (context, _) => _title(context, moving: moving.value == id),
      );
    }
    return _title(context, moving: false);
  }

  Widget _title(BuildContext context, {required bool moving}) {
    final desk = macSizesAt(context), sort = widget.column.onSort;
    final sorts = sort != null && widget.enabled;
    final Widget cell = !sorts && !widget.changes
        ? (desk ? _desk(pressed: moving) : _touch())
        : !sorts
        // It takes the keyboard for its width and its place alone.
        ? Focus(
            onFocusChange: (focused) => setState(() => _focused = focused),
            child: Ring(
              shown: _focused,
              shape: GlassShape.rounded(desk ? 5 : 10),
              child: desk ? _desk(pressed: moving) : _touch(),
            ),
          )
        : RawButton(
            reach: rowReach,
            onPressed: () =>
                sort(widget.index, !widget.sorted || !widget.ascending),
            onStatesChanged: _changed,
            builder: (context, states, _) => Ring(
              shown: _focused,
              shape: GlassShape.rounded(desk ? 5 : 10),
              child: desk
                  ? _desk(
                      pressed: moving || states.contains(WidgetState.pressed),
                    )
                  : _touch(),
            ),
          );
    return MergeSemantics(
      child: Semantics(
        header: true,
        enabled: widget.enabled,
        value: widget.sorted
            ? RawWidgetsLocalizations.of(context).dataTableSortedHint(
                widget.ascending
                    ? RawSortDirection.ascending
                    : RawSortDirection.descending,
              )
            : null,
        child: cell,
      ),
    );
  }
}

// Behind a title of a Mac's table: the line before it, 16 high, and while it is held down the grey between its two lines, which are then as
// high as it.
class _DeskTitlePainter extends CustomPainter {
  const _DeskTitlePainter({
    required this.laid,
    required this.fill,
    required this.rule,
    required this.first,
    required this.last,
    required this.rtl,
  });

  // Whether its line is at its end.
  final bool laid;
  final Color? fill;
  final Color rule;
  final bool first, last, rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final line = Paint()..color = rule,
        start = first || laid ? 0.0 : -3.0,
        end = last || laid ? size.width : size.width - 3;
    if (fill case final fill?) {
      canvas
        ..drawRect(
          Rect.fromLTRB(start, 0, end, size.height),
          Paint()..color = fill,
        )
        ..drawRect(Rect.fromLTWH(start, 0, 1, size.height), line)
        ..drawRect(
          Rect.fromLTWH(last && !laid ? end - 1 : end, 0, 1, size.height),
          line,
        );
    } else if (laid) {
      canvas.drawRect(Rect.fromLTRB(end, 6, end + 1, size.height - 5), line);
    } else if (!first) {
      canvas.drawRect(
        Rect.fromLTRB(start, 6, start + 1, size.height - 5),
        line,
      );
    }
  }

  @override
  bool shouldRepaint(_DeskTitlePainter old) =>
      old.laid != laid ||
      old.fill != fill ||
      old.rule != rule ||
      old.first != first ||
      old.last != last ||
      old.rtl != rtl;
}

// The sort chevron: the chevron of a row turned up or down, its middle at the capitals' middle and half a point under it.
class _SortPainter extends CustomPainter {
  _SortPainter(this.color, this.s, this.up);

  final Color color;
  final double s;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final w = .706 * s, h = .41 * s, t = .111 * s;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = t
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // The capitals' middle: the baseline less half of 0.705 of the size, half a point lower.
    final middle = Offset(size.width / 2, size.height - .3525 * s + s / 30);
    final box = Rect.fromCenter(
      center: middle,
      width: w,
      height: h,
    ).deflate(t / 2);
    final path = up
        ? (Path()
            ..moveTo(box.left, box.bottom)
            ..lineTo(box.center.dx, box.top)
            ..lineTo(box.right, box.bottom))
        : (Path()
            ..moveTo(box.left, box.top)
            ..lineTo(box.center.dx, box.bottom)
            ..lineTo(box.right, box.top));
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_SortPainter old) =>
      old.color != color || old.s != s || old.up != up;
}

// A row of a table. Apple's: 52 points high up to 23 point text, then the line and 21.04 + .08 (size - 28) round it (85.5 at 53), the line
// in the middle; a 1 point separator at its foot from 8 points in
// (28 to 806 on the 834 iPad) under every row, hidden next to the chosen one; columns of equal width 8 points apart, from 8 points in.
// Narrow: the list's row, the first column 20 points in, the separator 20 points in, the chosen row grey from edge to edge.
// A Mac's: every column in the ink from 8 into its cell, no separator, the chosen row from 10 in with corners of 8, on a deeper accent, all white.
class _TableRow extends StatefulWidget {
  const _TableRow({
    required this.row,
    required this.chosen,
    required this.ringed,
    required this.chooses,
    required this.press,
    required this.node,
    required this.compact,
    required this.lead,
    required this.laid,
    required this.s,
    required this.ruled,
    required this.enabled,
    required this.opens,
    required this.tint,
    required this.dark,
    required this.strong,
  });

  final GlassTableRow row;
  // Whether it is chosen, and whether rows like it can be.
  final bool chosen, chooses;
  // Whether the keyboard's ring shows on its capsule.
  final bool ringed;
  // Chooses or opens it, and the keyboard's place on it.
  final VoidCallback? press;
  final FocusNode? node;
  final bool compact, ruled, enabled;
  // The first column that shows: its words are in the ink, and on a phone they are all there is.
  final int lead;
  // What columns of their own widths keep free beside them; null where all are as wide.
  final EdgeInsetsDirectional? laid;
  // Whether a row of the table opens: the words of each leave room for an arrow.
  final bool opens;
  final double s, dark, strong;
  // The chosen row's capsule, under white words.
  final Color tint;

  @override
  State<_TableRow> createState() => _TableRowState();
}

class _TableRowState extends State<_TableRow>
    with SingleTickerProviderStateMixin {
  // SwiftUI's on an iPhone, critically damped: 259 ms to open and 300 to close, and as an iPhone's disclosures also with Reduce Motion.
  static final _comes = spring(259, 0), _goes = spring(300, 0);

  bool _focused = false;
  // How far what is inside is out.
  late final _out = AnimationController(
    vsync: this,
    value: widget.row.expanded ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));

  @override
  void didUpdateWidget(_TableRow old) {
    super.didUpdateWidget(old);
    final open = widget.row.expanded;
    if (open == old.row.expanded) return;
    if (Moves.of(context) == Moves.none) {
      _out.value = open ? 1 : 0;
    } else {
      _out.animateWith(
        SpringSimulation(
          open ? _comes : _goes,
          _out.value,
          open ? 1 : 0,
          _out.velocity,
          tolerance: const Tolerance(distance: .002, velocity: .02),
          snapToEnd: true,
        ),
      );
    }
  }

  @override
  void dispose() {
    _out.dispose();
    super.dispose();
  }

  // How much further in the words stand in a wide table whose rows open: an arrow as wide as its room and 9 after it.
  double _arrowRoom(BuildContext context) => macSizesAt(context) ? 18 : 28;

  void _turn() => widget.row.onExpansionChanged?.call(!widget.row.expanded);

  @override
  Widget build(BuildContext context) {
    final row = widget.row, line = _face(context);
    // What is inside the row stays in view where the columns scroll sideways.
    Widget along(Widget line) => widget.laid != null
        ? RawTableLine(
            // A lifted column's card has the chosen row's colour in it.
            heldDecoration: widget.chosen && !macSizesAt(context)
                ? BoxDecoration(color: widget.tint)
                : null,
            child: line,
          )
        : line;
    if (row.onExpansionChanged == null && row.detail == null) {
      return along(line);
    }
    final desk = macSizesAt(context),
        rtl = Directionality.of(context) == TextDirection.rtl,
        sizes = Sizes.of(context),
        compact = widget.compact,
        side = desk ? _deskSide : sizes.inset,
        room = _arrowRoom(context);
    // A row that only opens is one button; the arrow of a row that can be chosen too is one of its own.
    final alone = widget.press == null;
    // An iPhone's arrow turns once the rows are still, a Mac's at once.
    final turned = desk || !_out.isAnimating ? row.expanded : !row.expanded;
    final second = widget.chosen && !compact && !calmAt(context)
        ? _white
        : _half.at(widget.dark, widget.strong);
    final words = RawWidgetsLocalizations.of(context);
    // An iPhone's is a disclosure's: as large as the words, in their ink, and it ends where they would.
    final glyph = compact
        ? _Glyph.disclosure(
            widget.s,
            pageInk(context).at(widget.dark, widget.strong),
            AlwaysStoppedAnimation(turned ? 1 : 0),
            Directionality.of(context),
          )
        : null;
    final reach = glyph == null
        ? side + 8 + room
        : side + glyph.size.width + 20;
    final arrow = row.onExpansionChanged == null
        ? null
        : PositionedDirectional(
            // Its press reaches from the row's edge to its words.
            start: compact ? null : 0,
            end: compact ? 0 : null,
            top: 0,
            bottom: 0,
            width: reach,
            child: Semantics(
              container: !alone,
              button: alone ? null : true,
              enabled: alone ? null : widget.enabled,
              expanded: alone ? null : row.expanded,
              label: alone
                  ? null
                  : row.expanded
                  ? words.expandedIconTapHint
                  : words.collapsedIconTapHint,
              onTap: widget.enabled && !alone ? _turn : null,
              child: MouseRegion(
                cursor: widget.enabled
                    ? SystemMouseCursors.click
                    : MouseCursor.defer,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: widget.enabled ? _turn : null,
                  child: Align(
                    alignment: compact
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: compact ? 0 : side + 8,
                        end: glyph == null ? 0 : side - glyph.overhang,
                      ),
                      child:
                          glyph ??
                          SizedBox(
                            width: desk ? 9 : 14,
                            child: Center(
                              child: Transform.rotate(
                                angle: turned
                                    ? math.pi / 2 * (rtl ? -1 : 1)
                                    : 0,
                                child: MenuChevron(
                                  way: AxisDirection.right,
                                  color: second,
                                  height: desk ? 7 : 11,
                                  weight: desk ? 1.7 : 2,
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),
                ),
              ),
            ),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        along(
          Stack(
            children: [
              if (arrow == null || alone)
                line
              else
                _Beside(
                  left: compact == rtl ? reach : 0,
                  right: compact == rtl ? 0 : reach,
                  child: line,
                ),
              ?arrow,
            ],
          ),
        ),
        if (row.detail case final detail? when row.expanded || _out.value > 0)
          AnimatedBuilder(
            animation: _out,
            builder: (context, child) {
              final shown = clampDouble(_out.value, 0, 1);
              return ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: shown,
                  child: Strength(strength: shown, child: child),
                ),
              );
            },
            child: _inside(context, detail, desk: desk, side: side, room: room),
          ),
      ],
    );
  }

  // What is inside, a level further in than the row's words, with the row's line at its foot.
  Widget _inside(
    BuildContext context,
    Widget detail, {
    required bool desk,
    required double side,
    required double room,
  }) {
    final w = widget, sizes = Sizes.of(context);
    return CustomPaint(
      painter: _TableRowPainter(
        rule: w.ruled ? _tableRule.at(w.dark, w.strong) : null,
        inset: w.compact ? side : side + 8,
        fill: null,
        shape: const RoundedRectangleBorder(),
        side: 0,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          w.compact ? side + 20 : side + 8 + room + (desk ? 13 : 20),
          desk ? 2 : 12,
          w.compact ? side : side + 8,
          desk ? 10 : 14,
        ),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: DefaultTextStyle.merge(
            style: _lines(
              sizes.body,
              w.s,
              desk: desk,
            ).copyWith(color: pageInk(context).at(w.dark, w.strong)),
            child: detail,
          ),
        ),
      ),
    );
  }

  // The row itself.
  Widget _face(BuildContext context) {
    final w = widget,
        s = w.s,
        row = w.row,
        chosen = w.chosen,
        sizes = Sizes.of(context),
        desk = macSizesAt(context),
        inset = sizes.inset,
        side = w.compact
            ? 0.0
            : desk
            ? _deskSide
            : inset;
    final ink = pageInk(context).at(w.dark, w.strong),
        half = _half.at(w.dark, w.strong);
    final style = _lines(sizes.body, s, desk: desk);
    Widget cell(int i, Widget child) => DefaultTextStyle.merge(
      // On the capsule the other columns are in the dark's second grey, as in Files; with more contrast all white, to read well.
      style: style.copyWith(
        color: chosen && !w.compact && !calmAt(context)
            ? (i == w.lead || desk
                  ? _white
                  : Color.lerp(_onCapsule, _white, w.strong))
            : (i == w.lead || desk ? ink : half),
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: _Own(child),
    );
    final Widget content;
    final ShapeBorder shape;
    if (w.compact) {
      shape = const RoundedRectangleBorder();
      content = Ring(
        shown: _focused,
        shape: const GlassShape.rounded(0),
        lap: Ring.wide,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: sizes.row),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              inset,
              15.08 + .037 * (s - 17),
              inset,
              14.55 - .0195 * (s - 17),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: row.cells.length <= w.lead
                  ? null
                  : Padding(
                      padding: EdgeInsetsDirectional.only(
                        end: row.onExpansionChanged == null ? 0 : .706 * s + 12,
                      ),
                      child: cell(w.lead, row.cells[w.lead]),
                    ),
            ),
          ),
        ),
      );
    } else {
      // The row's height whatever the font's line; the line in its middle.
      final height = math.max(
        sizes.row,
        desk ? s * 16 / 13 + 16 : _line(s) + 21.04 + .08 * (s - 28),
      );
      shape = desk
          ? const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            )
          : const StadiumBorder();
      // The keyboard ring round the capsule.
      Widget capsule(Widget child) => Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: Ring(
          shown: _focused && w.ringed,
          shape: GlassShape.rounded(desk ? 8 : height / 2),
          lap: Ring.wide,
          child: child,
        ),
      );
      final before = _before(desk: desk);
      content = SizedBox(
        height: height,
        child: w.laid != null
            ? Stack(
                fit: StackFit.expand,
                children: [
                  capsule(const SizedBox.expand()),
                  Padding(
                    padding: w.laid!,
                    child: RawTableCells(
                      children: [
                        for (var i = 0; i < row.cells.length; i++)
                          Padding(
                            padding: EdgeInsetsDirectional.only(
                              start:
                                  8 +
                                  before +
                                  (i == 0 && w.opens ? _arrowRoom(context) : 0),
                              end: desk ? 8 - before : 8,
                            ),
                            child: cell(i, row.cells[i]),
                          ),
                      ],
                    ),
                  ),
                ],
              )
            : capsule(
                desk
                    ? Row(
                        children: [
                          for (var i = 0; i < row.cells.length; i++)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: i == 0 && w.opens
                                      ? 8 + _arrowRoom(context)
                                      : 8,
                                  end: 8,
                                ),
                                child: cell(i, row.cells[i]),
                              ),
                            ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Row(
                          children: [
                            for (var i = 0; i < row.cells.length; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(
                                child: i == 0 && w.opens
                                    ? Padding(
                                        padding: EdgeInsetsDirectional.only(
                                          start: _arrowRoom(context),
                                        ),
                                        child: cell(i, row.cells[i]),
                                      )
                                    : cell(i, row.cells[i]),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
      );
    }
    final painted = CustomPaint(
      painter: _TableRowPainter(
        rule: w.ruled ? _tableRule.at(w.dark, w.strong) : null,
        inset: w.compact ? inset : inset + 8,
        fill: chosen ? (w.compact ? _held.at(w.dark, w.strong) : w.tint) : null,
        shape: shape,
        side: side,
      ),
      child: content,
    );
    // A row that can't be chosen but opens does that at a press anywhere.
    final turn = row.onExpansionChanged,
        tap = w.press ?? (turn == null ? null : _turn);
    if (tap == null || !w.enabled) {
      return MergeSemantics(
        child: Semantics(selected: chosen, enabled: w.enabled, child: painted),
      );
    }
    final button = RawButton(
      reach: rowReach,
      focusNode: w.node,
      onPressed: tap,
      selected: chosen,
      semanticSelected: w.chooses || chosen ? chosen : null,
      expanded: turn != null && w.press == null ? row.expanded : null,
      onStatesChanged: (states) {
        final focused = states.contains(WidgetState.focused);
        if (focused != _focused) setState(() => _focused = focused);
      },
      builder: (context, states, child) => child!,
      child: painted,
    );
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowRight): _TableOpen(right: true),
        SingleActivator(LogicalKeyboardKey.arrowLeft): _TableOpen(right: false),
      },
      child: Actions(
        actions: {
          if (turn != null)
            _TableOpen: CallbackAction<_TableOpen>(
              onInvoke: (intent) {
                final open =
                    intent.right ==
                    (Directionality.of(context) == TextDirection.ltr);
                if (open != row.expanded) turn(open);
                return null;
              },
            ),
        },
        child: button,
      ),
    );
  }
}

// A row beside a control that lies on its end: a screen reader outlines, and a tap reaches, the row without the control's [left] or [right].
class _Beside extends SingleChildRenderObjectWidget {
  const _Beside({required this.left, required this.right, super.child});

  final double left, right;

  @override
  _RenderBeside createRenderObject(BuildContext context) =>
      _RenderBeside(left, right);

  @override
  void updateRenderObject(BuildContext context, _RenderBeside render) {
    if (render.left == left && render.right == right) return;
    render
      ..left = left
      ..right = right
      ..markNeedsSemanticsUpdate();
  }
}

class _RenderBeside extends RenderProxyBox {
  _RenderBeside(this.left, this.right);

  double left, right;

  Rect get _own => Rect.fromLTRB(left, 0, size.width - right, size.height);

  @override
  Rect describeSemanticsClip(RenderObject? child) => _own;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      _own.contains(position) && super.hitTest(result, position: position);
}

// A table's right or left arrow: opens the row, or closes it.
class _TableOpen extends Intent {
  const _TableOpen({required this.right});

  final bool right;
}

// A row that only opens: the arrows bring the keyboard to it.
class _Stop extends StatefulWidget {
  const _Stop({required this.builder});

  final Widget Function(FocusNode node) builder;

  @override
  State<_Stop> createState() => _StopState();
}

class _StopState extends State<_Stop> {
  final _node = FocusNode(debugLabel: 'GlassTable row');

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RawRovingFocusItem(focusNode: _node, child: widget.builder(_node));
}

// The words of [cell], for a typed letter.
String _words(Widget? cell) => switch (cell) {
  Text(:final data?) => data,
  Text(:final textSpan?) => textSpan.toPlainText(),
  _ => '',
};

// Under a row: the chosen row's capsule (from 20 to the width less 20) or grey (the whole row), and the separator at the foot.
class _TableRowPainter extends CustomPainter {
  _TableRowPainter({
    required this.rule,
    required this.inset,
    required this.fill,
    required this.shape,
    required this.side,
  });

  final Color? rule, fill;
  final double inset, side;
  final ShapeBorder shape;

  @override
  void paint(Canvas canvas, Size size) {
    if (fill case final fill?) {
      final area = Rect.fromLTRB(side, 0, size.width - side, size.height);
      canvas.drawPath(shape.getOuterPath(area), Paint()..color = fill);
    }
    if (rule case final rule?) {
      canvas.drawRect(
        Rect.fromLTRB(inset, size.height - 1, size.width - inset, size.height),
        Paint()..color = rule,
      );
    }
  }

  @override
  bool shouldRepaint(_TableRowPainter old) =>
      old.rule != rule ||
      old.fill != fill ||
      old.inset != inset ||
      old.side != side ||
      old.shape != shape;
}

/// Where a [GlassBadge] stands on what it marks.
enum GlassBadgePlace {
  /// On a round button in a bar: over its top end corner, reaching a little past its end, as on a toolbar button. It keeps its size at
  /// any text size.
  button,

  /// Just past the end of an icon, a little over its top, as on a tab. It grows with the text size up to accessibility size 2.
  icon,
}

/// A count or a short word in a red capsule at the corner of [child], as SwiftUI's `.badge` marks a tab or a toolbar button, or a red dot
/// ([GlassBadge.dot]) as UIKit's badge indicator.
///
/// Nothing shows when [count] is null or 0 and [label] is null, as Apple's badge of 0. On a list row Apple's badge is grey words at the
/// row's end: give the row a [GlassListRow.badge] instead.
///
/// Round the icon of a [GlassBarItem] it stands on the corner of the button's place on the glass, and a screen reader hears it with the
/// button, in [semanticLabel]'s words where the app gives them. When the button goes into the bar's ··· menu its row shows the icon
/// without the badge, as on iOS:
///
/// ```dart
/// GlassTab(label: 'Inbox', icon: GlassBadge(count: unread, place: GlassBadgePlace.icon, child: const Icon(Symbols.inbox)))
/// GlassBarItem(
///   icon: GlassBadge(count: unread, semanticLabel: '$unread unread', child: const Icon(Symbols.notifications)),
///   semanticLabel: 'Alerts',
///   onPressed: open,
/// )
/// ```
class GlassBadge extends StatelessWidget {
  /// Marks [child] with [count], or with [label] when it is set.
  const GlassBadge({
    super.key,
    this.count,
    this.label,
    this.semanticLabel,
    this.place = GlassBadgePlace.button,
    this.brightness,
    required this.child,
  }) : _dot = false;

  /// Marks [child] with a red dot and no words, as large as a one-figure count and where one stands. A screen reader hears only
  /// [semanticLabel], when it is set.
  const GlassBadge.dot({
    super.key,
    this.semanticLabel,
    this.place = GlassBadgePlace.button,
    this.brightness,
    required this.child,
  }) : count = null,
       label = null,
       _dot = true;

  /// The number shown; none at 0.
  final int? count;

  /// A short word shown in place of a count.
  final String? label;

  /// What a screen reader hears of it, in the app's words, such as "3 unread"; when null the count or [label] itself, and nothing for a
  /// dot.
  final String? semanticLabel;

  final bool _dot;

  /// Where it stands on [child].
  final GlassBadgePlace place;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  /// What it marks.
  final Widget child;

  String? _words(BuildContext context) => _dot
      ? null
      : switch (count) {
          _ when label != null => label!,
          null || 0 => null,
          final count => RawWidgetsLocalizations.of(
            context,
          ).formatDecimal(count),
        };

  @override
  Widget build(BuildContext context) {
    // In the row of a bar's ··· menu the icon stands alone, as on iOS.
    if (BadgesOff.on(context)) return child;
    final words = _words(context);
    // Without a badge the child stays where it is in the tree: a button keeps its focus, and a press goes on, as a count comes or goes.
    final shows = _dot || words != null;
    // Apple's capsules: 18.33 high, the words 5 in from each end, never narrower than high. A tab's (icon) starts 1.67 before its symbol's
    // end and 6 over its top, which over a tab bar's icon box of 24 is 2.66 in from the box's end (the mean of Apple's three tabs, 0.3 to
    // 4.6 by symbol) and 7.17 over it; it grows to 23.33 high at accessibility size 2 and no further. A toolbar button's (button) ends 2.6
    // past the button and has its middle 6.5 under its top.
    final grows = place == GlassBadgePlace.icon;
    // In a tab bar, which lays its tabs out at one text size, the page's.
    final scaler =
        GlassTabBar.pageTextScalerOf(context) ??
        MediaQuery.textScalerOf(context);
    // With a Mac's sizes the capsule is 15 high, and in a bar, where every key is an icon on a place of its own (a circle of 28 round an icon of 20),
    // it stands on that place's corner, clear of the icon: ours.
    final desk = macSizesAt(context),
        s =
            (desk ? 15 / 18.33 : 1.0) *
            (grows ? clampDouble(scaler.scale(12) / 12, 1, 23.33 / 18.33) : 1);
    final heard = shows ? semanticLabel ?? words : null,
            // On a Mac the count goes into the name. Say it on the badge itself so nothing comes or goes round the child.
            onBadge =
            NameFirst.of(context) ||
            defaultTargetPlatform == TargetPlatform.macOS && !kIsWeb;
    final pill = shows
        ? BadgeSaid(
            words: onBadge ? heard : null,
            child: OverLens(
              child: words == null
                  ? _BadgeDot(scale: s, brightness: brightness)
                  : _BadgePill(words: words, scale: s, brightness: brightness),
            ),
          )
        : null;
    final corner = desk && inGlassBar(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // On a phone or a tablet, round the icon of a bar's button, it stands on the corner of the button's place on the glass.
    if (!grows && !desk) {
      return RawValueSemantics(
        value: onBadge ? null : heard,
        child: _OnPlace(rtl: rtl, children: [child, ?pill]),
      );
    }
    return RawValueSemantics(
      value: onBadge ? null : heard,
      child: Stack(
        clipBehavior: Clip.none,
        // As large as without a badge.
        fit: StackFit.passthrough,
        children: [
          child,
          if (pill != null && grows)
            PositionedDirectional(
              end: corner ? 2.5 : 2.66,
              top: corner ? -11.5 : -7.17,
              child: FractionalTranslation(
                translation: Offset(rtl ? -1 : 1, 0),
                child: pill,
              ),
            )
          else if (pill != null)
            PositionedDirectional(
              end: -2.6,
              top: desk ? -3.5 : 6.5 - 18.33 / 2,
              child: pill,
            ),
        ],
      ),
    );
  }
}

// [children] is what it marks and the badge, where there is one. Under a bar's button (a [RenderBadgeRoom]) the badge stands on the place's
// corner: measured on Apple's, its end 2.7 past the place's and its middle 7 under the glass's top (a count of 3 on a bell at 286 to 325.3, the glass 61.33 to
// 105.33: 310 to 328, 59.33 to 77.33), a longer count growing towards the start. Elsewhere it ends 2.6 past what it marks, its middle 6.5
// under its top.
class _OnPlace extends MultiChildRenderObjectWidget {
  const _OnPlace({required this.rtl, required super.children});

  final bool rtl;

  @override
  _RenderOnPlace createRenderObject(BuildContext context) =>
      _RenderOnPlace(rtl);

  @override
  void updateRenderObject(BuildContext context, _RenderOnPlace renderObject) =>
      renderObject.rtl = rtl;
}

class _OnPlaceData extends ContainerBoxParentData<RenderBox> {}

class _RenderOnPlace extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _OnPlaceData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _OnPlaceData> {
  _RenderOnPlace(this._rtl);

  bool get rtl => _rtl;
  bool _rtl;
  set rtl(bool value) {
    if (value == _rtl) return;
    _rtl = value;
    markNeedsPaint();
  }

  RenderBadgeRoom? _room;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _OnPlaceData) child.parentData = _OnPlaceData();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var up = parent;
    for (var i = 0; i < 40 && up != null && up is! RenderBadgeRoom; i++) {
      up = up.parent;
    }
    _room = up is RenderBadgeRoom ? up : null;
    _room?.add(this);
  }

  @override
  void detach() {
    _room?.remove(this);
    _room = null;
    super.detach();
  }

  @override
  void performLayout() {
    final marked = firstChild!;
    marked.layout(constraints, parentUsesSize: true);
    _badge?.layout(const BoxConstraints(), parentUsesSize: true);
    size = marked.size;
  }

  // Null while there is nothing to show.
  RenderBox? get _badge => childCount > 1 ? lastChild : null;

  // Where the badge stands, in its own coordinates.
  Offset _badgeAt(Size badge) {
    final room = _room;
    if (room != null && room.attached && room.hasSize) {
      final back = Matrix4.tryInvert(getTransformTo(room));
      if (back != null) {
        final at = MatrixUtils.transformPoint(
          back,
          Offset(rtl ? -2.7 : room.size.width + 2.7, 7 - room.edge),
        );
        return Offset(
          rtl ? at.dx : at.dx - badge.width,
          at.dy - badge.height / 2,
        );
      }
    }
    return Offset(
      rtl ? -2.6 : size.width + 2.6 - badge.width,
      6.5 - badge.height / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.paintChild(firstChild!, offset);
    if (_badge case final badge?) {
      context.paintChild(badge, offset + _badgeAt(badge.size));
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      firstChild!.hitTest(result, position: position);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (child == _badge) {
      final at = _badgeAt(child.size);
      transform.translateByDouble(at.dx, at.dy, 0, 1);
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(height);
  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height);
  @override
  double computeMinIntrinsicHeight(double width) =>
      firstChild!.getMinIntrinsicHeight(width);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      firstChild!.getMaxIntrinsicHeight(width);
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      firstChild!.getDistanceToActualBaseline(baseline);
  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      firstChild!.getDryLayout(constraints);
}

/// Marks a part in which a [GlassBadge] shows its child alone: the row of a bar's ··· menu that holds a folded button.
class BadgesOff extends InheritedWidget {
  /// Shows the badges in [child] without their marks.
  const BadgesOff({super.key, required super.child});

  /// Whether the badges at [context] stand without their marks.
  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BadgesOff>() != null;

  @override
  bool updateShouldNotify(BadgesOff oldWidget) => false;
}

// A red dot without words, as UIKit's badge indicator.
class _BadgeDot extends StatelessWidget {
  const _BadgeDot({required this.scale, required this.brightness});

  final double scale;
  final Brightness? brightness;

  // Apple's dot is the capsule of a one-figure count without the figure, on a bar's button and on a tab alike.
  static const across = 18.33;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) => SizedBox.square(
          dimension: across * scale,
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: _redUnderWhite.at(dark, strong),
              shape: const CircleBorder(),
            ),
          ),
        ),
      ),
    ),
  );
}

/// What [badge] shows without what it marks, [scale] times as large as on an iPhone: at the end of a tab's name in a strip, which leaves out
/// its icon. Within a [NameFirst] it is heard after the name. It lies over the lens while it is [whole], not while its tab comes or goes with a page.
@internal
class BadgeAlone extends StatelessWidget {
  /// Shows [badge] alone.
  const BadgeAlone({
    super.key,
    required this.badge,
    this.scale = 1,
    this.whole = true,
  });

  /// The badge.
  final GlassBadge badge;

  /// How large it is.
  final double scale;

  /// Whether all of its tab is there.
  final bool whole;

  @override
  Widget build(BuildContext context) {
    final words = badge._words(context);
    if (!badge._dot && words == null) return const SizedBox.shrink();
    final shown = words == null
        ? _BadgeDot(scale: scale, brightness: badge.brightness)
        : _BadgePill(words: words, scale: scale, brightness: badge.brightness);
    return BadgeSaid(
      words: badge.semanticLabel ?? words,
      child: whole ? OverLens(child: shown) : shown,
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.words,
    required this.scale,
    required this.brightness,
  });

  final String words;
  final double scale;
  final Brightness? brightness;

  @override
  // It only marks what it stands on: a tap on it is that part's.
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: TonesChange(
        brightness: brightness,
        builder: (context, dark, strong) => ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 18.33 * scale,
            minHeight: 18.33 * scale,
            maxHeight: 18.33 * scale,
          ),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: _redUnderWhite.at(dark, strong),
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5 * scale),
              child: Center(
                widthFactor: 1,
                child: Text(
                  words,
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    fontSize: 12 * scale,
                    height: 1,
                    leadingDistribution: TextLeadingDistribution.even,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFFFFFFFF),
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The words of [GlassEmptyState.search], where they aren't the ones it has in the app's language.
///
/// ```dart
/// GlassEmptyState.search(
///   text: query,
///   words: GlassEmptyStateWords(noResultsFor: (text) => 'No trips to $text', checkSpelling: 'Try another place.'),
/// )
/// ```
class GlassEmptyStateWords {
  /// Each is the app's language's when null.
  const GlassEmptyStateWords({
    this.noResults,
    this.noResultsFor,
    this.checkSpelling,
  });

  /// The title when nothing was searched for.
  final String? noResults;

  /// The title for what was searched for.
  final String Function(String text)? noResultsFor;

  /// The description under the title.
  final String? checkSpelling;
}

// What a search that found nothing says: its title for [text], what was searched for, or its description where that is null.
class _SearchWords extends StatelessWidget {
  const _SearchWords(this.words, {this.text});

  final GlassEmptyStateWords words;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final own = BuiltInWords.of(context);
    return Text(switch (text) {
      null => words.checkSpelling ?? own.checkSpelling,
      '' =>
        words.noResults ??
            own.noResults ??
            RawWidgetsLocalizations.of(context).noResultsLabel,
      final text => (words.noResultsFor ?? own.noResultsFor)(text),
    });
  }
}

/// What a screen or a list shows when it has nothing to show, as SwiftUI's ContentUnavailableView: a large grey [icon], a [title] in bold,
/// a [description] in grey and [actions] under them, all in the middle of the room it is given.
///
/// ```dart
/// GlassEmptyState(
///   icon: const Icon(Symbols.luggage),
///   title: const Text('No Trips'),
///   description: const Text('Trips you plan will show here.'),
///   actions: [GlassEmptyStateAction(label: 'Plan a Trip', onPressed: plan)],
/// )
/// ```
class GlassEmptyState extends StatelessWidget {
  /// Creates it.
  const GlassEmptyState({
    super.key,
    this.icon,
    required this.title,
    this.description,
    this.actions = const [],
    this.brightness,
  }) : _search = false;

  /// Apple's for a search that found nothing: a magnifying glass, "No Results for “[text]”" (or "No Results" when [text] is empty) and
  /// "Check the spelling or try a new search." in smaller words, in the app's language, as ContentUnavailableView.search.
  GlassEmptyState.search({
    super.key,
    String text = '',
    GlassEmptyStateWords words = const GlassEmptyStateWords(),
    this.actions = const [],
    this.brightness,
  }) : icon = const _Magnifier(),
       title = _SearchWords(words, text: text),
       description = _SearchWords(words),
       _search = true;

  /// A picture over the title, drawn 48 points large in grey: an [Icon], mostly.
  final Widget? icon;

  /// What is missing, in bold.
  final Widget title;

  /// More about it, or what to do, in grey.
  final Widget? description;

  /// What can be done about it, under the words, one under the other: [GlassEmptyStateAction]s, mostly.
  final List<Widget> actions;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  final bool _search;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        desk = macSizesAt(context),
        body = MediaQuery.textScalerOf(context).scale(sizes.body);
    // Apple's: the title 20 points bold, the description 20 in grey (both title 3), an action's words 15 in the accent colour
    // (subheadline), all in the middle of the room (a search's a little over it). Title 3 grows less than body text, and the picture a
    // little less again: 1.67 times at accessibility size 2 where the title is 1.75 times.
    // A Mac's title 3 is 15 on 20, and all of it grows as its text does.
    final (title, act) = desk ? (15.0, sizes.body) : (20.0, sizes.second);
    final scaler = desk ? TextScaler.linear(body / sizes.body) : _Title3(body),
        acts = desk ? scaler : _Subheadline(body),
        size = scaler.scale(title),
        grow = size / title,
        picture = math.pow(grow, .9).toDouble(),
        // The gaps and the picture beside a phone's.
        less = desk
            ? title / 20
            : 1.0;
    final macWords = TextStyle(
      fontSize: title,
      height: 20 / 15,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
    );
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) => Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: sizes.inset),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon case final icon?) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: 48 * less * picture,
                    color: _second.at(dark, strong),
                  ),
                  child: icon,
                ),
                SizedBox(height: less * (_iconGap + (grow - 1) * 3)),
              ],
              MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: scaler),
                child: DefaultTextStyle.merge(
                  textAlign: TextAlign.center,
                  style: (desk ? macWords : _lines(title, size)).copyWith(
                    fontWeight: FontWeight.w700,
                    color: pageInk(context).at(dark, strong),
                  ),
                  child: _PushOut(this.title),
                ),
              ),
              if (description case final description?) ...[
                SizedBox(height: less * (_wordsGap + (grow - 1) * 3.5)),
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: scaler),
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    style: (desk ? macWords : _paragraph(size)).copyWith(
                      color: _second.at(dark, strong),
                    ),
                    child: _PushOut(description),
                  ),
                ),
              ],
              if (actions.isNotEmpty) ...[
                SizedBox(height: less * (_actionGap + (grow - 1) * 4.5)),
                MediaQuery(
                  data: MediaQuery.of(context).copyWith(textScaler: acts),
                  child: DefaultTextStyle.merge(
                    textAlign: TextAlign.center,
                    style: _lines(
                      act,
                      acts.scale(act),
                      desk: desk,
                    ).copyWith(color: accentTone(context, dark, strong)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: actions,
                    ),
                  ),
                ),
              ],
              if (_search) SizedBox(height: less * _searchLift),
            ],
          ),
        ),
      ),
    );
  }

  // Apple's ink: the picture's foot 26.67 over the title's top, the title's baseline 27 over the description's, the description's 52.33
  // over the action's top; its search stands _searchLift / 2 over the middle. The gaps grow a little with the text (at accessibility
  // sizes 2 and 5 the picture's foot 34 and 40 over the title, the description's last line 72.3 and 94 over the action), the room
  // between the lines more.
  static const _iconGap = 15.67,
      _wordsGap = 2.0,
      _actionGap = 22.67,
      _searchLift = 32.0;
}

/// Words that run [onPressed] when tapped, in the accent colour and without glass, as the actions of Apple's ContentUnavailableView:
/// fainter while held, grey when [onPressed] is null.
///
/// ```dart
/// GlassEmptyStateAction(label: 'Clear Filters', onPressed: clearFilters)
/// ```
class GlassEmptyStateAction extends StatefulWidget {
  /// Creates it.
  const GlassEmptyStateAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
  });

  /// The words.
  final String label;

  /// What a tap, Enter or Space does; null: it can't be used.
  final VoidCallback? onPressed;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  @override
  State<GlassEmptyStateAction> createState() => _GlassEmptyStateActionState();
}

class _GlassEmptyStateActionState extends State<GlassEmptyStateAction> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: widget.onPressed,
    semanticLabel: widget.semanticLabel,
    onStatesChanged: (states) {
      final focused = states.contains(WidgetState.focused);
      if (focused != _focused) setState(() => _focused = focused);
    },
    builder: (context, states, _) {
      final off = widget.onPressed == null,
          held = states.contains(WidgetState.pressed);
      return Ring(
        shown: _focused,
        shape: const GlassShape.rounded(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: off
              ? TonesChange(
                  brightness: null,
                  builder: (context, dark, strong) => Text(
                    widget.label,
                    style: TextStyle(color: _third.at(dark, strong)),
                  ),
                )
              : Strength(strength: held ? .3 : 1, child: Text(widget.label)),
        ),
      );
    },
  );
}

// iOS's line breaking keeps two words or more on a paragraph's last line ("Trips you plan will / show here.", not "Trips you plan will
// show / here."): when Flutter's would leave one word alone there, the words are laid out a little narrower until another word goes down
// with it. Only for a plain [Text]; anything else is shown as it is.
class _PushOut extends StatelessWidget {
  const _PushOut(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = child;
    final words = text is Text ? text.data : null;
    if (text is! Text || words == null || !words.trim().contains(' ')) {
      return child;
    }
    return LayoutBuilder(
      builder: (context, box) {
        if (!box.hasBoundedWidth) return child;
        Fonts.follow(context);
        final paint = TextPainter(
          text: TextSpan(
            text: words,
            style: DefaultTextStyle.of(context).style.merge(text.style),
          ),
          textDirection: Directionality.of(context),
          textScaler: text.textScaler ?? MediaQuery.textScalerOf(context),
          textAlign: TextAlign.center,
        );
        bool alone(double width) {
          paint.layout(maxWidth: width);
          final last = paint.getLineBoundary(
            TextPosition(offset: words.trimRight().length),
          );
          return last.start > 0 &&
              !words.substring(last.start, last.end).trim().contains(' ');
        }

        var width = box.maxWidth;
        if (alone(width)) {
          final lines = paint.computeLineMetrics().length;
          // Narrower by 4 points at a time, as long as no line is added.
          for (var w = width - 4; w > 40; w -= 4) {
            final still = alone(w);
            if (paint.computeLineMetrics().length > lines) break;
            if (!still) {
              width = w;
              break;
            }
          }
        }
        paint.dispose();
        return width == box.maxWidth
            ? child
            : SizedBox(width: width, child: child);
      },
    );
  }
}

// ContentUnavailableView.search's magnifying glass, in a box of the icon size (48): a ring 31 across and a handle at 45 degrees, as
// Apple's (the ring's middle 3.6 left and 3.7 up from the middle of the ink, 13.9 across its stroke of 3.2, the handle 3.6 thick to
// 17.2 right and 17.3 down).
class _Magnifier extends StatelessWidget {
  const _Magnifier();

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 48),
      painter: _MagnifierPainter(theme.color ?? const Color(0xFF8A8A8E)),
    );
  }
}

class _MagnifierPainter extends CustomPainter {
  _MagnifierPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 48, c = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(
      c + const Offset(-3.6, -3.7) * k,
      13.9 * k,
      paint..strokeWidth = 3.2 * k,
    );
    canvas.drawLine(
      c + const Offset(6.2, 6.1) * k,
      c + const Offset(17.2, 17.3) * k,
      paint..strokeWidth = 3.6 * k,
    );
  }

  @override
  bool shouldRepaint(_MagnifierPainter old) => old.color != color;
}

/// A row of a [GlassTree] in a list: a [GlassListRow]'s layout and look, set in by [depth] steps of a list's inset, with the disclosure's
/// chevron at its end where it has rows under it, turning down as it opens. Its picture takes the accent, white on the accent. Not exported.
class TreeListRow extends StatefulWidget {
  /// Creates it.
  const TreeListRow({
    super.key,
    required this.first,
    required this.last,
    required this.depth,
    required this.title,
    this.leading,
    this.open,
    this.selected = false,
    this.ruled = true,
    this.states = const {},
    this.brightness,
  });

  /// Whether a separator runs under it: none over the chosen row, as none runs beside it.
  final bool ruled;

  /// Whether it is the tree's first row, and its last.
  final bool first, last;

  /// How deep it is, 0 at the top.
  final int depth;

  /// Its words.
  final Widget title;

  /// A picture before its words.
  final Widget? leading;

  /// Whether its rows show; null: it has none.
  final bool? open;

  /// Whether it is chosen.
  final bool selected;

  /// As its button gives them: pressed and focused.
  final Set<WidgetState> states;

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  State<TreeListRow> createState() => _TreeListRowState();
}

class _TreeListRowState extends State<TreeListRow>
    with TickerProviderStateMixin {
  late final _held = AnimationController(
    vsync: this,
    value: widget.states.contains(WidgetState.pressed) ? 1 : 0,
  );
  late final _turn = AnimationController(
    vsync: this,
    value: widget.open ?? false ? 1 : 0,
  );

  @override
  void dispose() {
    _held.dispose();
    _turn.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(TreeListRow old) {
    super.didUpdateWidget(old);
    final still = Moves.of(context) == Moves.none;
    // As a list's row: grey at once under a finger, back on Apple's spring.
    if (widget.states.contains(WidgetState.pressed)) {
      _held.value = 1;
    } else if (_held.value > 0 && !_held.isAnimating) {
      if (still) {
        _held.value = 0;
      } else {
        _held.animateWith(
          SpringSimulation(
            _GlassListRowState._fade,
            _held.value,
            0,
            0,
            tolerance: const Tolerance(distance: .002, velocity: .02),
          ),
        );
      }
    }
    // The chevron turns as a disclosure's does.
    final open = widget.open ?? false;
    if (open == (old.open ?? false)) return;
    if (still) {
      _turn.value = open ? 1 : 0;
    } else {
      _turn.animateWith(
        SpringSimulation(
          SpringDescription(
            mass: 1,
            stiffness: foldStiffness,
            damping: 2 * math.sqrt(foldStiffness),
          ),
          _turn.value,
          open ? 1 : 0,
          _turn.velocity,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // An iPhone's list keeps the chosen node grey; an iPad's lays it on the accent.
    final outer = _Place.of(context),
        grey = MediaQuery.sizeOf(context).shortestSide < 600,
        lit = widget.selected && !grey && GlassSplitView.activeOf(context),
        leading = widget.leading;
    return _Place(
      column: outer.column,
      first: outer.first && widget.first,
      last: outer.last && widget.last,
      indent: outer.indent + widget.depth * Sizes.of(context).inset,
      rule: widget.last
          ? outer.rule
          : widget.ruled
          ? 1
          : 0,
      child: _Row(
        leading: leading == null
            ? null
            : TonesChange(
                brightness: widget.brightness,
                builder: (context, dark, strong) => IconTheme.merge(
                  data: IconThemeData(
                    color: lit ? _white : accentTone(context, dark, strong),
                  ),
                  child: leading,
                ),
              ),
        title: widget.title,
        turn: widget.open == null ? null : _turn,
        held: _held,
        selected: widget.selected,
        choice: grey ? _Choice.grey : _Choice.list,
        focused: widget.states.contains(WidgetState.focused),
        brightness: widget.brightness,
      ),
    );
  }
}

// How a row shows that it is chosen: as UIKit's list, on the accent where the column is in use and grey in the others; grey wherever it is,
// as an iPhone's list keeps it.
enum _Choice { list, grey }
