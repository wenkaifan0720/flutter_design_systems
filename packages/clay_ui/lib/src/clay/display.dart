/// Claymorphism's disclosures and accordion, table, description list, timeline,
/// avatars, badge, tags, pictures, skeletons, meter, banner and status views.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'charts.dart' show claySeriesColor;
import 'feedback.dart' show ClaySpinner;
import 'fonts.dart';
import 'localizations.dart';
import 'merge.dart';
import 'shared/corners.dart';
import 'shared/menu.dart' show ClayChevronPainter;
import 'shared/plain_corners.dart';
import 'shared/spring.dart';
import 'shared/words_fit.dart';
import 'lists.dart' show ClayGroove;
import 'surface.dart';
import 'theme.dart';
import 'shared/glyph_slot.dart';
import 'shared/slot.dart';
import 'shared/mound.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A section that opens and closes with a press on its title. To put several on
/// one card, use a [ClayDisclosureGroup], or a [ClayAccordion], where [value]
/// names each one.
///
/// ```dart
/// ClayDisclosure(title: const Text('Why it matters'), child: const Text('A glass before coffee.'))
/// ```
class ClayDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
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

  /// The title, usually a [Text].
  final Widget title;

  /// The content shown while it is open.
  final Widget child;

  /// A second text below the title.
  final Widget? subtitle;

  /// Whether it is open, if you keep the state yourself; null lets it keep its
  /// own.
  final bool? expanded;

  /// Whether it is open at first, if you don't give [expanded].
  final bool initiallyExpanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// What stands for it in a [ClayAccordion]. If null, it keeps by itself
  /// whether it is open.
  final Object? value;

  /// The level of the title as a heading, from 1 to 6, for a screen reader.
  /// Null is a heading without a level in a group, and no heading outside of
  /// one.
  final int? headingLevel;

  /// The style; it overrides [ClayThemeData.disclosureStyle].
  ///
  /// Doesn't use `iconSize`.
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
          final around = clayPlateInset(slab.radius, theme.rowHeight);
          final inset = EdgeInsets.all(around);
          // The words stay where they are, however far in the well stands.
          const least = ClaySpacing.tight;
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
                  BoxConstraints(minHeight: theme.rowHeight - 2 * around),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: ClaySpacing.medium + least - around,
                        vertical: ClaySpacing.small + least - around,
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

/// [ClayDisclosure]s below each other on one card, each open or closed by
/// itself. To allow only one open, use a [ClayAccordion].
///
/// ```dart
/// ClayDisclosureGroup(children: [ClayDisclosure(title: const Text('Reminders'), child: const Text('Each habit sets its own.'))])
/// ```
class ClayDisclosureGroup extends StatelessWidget {
  /// A group of [children].
  const ClayDisclosureGroup({super.key, required this.children, this.style});

  /// The disclosures.
  final List<Widget> children;

  /// The style; it overrides [ClayThemeData.disclosureStyle]. Uses only
  /// `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<Object?>(
    child: _DisclosureCard(style: style, children: children),
  );
}

/// Sections that open and close on one card, several at once or, if [multiple]
/// is false, one at a time. Give each [ClayDisclosure] a `value`.
///
/// The accordion keeps which ones are open, unless you set [expanded].
///
/// ```dart
/// ClayAccordion<String>(multiple: false, initiallyExpanded: const {'water'}, children: const [ClayDisclosure(value: 'water', title: Text('Water'), child: Text('A glass before coffee.')), ClayDisclosure(value: 'walk', title: Text('Walk'), child: Text('Ten minutes after lunch.'))])
/// ```
class ClayAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [ClayDisclosure]s.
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

  /// The sections, in order.
  final List<Widget> children;

  /// The values of the open sections. If null, the accordion keeps them itself.
  final Set<T>? expanded;

  /// The values of the sections that are open at first, if [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the open section can be closed when [multiple] is false.
  final bool collapsible;

  /// The style; it overrides [ClayThemeData.disclosureStyle]. Uses only
  /// `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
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
  /// A column with [label].
  const ClayTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The label.
  final String label;

  /// Whether it holds numbers, which are then at the end of the column.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

