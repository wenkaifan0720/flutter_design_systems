/// Containers and disclosure in the vocabulary of drawn panels and ruled rows.
library;

import 'package:ui_core/ui_core.dart'
    show RawAccordion, RawCorner, RawDisclosure, RawMotion;
import 'package:flutter/foundation.dart';

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'frames.dart';
import 'parts/row_frame.dart';
import 'parts/lettering.dart' show comicDisplayFor;
import 'layout.dart';
import 'styled.dart';
import 'component_themes.dart';
import 'press.dart';
import 'rows.dart';
import 'theme.dart';
import 'overhang.dart';
import 'parts/style_guard.dart';
import 'knobs.dart' show ComicSpace;
import 'parts/content.dart';
import 'parts/corners.dart';
import 'parts/glyph.dart';

import 'package:ui_core/ui_core.dart' show RawGlyph;

/// A drawn card with a title and a stack of content. Given a height (cards sharing a row), a child wrapped in
/// [ComicGrow] takes the slack, so what follows it (an action) stands on the card's foot, on one line across the row.
///
/// ```dart
/// ComicCard(title: Text('This issue'), children: [ComicGrow(child: Text('Twelve pages')), ComicButton.text(child: Text('Read'))])
/// ```
class ComicCard extends StatelessWidget {
  /// Creates a titled card.
  const ComicCard({
    super.key,
    required this.title,
    required this.children,
    this.style,
  });

  /// Frame style above the card component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The card's heading.
  final Widget title;

