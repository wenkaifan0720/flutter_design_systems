import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'built_in_words.dart';
import 'card_shape.dart';
import 'check_mark.dart';
import 'faint.dart';
import 'fields.dart' show firstLetterWay;
import 'glass.dart';
import 'margin.dart';
import 'bar.dart' show ColumnRows, inGlassBar;
import 'fonts.dart';
import 'nav.dart' show GlassSplitView, columnIdle, columnRule;
import 'on_glass.dart';
import 'ring.dart';
import 'row_exit.dart';
import 'run.dart';
import 'sizes.dart';
import 'tab_bar.dart' show GlassTabBar;
import 'thumb.dart';
import 'tone.dart';
import 'tones.dart';

// Apple's inset grouped list, as iOS 26 draws it (every number is measured on Apple's).

// The card: white, #1C1C1E in the dark, #242426 in the dark with more contrast.
const _card = Tones(
  Color(0xFFFFFFFF),
  Color(0xFF1C1C1E),
  Color(0xFFFFFFFF),
  Color(0xFF242426),
);

// Separators: one point, opaque.
const _rule = Tones(
  Color(0xFFE8E8E8),
  Color(0xFF38383B),
  Color(0xFFE8E8E8),
  Color(0xFF3C3C3F),
);

// A row held down: at once, and back on a spring of 0.28 s when let go.
const _held = Tones(
  Color(0xFFD1D1D6),
  Color(0xFF3A3A3C),
  Color(0xFFBEBEC3),
  Color(0xFF343438),
);

const _ink = Tones(
  Color(0xFF000000),
  Color(0xFFFFFFFF),
  Color(0xFF000000),
  Color(0xFFFFFFFF),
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
// With more contrast, darker in the light and lighter in the dark: 4.5:1 at the least on a row.
const _half = Tones(
  Color(0x80000000),
  Color(0x80FFFFFF),
  Color(0xB3000000),
  Color(0xB3FFFFFF),
);

// On a column of glass (see OnGlass) what is in grey takes a tone, a step from the glass under it; on a card, the grey.
TextStyle _grey(
  BuildContext context,
  GlassTextTone tone,
  Color grey,
  double dark,
  double strong,
) => OnGlass.of(context)
    ? glassTextStyle(tone, dark, strong)
    : TextStyle(color: grey);

const _red = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFFF6165),
);

// Under white words (a badge's): with more contrast Apple's darker red of the light in the dark too, which holds them at 4.5:1.
const _redUnderWhite = Tones(
  Color(0xFFFF383C),
  Color(0xFFFF4245),
  Color(0xFFE9152D),
  Color(0xFFE9152D),
);

// Apple's line pitch for SwiftUI's text: 22 points at 17, 34.5 at 28, 62.5 at 53.
double _line(double size) => 1.12 * size + 3.1;

// Words of [size] points, scaled to [scaled], whose lines stand as far apart as Apple's: on a Mac [size] and 3 more (13 on 16, 11 on 14).
TextStyle _lines(double size, double scaled, {bool desk = false}) => TextStyle(
  fontSize: size,
  height: desk ? (size + 3) / size : _line(scaled) / scaled,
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

/// An inset grouped list, as iOS draws SwiftUI's List: [GlassListSection]s one under another on the grouped page colour, scrolling.
///
/// The list keeps clear of the system's bars (the [MediaQuery]'s padding), as a [ListView] does. With [background] false the page shows
/// through, as SwiftUI's `.scrollContentBackground(.hidden)` lets a picture show behind the cards.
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
    this.background = true,
    this.controller,
    this.padding,
    this.brightness,
  });

  /// The sections.
  final List<Widget> children;

  /// Whether it paints the grouped page colour under the cards.
  final bool background;

  /// Scrolls it from outside.
  final ScrollController? controller;

  /// Room round the sections; the system bars' when null.
  final EdgeInsetsGeometry? padding;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final list = ListView(
      controller: controller,
      padding: padding,
      children: children,
    );
    if (!background) return list;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) =>
          ColoredBox(color: _page.at(dark, strong), child: list),
    );
  }
}

/// A group of rows on a card of the page, as iOS's inset grouped list draws a section: a header above the card, words under it.
///
/// The rows ([GlassListRow], [GlassDisclosure], or any widget) lie one under another, a separator between two of them; a row that is held
/// down turns grey. Sections follow each other in a scroll view on the grouped page (`Color(0xFFF2F2F7)`, black in the dark), as in
/// `ListView(children: [GlassListSection(...), GlassListSection(...)])`.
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
    this.margin,
    this.brightness,
  }) : _onCard = true;

  /// Creates a section whose [children] lie on the page itself with no card, as iPadOS draws a list in the middle column of a
  /// [GlassSplitView]: hairlines between them, and a row that is [GlassListRow.selected] on a rounded card of its own. For rows that fold
  /// under a [GlassDisclosure] or stand under headers; a [GlassColumnList] is simpler where they do neither.
  const GlassListSection.column({
    super.key,
    this.header,
    this.footer,
    required this.children,
    this.margin,
    this.brightness,
  }) : _onCard = false;

  final bool _onCard;

  /// A short title above the rows, in semibold grey; a screen reader hears it as a heading.
  final Widget? header;

  /// Words under the rows, in small grey.
  final Widget? footer;

  /// The rows.
  final List<Widget> children;

  /// The room beside the rows. When null, [marginOf] beside a card, and in a column 16 points on each side or, where its rows stand as a
  /// Mac's, 10. Within a page that has its own room, less.
  final EdgeInsetsGeometry? margin;

  /// Light or dark; the platform's when null.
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
        edge = column?.words ?? Sizes.of(context).inset;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        return Padding(
          padding:
              margin ??
              (column == null
                  ? GlassListSection.marginOf(context)
                  : EdgeInsets.symmetric(horizontal: column.inset)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              // Whatever lies in its rows lies as it does in a list: a menu picker there opens over itself, stacked under its name or not.
              RowEnd(
                child: _Card(
                  column: column,
                  color: column != null
                      ? null
                      : OnGlass.of(context)
                      ? OnGlass.card.at(dark, strong)
                      : OnSheet.of(context)
                      ? OnSheet.cardOf(context, dark, strong)
                      : _card.at(dark, strong),
                  children: children,
                ),
              ),
              if (footer case final footer?)
                _Footer(edge: edge, dark: dark, strong: strong, child: footer)
              else if (_onCard)
                SizedBox(height: _cardGap(context)),
            ],
          ),
        );
      },
    );
  }
}