/// A simple table. If a column would be narrower than [minColumnWidth], it
/// scrolls sideways. For one whose rows can be sorted and selected, use a
/// [ClayDataTable].
///
/// ```dart
/// ClayTable(columns: const [ClayTableColumn('Habit'), ClayTableColumn('Streak', numeric: true)], rows: const [['Walk', '12'], ['Read', '4']])
/// ```
class ClayTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const ClayTable({
    super.key,
    required this.columns,
    required this.rows,
    this.cellBuilder,
    this.minColumnWidth = 96,
    this.style,
  });

  /// The columns, in order.
  final List<ClayTableColumn> columns;

  /// The rows, each with a text for every column.
  final List<List<String>> rows;

  /// Builds the content of a cell in place of its text; null shows the text.
  /// The first row and the first column are 0. The text in [rows] still sets
  /// the width of the column.
  final Widget? Function(BuildContext context, int row, int column)?
  cellBuilder;

  /// The narrowest a column gets before the table scrolls.
  final double minColumnWidth;

  /// The style; it overrides [ClayThemeData.tableStyle]. `backgroundColor` is
  /// for the card.
  ///
  /// Doesn't use `foregroundColor`.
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

/// A term with its value in a [ClayDescriptionList].
@immutable
class ClayDescription {
  /// [term] with its [description].
  const ClayDescription(this.term, this.description);

  /// The term.
  final Widget term;

  /// The value, usually a [Text].
  final Widget description;
}

/// A list of terms with their values, such as for an order or a device. With
/// too little space, a value is below its term.
///
/// ```dart
/// ClayDescriptionList(entries: const [ClayDescription(Text('Started'), Text('2 November')), ClayDescription(Text('Best streak'), Text('21 days'))])
/// ```
class ClayDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const ClayDescriptionList({super.key, required this.entries, this.style});

  /// The terms and values, in order.
  final List<ClayDescription> entries;

  /// The style; it overrides [ClayThemeData.descriptionListStyle]. Uses only
  /// `foregroundColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`
  /// and `textStyle`.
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

/// One entry of a [ClayTimeline].
@immutable
class ClayTimelineEntry {
  /// An entry with [title].
  const ClayTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = true,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// The time, as text.
  final Widget? time;

  /// A second text below the title.
  final Widget? body;

  /// Whether it has happened. Its dot is then filled.
  final bool done;

  /// A small widget in place of the dot, such as a `ClayWorkMark`, 20 wide at
  /// the normal text size. [done] isn't shown then.
  final Widget? mark;
}

/// Events in order along a line, each with a dot, which is filled if it has
/// happened.
///
/// ```dart
/// ClayTimeline(entries: const [ClayTimelineEntry(title: Text('Started Drink water'), time: Text('2 Nov')), ClayTimelineEntry(title: Text('First week kept'), time: Text('9 Nov'))])
/// ```
class ClayTimeline extends StatelessWidget {
  /// A timeline of [entries], the oldest first.
  const ClayTimeline({super.key, required this.entries, this.style});

  /// The entries, in order.
  final List<ClayTimelineEntry> entries;

  /// The style; it overrides [ClayThemeData.timelineStyle]. `backgroundColor`
  /// is for the dots of what has happened.
  ///
  /// Doesn't use `foregroundColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final fill = layered.backgroundColor ?? c.accent;
    final ball = layered.squareOf(20);
    final mark = MediaQuery.textScalerOf(context).scale(20);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(ball, mark)
        : ball;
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
                    width: math.max(32.0, wide + 12),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (i < entries.length - 1)
                          Positioned(
                            top: (e.mark == null ? ball : mark) + 4,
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
                          child:
                              e.mark ??
                              SizedBox.square(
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
                                    alwaysRound: true,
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

/// The first letters of a name, two at most.
String _initials(String name, Locale? locale) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return [
    for (final w in words.take(2)) upperCaseFor(w.characters.first, locale),
  ].join();
}

// Initials on a ball [side] across.
TextStyle _avatarLetters(
  ClayThemeData theme,
  RawStyleOf layered,
  double side, {
  Color? color,
}) => theme.textTheme.label
    .copyWith(color: color, fontSize: side * 0.38, height: 1)
    .merge(layered.textStyle);

/// An avatar: the picture of a person, or their initials if there is none.
///
/// ```dart
/// const ClayAvatar(name: 'Mia Okafor')
/// ```
class ClayAvatar extends StatelessWidget {
  /// An avatar for the person called [name].
  const ClayAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.tint,
    this.style,
  });

