/// Clay's display parts: disclosures and the accordion, a plain table, a description list, a
/// timeline, avatars, a count badge, tags, media, skeletons, a meter, a
/// banner and the state views (empty, error, loading, done).
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show ClaySpinner;
import 'fonts.dart';
import 'localizations.dart';
import 'merge.dart';
import 'shared/corners.dart';
import 'shared/menu.dart' show ClayChevronPainter;
import 'shared/spring.dart';
import 'shared/words_fit.dart';
import 'lists.dart' show ClayGroove;
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

/// A section that opens and closes: its title and a chevron on a row that
/// dents under a press; what it holds slides open under it on a spring.
/// Alone it is a clay card; in a [ClayDisclosureGroup] or a [ClayAccordion]
/// the group is, and there the arrows move between the rows. In a
/// [ClayAccordion] its [value] names it in the accordion's open set.
///
/// A screen reader hears the row as a button that says whether it is
/// expanded, a heading too in a group or at a [headingLevel]; what it holds,
/// open, is a region named by its title.
///
/// ```dart
/// ClayDisclosure(title: const Text('Why it matters'), child: const Text('A glass before coffee.'))
/// ```
class ClayDisclosure extends StatefulWidget {
  /// A disclosure titled [title] holding [child].
  const ClayDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.value,
    this.headingLevel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// Its title.
  final Widget title;

  /// What it holds.
  final Widget child;

  /// A line under the title.
  final Widget? subtitle;

  /// Whether it is open, when the caller keeps it; null: it keeps its own.
  final bool? expanded;

  /// Whether it starts open, when it keeps its own.
  final bool initiallyExpanded;

  /// It opened (true) or closed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its name in a [ClayAccordion]'s open set; null keeps its own state.
  final Object? value;

  /// The row's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it. Null: a heading with no level in a group,
  /// none alone.
  final int? headingLevel;

  /// This disclosure's own style, over [ClayThemeData.disclosureStyle]:
  /// `fill` the card.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  State<ClayDisclosure> createState() => _ClayDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(FlagProperty('expanded', value: expanded, ifTrue: 'expanded'))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _ClayDisclosureState extends State<ClayDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final group = _InGroup.of(context);
    // In a group it stands on the group's slab, unless it stands separate.
    final slabGroup =
        group == null ||
            ClayMerge.resolve(context, kind: ClayDisclosure) ==
                ClayMerge.separate
        ? null
        : group;
    final grouped = slabGroup?.slab;
    // Its style in a state: open counts as selected.
    RawStyleOf styleOf({required bool open}) => RawStyleOf(
      [widget.style, theme.disclosureStyle],
      {if (open) WidgetState.selected},
    );
    // The slab: the group's, or its own.
    ClaySurfaceDecoration slabOf({required bool open}) {
      if (grouped != null) return grouped;
      final layered = styleOf(open: open);
      return clayStyledDecoration(
        ClaySurfaceDecoration.raised(
          c,
          color: layered.backgroundColor,
          radius: clayCornerRadius(theme, layered, RawCorner.large),
        ),
        theme,
        layered,
        RawCorner.large,
      );
    }

    const inset = EdgeInsets.all(ClaySpacing.tight);
    final spring = theme.motion.panelSpring;
    final body = RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: group != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: clayTextOf(widget.title),
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      layoutBuilder: (context, header, body) {
        final column = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [header, ?body],
        );
        if (grouped != null) return column;
        return ClaySurface(
          decoration: slabOf(open: body != null),
          child: column,
        );
      },
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: clayTextOf(widget.title),
        semanticHint: clayTextOf(widget.subtitle),
        builder: (context, states, _) {
          final layered = styleOf(open: details.isExpanded);
          final slab = slabOf(open: details.isExpanded);
          // Under a style's outline the header's well keeps to the slab's
          // corners less its inset (family rule 8); else Clay's own.
          final well = (slabGroup?.outlined ?? clayOutlines(layered))
              ? clayNestedIn(ClaySurfaceDecoration.well(c), slab, inset)
              : ClaySurfaceDecoration.well(
                  c,
                  radius: theme.shapeScheme.corners.medium,
                );
          return Padding(
            padding: inset,
            child: AnimatedClaySurface(
              decoration:
                  clayMound(
                    c,
                    states,
                    radius: well.radius,
                    shape: well.shape,
                  ).copyWith(
                    focus: states.contains(WidgetState.focused) ? 1 : 0,
                    focusColor: c.focus,
                  ),
              child: ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(minHeight: theme.rowHeight - 8),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsetsDirectional.only(
                        start: ClaySpacing.medium,
                        end: ClaySpacing.medium,
                        top: ClaySpacing.small,
                        bottom: ClaySpacing.small,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            claySlot(
                              widget.title,
                              theme.textTheme.label
                                  .copyWith(
                                    color: layered.foregroundColor ?? c.text,
                                  )
                                  .merge(layered.textStyle),
                              (w, s) => Text(w, style: s),
                            ),
                            if (widget.subtitle != null)
                              claySlot(
                                widget.subtitle!,
                                theme.textTheme.secondary,
                                (w, s) => Text(w, style: s),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: ClaySpacing.small),
                      ClaySpring(
                        target: details.isExpanded ? 1 : 0,
                        builder: (context, t) => SizedBox(
                          width: 20,
                          height: 20,
                          child: CustomPaint(
                            painter: ClayChevronPainter(
                              c.textSecondary,
                              t.clamp(0.0, 1.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, held) {
          final shown = details.animation.value.clamp(0.0, 1.0);
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: shown,
              child: Opacity(opacity: shown, child: held),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            ClaySpacing.regular,
            ClaySpacing.tight,
            ClaySpacing.regular,
            ClaySpacing.regular,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.text),
            child: widget.child,
          ),
        ),
      ),
    );
    return body;
  }
}

class _InGroup extends InheritedWidget {
  const _InGroup({
    required this.slab,
    required this.outlined,
    required super.child,
  });

  // The group's slab, whose corners a header's well keeps to when the
  // group's style outlines it.
  final ClaySurfaceDecoration slab;
  final bool outlined;

  static _InGroup? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>();

  @override
  bool updateShouldNotify(_InGroup old) =>
      old.slab != slab || old.outlined != outlined;
}

/// Disclosures on one clay card, a groove between each.
///
/// Each keeps its own state. Each row is a Tab stop; while one has the
/// focus, Down and Up move to the next and the previous row, round the
/// ends, and Home and End to the first and the last. Each is a heading to a
/// screen reader. For one open at a time, or open state held by value, use a
/// [ClayAccordion].
///
/// ```dart
/// ClayDisclosureGroup(children: [ClayDisclosure(title: const Text('Reminders'), child: const Text('Each habit sets its own.'))])
/// ```
class ClayDisclosureGroup extends StatelessWidget {
  /// A card of [children].
  const ClayDisclosureGroup({super.key, required this.children, this.style});

  /// The disclosures.
  final List<Widget> children;

  /// This group's own style, over [ClayThemeData.disclosureStyle]: `fill`
  /// the card.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<Object?>(
    child: _DisclosureCard(style: style, children: children),
  );
}

/// An accordion: [children] ([ClayDisclosure]s, each with its own
/// [ClayDisclosure.value]) on one clay card, a groove between each, as a
/// [ClayDisclosureGroup] sets them. One or several open at once
/// ([multiple]); the open one shuts again when [collapsible]. Which are open
/// is the caller's ([expanded], told through [onExpansionChanged]) or the
/// accordion's own from [initiallyExpanded].
///
/// Each row is a Tab stop; while one has the focus, Down and Up move to the
/// next and the previous row, round the ends, and Home and End to the first
/// and the last. Each is a heading to a screen reader.
///
/// ```dart
/// ClayAccordion<String>(multiple: false, initiallyExpanded: const {'water'}, children: const [ClayDisclosure(value: 'water', title: Text('Water'), child: Text('A glass before coffee.')), ClayDisclosure(value: 'walk', title: Text('Walk'), child: Text('Ten minutes after lunch.'))])
/// ```
class ClayAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
  const ClayAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.style,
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

  /// Its own style, over [ClayThemeData.disclosureStyle]: `fill` the card.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _DisclosureCard(style: style, children: children),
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
      )
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}