/// A [GlassListSection] whose rows the reader puts in order, as SwiftUI's List with `onMove`: each row has a grabber of three lines at its
/// end to drag it by, a finger that rests on a row lifts it too, and Alt with the up or down arrow moves the row the keyboard is in.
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

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context);
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        final card = (OnGlass.of(context)
            ? OnGlass.card.at(dark, strong)
            : (OnSheet.of(context)
                  ? OnSheet.cardOf(context, dark, strong)
                  : _card.at(dark, strong)));
        final corners = BorderRadius.circular(sizes.corner);
        return Padding(
          padding: margin ?? GlassListSection.marginOf(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (header case final header?)
                _Header(
                  edge: sizes.inset,
                  dark: dark,
                  strong: strong,
                  child: header,
                )
              else
                SizedBox(height: _cardGap(context)),
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: card,
                  shape: CardShape.border(corners),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(shape: CardShape.border(corners)),
                  child: _Noted(
                    places: items.length,
                    builder: (context, notes) => RawReorderableList<T>(
                      items: items,
                      onReorder: onReorder,
                      labelOf: labelOf,
                      keyOf: keyOf,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      proxyDecorator: (child, index, animation) => _Lifted(
                        animation: animation,
                        color: Color.lerp(
                          card,
                          const Color(0xFF000000),
                          .21 * dark,
                        )!,
                        child: child,
                      ),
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
                              label:
                                  grabberLabel ??
                                  BuiltInWords.of(context).reorder,
                              focused: states.contains(WidgetState.focused),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (footer case final footer?)
                _Footer(
                  edge: sizes.inset,
                  dark: dark,
                  strong: strong,
                  child: footer,
                )
              else
                SizedBox(height: _cardGap(context)),
            ],
          ),
        );
      },
    );
  }
}

// The three lines at the end of a row that drag it: the tertiary grey, 18 points wide at the usual size of text, in a 44-point square.
class _Grabber extends StatelessWidget {
  const _Grabber({required this.label, required this.focused});

  final String label;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        s = MediaQuery.textScalerOf(context).scale(sizes.body),
        side = math.max(sizes.checkRoom, s * 1.6);
    // As on iPhone, the lines end 21.7 points from the card's edge, inside the row's end margin, so the grabber stands 9.8 points out of it.
    // On a Mac they end where the row's words do.
    final out = GlassSizes.isDesktopOf(context) ? 4.0 : 9.8;
    return Transform.translate(
      offset: Offset(
        Directionality.of(context) == TextDirection.rtl ? -out : out,
        0,
      ),
      child: Semantics(
        label: label,
        child: TonesChange(
          brightness: null,
          builder: (context, dark, strong) => Ring(
            shown: focused,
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
        context.dependOnInheritedWidgetOfExactType<_LiftedMark>() != null;
    return _Place(
      first: first || lifted,
      last: last || lifted,
      note: lifted ? null : note,
      next: lifted ? null : next,
      child: child,
    );
  }
}

class _LiftedMark extends InheritedWidget {
  const _LiftedMark({required super.child});

  @override
  bool updateShouldNotify(_LiftedMark old) => false;
}

// A row as it is dragged, as measured on iPhone: on the card's colour (a fifth darker in dark), square, grown 3.4 % about its grabber,
// where the finger holds it, its words at 81 %, over a wide soft shadow and a close one, which come as it lifts.
class _Lifted extends StatelessWidget {
  const _Lifted({
    required this.animation,
    required this.color,
    required this.child,
  });

  final Animation<double> animation;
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
            scale: 1 + .034 * t,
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

/// Around a list's rows and what stands at the end of a [GlassListRow], so that a part there can lie as it does in a row: a [GlassMenuPicker]
/// opens its menu over itself there, as iPhone's does in a list (at a row's end, or under its name at the larger text sizes), and under its
/// words standing alone on a page.
// Measured on an iPhone at accessibility size 2.
class RowEnd extends InheritedWidget {
  /// Marks [child] as in a row.
  const RowEnd({super.key, required super.child});

  /// Whether [context] is in a list's row or at the end of a [GlassListRow].
  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RowEnd>() != null;

  @override
  bool updateShouldNotify(RowEnd old) => false;
}

// The words over a section and under it: its rows' [edge] in.
class _Header extends StatelessWidget {
  const _Header({
    required this.edge,
    this.onCard = true,
    required this.dark,
    required this.strong,
    required this.child,
  });

  final double edge, dark, strong;
  final bool onCard;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
        body = MediaQuery.textScalerOf(context).scale(sizes.body),
        lift = clampDouble(.1 * (body - 17), 0, 1.67);
    // Apple's: the header's line 9.4 points under what is above it, 8.9 over the card; at the larger sizes up to 1.7 points of the first go
    // to the second. In a column 39 over the line and 17.5 under it. A Mac's stands 24 under the card above it, 8 over its own: ours.
    final (above, under) = switch ((desk, onCard)) {
      (true, true) => (_deskGap + 4, 8.0),
      (true, false) => (20.0, 6.0),
      (false, true) => (
        9.35 + .08 * (body - 17) - lift,
        8.9 + .015 * (body - 17) + lift,
      ),
      (false, false) => (39.0, 17.5),
    };
    final words = _lines(sizes.body, body, desk: desk);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(edge, above, edge, under),
      child: Semantics(
        header: true,
        child: DefaultTextStyle.merge(
          // A Mac's Headline: bold, in the ink.
          style: desk
              ? words.copyWith(
                  fontWeight: FontWeight.w700,
                  color: _ink.at(dark, strong),
                )
              : words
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
        ),
      ),
    );
  }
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
        desk = GlassSizes.isDesktopOf(context),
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
        child: _Own(child),
      ),
    );
  }
}

// The room over a card without a header and under one without a footer: Apple's 17.5 on a phone, and half of a Mac page's 20 between two.
const _deskGap = 10.0;
double _cardGap(BuildContext context) =>
    GlassSizes.isDesktopOf(context) ? _deskGap : 17.5;

// Where a row stands on its card, or in a list's [column]: whether it is the first or the last, how far its words are set in
// (a disclosure's rows), and how strong the separator under it is: none under a card's last, and between while the rows after it come or go.
class _Place extends InheritedWidget {
  const _Place({
    required this.first,
    required this.last,
    this.column,
    this.indent = 0,
    double? rule,
    this.note,
    this.next,
    required super.child,
  }) : rule = rule ?? (last && column == null ? 0.0 : 1.0);

  final bool first, last;

  // How its rows stand in a column; null on a card.
  final ColumnRows? column;
  final double indent, rule;

  // What its row tells, and the row after it.
  final _RowNote? note, next;

  bool get onCard => column == null;

  // How far a row's words stand in from its sides.
  double edge(BuildContext context) => column?.words ?? Sizes.of(context).inset;

  // The separators' colour: on a column of glass a tint of the card; on a grouped sheet's glass a tint too, turning into the opaque line as
  // the card turns opaque.
  Color rules(BuildContext context, double dark, double strong) => !onCard
      ? columnRule.at(dark, strong)
      : OnGlass.of(context)
      ? OnGlass.rule.at(dark, strong)
      : OnSheet.overGlass(
          context,
          OnSheet.rule.at(dark, strong),
          _rule.at(dark, strong),
        );