  /// The name, for the initials and for a screen reader.
  final String name;

  /// The picture; null shows the initials.
  final ImageProvider? image;

  /// The width and height.
  final double size;

  /// The colour behind the initials; null chooses one by the [name].
  final ClayTint? tint;

  /// The style; it overrides [ClayThemeData.avatarStyle].
  ///
  /// Doesn't use `iconSize`.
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
      alwaysRound: true,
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
                      style: _avatarLetters(
                        theme,
                        layered,
                        side,
                        color: layered.foregroundColor ?? c.onColor(fill),
                      ),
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

/// The avatars of several people, one over the other. Above [max], the last one
/// shows how many more there are.
///
/// ```dart
/// ClayAvatarGroup(avatars: const [ClayAvatar(name: 'Mia'), ClayAvatar(name: 'Sam'), ClayAvatar(name: 'Lee')])
/// ```
class ClayAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const ClayAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 36,
    this.style,
  });

  /// The avatars.
  final List<ClayAvatar> avatars;

  /// How many avatars show at most.
  final int max;

  /// The width and height of an avatar.
  final double size;

  /// The style; it overrides [ClayThemeData.avatarGroupStyle]. `sideColor` is
  /// for the ring round each avatar, and `backgroundColor` and
  /// `foregroundColor` for the number of those that don't show.
  ///
  /// Doesn't use `iconSize`. Also uses `sideColor`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarGroupStyle], const {});
    final shown = avatars.take(max).toList();
    final rest = avatars.length - shown.length;
    final size = layered.squareOf(this.size);
    final count = shown.length + (rest > 0 ? 1 : 0);
    // Each face over a sixth of the one before: enough to read as a group;
    // less where the initials would not stay whole.
    final step = avatarGroupStep(
      context,
      step: size * 0.84,
      size: size,
      ring: 2,
      initials: [
        for (final (i, a) in shown.indexed)
          if (i < count - 1 && a.image == null)
            (
              _initials(a.name, Localizations.maybeLocaleOf(context)),
              _avatarLetters(
                theme,
                RawStyleOf([a.style, theme.avatarStyle], const {}),
                size,
              ),
            ),
      ],
    );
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
      alwaysRound: true,
    );
    final outlined = ringFace.shape != null || ringFace.radius < (size + 4) / 2;
    final inner = clayNestedIn(ClaySurfaceDecoration.raised(c), ringFace, pad);
    final innerShape =
        inner.shape ?? clayCornerBorder(BorderRadius.circular(inner.radius));
    final OutlinedBorder ringShape = outlined
        ? ringFace.shape ??
              clayCornerBorder(BorderRadius.circular(ringFace.radius))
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
                            '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}',
                            // "+2" in either direction.
                            textDirection: TextDirection.ltr,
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

/// A badge: a small number, alone or over the corner of [child]. At 0 it
/// doesn't show.
///
/// ```dart
/// const ClayBadge(count: 3, child: Icon(IconData(0x1F514)))
/// ```
class ClayBadge extends StatelessWidget {
  /// A badge with [count].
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

  /// What it marks; null shows the badge on its own.
  final Widget? child;

  /// The largest number shown. Above it, a plus sign follows, such as "99+".
  final int maxCount;

  /// What a screen reader reads for it, such as "3 new"; null reads what the
  /// badge shows.
  final String? semanticLabel;

  /// The style; it overrides [ClayThemeData.badgeStyle].
  ///
  /// Doesn't use `iconSize`.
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

/// What a [ClayTag] means, which decides its colour.
enum ClayTagTone {
  /// No special meaning.
  neutral,

  /// Something new or chosen, in the accent colour.
  accent,

  /// Something done or going well.
  success,

  /// Something wrong.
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

/// A small label for a state or a category. It can't be pressed.
///
/// ```dart
/// const ClayTag(Text('Morning'))
/// ```
class ClayTag extends StatelessWidget {
  /// A tag with [label].
  const ClayTag(
    this.label, {
    super.key,
    this.tone = ClayTagTone.neutral,
    this.icon,
    this.style,
  });