// Disclosures on one clay card, a groove between each: a group's and an
// accordion's.
class _DisclosureCard extends StatelessWidget {
  const _DisclosureCard({required this.children, required this.style});

  final List<Widget> children;
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final layered = RawStyleOf([style, theme.disclosureStyle], const {});
    final slab = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        theme.colors,
        color: layered.backgroundColor,
        radius: clayCornerRadius(theme, layered, RawCorner.large),
      ),
      theme,
      layered,
      RawCorner.large,
    );
    return ClaySurface(
      decoration: slab,
      child: _InGroup(
        slab: slab,
        outlined: clayOutlines(layered),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[
              if (i > 0)
                const ClayGroove(
                  indent: ClaySpacing.regular,
                  endIndent: ClaySpacing.regular,
                ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}

/// A column of a [ClayTable].
@immutable
class ClayTableColumn {
  /// A column headed [label].
  const ClayTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading.
  final String label;

  /// Whether it holds figures: they stand at its end, in even widths.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// A plain table on a clay card: headings, then rows between soft grooves.
/// Narrower than [minColumnWidth] a column, it scrolls sideways.
///
/// ```dart
/// ClayTable(columns: const [ClayTableColumn('Habit'), ClayTableColumn('Streak', numeric: true)], rows: const [['Walk', '12'], ['Read', '4']])
/// ```
class ClayTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const ClayTable({
    super.key,
    required this.columns,
    required this.rows,
    this.cellBuilder,
    this.minColumnWidth = 96,
    this.style,
  });

  /// The columns.
  final List<ClayTableColumn> columns;

  /// The rows, a cell's words per column.
  final List<List<String>> rows;

  /// A body cell as a widget, by its row and column (0 first), over its text
  /// in [rows]; null keeps the text. It stands in the cell's words and text colour (a
  /// [Text] in it takes them), at the column's end when the column is
  /// numeric. The text still set the column's width.
  final Widget? Function(BuildContext context, int row, int column)?
  cellBuilder;

  /// The narrowest a column may be before the table scrolls.
  final double minColumnWidth;

  /// This table's own style, over [ClayThemeData.tableStyle]: `fill` the
  /// card.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final headStyle = theme.textTheme.caption.copyWith(
      color: c.textSecondary,
      fontWeight: FontWeight.w600,
      fontVariations: clayWeight(FontWeight.w600),
    );
    TextStyle bodyStyle(ClayTableColumn col) => theme.textTheme.body
        .copyWith(
          color: c.text,
          fontFeatures: col.numeric
              ? const [FontFeature.tabularFigures()]
              : null,
        )
        .merge(layered.textStyle);
    final cellPad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: ClaySpacing.small,
          vertical: ClaySpacing.medium,
        );
    Widget row(List<String> cells, {required bool head, int? index}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.small),
      child: Row(
        children: [
          for (final (i, col) in columns.indexed)
            Expanded(
              flex: col.flex,
              child: Padding(
                padding: cellPad,
                child: switch (index == null
                    ? null
                    : cellBuilder?.call(context, index, i)) {
                  final own? => DefaultTextStyle.merge(
                    style: bodyStyle(col),
                    textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: bodyStyle(col).color,
                        size: layered.iconSize,
                      ),
                      child: Align(
                        alignment: col.numeric
                            ? AlignmentDirectional.centerEnd
                            : AlignmentDirectional.centerStart,
                        widthFactor: 1,
                        child: own,
                      ),
                    ),
                  ),
                  null => Text(
                    i < cells.length ? cells[i] : '',
                    textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                    style: head ? headStyle : bodyStyle(col),
                  ),
                },
              ),
            ),
        ],
      ),
    );
    final table = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          child: row([for (final col in columns) col.label], head: true),
        ),
        for (final (r, cells) in rows.indexed) ...[
          const ClayGroove(
            indent: ClaySpacing.regular,
            endIndent: ClaySpacing.regular,
          ),
          Semantics(container: true, child: row(cells, head: false, index: r)),
        ],
      ],
    );
    return layered.constrain(
      ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.raised(
            c,
            color: layered.backgroundColor,
            radius: clayCornerRadius(theme, layered, RawCorner.large),
          ),
          theme,
          layered,
          RawCorner.large,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ClaySpacing.small),
          child: LayoutBuilder(
            builder: (context, box) {
              // Each column as wide as its widest word (large text on a phone),
              // a figure whole ("6 of 7" on one line), and [minColumnWidth]:
              // narrower, the table scrolls rather than break a word or a
              // figure, as a Material table scrolls.
              final shares = columns.fold(0, (sum, col) => sum + col.flex);
              var least = columns.length * minColumnWidth;
              for (final (i, col) in columns.indexed) {
                final word = math.max(
                  clayWidestWord(context, [col.label], headStyle),
                  clayWidestWord(
                    context,
                    [
                      for (final cells in rows)
                        if (i < cells.length) cells[i],
                    ],
                    bodyStyle(col),
                    whole: col.numeric,
                  ),
                );
                least = math.max(
                  least,
                  // A pixel spare: text widths round, and a figure a hair too
                  // wide breaks.
                  (word + 1 + cellPad.horizontal) *
                      shares /
                      math.max(1, col.flex),
                );
              }
              least += 2 * ClaySpacing.small;
              if (!box.hasBoundedWidth || box.maxWidth >= least) return table;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: least, child: table),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// One pair of a [ClayDescriptionList].
@immutable
class ClayDescription {
  /// [term], described by [description].
  const ClayDescription(this.term, this.description);

  /// What is described.
  final Widget term;

  /// What it is.
  final Widget description;
}

/// Terms and what they are, between soft grooves: side by side where there
/// is space, the term over its description where there is not.
///
/// ```dart
/// ClayDescriptionList(entries: const [ClayDescription(Text('Started'), Text('2 November')), ClayDescription(Text('Best streak'), Text('21 days'))])
/// ```
class ClayDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const ClayDescriptionList({super.key, required this.entries, this.style});

  /// The pairs, in order.
  final List<ClayDescription> entries;

  /// This list's own style, over [ClayThemeData.descriptionListStyle]:
  /// `foreground` the descriptions, `textStyle` their words.
  ///
  /// Reads only `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.descriptionListStyle], const {});
    final said = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.text);
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(vertical: ClaySpacing.medium);
    return layered.constrain(
      LayoutBuilder(
        builder: (context, box) {
          final wide = !box.hasBoundedWidth || box.maxWidth >= 360;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, e) in entries.indexed) ...[
                if (i > 0) const ClayGroove(),
                MergeSemantics(
                  child: Padding(
                    padding: pad,
                    child: wide
                        ? Row(
                            // The term and its description on one baseline.
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(
                                flex: 2,
                                child: claySlot(
                                  e.term,
                                  theme.textTheme.secondary,
                                  (w, s) => Text(w, style: s),
                                ),
                              ),
                              const SizedBox(width: ClaySpacing.regular),
                              Expanded(
                                flex: 3,
                                child: claySlot(
                                  e.description,
                                  said,
                                  (w, s) => Text(w, style: s),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              claySlot(
                                e.term,
                                theme.textTheme.secondary,
                                (w, s) => Text(w, style: s),
                              ),
                              const SizedBox(height: ClaySpacing.hairline),
                              claySlot(
                                e.description,
                                said,
                                (w, s) => Text(w, style: s),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// One event of a [ClayTimeline].
@immutable
class ClayTimelineEntry {
  /// An event titled [title].
  const ClayTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
  });

  /// What happened.
  final Widget title;

  /// When, in the reader's words.
  final Widget? time;

  /// More about it.
  final Widget? body;

  /// Whether it has happened: a coral ball; else a cup still to fill.
  final bool done;
}

/// Events down a soft groove: each a ball on the groove (coral once done, a
/// cup before), its title, time and words beside it.
///
/// ```dart
/// ClayTimeline(entries: const [ClayTimelineEntry(title: Text('Started Drink water'), time: Text('2 Nov')), ClayTimelineEntry(title: Text('First week kept'), time: Text('9 Nov'))])
/// ```
class ClayTimeline extends StatelessWidget {
  /// A timeline of [entries], oldest first.
  const ClayTimeline({super.key, required this.entries, this.style});

  /// The events.
  final List<ClayTimelineEntry> entries;

  /// This timeline's own style, over [ClayThemeData.timelineStyle]: `fill`
  /// the balls of events done.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final fill = layered.backgroundColor ?? c.accent;
    final ball = layered.squareOf(20);
    final pad = layered.padding(Directionality.of(context));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          MergeSemantics(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: math.max(32.0, ball + 12),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (i < entries.length - 1)
                          Positioned(
                            top: ball + 4,
                            bottom: 0,
                            child: SizedBox(
                              width: 4,
                              child: ClaySurface(
                                decoration: ClaySurfaceDecoration.well(
                                  c,
                                  color: Color.lerp(c.well, c.track, 0.4),
                                  radius: 2,
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: ClaySpacing.hairline,
                          ),
                          child: SizedBox.square(
                            dimension: ball,
                            child: ClaySurface(
                              decoration: clayStyledDecoration(
                                e.done
                                    ? ClaySurfaceDecoration.raised(
                                        c,
                                        color: fill,
                                        radius: ball / 2,
                                      ).copyWith(elevation: 0.6)
                                    : ClaySurfaceDecoration.well(
                                        c,
                                        color: c.track,
                                        radius: ball / 2,
                                      ),
                                theme,
                                layered,
                                RawCorner.full,
                              ),
                              child: e.done
                                  ? clayGlyph(
                                      context,
                                      RawGlyph.check,
                                      size: layered.iconSize ?? 12,
                                      color: c.onColor(fill),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ClaySpacing.medium),
                  Expanded(
                    child: Padding(
                      padding:
                          pad ??
                          EdgeInsets.only(
                            bottom: i < entries.length - 1
                                ? ClaySpacing.large
                                : 0,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          claySlot(
                            e.title,
                            theme.textTheme.label
                                .copyWith(color: c.text)
                                .merge(layered.textStyle),
                            (w, s) => Text(w, style: s),
                          ),
                          if (e.time != null)
                            claySlot(
                              e.time!,
                              theme.textTheme.caption,
                              (w, s) => Text(w, style: s),
                            ),
                          if (e.body != null) ...[
                            const SizedBox(height: ClaySpacing.tight),
                            claySlot(
                              e.body!,
                              theme.textTheme.secondary,
                              (w, s) => Text(w, style: s),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

/// [name]'s initials, one or two.
String _initials(String name, Locale? locale) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return [
    for (final w in words.take(2)) upperCaseFor(w.characters.first, locale),
  ].join();
}

/// A person as a ball of tinted clay: their picture set in it, or their
/// initials on a pastel picked from their name.
///
/// ```dart
/// const ClayAvatar(name: 'Mia Okafor')
/// ```
class ClayAvatar extends StatelessWidget {
  /// [name]'s avatar.
  const ClayAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.tint,
    this.style,
  });

  /// Who it is: said to a screen reader, and their initials.
  final String name;

  /// Their picture.
  final ImageProvider? image;

  /// Its side.
  final double size;

  /// Its pastel; null: one picked from [name].
  final ClayTint? tint;

  /// This avatar's own style, over [ClayThemeData.avatarStyle]: `fill` the
  /// ball.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final picked =
        tint ??
        ClayTint.values[name.codeUnits.fold<int>(0, (a, b) => a + b) %
            ClayTint.values.length];
    final fill = layered.backgroundColor ?? c.tint(picked);
    final side = layered.squareOf(size);
    final face = clayStyledDecoration(
      ClaySurfaceDecoration.raised(
        c,
        color: fill,
        radius: side / 2,
      ).copyWith(elevation: 0.6),
      theme,
      layered,
      RawCorner.full,
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        EdgeInsets.all(side * 0.06);
    // The picture keeps to the ball's corners less its rim (family rule 8).
    final inner = clayNestedIn(ClaySurfaceDecoration.raised(c), face, pad);
    final picture = image == null
        ? null
        : Image(image: image!, fit: BoxFit.cover);
    return Semantics(
      label: name,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: ClaySurface(
          decoration: face,
          child: picture != null
              ? Padding(
                  padding: pad,
                  child: face.shape == null && face.radius >= side / 2
                      ? ClipOval(child: picture)
                      : ClayCornerClip(
                          radius: inner.radius,
                          shape: inner.shape,
                          child: picture,
                        ),
                )
              // The initials keep their size at any text size, as Material's
              // CircleAvatar keeps them: the ball is fixed, and letters grown
              // with the text would break and spill out of it.
              : Center(
                  child: MediaQuery.withNoTextScaling(
                    child: Text(
                      _initials(name, Localizations.maybeLocaleOf(context)),
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.label
                          .copyWith(
                            color: layered.foregroundColor ?? c.onColor(fill),
                            fontSize: side * 0.38,
                            height: 1,
                          )
                          .merge(layered.textStyle),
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
      ..add(StringProperty('name', name))
      ..add(DoubleProperty('size', size));
  }
}

/// Avatars overlapping in a row, each ringed in the background so they part;
/// past [max], one ball counts the rest.
///
/// ```dart
/// ClayAvatarGroup(avatars: const [ClayAvatar(name: 'Mia'), ClayAvatar(name: 'Sam'), ClayAvatar(name: 'Lee')])
/// ```
class ClayAvatarGroup extends StatelessWidget {
  /// A row of [avatars].
  const ClayAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
    this.style,
  });

  /// The people.
  final List<ClayAvatar> avatars;

  /// How many show before the count.
  final int max;

  /// Each ball's side.
  final double size;

  /// This group's own style, over [ClayThemeData.avatarGroupStyle]: `edge`
  /// the ring round each surface (the background's colour by default), `fill` the
  /// ball that counts the rest, `foreground` its text.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarGroupStyle], const {});
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final size = layered.squareOf(this.size);
    // Each face over a sixth of the one before: enough to read as a group,
    // little enough that initials stay whole.
    final step = size * 0.84;
    final count = shown.length + (rest > 0 ? 1 : 0);
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.hairline);
    // The ring round each face, in the style's outline when it gives one;
    // each face inside keeps to the ring's corners less its width (family
    // rule 8), unless the face's own style gives it a shape.
    final ringFace = clayStyledDecoration(
      ClaySurfaceDecoration.raised(c, radius: (size + 4) / 2),
      theme,
      layered,
      RawCorner.full,
    );
    final outlined = ringFace.shape != null || ringFace.radius < (size + 4) / 2;
    final inner = clayNestedIn(ClaySurfaceDecoration.raised(c), ringFace, pad);
    final innerShape =
        inner.shape ??
        RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(inner.radius),
        );
    final OutlinedBorder ringShape = outlined
        ? ringFace.shape ??
              RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(ringFace.radius),
              )
        : const CircleBorder();
    Widget ring(Widget child) => Container(
      width: size + 4,
      height: size + 4,
      padding: pad,
      decoration: ShapeDecoration(
        shape: switch (ringFace.side) {
          null => ringShape,
          final side => ringShape.copyWith(side: side),
        },
        color: layered.sideColor ?? c.background,
      ),
      child: child,
    );
    return Semantics(
      label: [for (final a in avatars) a.name].join(', '),
      excludeSemantics: true,
      child: SizedBox(
        width: step * (count - 1) + size + 4,
        height: size + 4,
        child: Stack(
          children: [
            for (final (i, a) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                child: ring(
                  ClayAvatar(
                    name: a.name,
                    image: a.image,
                    tint: a.tint,
                    size: size,
                    style: outlined
                        ? RawStyle.layered([
                            a.style,
                            RawStyle.from(shape: innerShape),
                          ])
                        : a.style,
                  ),
                ),
              ),
            if (rest > 0)
              PositionedDirectional(
                start: step * shown.length,
                child: ring(
                  SizedBox.square(
                    dimension: size,
                    child: ClaySurface(
                      decoration: clayNestedIn(
                        clayReliefOf(
                          ClaySurfaceDecoration.raised(
                            c,
                            color: layered.backgroundColor,
                          ),
                          layered,
                        ),
                        ringFace,
                        pad,
                      ),
                      // The count keeps its size, as a face's initials do.
                      child: Center(
                        child: MediaQuery.withNoTextScaling(
                          child: Text(
                            '+$rest',
                            maxLines: 1,
                            softWrap: false,
                            style: theme.textTheme.caption
                                .copyWith(
                                  color: layered.foregroundColor ?? c.text,
                                  fontWeight: FontWeight.w600,
                                  fontVariations: clayWeight(FontWeight.w600),
                                )
                                .merge(layered.textStyle),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A count on a small raised coral pill: alone, or over [child]'s top end
/// corner. Past [max] it reads "99+"; at 0 it hides.
///
/// ```dart
/// const ClayBadge(count: 3, child: Icon(IconData(0x1F514)))
/// ```
class ClayBadge extends StatelessWidget {
  /// A badge of [count].
  const ClayBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The number.
  final int count;

  /// What it sits on.
  final Widget? child;

  /// The most it shows before "+".
  final int maxCount;

  /// What a screen reader says; null: "[count] new".
  final String? semanticLabel;

  /// This badge's own style, over [ClayThemeData.badgeStyle]: `fill` the
  /// pill.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final fill = layered.backgroundColor ?? c.accent;
    final digits = RawWidgetsLocalizations.of(context);
    final words = count > maxCount
        ? '${digits.formatDecimal(maxCount)}+'
        : digits.formatDecimal(count);
    final box = layered.boxOf(
      const BoxConstraints(minWidth: 20, minHeight: 20, maxHeight: 20),
    );
    final height = box.maxHeight.isFinite ? box.maxHeight : 20.0;
    final pill = count <= 0
        ? null
        : ConstrainedBox(
            constraints: box,
            child: ClaySurface(
              decoration: clayStyledDecoration(
                ClaySurfaceDecoration.raised(
                  c,
                  color: fill,
                  radius: height / 2,
                ).copyWith(elevation: 0.5),
                theme,
                layered,
                RawCorner.full,
              ),
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(horizontal: ClaySpacing.tight),
                child: Center(
                  widthFactor: 1,
                  // The count grows with the text up to 1.3 times, as
                  // Material's NavigationBar caps its labels: past that a
                  // count would outgrow the small mark it is.
                  child: Text(
                    words,
                    maxLines: 1,
                    softWrap: false,
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: theme.textTheme.caption
                        .copyWith(
                          color: layered.foregroundColor ?? c.onColor(fill),
                          fontWeight: FontWeight.w600,
                          fontVariations: clayWeight(FontWeight.w600),
                          fontSize: 11,
                          height: 1,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        )
                        .merge(layered.textStyle),
                  ),
                ),
              ),
            ),
          );
    final said = semanticLabel ?? ClayLocalizations.of(context).newCount(count);
    if (child == null) {
      return pill == null
          ? const SizedBox.shrink()
          : Semantics(label: said, excludeSemantics: true, child: pill);
    }
    return Semantics(
      label: count > 0 ? said : null,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          child!,
          // The pill starts 12 inside the part's top end corner and a longer
          // count runs on past it, as Material's Badge grows: the part it
          // marks stays in sight.
          if (pill != null)
            PositionedDirectional(
              top: -6,
              end: 12,
              width: 0,
              height: height,
              child: OverflowBox(
                alignment: AlignmentDirectional.centerStart,
                maxWidth: double.infinity,
                child: ExcludeSemantics(child: pill),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('count', count));
  }
}

/// The colour a [ClayTag] says itself in.
enum ClayTagTone {
  /// Plain clay.
  neutral,

  /// The accent: new, chosen.
  accent,

  /// Done, kept.
  success,

  /// Wrong, behind.
  danger,
}

// A tag's fills in [colors], kept apart: the fills of any two tones stand at
// least ΔE00 15 apart (CIEDE2000), so colour tells a status as well as its
// word. Neutral is plain clay, the palette's tint kept to a quarter, so it
// never reads as a pale accent. Accent, success and danger each take a third
// of their tone; one that would stand nearer than 15 to a tone before it
// (neutral, accent, success, danger) is moulded deeper, a hundredth at a
// time, until it stands clear: Mint's success beside its green key, Clay's
// danger beside its coral one. Worked out once for each set of colours.
final Expando<Map<ClayTagTone, Color>> _tagFillsOf = Expando('ClayTag fills');

Map<ClayTagTone, Color> _tagFills(ClayColors colors) =>
    _tagFillsOf[colors] ??= _workOutTagFills(colors);

const double _tagTonesApart = 15;

// A status's fill this near the key's in hue (CIELAB LCh, in degrees) reads
// as the key's colour at another depth.
const double _keyHueFamily = 30;

// The glyph a status's tag carries when its fill is in the key's hue family.
const Map<ClayTagTone, RawGlyph> _statusGlyphs = {
  ClayTagTone.success: RawGlyph.success,
  ClayTagTone.danger: RawGlyph.error,
};

// The gap between two colours' hues (CIELAB LCh), 0 to 180 degrees.
double _hueGap(Color p, Color q) {
  double hue(Color c) {
    final (_, a, b) = _labOf(c);
    return (math.atan2(b, a) * 180 / math.pi + 360) % 360;
  }

  final gap = (hue(p) - hue(q)).abs();
  return gap > 180 ? 360 - gap : gap;
}

Map<ClayTagTone, Color> _workOutTagFills(ClayColors c) {
  final (l, a, b) = _labOf(Color.lerp(c.well, c.track, 0.3)!);
  final fills = {
    ClayTagTone.neutral: _eightBit(_colorOfLab(l, a * 0.25, b * 0.25)),
  };
  for (final (tone, hue) in [
    (ClayTagTone.accent, c.accent),
    (ClayTagTone.success, c.success),
    (ClayTagTone.danger, c.danger),
  ]) {
    Color? best;
    var bestApart = -1.0;
    for (var step = 34; step <= 90; step++) {
      final fill = _eightBit(Color.lerp(c.well, hue, step / 100)!);
      final apart = fills.values
          .map((other) => _deltaE2000(fill, other))
          .reduce(math.min);
      if (apart > bestApart) {
        best = fill;
        bestApart = apart;
      }
      if (apart >= _tagTonesApart) break;
    }
    fills[tone] = best!;
  }
  return fills;
}

// [c] as the screen shows it, eight bits a channel, so the distances are
// those of the colours painted.
Color _eightBit(Color c) => Color.fromARGB(
  255,
  (c.r * 255).round(),
  (c.g * 255).round(),
  (c.b * 255).round(),
);

// CIELAB (L*, a*, b*) of an sRGB colour, under D65.
(double, double, double) _labOf(Color c) {
  double lin(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  final r = lin(c.r), g = lin(c.g), b = lin(c.b);
  final x = (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047;
  final y = 0.2126729 * r + 0.7151522 * g + 0.0721750 * b;
  final z = (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883;
  double f(double t) => t > 216 / 24389
      ? math.pow(t, 1 / 3).toDouble()
      : (24389 / 27 * t + 16) / 116;
  final fx = f(x), fy = f(y), fz = f(z);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

// The sRGB colour of a CIELAB one, clamped into sRGB.
Color _colorOfLab(double l, double a, double b) {
  final fy = (l + 16) / 116, fx = fy + a / 500, fz = fy - b / 200;
  double inv(double t) =>
      t * t * t > 216 / 24389 ? t * t * t : (116 * t - 16) / (24389 / 27);
  final x = inv(fx) * 0.95047, y = inv(fy), z = inv(fz) * 1.08883;
  double gamma(double v) {
    final c = v.clamp(0.0, 1.0);
    return c <= 0.0031308
        ? 12.92 * c
        : 1.055 * math.pow(c, 1 / 2.4).toDouble() - 0.055;
  }

  return Color.from(
    alpha: 1,
    red: gamma(3.2404542 * x - 1.5371385 * y - 0.4985314 * z),
    green: gamma(-0.9692660 * x + 1.8760108 * y + 0.0415560 * z),
    blue: gamma(0.0556434 * x - 0.2040259 * y + 1.0572252 * z),
  );
}

// CIEDE2000 colour difference (Sharma, Wu and Dalal, 2005), kL = kC = kH = 1.
double _deltaE2000(Color p, Color q) {
  final (l1, a1, b1) = _labOf(p);
  final (l2, a2, b2) = _labOf(q);
  double rad(double d) => d * math.pi / 180;
  double deg(double r) => r * 180 / math.pi;
  final c1 = math.sqrt(a1 * a1 + b1 * b1), c2 = math.sqrt(a2 * a2 + b2 * b2);
  final cb7 = math.pow((c1 + c2) / 2, 7);
  final g = 0.5 * (1 - math.sqrt(cb7 / (cb7 + math.pow(25, 7))));
  final a1p = (1 + g) * a1, a2p = (1 + g) * a2;
  final c1p = math.sqrt(a1p * a1p + b1 * b1);
  final c2p = math.sqrt(a2p * a2p + b2 * b2);
  double hue(double b, double a) =>
      (b == 0 && a == 0) ? 0 : (deg(math.atan2(b, a)) + 360) % 360;
  final h1p = hue(b1, a1p), h2p = hue(b2, a2p);
  var dh = 0.0;
  if (c1p * c2p != 0) {
    dh = h2p - h1p;
    if (dh > 180) dh -= 360;
    if (dh < -180) dh += 360;
  }
  final dl = l2 - l1, dc = c2p - c1p;
  final dH = 2 * math.sqrt(c1p * c2p) * math.sin(rad(dh / 2));
  final lb = (l1 + l2) / 2, cbp = (c1p + c2p) / 2;
  final hb = c1p * c2p == 0
      ? h1p + h2p
      : (h1p - h2p).abs() > 180
      ? (h1p + h2p < 360 ? (h1p + h2p + 360) / 2 : (h1p + h2p - 360) / 2)
      : (h1p + h2p) / 2;
  final t =
      1 -
      0.17 * math.cos(rad(hb - 30)) +
      0.24 * math.cos(rad(2 * hb)) +
      0.32 * math.cos(rad(3 * hb + 6)) -
      0.20 * math.cos(rad(4 * hb - 63));
  final dTheta = 30 * math.exp(-math.pow((hb - 275) / 25, 2));
  final cbp7 = math.pow(cbp, 7);
  final rc = 2 * math.sqrt(cbp7 / (cbp7 + math.pow(25, 7)));
  final sl =
      1 + 0.015 * math.pow(lb - 50, 2) / math.sqrt(20 + math.pow(lb - 50, 2));
  final sc = 1 + 0.045 * cbp, sh = 1 + 0.015 * cbp * t;
  final rt = -math.sin(rad(2 * dTheta)) * rc;
  return math.sqrt(
    math.pow(dl / sl, 2) +
        math.pow(dc / sc, 2) +
        math.pow(dH / sh, 2) +
        rt * (dc / sc) * (dH / sh),
  );
}

/// A tag: a short word on a small pill pressed into the clay, tinted by its
/// [tone]; the word says it too. In every palette, in light and dark mode, the
/// four tones' fills stand apart (CIEDE2000 15 or more): neutral is plain
/// clay, and a status whose colour the key shares (Mint's success, Clay's
/// danger) is moulded deeper and carries its glyph before its word (a check,
/// an alert), since its fill differs from the key's tag mostly in how deep it
/// is. The glyph is not heard: the word says it.
///
/// ```dart
/// const ClayTag(Text('Morning'))
/// ```
class ClayTag extends StatelessWidget {
  /// A tag reading [label].
  const ClayTag(
    this.label, {
    super.key,
    this.tone = ClayTagTone.neutral,
    this.icon,
    this.style,
  });

  /// Its word.
  final Widget label;

  /// Its tint.
  final ClayTagTone tone;

  /// A glyph before the word, in place of the glyph a status in the key's
  /// hue family carries.
  final Widget? icon;

  /// This tag's own style, over [ClayThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tagStyle], const {});
    final fills = _tagFills(c);
    final fill = layered.backgroundColor ?? fills[tone]!;
    final glyph =
        icon ??
        (_statusGlyphs.containsKey(tone) &&
                _hueGap(fills[tone]!, fills[ClayTagTone.accent]!) <
                    _keyHueFamily
            ? clayGlyph(context, _statusGlyphs[tone]!)
            : null);
    // The word in its tone's ink ([ClayColors.tagInks]).
    final words = layered.foregroundColor ?? c.tagTextColors[tone]!;
    // 26 high, and taller with a large text size, as Material's chips grow:
    // the word is never cut. Any height is a pill.
    return ConstrainedBox(
      constraints: layered.boxOf(const BoxConstraints(minHeight: 26)),
      child: ClaySurface(
        decoration: clayStyledDecoration(
          ClaySurfaceDecoration.well(
            c,
            color: fill,
            radius: 999,
          ).copyWith(shadeOpacity: 0.5),
          theme,
          layered,
          RawCorner.full,
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: ClaySpacing.small + 2,
                vertical: ClaySpacing.tight,
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                // The glyph grows with its word.
                ClayGlyphSlot(
                  glyph,
                  size: MediaQuery.textScalerOf(context)
                      .scale(layered.iconSize ?? 14),
                  color: words,
                ),
                const SizedBox(width: ClaySpacing.tight),
              ],
              Flexible(
                child: claySlot(
                  label,
                  theme.textTheme.caption
                      .copyWith(
                        color: words,
                        fontWeight: FontWeight.w600,
                        fontVariations: clayWeight(FontWeight.w600),
                      )
                      .merge(layered.textStyle),
                  (w, s) => RawCapCenter(
                    capHeightFactor: ClayTheme.of(context).capHeightFactor,
                    child: Text(
                      w,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s,
                    ),
                  ),
                  maxLines: 1,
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
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(EnumProperty<ClayTagTone>('tone', tone));
  }
}

/// A picture set into the clay: a well with rounded corners round it, a
/// quiet glyph in its place while it loads or if it cannot.
///
/// ```dart
/// const ClayMedia(image: AssetImage('images/walk.jpg'), semanticLabel: 'A path through birch trees')
/// ```
class ClayMedia extends StatelessWidget {
  /// [image], said as [semanticLabel]; with no image yet, its frame.
  const ClayMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.radius,
    this.style,
  });

  /// The picture; null: the frame and its glyph alone.
  final ImageProvider? image;

  /// What it shows, for a screen reader; '' for a picture that only
  /// decorates.
  final String semanticLabel;

  /// Its shape.
  final double aspectRatio;

  /// How it fills its frame.
  final BoxFit fit;

  /// Its corners; null, the theme's large step ([RawCorner.large] of
  /// [ClayThemeData.shapeScheme]).
  final double? radius;

  /// Its own style, over [ClayThemeData.mediaStyle]: `fill` the frame's
  /// well, `foreground` the glyph shown while there is no picture, `shape`
  /// its corners (over [radius]).
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final radius = clayCornerRadius(
      theme,
      layered,
      RawCorner.large,
      own: this.radius,
    );
    final face = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: layered.backgroundColor,
        radius: radius,
      ),
      theme,
      layered,
      RawCorner.large,
      own: this.radius,
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(ClaySpacing.tight);
    final inner = clayNestedIn(ClaySurfaceDecoration.well(c), face, pad);
    final blank = Center(
      child: clayGlyph(
        context,
        ClayGlyph.image,
        size: 28,
        color: layered.foregroundColor ?? c.textDisabled,
      ),
    );
    return Semantics(
      image: semanticLabel.isNotEmpty,
      label: semanticLabel.isEmpty ? null : semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: ClaySurface(
          decoration: face,
          child: Padding(
            padding: pad,
            // The picture keeps to the well's corners less the rim (family
            // rule 8).
            child: ClayCornerClip(
              radius: inner.radius,
              shape: inner.shape,
              child: image == null
                  ? blank
                  : Image(
                      image: image!,
                      fit: fit,
                      width: double.infinity,
                      height: double.infinity,
                      frameBuilder: (context, child, frame, sync) =>
                          sync || frame != null ? child : blank,
                      errorBuilder: (context, error, stack) => blank,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A place holding the shape of what is loading: a soft cup that breathes
/// slowly (still under Reduce Motion).
///
/// ```dart
/// const ClaySkeleton(width: 160, height: 16)
/// ```
class ClaySkeleton extends StatefulWidget {
  /// A skeleton [width] by [height]; null width spans its parent.
  const ClaySkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.style,
  });

  /// Its width; null spans its parent.
  final double? width;

  /// Its height.
  final double height;

  /// Its corners; null: half its height.
  final double? radius;

  /// Its own style, over [ClayThemeData.skeletonStyle]: `fill` the deeper
  /// end of its breath.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final ClayStyle? style;

  @override
  State<ClaySkeleton> createState() => _ClaySkeletonState();
}

class _ClaySkeletonState extends State<ClaySkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _breath.value = 0.5;
      _breath.stop();
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.skeletonStyle], const {});
    final base = layered.backgroundColor ?? Color.lerp(c.well, c.track, 0.25)!;
    final size = layered.sizeOf(
      Size(widget.width ?? double.infinity, widget.height),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: AnimatedBuilder(
          animation: _breath,
          builder: (context, _) => ClaySurface(
            decoration: clayStyledDecoration(
              ClaySurfaceDecoration.well(
                c,
                color: Color.lerp(
                  base,
                  c.well,
                  Curves.easeInOut.transform(_breath.value),
                ),
                radius: widget.radius ?? size.height / 2,
              ),
              theme,
              layered,
              RawCorner.full,
            ),
          ),
        ),
      ),
    );
  }
}

/// A meter: how much of a known whole, as a groove filled in coral (in the
/// danger red past [high]), its name and value above it.
///
/// ```dart
/// const ClayMeter(value: 6, max: 8, label: Text('Glasses today'), valueText: '6 of 8')
/// ```
class ClayMeter extends StatelessWidget {
  /// A meter at [value] of [max].
  const ClayMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.style,
  });

  /// How much.
  final double value;

  /// What it measures.
  final Widget label;

  /// The whole.
  final double max;

  /// Past this it turns to the danger red.
  final double? high;

  /// The value in words; null: a percentage in the reader's digits.
  final String? valueText;

  /// This meter's own style, over [ClayThemeData.meterStyle]: `fill` the
  /// run.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final share = max <= 0 ? 0.0 : (value / max).clamp(0.0, 1.0);
    final over = high != null && value > high!;
    final fill = over ? c.danger : (layered.backgroundColor ?? c.accent);
    final said =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(share);
    final track = layered.sizeOf(const Size(double.infinity, 12));
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, 0.45),
        radius: track.height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
    );
    return Semantics(
      label: clayTextOf(label),
      value: said,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The figure stands at the end of the label's line, or under it
          // where the two don't fit beside each other.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ClaySpacing.small,
            children: [
              claySlot(
                label,
                theme.textTheme.label
                    .copyWith(color: c.text)
                    .merge(layered.textStyle),
                (w, s) => Text(w, style: s),
              ),
              Text(
                said,
                style: theme.textTheme.secondary
                    .copyWith(
                      color: over ? c.dangerText : c.textSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    )
                    .merge(layered.textStyle),
              ),
            ],
          ),
          const SizedBox(height: ClaySpacing.small),
          SizedBox(
            height: track.height,
            width: track.width,
            child: ClaySurface(
              decoration: groove,
              child: ClaySpring(
                target: share,
                damping: ClayTheme.of(context).motion.liftSpring.dampingRatio,
                stiffness: ClayTheme.of(context).motion.liftSpring.stiffness,
                builder: (context, t) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: t.clamp(0.0, 1.0),
                  child: t <= 0.001
                      ? const SizedBox.shrink()
                      // The fill keeps to the groove's corners (family
                      // rule 8).
                      : ClaySurface(
                          decoration: clayNestedIn(
                            ClaySurfaceDecoration.raised(
                              c,
                              color: fill,
                            ).copyWith(shadowOpacity: 0),
                            groove,
                            EdgeInsets.zero,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What a [ClayBanner] says itself as.
enum ClayBannerTone {
  /// Something to know.
  info,

  /// Something done.
  success,

  /// Something to watch.
  warning,

  /// Something wrong.
  danger,
}

/// A banner across a page: a clay card faintly tinted by its [tone], a ball
/// with its glyph, its title and message, and keys to act on it. A [live]
/// banner is said as it appears.
///
/// ```dart
/// const ClayBanner(title: Text('Reminders are off'), message: Text('Turn them on in Settings to be nudged.'), tone: ClayBannerTone.warning)
/// ```
class ClayBanner extends StatelessWidget {
  /// A banner titled [title].
  const ClayBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = ClayBannerTone.info,
    this.icon,
    this.actions = const [],
    this.live = false,
    this.style,
  });

  /// What it says first.
  final Widget title;

  /// More.
  final Widget? message;

  /// Its tint and glyph.
  final ClayBannerTone tone;

  /// Its glyph; null: its tone's.
  final Widget? icon;

  /// Keys to act on it, at its foot.
  final List<Widget> actions;

  /// Whether a screen reader says it as it appears.
  final bool live;

  /// This banner's own style, over [ClayThemeData.bannerStyle]: `fill` the
  /// card.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    final (hue, glyph) = switch (tone) {
      ClayBannerTone.info => (c.tint(ClayTint.sky), RawGlyph.info),
      ClayBannerTone.success => (c.success, RawGlyph.success),
      ClayBannerTone.warning => (c.tint(ClayTint.butter), RawGlyph.warning),
      ClayBannerTone.danger => (c.danger, RawGlyph.error),
    };
    final glyphSize = layered.iconSize ?? 18;
    final ball = math.max(36.0, glyphSize * 2);
    return Semantics(
      liveRegion: live,
      container: true,
      child: layered.constrain(
        ClaySurface(
          decoration: clayStyledDecoration(
            ClaySurfaceDecoration.raised(
              c,
              color: layered.backgroundColor ?? Color.lerp(c.clay, hue, 0.12),
              radius: clayCornerRadius(theme, layered, RawCorner.large),
            ),
            theme,
            layered,
            RawCorner.large,
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(ClaySpacing.regular),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox.square(
                  dimension: ball,
                  child: ClaySurface(
                    decoration: ClaySurfaceDecoration.raised(
                      c,
                      color: hue,
                      radius: ball / 2,
                    ).copyWith(elevation: 0.6),
                    child: ClayGlyphSlot(
                      icon ?? clayGlyph(context, glyph),
                      size: glyphSize,
                      color: c.onColor(hue),
                    ),
                  ),
                ),
                const SizedBox(width: ClaySpacing.medium),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          // The title's cap height level with the ball.
                          top: ClaySpacing.tight + ClaySpacing.hairline,
                        ),
                        child: claySlot(
                          title,
                          theme.textTheme.label
                              .copyWith(color: c.text)
                              .merge(layered.textStyle),
                          (w, s) => Text(w, style: s),
                        ),
                      ),
                      if (message != null) ...[
                        const SizedBox(height: ClaySpacing.hairline),
                        claySlot(
                          message!,
                          theme.textTheme.secondary.merge(layered.textStyle),
                          (w, s) => Text(w, style: s),
                        ),
                      ],
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: ClaySpacing.medium),
                        Wrap(
                          spacing: ClaySpacing.small,
                          runSpacing: ClaySpacing.small,
                          children: actions,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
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
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(EnumProperty<ClayBannerTone>('tone', tone));
  }
}

/// Which state a [ClayStateView] shows.
enum ClayState {
  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// On its way.
  loading,

  /// Done.
  success,
}

/// What a place says when it has nothing to show: a big ball of clay (a cup
/// pressed in when empty, coral when done, rose when wrong, a spinner while
/// loading), a title, a line and the keys to move on. It spans its parent,
/// its text centred.
///
/// ```dart
/// ClayStateView(state: ClayState.empty, title: const Text('No habits yet'), message: const Text('Start with one small thing.'), actions: [ClayButton.filled(onPressed: () {}, child: const Text('New habit'))])
/// ```
class ClayStateView extends StatelessWidget {
  /// A [state] view titled [title].
  const ClayStateView({
    super.key,
    required this.state,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// Which state.
  final ClayState state;

  /// What it says first.
  final Widget title;

  /// More.
  final Widget? message;

  /// Its glyph; null: its state's.
  final Widget? icon;

  /// Keys to move on.
  final List<Widget> actions;

  /// This view's own style, over [ClayThemeData.stateViewStyle]: `fill`
  /// the ball.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.stateViewStyle], const {});
    final ball = layered.squareOf(72);
    final glyph =
        icon ??
        clayGlyph(context, switch (state) {
          ClayState.empty => ClayGlyph.empty,
          ClayState.error => ClayGlyph.offline,
          ClayState.loading => RawGlyph.busy,
          ClayState.success => RawGlyph.check,
        });
    final face = switch (state) {
      ClayState.empty => ClaySurfaceDecoration.well(
        c,
        color: layered.backgroundColor,
        radius: ball / 2,
      ),
      ClayState.error => ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor ?? c.tint(ClayTint.rose),
        radius: ball / 2,
      ),
      ClayState.loading => ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor,
        radius: ball / 2,
      ),
      ClayState.success => ClaySurfaceDecoration.raised(
        c,
        color: layered.backgroundColor ?? c.accent,
        radius: ball / 2,
      ),
    };
    final ink = state == ClayState.empty
        ? c.textSecondary
        : c.onColor(face.color);
    final styled = clayStyledDecoration(face, theme, layered, RawCorner.full);
    return Semantics(
      container: true,
      liveRegion: state != ClayState.empty,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.symmetric(
              horizontal: ClaySpacing.regular,
              vertical: ClaySpacing.extraLarge,
            ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: SizedBox.square(
                dimension: ball,
                child: ClaySurface(
                  decoration: styled,
                  child: Center(
                    child: state == ClayState.loading
                        ? const ClaySpinner(size: 32)
                        : ExcludeSemantics(
                            child: ClayGlyphSlot(
                              glyph,
                              size: layered.iconSize ?? 30,
                              color: ink,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: ClaySpacing.large),
            Semantics(
              header: true,
              child: claySlot(
                title,
                theme.textTheme.title
                    .copyWith(color: c.text)
                    .merge(layered.textStyle),
                (w, s) => Text(w, textAlign: TextAlign.center, style: s),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: ClaySpacing.small),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: claySlot(
                    message!,
                    theme.textTheme.secondary,
                    (w, s) => Text(w, textAlign: TextAlign.center, style: s),
                  ),
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: ClaySpacing.large),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: ClaySpacing.small,
                runSpacing: ClaySpacing.small,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<ClayState>('state', state))
      ..add(DiagnosticsProperty<Widget>('title', title));
  }
}