  static _Place of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Place>() ??
      const _Place(first: true, last: true, child: SizedBox());

  // The outline of the row: the card's round corners where it has them, and in a column corners of its own.
  GlassShape shape(BuildContext context) {
    final corner = Sizes.of(context).corner;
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
      old.note != note ||
      old.next != next;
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
}

class _Card extends StatefulWidget {
  const _Card({
    required this.color,
    required this.column,
    required this.children,
  });

  // None in a column's list, whose rows lie on the page.
  final Color? color;
  final ColumnRows? column;
  final List<Widget> children;

  @override
  State<_Card> createState() => _CardState();
}

// A row of the card: one that stands, comes or goes.
class _Entry {
  _Entry(this.widget);

  Widget widget;
  final note = _RowNote();

  // How much of it shows, from 0 to 1, while it comes or goes; null while it stands.
  AnimationController? motion;
  bool going = false, faded = true;

  // Its place on the card, kept as it was when it began to go.
  bool first = false, last = false;
  double rule = 1;

  Key? get key => widget.key;
  double get shown => motion?.value ?? 1;
  bool get coming => !going && motion != null;
}

// Apple's, iOS 27.2. A row taken out stays where it was and fades, its own slice of the card with it, while
// the rows after it slide up over it; a row put in fades in under them as they slide down. One critically damped spring for both, 20.8 to
// 21.2 a second over seven takes (rms .04 to .19 pt); the row's opacity is the share of the way still to go (in), or gone (out), within a
// frame. After a destructive swipe action (full or tapped) 22.9 and 23.0 a second, and the row is not faded: the red action stays whole
// until covered. The corners next to a first or last row that comes or goes grow or shrink with it (26 points times the share, within .3
// pt), and so does the separator over a last one. The same with Reduce Motion; at once only when nothing may move, and for a row with no
// key to tell whether it went or came.
class _CardState extends State<_Card> with TickerProviderStateMixin {
  static final _spring = spring(300, 0), _swept = spring(274, 0);

  late List<_Entry> _entries = [for (final c in widget.children) _Entry(c)];
  List<Widget>? _was;

  @override
  void dispose() {
    for (final e in _entries) {
      e.motion?.dispose();
    }
    super.dispose();
  }