  /// The text, usually a [Text].
  final Widget label;

  /// What it means, which decides its colour and mark.
  final ClayTagTone tone;

  /// An icon before the text. Without one, a tag for success or danger has a
  /// mark if its colour is close to the accent colour.
  final Widget? icon;

  /// The style; it overrides [ClayThemeData.tagStyle].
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
    // The word in its tone's ink ([ClayColors.tagTextColors]).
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

/// A picture with round corners. While it loads, or if it can't be loaded, an
/// icon is in its place.
///
/// ```dart
/// const ClayMedia(image: AssetImage('images/walk.jpg'), semanticLabel: 'A path through birch trees')
/// ```
class ClayMedia extends StatelessWidget {
  /// The picture [image].
  const ClayMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 4 / 3,
    this.fit = BoxFit.cover,
    this.radius,
    this.style,
  });

  /// The picture; null shows only the icon.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader; use an empty text for a
  /// picture that is only decoration.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// The corner radius; the theme's [RawCorner.large] when null.
  final double? radius;

  /// The style; it overrides [ClayThemeData.mediaStyle]. `backgroundColor` and
  /// `foregroundColor` are for the place of a picture that isn't there.
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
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

/// A placeholder in the shape of content that is still loading. It moves
/// slowly, but not with Reduce Motion.
///
/// ```dart
/// const ClaySkeleton(width: 160, height: 16)
/// ```
class ClaySkeleton extends StatelessWidget {
  /// A placeholder that is [width] by [height]. Without a [width] it is as wide
  /// as its place.
  const ClaySkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.style,
  });

  /// The width; null fills the width, or is 160 in a [Row], which sets no
  /// limit.
  final double? width;

  /// The height.
  final double height;

  /// The corner radius; null rounds the ends fully.
  final double? radius;

  /// The style; it overrides [ClayThemeData.skeletonStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `textStyle` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.skeletonStyle], const {});
    final base = layered.backgroundColor ?? Color.lerp(c.well, c.track, 0.25)!;
    final size = layered.sizeOf(Size(width ?? double.infinity, height));
    return ExcludeSemantics(
      child: LimitedBox(
        maxWidth: size.width.isFinite ? size.width : 160,
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: RawLoopBuilder(
            time: const Duration(milliseconds: 1400),
            running: !still,
            reverse: true,
            builder: (context, breath, _) => ClaySurface(
              decoration: clayStyledDecoration(
                ClaySurfaceDecoration.well(
                  c,
                  color: Color.lerp(
                    base,
                    c.well,
                    Curves.easeInOut.transform(still ? 0.5 : breath),
                  ),
                  radius: radius ?? size.height / 2,
                ),
                theme,
                layered,
                RawCorner.full,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A meter: a bar that shows how much of a whole there is, such as the storage
/// of a phone. For several values in one bar, use [ClayMeter.parts]. For the
/// progress of a task, use a [ClayProgressBar]. ```dart const ClayMeter(value:
/// 6, max: 8, label: Text('Glasses today'), valueText: '6 of 8') ```
///
/// ```dart
/// const ClayMeter(value: 6, max: 8, label: Text('Glasses today'), valueText: '6 of 8')
/// ```
class ClayMeter extends StatelessWidget {
  /// A meter at [value], of [max].
  const ClayMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.style,
  }) : parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with several [parts] of a whole, each in its own colour, with a
  /// row below for the name and the value of each. A mouse, a tap or the arrow
  /// keys pick one, and the others get paler.
  ///
  /// ```dart
  /// ClayMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB')
  /// ```
  const ClayMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    required this.label,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.valueText,
    this.style,
  }) : value = 0,
       max = 1,
       high = null;

  /// What the whole consists of, with [ClayMeter.parts]; null for a single
  /// value.
  final List<RawMeterPart>? parts;

  /// The whole that the [parts] belong to. If it is null or less than their
  /// sum, the sum is used.
  final double? total;

  /// The name of what is left of [total], such as "Free", which can then be
  /// picked too; null leaves it empty.
  final String? freeLabel;

  /// Writes the value of one of the [parts], such as "84.2 GB"; null writes the
  /// number in the user's language.
  final String Function(double value)? formatValue;

  /// Whether the rows with the names and values show below.
  final bool legend;

  /// Called with the index in [parts] of the one that is picked, with the
  /// length of [parts] for what is free, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// What it measures, above the bar; usually a [Text].
  final Widget label;

  /// The value of a full bar.
  final double max;

  /// The bar is red for a value above this; null for never.
  final double? high;

  /// A text for the value, at the end of the line of the [label]; null shows a
  /// percentage, or nothing for [ClayMeter.parts].
  final String? valueText;

  /// The style; it overrides [ClayThemeData.meterStyle]. `backgroundColor` is
  /// for the bar. The [parts] have colours of their own.
  ///
  /// Doesn't use `foregroundColor`, `padding` and `iconSize`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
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
      alwaysRound: true,
    );
    return RawValueSemantics(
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'));
  }
}

// A meter of several parts: its label and value, the pieces in their groove, and
// a line for each.
class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final ClayMeter meter;