  /// Content in reading order.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => ComicPanel(
    style: style,
    child: ComicColumn(
      gap: 12,
      children: [
        Semantics(
          header: true,
          child: comicText(
            title,
            comicDisplayFor(
              (comicTextOf(title) ?? ''),
              ComicTheme.of(context).type.panel,
              locale: Localizations.maybeLocaleOf(context),
            ),
          ),
        ),
        ...children,
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}

/// A ruled group whose rows retain their own semantics and controls.
///
/// ```dart
/// ComicListSection(children: [ComicListTile(title: Text('First')), ComicListTile(title: Text('Second'))])
/// ```
class ComicListSection extends StatelessWidget {
  /// Creates a group of rows.
  const ComicListSection({
    super.key,
    this.style,
    required this.children,
    this.semanticLabel,
  });

  /// This list section's style, over [ComicComponentThemes.listSectionStyle]: fill, side, shape and padding (the group around the rows), over the card style.
  ///
  /// Reads only `edge`, `side`, `shape`, `borderRadius`, `corners` and
  /// `padding`.
  final ComicStyle? style;

  /// Rows in reading order.
  final List<Widget> children;

  /// Optional accessible group name.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      style,
      t.components.listSectionStyle,
      t.components.cardStyle,
    ], const {});
    final inset =
        (look.padding(Directionality.of(context)) ?? comicPanelInset(t))
            .resolve(Directionality.of(context));
    // The rows stand [_rowGap] inside the rim, as an open menu's do, and their fill takes the group's corner less
    // that inset: concentric, the first and last rows with the group's own corners. Each row reaches past the
    // group's padding to there while its words keep the padding; anything else in the group keeps the padding.
    final gap = math.min(_rowGap, math.min(inset.left, inset.right));
    // The first row's words stand as far below the rim as the last row's stand above it: a panel's own inset is
    // 2 px deeper at the foot on a desktop (20 over 22), which a group of rows would show as uneven ends.
    final end = math.max(0.0, math.max(inset.top, inset.bottom) - gap);
    final rows = comicInsetShape(
      comicPartShape(t, look, RawCorner.medium),
      comicBorderSide(t, look, t.colors.nightLine, 3).width + gap,
    );
    return Semantics(
      label: semanticLabel,
      child: ComicPanel(
        style: look.freeze(),
        bleed: true,
        child: Padding(
          padding: EdgeInsets.fromLTRB(inset.left, gap, inset.right, gap),
          child: ComicRowGroup(
            shape: rows,
            reach: EdgeInsets.only(
              left: inset.left - gap,
              right: inset.right - gap,
            ),
            ends: EdgeInsets.only(top: end, bottom: end),
            children: children,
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
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// How far a group's rows stand inside its border, as an open menu's rows do.
const double _rowGap = 4;

/// A section that opens in place, between rules. Use [expanded] for
/// external control.
///
/// In a [ComicAccordion] its [value] names it in the accordion's open set,
/// and there the arrows move between the titles. A screen reader hears the
/// title as a button that says whether it is expanded, a heading too in an
/// accordion or at a [headingLevel]; what it holds, open, is a region named
/// by its title.
///
/// ```dart
/// ComicDisclosure(title: Text('More about this issue'), child: Text('The full story'))
/// ```
class ComicDisclosure extends StatefulWidget {
  /// Creates a disclosure, initially closed unless requested otherwise.
  const ComicDisclosure({
    super.key,
    this.style,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.focusNode,
    this.autofocus = false,
    this.value,
    this.headingLevel,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// This disclosure's style, over [ComicComponentThemes.disclosureStyle]: padding (the head), foreground and textStyle (the title).
  ///
  /// `side`, `shape`, `borderRadius` and `corners` don't apply: it stands between rules, with no outline.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `tapTargetSize`.
  final ComicStyle? style;

  /// The header and accessible name.
  final Widget title;

  /// Content shown while expanded.
  final Widget child;

  /// Initial state when uncontrolled.
  final bool initiallyExpanded;

  /// A controlled state, or null to maintain state internally.
  final bool? expanded;

  /// Reports a requested state change once.
  final ValueChanged<bool>? onExpansionChanged;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  /// Its name in a [ComicAccordion]'s open set; null keeps its own state.
  final Object? value;

  /// The title's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it. Null: a heading with no level in an
  /// accordion, none alone.
  final int? headingLevel;

  @override
  State<ComicDisclosure> createState() => _ComicDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initiallyExpanded',
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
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
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _ComicDisclosureState extends State<ComicDisclosure> {
  _InAccordion? _place;
  var _told = (lit: false, shut: true);

  // Tells the accordion, after this frame, whether the heading is lit and
  // shut, so the rules it meets stand aside.
  void _tell({required bool lit, required bool shut}) {
    final place = _place;
    if (place == null || (lit: lit, shut: shut) == _told) return;
    _told = (lit: lit, shut: shut);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => place.rules.report(place.index, lit: lit, shut: shut),
    );
  }

  @override
  void dispose() {
    _tell(lit: false, shut: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duration = ComicMotion.of(context).state;
    final t = ComicTheme.of(context);
    final look = comicStyleOf([
      widget.style,
      t.components.disclosureStyle,
    ], const {});
    final place = _place = _InAccordion.placeOf(context);
    Widget ruled(Widget disclosure) => place == null
        ? ComicRuled(child: disclosure)
        : ListenableBuilder(
            listenable: place.rules,
            builder: (context, held) => ComicRuled(
              style: place.rules.hides(place.index) ? _ruleAside(t) : null,
              child: held!,
            ),
            child: disclosure,
          );
    return comicSized(
      look,
      ruled(
        RawDisclosure(
          value: widget.value,
          expanded: widget.expanded,
          initiallyExpanded: widget.initiallyExpanded,
          onExpansionChanged: widget.onExpansionChanged,
          heading: _InAccordion.of(context) || widget.headingLevel != null,
          headingLevel: widget.headingLevel,
          regionLabel: comicTextOf(widget.title),
          // The page's state change: the body grows open over it, none
          // under reduced motion.
          motion: duration == Duration.zero
              ? RawMotion.none
              : RawMotion.timed(duration: duration),
          layoutBuilder: (context, header, body) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [header, ?body],
          ),
          headerBuilder: (context, details) {
            // The lit plate bleeds past the keyline by the row's padding,
            // the title and the glyph padded back onto it: equal room round
            // them on every side, the words on the page's line.
            final pad =
                look.padding(Directionality.of(context)) ??
                const EdgeInsets.all(ComicSpace.near);
            final ltr = Directionality.of(context) == TextDirection.ltr;
            return ComicOverhang(
              start: ltr ? pad.left : pad.right,
              end: ltr ? pad.right : pad.left,
              child: ComicPressable(
                look: look,
                focusNode: widget.focusNode,
                autofocus: widget.autofocus,
                semanticLabel: comicTextOf(widget.title),
                onPressed: details.toggle,
                builder: (context, states) {
                  _tell(
                    lit: states.hovered || states.pressed || states.focused,
                    shut: !details.isExpanded,
                  );
                  return Padding(
                    padding: pad,
                    child: Row(
                      children: [
                        Expanded(
                          child: comicText(
                            widget.title,
                            comicTextStyle(t.type.title, look),
                          ),
                        ),
                        const SizedBox(width: ComicSpace.close),
                        ComicGlyph(
                          details.isExpanded
                              ? RawGlyph.collapse
                              : RawGlyph.expand,
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
          bodyBuilder: (context, details) => AnimatedBuilder(
            animation: details.animation,
            builder: (context, held) => ClipRect(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: details.animation.value.clamp(0.0, 1.0),
                child: held,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: ComicSpace.near),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

// Marks the disclosures of a ComicAccordion: their titles are headings.
class _InAccordion extends InheritedWidget {
  const _InAccordion({
    super.key,
    required this.rules,
    required this.index,
    required super.child,
  });

  // The accordion's lit headings, and where this one stands among them.
  final _RulesAside rules;
  final int index;

  static bool of(BuildContext context) => placeOf(context) != null;

  static _InAccordion? placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>();

  @override
  bool updateShouldNotify(_InAccordion old) =>
      rules != old.rules || index != old.index;
}

// Which of an accordion's headings are lit (under a pointer, the keyboard's
// focus or a press). A lit plate reaches past the keyline, while a rule runs
// only between the keylines: across the plate's edge it would print a
// two-toned edge, so the rules a lit heading meets stand aside, clear.
class _RulesAside extends ChangeNotifier {
  final _lit = <int>{};
  // Lit and shut: the heading meets the next one's rule as well.
  final _over = <int>{};
  bool _gone = false;

  void report(int index, {required bool lit, required bool shut}) {
    if (_gone) return;
    final a = lit ? _lit.add(index) : _lit.remove(index);
    final b = lit && shut ? _over.add(index) : _over.remove(index);
    if (a || b) notifyListeners();
  }

  // Whether the rule over the heading at [index] stands aside.
  bool hides(int index) => _lit.contains(index) || _over.contains(index - 1);

  @override
  void dispose() {
    _gone = true;
    super.dispose();
  }
}

class _AccordionColumn extends StatefulWidget {
  const _AccordionColumn({required this.children});

  final List<Widget> children;

  @override
  State<_AccordionColumn> createState() => _AccordionColumnState();
}

class _AccordionColumnState extends State<_AccordionColumn> {
  final _rules = _RulesAside();

  @override
  void dispose() {
    _rules.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in widget.children.indexed)
        _InAccordion(
          key: child.key == null ? null : ValueKey<Key>(child.key!),
          rules: _rules,
          index: i,
          child: child,
        ),
    ],
  );
}

// A rule standing aside: clear, at its width, so nothing moves.
ComicStyle _ruleAside(ComicThemeData t) {
  final look = comicStyleOf([t.components.dividerStyle], const {});
  return ComicStyle(
    side: WidgetStatePropertyAll(
      BorderSide(
        color: const Color(0x00000000),
        width: look.side?.width ?? t.rule(2),
      ),
    ),
  );
}

/// An accordion: [children] ([ComicDisclosure]s, each with its own
/// [ComicDisclosure.value]) stacked between their rules. One or several open
/// at once ([multiple]); the open one shuts again when [collapsible]. Which
/// are open is the caller's ([expanded], told through [onExpansionChanged])
/// or the accordion's own from [initiallyExpanded].
///
/// Each title is a Tab stop; while one has the focus, Down and Up move to
/// the next and the previous title, round the ends, and Home and End to the
/// first and the last. Each is a heading to a screen reader.
///
/// ```dart
/// ComicAccordion<String>(multiple: false, initiallyExpanded: const {'cast'}, children: const [ComicDisclosure(value: 'cast', title: Text('The cast'), child: Text('Six heroes and a cat.')), ComicDisclosure(value: 'run', title: Text('The run'), child: Text('Twelve issues, monthly.'))])
/// ```
class ComicAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
  const ComicAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
  }) : assert(
         collapsible || !multiple,
         'every section of a multiple accordion can shut',
       );

  /// The disclosures, each with a value.
  final List<Widget> children;

  /// The open disclosures' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The disclosures open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open disclosures' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may stand open.
  final bool multiple;

  /// Whether the open one may be shut again (with none open after).
  final bool collapsible;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _AccordionColumn(children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const {},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'collapsible: false',
        ),
      );
  }
}

/// A table that becomes labelled ledger rows below 600 logical pixels.
///
/// ```dart
/// ComicTable(columns: [Text('Issue'), Text('Pages')], rows: [[Text('Twelve'), Text('24')], [Text('Thirteen'), Text('32')]])
/// ```
class ComicTable extends StatelessWidget {
  /// Creates a table; each row must have one value per column.
  const ComicTable({
    super.key,
    this.style,
    required this.columns,
    required this.rows,
  });

  /// This table's style, over [ComicComponentThemes.tableStyle]: foreground and textStyle (the cells), edge or side (the rules), padding (each cell).
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// Column labels in reading order.
  final List<Widget> columns;

  /// Cell values in row order.
  final List<List<Widget>> rows;
  @override
  Widget build(BuildContext context) {
    assert(columns.isNotEmpty);
    assert(rows.every((row) => row.length == columns.length));
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final cellPad =
        look.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ComicSpace.near);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < rows.length; i++)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : ComicSpace.near),
                  child: ComicPanel(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var j = 0; j < columns.length; j++)
                          ComicKvRow(columns[j], rows[i][j], isFirst: j == 0),
                      ],
                    ),
                  ),
                ),
            ],
          );
        }
        return Table(
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside:
                look.side ??
                BorderSide(
                  color: look.sideColor ?? t.colors.divider,
                  width: t.rule(2),
                ),
          ),
          children: [
            TableRow(
              children: [
                for (final column in columns)
                  Padding(
                    padding: cellPad,
                    child: Semantics(
                      header: true,
                      child: comicText(
                        column,
                        comicTextStyle(t.type.title, look),
                      ),
                    ),
                  ),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  for (final cell in row)
                    Padding(
                      padding: cellPad,
                      child: comicText(cell, comicTextStyle(t.type.body, look)),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<Widget>('columns', columns))
      ..add(IterableProperty<List<Widget>>('rows', rows));
  }
}