  AnimationController _motion(_Entry e, double from) =>
      e.motion ??= AnimationController(vsync: this, value: from)
        ..addListener(() => setState(() {}));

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
            if (going) _entries.remove(e);
            e.motion?.dispose();
            e.motion = null;
          });
        });
  }

  void _merge(List<Widget> children, bool moving) {
    final keys = [for (final c in children) ?c.key];
    if (!moving || keys.toSet().length != keys.length) {
      // By place, as a column matches its children; those still going are gone at once.
      final standing = <_Entry>[];
      for (final e in _entries) {
        if (e.going || standing.length >= children.length) {
          e.motion?.dispose();
        } else {
          standing.add(e);
        }
      }
      _entries = [
        for (var i = 0; i < children.length; i++)
          i < standing.length ? standing[i] : _Entry(children[i]),
      ];
      for (var i = 0; i < children.length; i++) {
        _entries[i]
          ..widget = children[i]
          ..motion?.dispose()
          ..motion = null;
      }
      return;
    }
    // Rows with keys are found by them. Those without are taken in their order among the others without, and come and go at once.
    final wanted = keys.toSet(),
        byKey = {for (final e in _entries) ?e.key: e},
        after = <_Entry?, List<_Entry>>{};
    final loose = _entries
        .where((e) => e.key == null)
        .take(children.where((c) => c.key == null).length)
        .toList();
    // A row that goes stays after the row it followed.
    _Entry? anchor;
    for (final e in _entries) {
      if (e.key == null ? loose.contains(e) : wanted.contains(e.key)) {
        anchor = e;
        continue;
      }
      if (e.key == null) {
        e.motion?.dispose();
        continue;
      }
      if (!e.going) {
        e
          ..going = true
          ..faded = !e.note.swiped;
        _motion(e, 1);
        _run(e, 0);
      }
      (after[anchor] ??= []).add(e);
    }
    final next = <_Entry>[...?after[null]];
    var free = 0;
    for (final c in children) {
      var e = c.key == null
          ? (free < loose.length ? loose[free++] : _Entry(c))
          : byKey[c.key];
      if (e == null) {
        e = _Entry(c);
        _motion(e, 0);
        _run(e, 1);
      } else if (e.going) {
        // Back before it was gone: it comes again from where it is.
        e.going = false;
        _run(e, 1);
      }
      e
        ..widget = c
        ..note.swiped = false;
      next.add(e);
      next.addAll(after[e] ?? const []);
    }
    _entries = next;
  }

  @override
  Widget build(BuildContext context) {
    if (!identical(widget.children, _was)) {
      if (_was != null) {
        _merge(widget.children, Moves.of(context) != Moves.none);
      }
      _was = widget.children;
    }
    final n = _entries.length,
        color = widget.color,
        radius = Sizes.of(context).corner,
        live = Iterable<int>.generate(n)
            .where((i) => !_entries[i].going)
            .toList();
    final onCard = widget.column == null;
    // The separator under a row: whole when a row that stands follows it, none under a card's last, as strong as the rows after it show
    // while they come or go.
    double rule(int i) {
      if (!onCard) return 1;
      var strength = 0.0;
      for (var j = i + 1; j < n; j++) {
        final e = _entries[j];
        if (!e.going && e.motion == null) return 1;
        strength = math.max(strength, e.shown);
      }
      return strength;
    }

    return _CardBody(
      color: color,
      radius: radius,
      children: [
        for (var i = 0; i < n; i++)
          if (_entries[i] case final e)
            _Slot(
              key: ObjectKey(e),
              shown: e.shown,
              going: e.going,
              coming: e.coming,
              faded: e.faded,
              note: e.note,
              child: _Place(
                column: widget.column,
                first: e.going ? e.first : (e.first = live.first == i),
                last: e.going ? e.last : (e.last = live.last == i),
                rule: e.going ? e.rule : (e.rule = rule(i)),
                note: e.note,
                next: i + 1 < n ? _entries[i + 1].note : null,
                child: RowExit(
                  exit: e.note,
                  ground: color == null
                      ? null
                      : (
                          color: color,
                          top: e.first ? radius : 0.0,
                          bottom: e.last ? radius : 0.0,
                        ),
                  child: IgnorePointer(
                    ignoring: e.going,
                    child: ExcludeSemantics(
                      excluding: e.going,
                      child: _Ruled(child: e.widget),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

// The card and its rows, one under another on the card's colour. While rows come or go, each of them is drawn first, at its place and
// whole height with its own slice of the card, as strong as it shows; the rows after it take only that share of its height, so they lie
// over the rest of it. The card's corners next to it grow or shrink with it. In a column's list ([color] null) nothing would cover the rest
// of it, so it is cut off there.
class _CardBody extends MultiChildRenderObjectWidget {
  const _CardBody({
    required this.color,
    required this.radius,
    required super.children,
  });

  final Color? color;
  final double radius;

  @override
  _RenderCardBody createRenderObject(BuildContext context) =>
      _RenderCardBody(color, radius, Directionality.maybeOf(context));

  @override
  void updateRenderObject(BuildContext context, _RenderCardBody renderObject) =>
      renderObject
        ..color = color
        ..radius = radius
        ..way = Directionality.maybeOf(context);
}

class _SlotData extends ContainerBoxParentData<RenderBox> {
  double shown = 1;
  bool going = false, coming = false, faded = true;
  RowExitNote? note;

  // Swiped aside: the page shows in its place, not the card.
  bool get aside => note?.aside != null;
  bool get passing => going || coming;

  // How strong it and its slice of the card are drawn.
  double get strength => going && !faded ? 1 : shown;
}

class _Slot extends ParentDataWidget<_SlotData> {
  const _Slot({
    super.key,
    required this.shown,
    required this.going,
    required this.coming,
    required this.faded,
    required this.note,
    required super.child,
  });

  final double shown;
  final bool going, coming, faded;
  final RowExitNote note;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _SlotData;
    final card = renderObject.parent;
    if (data.note != note && card is _RenderCardBody) {
      card._follow(data, note);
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
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _CardBody;
}

class _RenderCardBody extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotData> {
  _RenderCardBody(this._color, this._radius, this._way);

  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  Color? _color;
  set color(Color? value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  TextDirection? _way;
  set way(TextDirection? value) {
    if (value == _way) return;
    _way = value;
    markNeedsPaint();
  }

  final _fades = <RenderBox, LayerHandle<OpacityLayer>>{};

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotData) child.parentData = _SlotData();
  }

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
    for (final child in getChildrenAsList()) {
      (child.parentData! as _SlotData).note?.addListener(markNeedsPaint);
    }
  }

  @override
  void detach() {
    super.detach();
    for (final child in getChildrenAsList()) {
      (child.parentData! as _SlotData).note?.removeListener(markNeedsPaint);
    }
  }

  @override
  void dropChild(RenderObject child) {
    _follow(child.parentData! as _SlotData, null);
    super.dropChild(child);
  }

  double _height(double Function(RenderBox child) of) {
    var height = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final data = child.parentData! as _SlotData;
      height += of(child) * (data.passing ? data.shown : 1);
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
      final data = child.parentData! as _SlotData;
      child.layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
      data.offset = Offset(0, y);
      y += child.size.height * (data.passing ? data.shown : 1);
    }
    size = constraints.constrain(Size(width, y));
  }

  void _slice(
    Canvas canvas,
    Rect rect,
    double top,
    double bottom,
    Color color,
  ) {
    final corners = top == bottom
        ? BorderRadius.all(Radius.circular(top))
        : BorderRadius.vertical(
            top: Radius.circular(top),
            bottom: Radius.circular(bottom),
          );
    final painter = ShapeDecoration(
      color: color,
      shape: CardShape.border(corners),
    ).createBoxPainter(markNeedsPaint);
    painter.paint(
      canvas,
      rect.topLeft,
      ImageConfiguration(size: rect.size, textDirection: _way),
    );
    painter.dispose();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final children = getChildrenAsList(),
        data = [for (final child in children) child.parentData! as _SlotData],
        color = _color;
    if (color == null) {
      _paintBare(context, offset, children, data);
      return;
    }
    if (!data.any((d) => d.passing || d.aside)) {
      _drop();
      _slice(context.canvas, offset & size, _radius, _radius, color);
      defaultPaint(context, offset);
      return;
    }
    // Round where nothing stands beyond a row, and as much less round as the rows that come or go beyond it show.
    double corner(Iterable<int> beyond) {
      var r = _radius;
      for (final j in beyond) {
        if (!data[j].passing) return 0;
        r = math.min(r, _radius * (1 - data[j].shown));
      }
      return r;
    }

    Iterable<int> above(int i) sync* {
      for (var j = i - 1; j >= 0; j--) {
        yield j;
      }
    }

    Iterable<int> below(int i) sync* {
      for (var j = i + 1; j < children.length; j++) {
        yield j;
      }
    }

    bool stands(Iterable<int> beyond) => beyond.any((j) => !data[j].passing);
    final faded = <RenderBox>{};
    for (var i = 0; i < children.length; i++) {
      final d = data[i], child = children[i];
      if (!d.passing || d.strength <= 0) continue;
      final at = offset + d.offset,
          covered = stands(below(i)),
          top = stands(above(i)) ? 0.0 : _radius,
          bottom = covered ? 0.0 : _radius;
      if (d.strength >= 1) {
        void whole(PaintingContext context, Offset at) {
          if (d.aside) return _paintAside(context, child, at, top, bottom);
          _slice(context.canvas, at & child.size, top, bottom, color);
          context.paintChild(child, at);
        }

        // The rows after it cover it. Where none does, or their card lets it show through, it is cut off at its place.
        if (d.shown >= 1 || covered && color.a == 1) {
          whole(context, at);
        } else {
          context.pushClipRect(
            needsCompositing,
            at,
            Offset.zero & Size(child.size.width, child.size.height * d.shown),
            whole,
            clipBehavior: Clip.antiAlias,
          );
        }
        continue;
      }
      if (!d.aside) {
        _slice(
          context.canvas,
          at & child.size,
          top,
          bottom,
          color.withValues(alpha: color.a * d.strength),
        );
      }
      faded.add(child);
      final fade = _fades.putIfAbsent(child, LayerHandle<OpacityLayer>.new);
      fade.layer = context.pushOpacity(
        at,
        (d.strength * 255).round(),
        (context, at) => context.paintChild(child, at),
        oldLayer: fade.layer,
      );
    }
    for (final child
        in _fades.keys.where((child) => !faded.contains(child)).toList()) {
      _fades.remove(child)!.layer = null;
    }
    for (var a = 0; a < children.length; a++) {
      if (data[a].passing || data[a].aside) continue;
      var b = a;
      while (b + 1 < children.length &&
          !data[b + 1].passing &&
          !data[b + 1].aside) {
        b++;
      }
      final top = offset.dy + data[a].offset.dy,
          bottom = offset.dy + data[b].offset.dy + children[b].size.height;
      _slice(
        context.canvas,
        Rect.fromLTRB(offset.dx, top, offset.dx + size.width, bottom),
        corner(above(a)),
        corner(below(b)),
        color,
      );
      a = b;
    }
    for (var i = 0; i < children.length; i++) {
      if (data[i].passing) continue;
      final at = offset + data[i].offset;
      if (data[i].aside) {
        _paintAside(
          context,
          children[i],
          at,
          corner(above(i)),
          corner(below(i)),
        );
      } else {
        context.paintChild(children[i], at);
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
    final data = child.parentData! as _SlotData;
    if (top == 0 && bottom == 0) {
      context.paintChild(child, at);
      return;
    }
    final left = data.note!.aside == AxisDirection.left,
        reach = math.min(_radius * 2, child.size.width / 2),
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

  void _paintBare(
    PaintingContext context,
    Offset offset,
    List<RenderBox> children,
    List<_SlotData> data,
  ) {
    for (final (i, child) in children.indexed) {
      final d = data[i], at = offset + d.offset;
      if (!d.passing) {
        context.paintChild(child, at);
      } else if (d.strength > 0) {
        context.pushClipRect(
          needsCompositing,
          at,
          Offset.zero & Size(child.size.width, child.size.height * d.shown),
          (context, at) => context.pushOpacity(
            at,
            (d.strength * 255).round(),
            (context, at) => context.paintChild(child, at),
          ),
        );
      }
    }
  }

  void _drop() {
    for (final fade in _fades.values) {
      fade.layer = null;
    }
    _fades.clear();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    // The rows that stand lie over those that come; those that go take nothing.
    for (final passing in const [false, true]) {
      for (var child = lastChild; child != null; child = childBefore(child)) {
        final data = child.parentData! as _SlotData, box = child;
        if (data.passing != passing || data.going) continue;
        final hit = result.addWithPaintOffset(
          offset: data.offset,
          position: position,
          hitTest: (result, at) => box.hitTest(result, position: at),
        );
        if (hit) return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _drop();
    super.dispose();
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
  /// every text size. Leave it null for a count of 0, as Apple shows none.
  final Widget? badge;

  /// A control at the end, before the [accessory].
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

  /// What a screen reader says for it, in place of its words.
  final String? semanticLabel;

  /// Light or dark; the platform's when null.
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

  // 1 while a finger holds the row down.
  late final _held = AnimationController(vsync: this);
  bool _focused = false;

  @override
  void dispose() {
    _held.dispose();
    super.dispose();
  }

  void _changed(Set<WidgetState> states) {
    final down = states.contains(WidgetState.pressed);
    if (down) {
      _held.value = 1;
    } else if (_held.value > 0 && !_held.isAnimating) {
      // Apple's goes back on a critically damped spring of 0.28 s (two runs: rms 0.016 and 0.041).
      if (Moves.of(context) == Moves.none) {
        _held.value = 0;
      } else {
        _held.animateWith(
          SpringSimulation(
            _fade,
            _held.value,
            0,
            0,
            tolerance: const Tolerance(distance: .002, velocity: .02),
          ),
        );
      }
    }
    final focused = states.contains(WidgetState.focused);
    if (focused != _focused) setState(() => _focused = focused);
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget, tap = widget.enabled ? widget.onTap : null;
    final row = _Row(
      off: !widget.enabled,
      leading: widget.leading,
      title: widget.title,
      subtitle: widget.subtitle,
      value: widget.additionalInfo,
      badge: widget.badge,
      trailing: widget.trailing,
      accessory: widget.accessory,
      role: widget.role,
      selected: widget.selected,
      held: switch (context
          .dependOnInheritedWidgetOfExactType<RowHeld>()
          ?.held) {
        final outer? => AnimationMax<double>(_held, outer),
        null => _held,
      },
      focused: _focused,
      brightness: widget.brightness,
    );
    final selected =
        widget.selected || widget.accessory == GlassRowAccessory.checkmark;
    final body = widget.onTap == null
        ? MergeSemantics(
            child: Semantics(
              label: widget.semanticLabel,
              selected: selected ? true : null,
              child: row,
            ),
          )
        : RawButton(
            onPressed: tap,
            selected: selected,
            semanticSelected: selected,
            semanticLabel: widget.semanticLabel,
            onStatesChanged: _changed,
            builder: (context, states, _) => row,
          );
    // Apple's: a link or a plain row at half its strength; an action's words in a faint grey, the rest as it is.
    return _Told(
      chosen: widget.selected,
      child: Faint(
        off: !widget.enabled && widget.role == GlassRowRole.plain,
        child: body,
      ),
    );
  }
}

// Words keep the direction of their first letter, as Apple's do ('Stops show on the map in this order.' stays so on a right-to-left
// page, its full stop at the end), and still stand at the page's start, as SwiftUI's leading alignment sets them.
class _Own extends StatelessWidget {
  const _Own(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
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

// The layout and painting a [GlassListRow] and a [GlassDisclosure]'s header share.
class _Row extends StatelessWidget {
  const _Row({
    this.leading,
    required this.title,
    this.subtitle,
    this.value,
    this.badge,
    this.trailing,
    this.accessory = GlassRowAccessory.none,
    this.role = GlassRowRole.plain,
    this.turn,
    this.held,
    this.selected = false,
    this.focused = false,
    this.off = false,
    this.brightness,
  });

  final Widget? leading, subtitle, value, badge, trailing;
  final Widget title;
  final GlassRowAccessory accessory;
  final GlassRowRole role;

  // A disclosure's chevron: how far it has turned, from pointing along the line (0) to pointing down (1).
  final Animation<double>? turn;

  final Animation<double>? held;
  final bool selected, focused;

  // Whether it can't be used: an action's words go a faint grey.
  final bool off;
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) {
    final place = _Place.of(context),
        way = Directionality.of(context),
        sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
        s = MediaQuery.textScalerOf(context).scale(sizes.body);
    // At the accessibility sizes (28 points and more) a value goes under the title, and a separator under a picture runs from the card's inset.
    final big = s >= 28 * sizes.body / 17;
    return TonesChange(
      brightness: brightness,
      builder: (context, dark, strong) {
        // On the accent all its words are white, as in UIKit's own list.
        final lit = selected && GlassSplitView.activeOf(context),
            onLit = lit ? _white : null,
            chosen = !selected
                ? null
                : lit
                ? accentUnderWhite(context, dark, strong)
                // On a card as grey as a row held down.
                : (place.onCard ? _held : columnIdle).at(dark, strong);
        final ink = onLit ?? _ink.at(dark, strong);
        final words = switch (role) {
          _ when lit => ink,
          GlassRowRole.plain => ink,
          // Apple's: a disabled button in a list, the ink at a quarter (191 on white, 85 on #1C1C1E).
          _ when off => ink.withValues(alpha: .25),
          GlassRowRole.action => onPane(
            context,
            accentTone(context, dark, strong),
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
            onLit ?? _third.at(dark, strong),
            way,
            tone: OnGlass.of(context) && !lit
                ? glassStepPaint(glassTertiaryStep, dark, strong)
                : null,
          ),
          (GlassRowAccessory.checkmark, _) => _Glyph.checkmark(
            s,
            onLit ?? onPane(context, accentTone(context, dark, strong), dark),
          ),
          _ => null,
        };
        // On the accent a grey word is white at .7, as the date on a chosen conversation of Apple's Messages (179, 219, 255 on 0, 136, 255);
        // with more contrast all white.
        TextStyle greyed(Color grey) => lit
            ? TextStyle(color: _white.withValues(alpha: .7 + .3 * strong))
            : _grey(context, GlassTextTone.secondary, grey, dark, strong);
        Widget second(
          Widget child,
          double size,
          double scaled,
          Color color,
          double over,
        ) => Padding(
          padding: EdgeInsets.only(top: over),
          child: DefaultTextStyle.merge(
            style: _lines(size, scaled, desk: desk).merge(greyed(color)),
            child: _Own(child),
          ),
        );
        final value = this.value,
            under = desk ? TextScaler.linear(s / sizes.body) : _Subheadline(s);
        // Apple's: a line's box 15.1 points under the row's top and 14.6 over its foot (16.4 and 13.9 at 53); with a subtitle 14.5 and 14.3
        // (16 at 53). A value at the end stands as the title does, on its line. In a column's list a row with a subtitle is 62.5 high and not
        // 70.5: 4 less over it and under it.
        final less = place.onCard ? 0.0 : 4.0;
        // A Mac's: a line of 16 in the middle of 32, two of 16 and 14 in the middle of 40.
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
        final content = ConstrainedBox(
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
                if (leading case final leading?)
                  _Picture(
                    column: desk ? 28 + 1.2 * (s - 13) : 40 + 1.2 * (s - 17),
                    gap: gap,
                    before: before,
                    wordsAt: wordsAt,
                    child: leading,
                  ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final named = Padding(
                        padding: pads,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DefaultTextStyle.merge(
                              style: _lines(
                                sizes.body,
                                s,
                                desk: desk,
                              ).copyWith(color: words),
                              child: _Own(title),
                            ),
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
                            style: _lines(
                              sizes.body,
                              s,
                              desk: desk,
                            ).merge(greyed(_second.at(dark, strong))),
                            textAlign: TextAlign.end,
                            child: _Own(value),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Apple's badge on a row: the value's grey on the title's line, there at accessibility size 2 too.
                if (badge case final badge?)
                  Padding(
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
                      ).merge(greyed(_second.at(dark, strong))),
                      child: _Own(badge),
                    ),
                  ),
                if (trailing case final trailing?)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 8),
                    child: RowEnd(child: trailing),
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
        final line = place.rules(context, dark, strong);
        final rule = selected || place.rule == 0
            ? null
            : _RulePainter(
                place.rule < 1
                    ? line.withValues(alpha: line.a * place.rule)
                    : line,
                leading != null && big
                    ? _WordsAt(place.indent + edge)
                    : wordsAt,
                edge,
                way,
                next: place.next,
                note: place.note,
                own: true,
              );
        final held = this.held;
        return Ring(
          shown: focused,
          shape: place.shape(context),
          child: CustomPaint(
            painter: held == null && chosen == null
                ? rule
                : _HeldPainter(
                    held ?? kAlwaysDismissedAnimation,
                    _held.at(dark, strong),
                    rule,
                    place.shape(context),
                    chosen: chosen,
                    over: place.onCard && !place.first,
                  ),
            child: content,
          ),
        );
      },
    );
  }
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
      (picture > _column ? _gap + picture : _column) + _gap;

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
    final start = picture > _column ? _gap : (_column - picture) / 2;
    (child.parentData! as BoxParentData).offset = Offset(
      _way == TextDirection.ltr ? start : size.width - start - picture,
      0,
    );
  }
}

// A held row's grey over the whole row, and [over] the separator above it; its own separator under that. A chosen row keeps the colour of its
// choice, held or not.
class _HeldPainter extends CustomPainter {
  _HeldPainter(
    this.held,
    this.color,
    this.rule,
    this.shape, {
    required this.chosen,
    required this.over,
  }) : super(repaint: Listenable.merge([held, rule]));

  final Animation<double> held;
  final Color color;
  final _RulePainter? rule;

  // The row's outline: the card's corners where it has them.
  final GlassShape shape;
  final Color? chosen;
  final bool over;

  @override
  void paint(Canvas canvas, Size size) {
    rule?.paint(canvas, size);
    final t = clampDouble(held.value, 0, 1), chosen = this.chosen;
    if (t == 0 && chosen == null) return;
    final grey = Paint()
      ..color = chosen ?? color.withValues(alpha: color.a * t);
    final area = Rect.fromLTRB(
      0,
      over && chosen == null ? -1 : 0,
      size.width,
      size.height,
    );
    if (shape.radius == 0 && shape.bottom == 0) {
      canvas.drawRect(area, grey);
    } else {
      canvas.drawPath(shape.path(area), grey);
    }
  }

  @override
  bool shouldRepaint(_HeldPainter old) =>
      old.held != held ||
      old.color != color ||
      old.shape != shape ||
      old.chosen != chosen ||
      old.over != over ||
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
  _ChevronPainter(this.color, this.s, this.way, {this.turn, this.tone})
    : super(repaint: turn);

  final Color color;

  // A step from the glass under it, in place of the colour; see glassStepPaint.
  final Paint? tone;
  final double s;
  final TextDirection way;
  final Animation<double>? turn;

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
    // Apple's sits half a point under the row's middle.
    canvas
      ..save()
      ..translate(0, s / 34);
    if (way == TextDirection.rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final Offset middle;
    if (turn case final turn?) {
      // Round the middle of the square, the chevron's own middle a point after it.
      final pivot = size.center(Offset.zero);
      canvas
        ..translate(pivot.dx, pivot.dy)
        ..rotate(clampDouble(turn.value, 0, 1.2) * math.pi / 2)
        ..translate(-pivot.dx, -pivot.dy);
      middle = pivot + Offset(s / 17, 0);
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
      old.tone?.color != tone?.color ||
      old.tone?.blendMode != tone?.blendMode;
}

/// A row of a [GlassListSection] that opens to show more rows under it, as SwiftUI's DisclosureGroup in a list.
///
/// The [title] has a chevron at the end, in the ink, that turns to point down as it opens. Its rows ([children], [GlassListRow]s) are set in
/// 20 points; they come into place as the rows under them move down, and fade in, on a spring of 0.3 s (also with Reduce Motion, as Apple's).
/// A tap anywhere on the title opens and shuts it; so do Enter and Space. A [controller] opens and shuts it from code.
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

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  // Apple's: critically damped with a response of 0.30 s (four runs, open and shut, light and dark; rms 0.005 to 0.02).
  static const _stiffness = (2 * math.pi / .3) * (2 * math.pi / .3);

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
        motion: const RawMotion.spring(dampingRatio: 1, stiffness: _stiffness),
        headerBuilder: (context, details) => RawButton(
          onPressed: details.toggle,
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
                child: Opacity(opacity: shown, child: child),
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
const _white = Color(0xFFFFFFFF), _whiteHalf = Color(0x80FFFFFF);

/// How a [GlassTableColumn] sorts: called with the column's index and whether the rows should now go up.
typedef GlassTableSort = void Function(int columnIndex, bool ascending);

/// A column of a [GlassTable]: its title in the header and what a tap on the title does.
///
/// ```dart
/// GlassTableColumn(label: const Text('Name'), onSort: (index, ascending) => setState(() => sortBy(index, ascending)))
/// ```
@immutable
class GlassTableColumn {
  /// Creates a column titled [label].
  const GlassTableColumn({required this.label, this.onSort});

  /// The title, usually a [Text]; in the accent colour, semibold.
  final Widget label;

  /// Called when the title is tapped: with this column's index and true, or the other way round when the table is already sorted by it.
  /// Null when the column doesn't sort.
  final GlassTableSort? onSort;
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
  });

  /// Keeps the row's state with its data when the rows change order.
  final LocalKey? key;

  /// One widget a column, usually [Text]s; the first in the ink, the others in grey, each on one line.
  final List<Widget> cells;

  /// Whether the row is chosen: on an accent capsule, or grey where only the first column shows.
  final bool selected;

  /// Called with the new state when the row is tapped, or pressed with Enter or Space; null when it can't be chosen.
  final ValueChanged<bool>? onSelectChanged;
}

/// A table, as iPadOS draws SwiftUI's Table: titles in the accent colour over columns of equal width, rows of words with a separator under
/// each, the chosen row on an accent capsule. The header stays while the rows scroll.
///
/// Narrower than 600 points (an iPhone, a narrow window) it shows what SwiftUI's does there: only the first column, as a list without
/// the header, the chosen row grey, and no separator under the last row.
///
/// Given a height, the rows scroll within it. Given none, as in a [Column] or straight on a page that scrolls, it is as tall as its rows.
///
/// The table sorts nothing itself: a tap on a sorting title calls its [GlassTableColumn.onSort], and the app gives the rows in their new
/// order with [sortColumnIndex] and [sortAscending] set; a chevron by that title points up or down. A tap on a row calls its
/// [GlassTableRow.onSelectChanged] as the finger lifts, and the app chooses it, as a tap chooses a row of SwiftUI's at once.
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
    this.enabled = true,
    this.background = true,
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

  /// Whether titles and rows take taps. Where it can't be used the titles turn a faint grey; the rows look as they do.
  final bool enabled;

  /// Whether it paints its page, white or black, under the rows.
  final bool background;

  /// Scrolls the rows from outside.
  final ScrollController? controller;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) => LayoutBuilder(
      builder: (context, box) {
        final compact = box.maxWidth < 600,
            sizes = Sizes.of(context),
            s = MediaQuery.textScalerOf(context).scale(sizes.body);
        final tint = accentTone(context, dark, strong),
            chosen = accentUnderWhite(context, dark, strong);
        // Up and down choose the row before or after, as a Mac's table does, and the keyboard goes with the choice.
        bool step(int from, int by) {
          final to = from + by;
          if (!enabled || to < 0 || to >= rows.length) return false;
          final choose = rows[to].onSelectChanged;
          if (choose == null) return false;
          if (!rows[to].selected) choose(true);
          return true;
        }

        Widget row(int i) => _TableRow(
          key: rows[i].key,
          row: rows[i],
          step: (by) => step(i, by),
          compact: compact,
          s: s,
          // A chosen row hides the separator above it too; a list has none under its last row.
          ruled:
              !(rows[i].selected ||
                  (i + 1 < rows.length && rows[i + 1].selected) ||
                  (compact && i == rows.length - 1)),
          enabled: enabled,
          tint: chosen,
          dark: dark,
          strong: strong,
        );
        // Within a page that scrolls, the page keeps the primary controller, so rows that fit leave a swipe to the page.
        final nested =
            controller == null && Scrollable.maybeOf(context) != null;
        // Given no height, it is as tall as its rows.
        final fits = !box.hasBoundedHeight;
        final list = ListView.builder(
          controller: controller,
          primary: nested || fits ? false : null,
          shrinkWrap: fits,
          physics: fits ? const NeverScrollableScrollPhysics() : null,
          padding: EdgeInsets.zero,
          itemCount: rows.length,
          itemBuilder: (context, i) => row(i),
        );
        final Widget table = compact
            ? list
            : Column(
                mainAxisSize: fits ? MainAxisSize.min : MainAxisSize.max,
                children: [
                  Padding(
                    // Apple's words take 400 of a phone's 440 points at most (a line 399.3 wide).
                    padding: EdgeInsets.symmetric(horizontal: sizes.inset),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < columns.length; i++)
                          Expanded(
                            child: _TableTitle(
                              column: columns[i],
                              index: i,
                              sorted: sortColumnIndex == i,
                              ascending: sortAscending,
                              enabled: enabled,
                              s: s,
                              color: enabled
                                  ? tint
                                  : _titleOff.at(dark, strong),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (fits) list else Expanded(child: list),
                ],
              );
        if (!background) return table;
        return ColoredBox(color: _sheet.at(dark, strong), child: table);
      },
    ),
  );
}

// A column's title: semibold in the accent colour, a chevron after it where the rows are sorted by it. Apple's: 15 points at 17 (the
// subheadline), its line at the top of a header 30 points high, 4 points into a cell as wide as a quarter of the row (20 to 814 on the
// iPad's 834), the chevron 10 points after the words, a quarter turned up or down, half a point under the capitals' middle.
class _TableTitle extends StatefulWidget {
  const _TableTitle({
    required this.column,
    required this.index,
    required this.sorted,
    required this.ascending,
    required this.enabled,
    required this.s,
    required this.color,
  });

  final GlassTableColumn column;
  final int index;
  final bool sorted, ascending, enabled;
  final double s;
  final Color color;

  @override
  State<_TableTitle> createState() => _TableTitleState();
}

class _TableTitleState extends State<_TableTitle>
    with SingleTickerProviderStateMixin {
  // Apple's title goes to 0.216 of its ink while held, and back on a critically damped spring of 0.44 s when let go, with Reduce Motion
  // too (four runs, responses 0.42 to 0.465, rms 0.009 to 0.024).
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

  @override
  Widget build(BuildContext context) {
    final s = widget.s,
        sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
        h = desk ? s * sizes.second / sizes.body : _subheadline(s),
        sort = widget.column.onSort;
    // Apple's: the title's line 0.2 points under the header's top at 17, 1.65 from accessibility size 3; the header 10.1 + .07 (size - 17)
    // higher than the line. On a Mac 24 high, a line of 14 in the middle.
    final lift = desk ? 5.0 : math.min(1.65, .2 + .06 * (s - 17));
    final title = Container(
      height: desk ? h * 14 / 11 + 10 : _line(h) + 10.1 + .07 * (s - 17),
      alignment: AlignmentDirectional.topStart,
      padding: EdgeInsetsDirectional.only(start: 4, end: 4, top: lift),
      child: FadeTransition(
        opacity: _ink,
        child: Row(
          children: [
            Flexible(
              child: MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(h / sizes.second)),
                child: DefaultTextStyle.merge(
                  style: _lines(
                    sizes.second,
                    h,
                    desk: desk,
                  ).copyWith(color: widget.color, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  child: _Own(widget.column.label),
                ),
              ),
            ),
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
    final Widget cell = sort == null || !widget.enabled
        ? title
        : RawButton(
            onPressed: () =>
                sort(widget.index, !widget.sorted || !widget.ascending),
            onStatesChanged: _changed,
            builder: (context, states, child) => child!,
            child: Ring(
              shown: _focused,
              shape: const GlassShape.rounded(10),
              child: title,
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
class _TableRow extends StatefulWidget {
  const _TableRow({
    super.key,
    required this.row,
    required this.step,
    required this.compact,
    required this.s,
    required this.ruled,
    required this.enabled,
    required this.tint,
    required this.dark,
    required this.strong,
  });

  final GlassTableRow row;
  // Chooses the row so many rows on; false where there is none to choose.
  final bool Function(int by) step;
  final bool compact, ruled, enabled;
  final double s, dark, strong;
  // The chosen row's capsule, under white words.
  final Color tint;

  @override
  State<_TableRow> createState() => _TableRowState();
}

class _TableRowState extends State<_TableRow> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final w = widget,
        s = w.s,
        row = w.row,
        chosen = row.selected,
        sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
        inset = sizes.inset;
    final ink = _ink.at(w.dark, w.strong), half = _half.at(w.dark, w.strong);
    final style = _lines(sizes.body, s, desk: desk);
    Widget cell(int i, Widget child) => DefaultTextStyle.merge(
      // On the capsule the other columns are white at half, as Apple's; with more contrast all white, to hold 4.5:1.
      style: style.copyWith(
        color: chosen && !w.compact
            ? (i == 0 ? _white : Color.lerp(_whiteHalf, _white, w.strong))
            : (i == 0 ? ink : half),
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
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: sizes.row),
          child: Padding(
            padding: desk
                ? EdgeInsets.symmetric(horizontal: inset, vertical: 8)
                : EdgeInsets.fromLTRB(
                    inset,
                    15.08 + .037 * (s - 17),
                    inset,
                    14.55 - .0195 * (s - 17),
                  ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: row.cells.isEmpty ? null : cell(0, row.cells.first),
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
      shape = const StadiumBorder();
      // The keyboard ring round the capsule.
      content = SizedBox(
        height: height,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: Ring(
            shown: _focused,
            shape: GlassShape.rounded(height / 2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  for (var i = 0; i < row.cells.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: cell(i, row.cells[i])),
                  ],
                ],
              ),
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
        side: w.compact ? 0 : inset,
      ),
      child: content,
    );
    final tap = row.onSelectChanged;
    if (tap == null || !w.enabled) {
      return MergeSemantics(
        child: Semantics(selected: chosen, enabled: w.enabled, child: painted),
      );
    }
    final button = RawButton(
      onPressed: () => tap(!chosen),
      selected: chosen,
      semanticSelected: chosen,
      onStatesChanged: (states) {
        final focused = states.contains(WidgetState.focused);
        if (focused != _focused) setState(() => _focused = focused);
      },
      builder: (context, states, child) => child!,
      child: painted,
    );
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.arrowDown): _TableStep(1),
        SingleActivator(LogicalKeyboardKey.arrowUp): _TableStep(-1),
      },
      child: Actions(
        actions: {
          _TableStep: CallbackAction<_TableStep>(
            onInvoke: (intent) {
              if (!w.step(intent.by)) return null;
              // The row there is the next one that way: the keyboard follows the choice, and the list scrolls to it.
              FocusManager.instance.primaryFocus?.focusInDirection(
                intent.by > 0 ? TraversalDirection.down : TraversalDirection.up,
              );
              return null;
            },
          ),
        },
        child: button,
      ),
    );
  }
}

// A table's arrows: the row [by] rows on.
class _TableStep extends Intent {
  const _TableStep(this.by);

  final int by;
}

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

/// A count or a short word in a red capsule at the corner of [child], as SwiftUI's `.badge` marks a tab or a toolbar button.
///
/// Nothing shows when [count] is null or 0 and [label] is null, as Apple's badge of 0. On a list row Apple's badge is grey words at the
/// row's end: give the row a [GlassListRow.badge] instead.
///
/// ```dart
/// GlassTab(label: 'Inbox', icon: GlassBadge(count: unread, place: GlassBadgePlace.icon, child: const Icon(Symbols.inbox)))
/// ```
class GlassBadge extends StatelessWidget {
  /// Marks [child] with [count], or with [label] when it is set.
  const GlassBadge({
    super.key,
    this.count,
    this.label,
    this.place = GlassBadgePlace.button,
    this.brightness,
    required this.child,
  });

  /// The number shown; none at 0.
  final int? count;

  /// A short word shown in place of a count.
  final String? label;

  /// Where it stands on [child].
  final GlassBadgePlace place;

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  /// What it marks.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final words = switch (count) {
      _ when label != null => label!,
      null || 0 => null,
      final count => RawWidgetsLocalizations.of(context).formatDecimal(count),
    };
    if (words == null) return child;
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
    final desk = GlassSizes.isDesktopOf(context),
        s =
            (desk ? 15 / 18.33 : 1.0) *
            (grows ? clampDouble(scaler.scale(12) / 12, 1, 23.33 / 18.33) : 1);
    final pill = _BadgePill(words: words, scale: s, brightness: brightness);
    final corner = desk && inGlassBar(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      value: words,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          if (grows)
            PositionedDirectional(
              end: corner ? 2.5 : 2.66,
              top: corner ? -11.5 : -7.17,
              child: FractionalTranslation(
                translation: Offset(rtl ? -1 : 1, 0),
                child: pill,
              ),
            )
          else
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

  /// Light or dark; the platform's when null.
  final Brightness? brightness;

  final bool _search;

  @override
  Widget build(BuildContext context) {
    final sizes = Sizes.of(context),
        desk = GlassSizes.isDesktopOf(context),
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
                    color: _ink.at(dark, strong),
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

  /// What a screen reader calls it; [label] when null.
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
              : Opacity(opacity: held ? .3 : 1, child: Text(widget.label)),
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