  // The clay between two pieces, and round them in the groove.
  static const double _seam = 3, _rim = 2;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([meter.style, theme.meterStyle], const {});
    final track = layered.sizeOf(const Size(double.infinity, 18));
    final groove = clayStyledDecoration(
      ClaySurfaceDecoration.well(
        c,
        color: Color.lerp(c.well, c.track, 0.45),
        radius: track.height / 2,
      ),
      theme,
      layered,
      RawCorner.full,
      alwaysRound: true,
    );
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: clayTextOf(meter.label) ?? '',
      motion: theme.motion.lift,
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: ClaySpacing.small,
            children: [
              claySlot(
                meter.label,
                theme.textTheme.label
                    .copyWith(color: c.text)
                    .merge(layered.textStyle),
                (w, s) => Text(w, style: s),
              ),
              if (meter.valueText case final said?)
                Text(
                  said,
                  style: theme.textTheme.secondary
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .merge(layered.textStyle),
                ),
            ],
          ),
          const SizedBox(height: ClaySpacing.tight),
          RawPartsMeterBar(
            child: Padding(
              // A little more to point at than the groove itself.
              padding: const EdgeInsets.symmetric(vertical: ClaySpacing.tight),
              child: SizedBox(
                height: track.height,
                width: track.width,
                child: ClaySurface(
                  decoration: groove,
                  child: Padding(
                    padding: const EdgeInsets.all(_rim),
                    child: LayoutBuilder(
                      builder: (context, box) =>
                          _pieces(context, details, groove, box.maxWidth),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (meter.legend) ...[
            const SizedBox(height: ClaySpacing.tight),
            _legend(context, details, layered),
          ],
        ],
      ),
    );
  }

  Color _clayOf(ClayColors c, RawPartsMeterDetails details, int i) =>
      details.parts[i].color ?? claySeriesColor(c, i);

  Widget _pieces(
    BuildContext context,
    RawPartsMeterDetails details,
    ClaySurfaceDecoration groove,
    double width,
  ) {
    final c = ClayTheme.of(context).colors;
    final piece = clayNestedIn(
      ClaySurfaceDecoration.raised(c),
      groove,
      const EdgeInsets.all(_rim),
    );
    final children = <Widget>[];
    var from = 0.0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final start = math.max(from, part.start * width);
      final end = math.max(
        start + 6,
        math.min((part.start + part.share) * width - _seam, width),
      );
      from = end + _seam;
      final picked = details.active == i;
      final back = details.active != null && !picked;
      final colour = _clayOf(c, details, i);
      children.add(
        PositionedDirectional(
          start: start,
          width: end - start,
          top: 0,
          bottom: 0,
          child: AnimatedClaySurface(
            decoration: piece
                .tinted(
                  c,
                  back ? Color.lerp(colour, groove.color, 0.6)! : colour,
                )
                .copyWith(
                  elevation: picked
                      ? 1.4
                      : back
                      ? 0.25
                      : 0.6,
                  lift: picked ? 1 : 0,
                ),
          ),
        ),
      );
    }
    return Stack(clipBehavior: Clip.none, children: children);
  }

  Widget _legend(
    BuildContext context,
    RawPartsMeterDetails details,
    RawStyleOf layered,
  ) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final scaler = MediaQuery.textScalerOf(context);
    final words = theme.textTheme.body
        .copyWith(color: c.text)
        .merge(layered.textStyle);
    final all = [...details.parts, ?details.free];
    final dot = scaler.scale(14);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      final keys = picked && details.states.contains(WidgetState.focused);
      return RawPartsMeterItem(
        index: i,
        child: AnimatedClaySurface(
          decoration: clayMound(
            c,
            {if (picked) WidgetState.hovered, if (keys) WidgetState.focused},
            radius: clayCornerBetween(theme, 12),
          ).copyWith(focus: keys ? 1 : 0, focusColor: c.focus),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(
                36,
                RawTapTargets.of(context).sizeOn().height,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpacing.small,
                vertical: ClaySpacing.tight,
              ),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: dot,
                    // What is free is a hollow, as in the groove.
                    child: ClaySurface(
                      decoration: free
                          ? ClaySurfaceDecoration.well(
                              c,
                              color: c.track,
                              radius: dot / 2,
                            )
                          : ClaySurfaceDecoration.raised(
                              c,
                              color: _clayOf(c, details, i),
                              radius: dot / 2,
                            ).copyWith(elevation: 0.6),
                    ),
                  ),
                  const SizedBox(width: ClaySpacing.small),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: ClaySpacing.small,
                      children: [
                        Text(all[i].label, style: words),
                        Text(
                          all[i].valueText,
                          style: words.copyWith(
                            fontWeight: FontWeight.w600,
                            fontVariations: clayWeight(FontWeight.w600),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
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

    return LayoutBuilder(
      builder: (context, box) {
        const gap = ClaySpacing.medium;
        final two = box.maxWidth >= scaler.scale(198) * 2 + gap;
        final across = two ? (box.maxWidth - gap) / 2 : box.maxWidth;
        return Wrap(
          spacing: gap,
          children: [
            for (var i = 0; i < all.length; i++)
              SizedBox(width: across, child: row(i)),
          ],
        );
      },
    );
  }
}

/// What a [ClayBanner] means, which decides its colour and its icon.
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

/// A message in the page, with an icon for its [tone], a [title], a [message]
/// and buttons, [actions].
///
/// ```dart
/// const ClayBanner(title: Text('Reminders are off'), message: Text('Turn them on in Settings to be nudged.'), tone: ClayBannerTone.warning)
/// ```
class ClayBanner extends StatelessWidget {
  /// A banner with [title].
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

  /// The title.
  final Widget title;

  /// The text.
  final Widget? message;

  /// What the message means, which decides its colour and its icon.
  final ClayBannerTone tone;

  /// The icon; null uses the one of [tone].
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether a screen reader reads it as soon as it appears.
  final bool live;

  /// The style; it overrides [ClayThemeData.bannerStyle]. `backgroundColor` is
  /// for the card.
  ///
  /// Doesn't use `foregroundColor`.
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

/// What a [ClayStateView] says about a page.
enum ClayState {
  /// Nothing here yet.
  empty,

  /// Something went wrong.
  error,

  /// It is loading.
  loading,

  /// It is done.
  success,
}

/// A message in the middle of a page that is empty, loading, failed or done,
/// with what to do next.
///
/// ```dart
/// ClayStateView(state: ClayState.empty, title: const Text('No habits yet'), message: const Text('Start with one small thing.'), actions: [ClayButton.filled(onPressed: () {}, child: const Text('New habit'))])
/// ```
class ClayStateView extends StatelessWidget {
  /// A view of [state] with [title].
  const ClayStateView({
    super.key,
    required this.state,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
    this.style,
  });

  /// The state.
  final ClayState state;

  /// The title.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// The icon; null uses the one of [state].
  final Widget? icon;

  /// Buttons to go on.
  final List<Widget> actions;

  /// The style; it overrides [ClayThemeData.stateViewStyle]. `backgroundColor`
  /// is for the circle round the icon.
  ///
  /// Doesn't use `foregroundColor`.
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
    final styled = clayStyledDecoration(
      face,
      theme,
      layered,
      RawCorner.full,
      alwaysRound: true,
    );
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
