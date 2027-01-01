/// [BrutalDisclosure] and its groups, [BrutalTable], [BrutalDescriptionList],
/// [BrutalTimeline], [BrutalAvatar], [BrutalAvatarGroup], [BrutalBadge],
/// [BrutalMedia], [BrutalSkeleton] and [BrutalMeter].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'lists.dart';
import 'localizations.dart';
import 'options.dart';
import 'shared/chart_marks.dart';
import 'shared/glyph_slot.dart';
import 'shared/keyed_row.dart';
import 'shared/pointer_rule.dart';
import 'shared/slot.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

bool _still(BuildContext context) => rawReduceMotionOf(context);

/// A heading that opens and closes the content below it.
///
/// It keeps its own state, starting with [initiallyExpanded], unless [expanded]
/// is set. Several can stand in a [BrutalDisclosureGroup] or in a
/// [BrutalAccordion], which holds which are open by their [value].
///
/// ```dart
/// BrutalDisclosure(title: Text('Refunds'), child: Text('Up to a day before.'))
/// ```
class BrutalDisclosure extends StatefulWidget {
  /// A heading [title] with [child] below it.
  const BrutalDisclosure({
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

  /// The heading.
  final Widget title;

  /// A second line below the heading, in the colour of secondary text.
  final Widget? subtitle;

  /// The content that is shown when it is open.
  final Widget child;

  /// Whether it is open; null keeps its own state.
  final bool? expanded;

  /// Whether it is open at first, when it keeps its own state.
  final bool initiallyExpanded;

  /// Called with the new state on a tap.
  final ValueChanged<bool>? onExpansionChanged;

  /// The value of this one in a [BrutalAccordion]; null keeps its own state
  /// there.
  final Object? value;

  /// The level of the heading for a screen reader, 1 to 6. With null it is a
  /// heading only in a group.
  final int? headingLevel;

  /// The style of the heading, over [BrutalThemeData.disclosureStyle].
  ///
  /// Uses `backgroundColor` while it is pressed, `foregroundColor`, `padding`,
  /// the height of `minimumSize`, `textStyle` for the title and `mouseCursor`.
  /// An open one counts as selected. Doesn't use `sideColor`.
  final BrutalStyle? style;

  @override
  State<BrutalDisclosure> createState() => _BrutalDisclosureState();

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

class _BrutalDisclosureState extends State<BrutalDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final title = brutalTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: _InGroup.of(context) || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: title,
      motion: _still(context)
          ? RawMotion.none
          : const RawMotion.timed(
              duration: Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
            ),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        mouseCursor: brutalCursor([widget.style, theme.disclosureStyle]),
        onPressed: details.toggle,
        builder: (context, states, _) {
          final lit = states.contains(WidgetState.pressed);
          final layered = RawStyleOf(
            [widget.style, theme.disclosureStyle],
            {...states, if (details.isExpanded) WidgetState.selected},
          );
          final ink =
              layered.foregroundColor ??
              (lit
                  ? c.onColor(layered.backgroundColor ?? c.foreground)
                  : c.foreground);
          return AnimatedBrutalSurface(
            motion: BrutalTheme.of(context).motion.color,
            // In a group, a cell of its frame (family rule 8).
            decoration: _InGroup.of(context)
                ? layered.formCell(
                    context,
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (layered.backgroundColor ?? c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: ink,
                      borderWidth: 0,
                    ),
                    own: RawStyleOf([widget.style], states),
                  )
                : layered.form(
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (layered.backgroundColor ?? c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: ink,
                      borderWidth: 0,
                    ),
                  ),
            builder: (context, now) => BrutalCellMark(
              states,
              focus: now,
              ink: now,
              child: ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(
                    minHeight:
                        layered.minimumSize?.height ?? theme.controlHeight + 8,
                  ),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: BrutalSpacing.regular,
                        vertical: BrutalSpacing.medium,
                      ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            brutalSlot(
                              widget.title,
                              layered.text(t.label).copyWith(color: now),
                              (w, s) => Text(w, style: s),
                            ),
                            if (widget.subtitle != null)
                              brutalSlot(
                                widget.subtitle!,
                                t.secondary.copyWith(
                                  color: (now == ink) == lit
                                      ? c.paper
                                      : c.textMuted,
                                ),
                                (w, s) => Text(w, style: s),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: BrutalSpacing.medium),
                      _PlusCell(
                        open: details.isExpanded,
                        ink: now,
                        width: theme.borderWidth,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bodyBuilder: (context, details) => ClipRect(
        child: AnimatedBuilder(
          animation: details.animation,
          builder: (context, body) => Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: body,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrutalRule(color: c.foreground),
              Padding(
                padding: const EdgeInsets.all(BrutalSpacing.regular),
                child: DefaultTextStyle.merge(
                  style: t.body.copyWith(color: c.foreground),
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The square with a plus, or a minus while it is open.
class _PlusCell extends StatelessWidget {
  const _PlusCell({required this.open, required this.ink, required this.width});

  final bool open;
  final Color ink;
  final double width;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 28,
    child: DecoratedBox(
      decoration: brutalFrame(BrutalTheme.of(context), ink, width),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(width: 12, height: 2, child: ColoredBox(color: ink)),
          if (!open)
            SizedBox(width: 2, height: 12, child: ColoredBox(color: ink)),
        ],
      ),
    ),
  );
}

/// Several [BrutalDisclosure]s in one frame with lines between them, each with
/// its own state.
///
/// The arrow keys, Home and End move between the headings. To have only one
/// open at a time, use a [BrutalAccordion].
///
/// ```dart
/// BrutalDisclosureGroup(children: [BrutalDisclosure(title: Text('A'), child: a)])
/// ```
class BrutalDisclosureGroup extends StatelessWidget {
  /// A frame with [children].
  const BrutalDisclosureGroup({super.key, required this.children, this.style});

  /// The disclosures, from the top.
  final List<BrutalDisclosure> children;

  /// The style of the frame, over [BrutalThemeData.disclosureStyle].
  ///
  /// Uses `backgroundColor` and `sideColor`. Doesn't use `foregroundColor`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<Object?>(
    child: _DisclosureBox(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDisclosure>('children', children))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// Several [BrutalDisclosure]s in one frame, which knows which are open by
/// their [BrutalDisclosure.value].
///
/// With [multiple] false only one is open at a time, and with [collapsible]
/// false it can't be closed. It keeps its own state, starting with
/// [initiallyExpanded], unless [expanded] is set. The arrow keys, Home and End
/// move between the headings.
///
/// ```dart
/// BrutalAccordion<String>(multiple: false, initiallyExpanded: const {'refunds'}, children: const [BrutalDisclosure(value: 'refunds', title: Text('Refunds'), child: Text('Up to a day before.')), BrutalDisclosure(value: 'access', title: Text('Access'), child: Text('Step-free from the side door.'))])
/// ```
class BrutalAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const BrutalAccordion({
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
         'every part of a multiple accordion can shut',
       );

  /// The disclosures, from the top, each with a value.
  final List<BrutalDisclosure> children;

  /// The values of the open ones; null keeps its own state.
  final Set<T>? expanded;

  /// The values of those that are open at first.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open ones on a tap.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open.
  final bool multiple;

  /// Whether the open one can be closed, so that none is open.
  final bool collapsible;

  /// The style of the frame, over [BrutalThemeData.disclosureStyle].
  ///
  /// Doesn't use `foregroundColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _DisclosureBox(style: style, children: children),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDisclosure>('children', children))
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
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// Disclosures in one ruled box, a rule between each: a group's and an
// accordion's.
class _DisclosureBox extends StatelessWidget {
  const _DisclosureBox({required this.children, required this.style});

  final List<BrutalDisclosure> children;
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.disclosureStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    return BrutalSurface(
      clipBehavior: Clip.antiAlias,
      decoration: layered.form(
        BrutalSurfaceDecoration(
          fill: layered.backgroundColor ?? c.surface,
          border: rule,
          foreground: c.foreground,
        ),
      ),
      child: _InGroup(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, d) in children.indexed) ...[
              if (i > 0) BrutalRule(color: rule),
              d,
            ],
          ],
        ),
      ),
    );
  }
}

/// A column of a [BrutalTable].
@immutable
class BrutalTableColumn {
  /// A column with the heading [label].
  const BrutalTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The heading.
  final String label;

  /// Whether the cells are numbers, which stand at the end in digits of the
  /// same width.
  final bool numeric;

  /// Its share of the width of the table.
  final double flex;
}

/// A table with lines between all cells.
///
/// No column is narrower than [minColumnWidth], its longest word or its longest
/// number; when they don't all fit, the table scrolls sideways. To sort, select
/// or show pages, use a [BrutalDataTable].
///
/// ```dart
/// BrutalTable(columns: [BrutalTableColumn('Night'), BrutalTableColumn('Sold', numeric: true)], rows: [['Friday', '212'], ['Saturday', '340']])
/// ```
class BrutalTable extends StatelessWidget {
  /// A table of [rows] with [columns].
  const BrutalTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minColumnWidth = 112,
    this.style,
  });

  /// The columns.
  final List<BrutalTableColumn> columns;

  /// The rows, with a text for each column.
  final List<List<String>> rows;

  /// The least width of a column.
  final double minColumnWidth;

  /// Its style, over [BrutalThemeData.dataTableStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `padding` and `textStyle` for
  /// the cells, and `sideColor` for the lines. The row with the headings keeps
  /// its colours.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.dataTableStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: BrutalSpacing.medium,
          vertical: BrutalSpacing.medium,
        );
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final words = layered.foregroundColor ?? c.foreground;
    // A numeric column's words are in even figures.
    TextStyle styled(BrutalTableColumn column, TextStyle style) =>
        column.numeric
        ? style.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
        : style;
    Widget cell(
      String text,
      BrutalTableColumn column,
      TextStyle style, {
      String? said,
    }) => Padding(
      padding: pad,
      child: Text(
        text,
        semanticsLabel: said,
        textAlign: column.numeric ? TextAlign.end : TextAlign.start,
        style: styled(column, style),
      ),
    );
    final side = BorderSide(color: rule, width: theme.borderWidth);
    final header = t.caption.copyWith(color: c.paper);
    final body = layered.text(t.body).copyWith(color: words);
    // Each column's least width: its widest figure (a numeric cell, whole)
    // or word, as laid out, and the cell's padding.
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    double measure(String text, TextStyle style) {
      painter.text = TextSpan(text: text, style: style);
      painter.layout();
      return painter.width.ceilToDouble();
    }

    final breaks = RegExp(r'\s+');
    final least = [
      for (final (i, col) in columns.indexed)
        pad.horizontal +
            [
              for (final word
                  in theme
                      .letters(
                        col.label,
                        locale: Localizations.maybeLocaleOf(context),
                      )
                      .split(breaks))
                measure(word, styled(col, header)),
              for (final row in rows)
                if (i < row.length)
                  for (final piece
                      in col.numeric ? [row[i]] : row[i].split(breaks))
                    measure(piece, styled(col, body)),
            ].fold(0.0, math.max),
    ];
    painter.dispose();
    final needed =
        least.fold(0.0, (a, b) => a + b) +
        (columns.length - 1) * theme.borderWidth;
    // Its sizes hold it.
    return layered.constrain(
      LayoutBuilder(
        builder: (context, constraints) {
          final inner = constraints.maxWidth - 2 * theme.borderWidth;
          final floor = math.max(columns.length * minColumnWidth, needed);
          final width = inner.isFinite
              ? floor.clamp(inner, double.infinity)
              : floor;
          final table = Table(
            columnWidths: {
              for (final (i, col) in columns.indexed)
                i: MaxColumnWidth(
                  FixedColumnWidth(least[i]),
                  FlexColumnWidth(col.flex),
                ),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            border: TableBorder(horizontalInside: side, verticalInside: side),
            children: [
              TableRow(
                decoration: BoxDecoration(color: c.foreground),
                children: [
                  for (final col in columns)
                    Semantics(
                      header: true,
                      child: cell(
                        theme.letters(
                          col.label,
                          locale: Localizations.maybeLocaleOf(context),
                        ),
                        col,
                        header,
                        said: col.label,
                      ),
                    ),
                ],
              ),
              for (final row in rows)
                TableRow(
                  children: [
                    for (final (i, col) in columns.indexed)
                      cell(i < row.length ? row[i] : '', col, body),
                  ],
                ),
            ],
          );
          return BrutalSurface(
            clipBehavior: Clip.antiAlias,
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: layered.backgroundColor ?? c.surface,
                border: rule,
                foreground: words,
              ),
            ),
            child: width > inner
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(width: width, child: table),
                  )
                : table,
          );
        },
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

/// A term in a [BrutalDescriptionList] with its value.
@immutable
class BrutalDescription {
  /// A [term] with its value [detail].
  const BrutalDescription(this.term, this.detail);

  /// The term, in the colour of secondary text.
  final Widget term;

  /// The value.
  final Widget detail;
}

/// Terms and their values with lines between them, such as the details of an
/// order.
///
/// They stand beside each other from a width of 400, and below each other in
/// less.
///
/// ```dart
/// BrutalDescriptionList(entries: [BrutalDescription(Text('Doors'), Text('19:30'))])
/// ```
class BrutalDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const BrutalDescriptionList({super.key, required this.entries, this.style});

  /// The terms, from the top.
  final List<BrutalDescription> entries;

  /// Its style, over [BrutalThemeData.descriptionListStyle].
  ///
  /// Uses only `foregroundColor` and `textStyle` for the values, `sideColor`
  /// and `side` for the lines, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.descriptionListStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    // Its sizes hold it.
    return layered.constrain(
      LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 400;
          Widget entry(BrutalDescription e) {
            final term = brutalSlot(
              e.term,
              t.caption.copyWith(color: c.textMuted),
              (w, s) => Text(
                theme.letters(w, locale: Localizations.maybeLocaleOf(context)),
                semanticsLabel: w,
                style: s,
              ),
            );
            final detail = brutalSlot(
              e.detail,
              layered
                  .text(t.body)
                  .copyWith(color: layered.foregroundColor ?? c.foreground),
              (w, s) => Text(w, style: s),
            );
            return MergeSemantics(
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(vertical: BrutalSpacing.medium),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          SizedBox(width: 160, child: term),
                          const SizedBox(width: BrutalSpacing.regular),
                          Expanded(child: detail),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          term,
                          const SizedBox(height: BrutalSpacing.tight),
                          detail,
                        ],
                      ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrutalRule(color: rule),
              for (final e in entries) ...[entry(e), BrutalRule(color: rule)],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalDescription>('entries', entries))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// An entry of a [BrutalTimeline].
@immutable
class BrutalTimelineEntry {
  /// An entry with a [title], a [time] and a [body].
  const BrutalTimelineEntry({
    required this.title,
    this.time,
    this.body,
    this.done = false,
    this.mark,
  });

  /// The title.
  final Widget title;

  /// The time, above the title.
  final Widget? time;

  /// More text below the title.
  final Widget? body;

  /// Whether it is done. Its square is then filled.
  final bool done;

  /// A small mark instead of the square, such as a `BrutalWorkMark`, 20 wide at
  /// the normal text size. [done] isn't shown then.
  final Widget? mark;
}

/// Entries along a line, each with a square: filled when it is done, and in the
/// accent colour for the next one.
///
/// ```dart
/// BrutalTimeline(entries: [BrutalTimelineEntry(title: Text('Doors'), time: Text('19:30'), done: true)])
/// ```
class BrutalTimeline extends StatelessWidget {
  /// A timeline of [entries], from first to last.
  const BrutalTimeline({super.key, required this.entries, this.style});

  /// The entries.
  final List<BrutalTimelineEntry> entries;

  /// Its style, over [BrutalThemeData.timelineStyle].
  ///
  /// Uses `sideColor` for the line and the squares, `backgroundColor` for those
  /// that are done, `foregroundColor` and `textStyle` for the titles, and
  /// `padding`. Doesn't use `iconColor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final next = entries.indexWhere((e) => !e.done && e.mark == null);
    final box = layered.squareOf(16);
    final wide = entries.any((e) => e.mark != null)
        ? math.max(box, MediaQuery.textScalerOf(context).scale(20) + 4)
        : box;
    // Its sizes hold it.
    return layered.constrain(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, e) in entries.indexed)
            MergeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: math.max(24, wide),
                      child: Column(
                        children: [
                          const SizedBox(height: BrutalSpacing.tight),
                          e.mark ??
                              SizedBox.square(
                                dimension: box,
                                child: DecoratedBox(
                                  decoration: brutalFrame(
                                    theme,
                                    rule,
                                    theme.borderWidth,
                                    shape: layered.outlineIn(theme),
                                    fill: e.done
                                        ? (layered.backgroundColor ??
                                              c.foreground)
                                        : i == next
                                        ? c.signal
                                        : c.surface,
                                  ),
                                ),
                              ),
                          if (i < entries.length - 1)
                            Expanded(
                              child: SizedBox(
                                width: theme.borderWidth,
                                child: ColoredBox(color: rule),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BrutalSpacing.medium),
                    Expanded(
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            EdgeInsets.only(
                              bottom: i < entries.length - 1
                                  ? BrutalSpacing.large
                                  : 0,
                            ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.time != null)
                              brutalSlot(
                                e.time!,
                                t.caption.copyWith(color: c.textMuted),
                                (w, s) => Text(
                                  theme.letters(
                                    w,
                                    locale: Localizations.maybeLocaleOf(
                                      context,
                                    ),
                                  ),
                                  semanticsLabel: w,
                                  style: s,
                                ),
                              ),
                            brutalSlot(
                              e.title,
                              layered
                                  .text(t.label)
                                  .copyWith(
                                    color:
                                        layered.foregroundColor ?? c.foreground,
                                  ),
                              (w, s) => Text(w, style: s),
                            ),
                            if (e.body != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: BrutalSpacing.tight,
                                ),
                                child: brutalSlot(
                                  e.body!,
                                  t.secondary.copyWith(color: c.textMuted),
                                  (w, s) => Text(w, style: s),
                                ),
                              ),
                            if (e.done && e.mark == null)
                              Semantics(
                                label: BrutalLocalizations.of(context)
                                    .doneLabel,
                                child: const SizedBox(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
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
      ..add(IterableProperty<BrutalTimelineEntry>('entries', entries))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

// An avatar's side: it grows with text up to twice its size.
double _avatarSide(BuildContext context, RawStyleOf layered, double size) =>
    layered.squareOf(
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 2).scale(size),
    );

// Initials in an avatar [side] wide.
TextStyle _avatarLetters(
  BrutalThemeData theme,
  RawStyleOf layered,
  double side,
) => layered
    .text(theme.textTheme.label)
    .copyWith(fontSize: (side * 0.38).clamp(10, 56), height: 1);

/// A person: a square picture, or the initials on a colour that belongs to the
/// name.
///
/// ```dart
/// BrutalAvatar(name: 'Ines Okafor')
/// ```
class BrutalAvatar extends StatelessWidget {
  /// The picture or the initials of [name].
  const BrutalAvatar({
    super.key,
    required this.name,
    this.image,
    this.size = 40,
    this.style,
  });

  /// The name, for the initials and a screen reader.
  final String name;

  /// The picture; null, or one that can't be loaded, shows the initials.
  final ImageProvider? image;

  /// The width and height. It grows with the user's text size, up to twice
  /// this.
  final double size;

  /// Its style, over [BrutalThemeData.avatarStyle].
  ///
  /// Uses `backgroundColor` instead of the colour for the name,
  /// `foregroundColor` and `textStyle` for the initials, and `sideColor`.
  /// Doesn't use `padding`.
  final BrutalStyle? style;

  /// The initials of [name]: the first letters of the first and the last word,
  /// in capitals as in the language of [locale].
  static String initialsOf(String name, {Locale? locale}) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    final first = words.first.characters.first;
    if (words.length == 1) return upperCaseFor(first, locale);
    return upperCaseFor(first, locale) +
        upperCaseFor(words.last.characters.first, locale);
  }

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final blocks = c.blocks;
    final fill =
        layered.backgroundColor ??
        blocks[name.codeUnits.fold(0, (a, b) => a + b) % 4];
    final words = layered.foregroundColor ?? c.onColor(fill);
    // It grows with text up to twice its side, its letters with it, so they
    // stay inside its square.
    final side = _avatarSide(context, layered, size);
    final initials = Center(
      child: RawCapCenter(
        capHeightFactor: BrutalTheme.of(context).capHeightFactor,
        child: Text(
          initialsOf(name, locale: Localizations.maybeLocaleOf(context)),
          maxLines: 1,
          textScaler: TextScaler.noScaling,
          style: _avatarLetters(theme, layered, side).copyWith(color: words),
        ),
      ),
    );
    return Semantics(
      label: name,
      image: image != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: side,
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: fill,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: words,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: image == null
              ? initials
              : Image(
                  image: image!,
                  fit: BoxFit.cover,
                  width: side,
                  height: side,
                  errorBuilder: (_, _, _) => initials,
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

/// Several avatars that overlap a little. More than [max] are counted in a last
/// square.
///
/// ```dart
/// BrutalAvatarGroup(avatars: [for (final n in names) BrutalAvatar(name: n)])
/// ```
class BrutalAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const BrutalAvatarGroup({
    super.key,
    required this.avatars,
    this.max = 4,
    this.size = 40,
    this.style,
  }) : assert(max > 0);

  /// The avatars.
  final List<BrutalAvatar> avatars;

  /// How many are shown.
  final int max;

  /// The width and height of each.
  final double size;

  /// The style of the square with the number, over
  /// [BrutalThemeData.avatarStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor` and `sideColor`. Doesn't use
  /// `padding`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.avatarStyle], const {});
    final countFill = layered.backgroundColor ?? c.foreground;
    final countWords = layered.foregroundColor ?? c.onColor(countFill);
    final shown = avatars.take(max).toList();
    final more = avatars.length - shown.length;
    // Its sizes set each avatar's side, which grows with text as a lone one's.
    final side = _avatarSide(context, layered, size);
    final count = shown.length + (more > 0 ? 1 : 0);
    final step = avatarGroupStep(
      context,
      step: side * 0.75,
      size: side,
      ring: 0,
      // A black letter so near a black rule would touch it to the eye.
      clearance: 2,
      initials: [
        for (final (i, a) in shown.indexed)
          if (i < count - 1 && a.image == null)
            (
              BrutalAvatar.initialsOf(
                a.name,
                locale: Localizations.maybeLocaleOf(context),
              ),
              _avatarLetters(
                theme,
                RawStyleOf([a.style, theme.avatarStyle], const {}),
                side,
              ),
            ),
      ],
    );
    final names = [for (final a in shown) a.name];
    final label = more > 0
        ? BrutalLocalizations.of(context).andMore(names.join(', '), more)
        : names.join(', ');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: count == 0 ? 0 : side + step * (count - 1),
        height: side,
        child: Stack(
          children: [
            for (final (i, a) in shown.indexed)
              PositionedDirectional(
                start: step * i,
                top: 0,
                child: BrutalAvatar(
                  name: a.name,
                  image: a.image,
                  style: RawStyle.layered([
                    a.style,
                    RawStyle.from(fixedSize: Size.square(side)),
                  ]),
                ),
              ),
            if (more > 0)
              PositionedDirectional(
                start: step * shown.length,
                top: 0,
                child: SizedBox.square(
                  dimension: side,
                  child: BrutalSurface(
                    decoration: layered.form(
                      BrutalSurfaceDecoration(
                        fill: countFill,
                        border:
                            layered.side?.color ??
                            layered.sideColor ??
                            theme.ruleColor,
                        foreground: countWords,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '+${RawWidgetsLocalizations.of(context).formatDecimal(more)}',
                        // "+2" in either direction.
                        textDirection: TextDirection.ltr,
                        maxLines: 1,
                        // It grows as far as the squares do.
                        textScaler: MediaQuery.textScalerOf(context)
                            .clamp(maxScaleFactor: 2),
                        style: layered
                            .text(theme.textTheme.caption)
                            .copyWith(color: countWords),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<BrutalAvatar>('avatars', avatars))
      ..add(IntProperty('max', max))
      ..add(DoubleProperty('size', size))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A number in a small square, alone or at the corner of a [child].
///
/// Zero shows nothing, and a number over [maxCount] is shown as `99+`.
///
/// ```dart
/// BrutalBadge(count: 3, child: Icon(LucideIcons.bell))
/// ```
class BrutalBadge extends StatelessWidget {
  /// A badge with the number [count].
  const BrutalBadge({
    super.key,
    required this.count,
    this.child,
    this.maxCount = 99,
    this.semanticLabel,
    this.style,
  });

  /// The number.
  final int count;

  /// What the badge is on; null shows the badge alone.
  final Widget? child;

  /// The greatest number that is shown.
  final int maxCount;

  /// The name for a screen reader, such as "3 new"; null reads the number.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.badgeStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
  /// `minimumSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.badgeStyle], const {});
    final fill = layered.backgroundColor ?? c.signal;
    final words =
        layered.foregroundColor ??
        (layered.backgroundColor == null ? c.onSignal : c.onColor(fill));
    final least = layered.minimumSize ?? const Size(22, 22);
    final digits = RawWidgetsLocalizations.of(context);
    final text = count > maxCount
        ? '${digits.formatDecimal(maxCount)}+'
        : digits.formatDecimal(count);
    final badge = Semantics(
      label: semanticLabel ?? text,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: layered.boxOf(
          BoxConstraints(minWidth: least.width, minHeight: least.height),
        ),
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: fill,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: words,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: BrutalSpacing.tight),
            child: Center(
              widthFactor: 1,
              child: Text(
                text,
                maxLines: 1,
                style: layered
                    .text(theme.textTheme.caption)
                    .copyWith(
                      color: words,
                      height: 1,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
          ),
        ),
      ),
    );
    if (child == null) return count <= 0 ? const SizedBox.shrink() : badge;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        if (count > 0) PositionedDirectional(top: -10, end: -12, child: badge),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('count', count))
      ..add(IntProperty('maxCount', maxCount))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A picture in a frame with a fixed [aspectRatio]. While it loads, or when it
/// can't be loaded, a cross with an icon stands there.
///
/// ```dart
/// BrutalMedia(image: NetworkImage(url), semanticLabel: 'The stage at night')
/// ```
class BrutalMedia extends StatelessWidget {
  /// A frame for [image].
  const BrutalMedia({
    super.key,
    required this.image,
    required this.semanticLabel,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// The picture; null shows the cross.
  final ImageProvider? image;

  /// What the picture shows, for a screen reader.
  final String semanticLabel;

  /// The width divided by the height.
  final double aspectRatio;

  /// How the picture fills the frame.
  final BoxFit fit;

  /// Its style, over [BrutalThemeData.mediaStyle].
  ///
  /// Uses `backgroundColor`, `sideColor`, `padding`, and `foregroundColor` and
  /// `iconSize` for the cross and its icon. Doesn't use `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.mediaStyle], const {});
    final ground = layered.backgroundColor ?? c.surface;
    final mark = layered.foregroundColor ?? c.textMuted;
    final standIn = CustomPaint(
      painter: _CrossPainter(mark, theme.borderWidth),
      child: Center(
        child: ColoredBox(
          color: ground,
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.all(BrutalSpacing.small),
            child: brutalGlyph(
              context,
              BrutalGlyph.image,
              size: layered.iconSize ?? 24,
              color: mark,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: BrutalSurface(
          decoration: layered.form(
            BrutalSurfaceDecoration(
              fill: ground,
              border:
                  layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
              foreground: c.foreground,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: image == null
              ? standIn
              : Image(
                  image: image!,
                  fit: fit,
                  width: double.infinity,
                  height: double.infinity,
                  frameBuilder: (context, child, frame, sync) =>
                      sync || frame != null ? child : standIn,
                  errorBuilder: (_, _, _) => standIn,
                ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ImageProvider>('image', image, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('aspectRatio', aspectRatio))
      ..add(DiagnosticsProperty<BoxFit>('fit', fit))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

class _CrossPainter extends CustomPainter {
  const _CrossPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    canvas
      ..drawLine(Offset.zero, Offset(size.width, size.height), paint)
      ..drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(_CrossPainter old) =>
      old.color != color || old.width != width;
}

/// A grey block where something is still loading, which gets slowly lighter and
/// darker, but not with Reduce Motion.
///
/// A screen reader skips it, so give the area around it a name.
///
/// ```dart
/// BrutalSkeleton(height: 16, width: 180)
/// ```
class BrutalSkeleton extends StatelessWidget {
  /// A block of this [width] and [height].
  const BrutalSkeleton({super.key, this.width, this.height = 16, this.style});

  /// The width; null fills the space, or is 160 in a [Row].
  final double? width;

  /// The height.
  final double height;

  /// Its style, over [BrutalThemeData.skeletonStyle].
  ///
  /// Uses only `backgroundColor`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  /// Blocks for [lines] lines of text, the last one shorter.
  static Widget lines(int lines, {double height = 14}) => LimitedBox(
    maxWidth: 160,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < lines; i++) ...[
          if (i > 0) const SizedBox(height: BrutalSpacing.small),
          FractionallySizedBox(
            widthFactor: i == lines - 1 && lines > 1 ? 0.6 : 1,
            child: BrutalSkeleton(height: height),
          ),
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final still = _still(context);
    final theme = BrutalTheme.of(context);
    final look = RawStyleOf([style, theme.skeletonStyle], const {});
    final fill = look.backgroundColor ?? theme.colors.disabled;
    return ExcludeSemantics(
      child: RawLoopBuilder(
        time: const Duration(milliseconds: 900),
        running: !still,
        reverse: true,
        builder: (context, breath, child) =>
            Opacity(opacity: still ? 1 : 0.55 + 0.45 * breath, child: child),
        // Its sizes hold it.
        child: look.constrain(
          LimitedBox(
            maxWidth: width ?? 160,
            child: SizedBox(
              width: width ?? double.infinity,
              height: height,
              child: ColoredBox(color: fill),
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
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(DoubleProperty('height', height))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// How much of something there is, such as storage, as a row of cells that are
/// filled up to [value]. From [high] on they have the danger colour.
///
/// For how far something has got, use a [BrutalProgressBar]. For several parts,
/// use [BrutalMeter.parts].
///
/// ```dart
/// BrutalMeter(value: 0.82, label: Text('Capacity'), valueText: '410 of 500', high: 0.9)
/// ```
class BrutalMeter extends StatelessWidget {
  /// A meter that shows [value], from 0 to [max].
  const BrutalMeter({
    super.key,
    required this.value,
    required this.label,
    this.max = 1,
    this.high,
    this.valueText,
    this.cells = 10,
    this.style,
  }) : assert(max > 0),
       assert(cells > 0),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = false,
       onActivePartChanged = null;

  /// A meter with several [parts], each in its own colour and with its name and
  /// value below.
  ///
  /// The pointer, a tap or the arrow keys select a part. It stays filled, and
  /// the others become lines.
  ///
  /// ```dart
  /// BrutalMeter.parts(const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)], label: const Text('Storage'), total: 256, freeLabel: 'Free', formatValue: (value) => '$value GB', valueText: '145 GB of 256 GB')
  /// ```
  const BrutalMeter.parts(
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
       high = null,
       cells = 1;

  /// The parts of [BrutalMeter.parts], in their order; null for a single value.
  final List<RawMeterPart>? parts;

  /// What the [parts] are a part of; null, or less than their sum, uses their
  /// sum.
  final double? total;

  /// The label for what is left of [total], such as "Free", which can then be
  /// selected too; null shows only the empty space.
  final String? freeLabel;

  /// Writes the value for each of the [parts], such as "84.2 GB"; null writes
  /// the number alone.
  final String Function(double value)? formatValue;

  /// Whether the names and values of the [parts] are shown below.
  final bool legend;

  /// Called with the index of the selected part, or with the number of [parts]
  /// for what is left, or with null for none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The value.
  final double value;

  /// What is measured.
  final Widget label;

  /// The greatest value.
  final double max;

  /// From this value on, the cells have the danger colour; null for never.
  final double? high;

  /// The value as text; null shows a percentage, or nothing with [parts].
  final String? valueText;

  /// The number of cells.
  final int cells;

  /// Its style, over [BrutalThemeData.meterStyle].
  ///
  /// Uses `backgroundColor` for the empty cells, `foregroundColor` for the
  /// filled ones, `sideColor`, the height of `minimumSize`, and `textStyle` for
  /// the label. Doesn't use `padding`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) =>
      parts == null ? _whole(context) : _several(context, parts!);

  // The label, and the figure at the end of its line, or under it where the two
  // don't fit beside each other.
  Widget _head(
    BuildContext context,
    RawStyleOf layered,
    String? words, {
    bool over = false,
  }) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: BrutalSpacing.small,
      children: [
        brutalSlot(
          label,
          layered.text(theme.textTheme.label).copyWith(color: c.foreground),
          (w, s) => Text(w, style: s),
        ),
        if (words != null)
          Text(
            words,
            style: theme.textTheme.secondary.copyWith(
              color: over ? c.danger : c.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
      ],
    );
  }

  Widget _several(BuildContext context, List<RawMeterPart> parts) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final rule = layered.ruleColor(c) ?? theme.ruleColor;
    final empty = layered.backgroundColor ?? c.surface;
    return RawPartsMeter(
      parts: parts,
      total: total,
      freeLabel: freeLabel,
      formatValue: formatValue,
      onActivePartChanged: onActivePartChanged,
      semanticLabel: brutalTextOf(label) ?? '',
      motion: theme.motion.color,
      builder: (context, details) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _head(context, layered, valueText),
          const SizedBox(height: BrutalSpacing.small),
          RawPartsMeterBar(
            child: SizedBox(
              height: layered
                  .sizeOf(Size(0, layered.minimumSize?.height ?? 28))
                  .height,
              child: BrutalSurface(
                clipBehavior: Clip.antiAlias,
                decoration: layered.form(
                  BrutalSurfaceDecoration(
                    fill: empty,
                    border: rule,
                    foreground: c.foreground,
                  ),
                ),
                child: CustomPaint(
                  painter: _PartsPainter(
                    parts: [
                      for (final (i, part) in details.parts.indexed)
                        (part.start, part.share, _blockOf(c, part, i), i),
                    ],
                    active: details.active,
                    rule: rule,
                    ground: empty,
                    weight: theme.borderWidth,
                    ratio: MediaQuery.devicePixelRatioOf(context),
                    direction: Directionality.of(context),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          if (legend) ...[
            const SizedBox(height: BrutalSpacing.small),
            _PartsLegend(details: details, rule: rule, ground: empty),
          ],
        ],
      ),
    );
  }

  Widget _whole(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.meterStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    final f = (value / max).clamp(0.0, 1.0);
    final over = high != null && value >= high!;
    final full = (f * cells).round();
    final words =
        valueText ?? RawWidgetsLocalizations.of(context).formatPercent(f);
    return RawValueSemantics(
      label: brutalTextOf(label),
      value: words,
      excludeSemantics: brutalTextOf(label) != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _head(context, layered, words, over: over),
          const SizedBox(height: BrutalSpacing.small),
          SizedBox(
            height: layered
                .sizeOf(Size(0, layered.minimumSize?.height ?? 20))
                .height,
            child: BrutalSurface(
              clipBehavior: Clip.antiAlias,
              decoration: layered.form(
                BrutalSurfaceDecoration(
                  fill: layered.backgroundColor ?? c.surface,
                  border: rule,
                  foreground: c.foreground,
                ),
              ),
              // The cells and the rules between them on device pixels, so
              // every rule stands whole and as wide as the others; between
              // two full cells it is the meter's ground, as the empty cells
              // read as cells.
              child: CustomPaint(
                painter: _MeterCellsPainter(
                  cells: cells,
                  full: full,
                  fill: over
                      ? c.danger
                      : layered.foregroundColor ?? c.foreground,
                  rule: rule,
                  ground: layered.backgroundColor ?? c.surface,
                  weight: RawStyleOf([
                    theme.ruleStyle,
                  ], const {}).sizeOf(Size(theme.borderWidth, 0)).width,
                  ratio: MediaQuery.devicePixelRatioOf(context),
                  direction: Directionality.of(context),
                ),
                child: const SizedBox.expand(),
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
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('max', max))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null))
      ..add(StringProperty('freeLabel', freeLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)>.has(
          'formatValue',
          formatValue,
        ),
      )
      ..add(FlagProperty('legend', value: legend, ifTrue: 'legend'))
      ..add(
        ObjectFlagProperty<ValueChanged<int?>>.has(
          'onActivePartChanged',
          onActivePartChanged,
        ),
      );
  }
}

// The colour of a meter's part: its own, or the chart's.
Color _blockOf(BrutalColors c, RawMeterPartDetails part, int i) =>
    part.color ?? brutalSeriesColor(c, i);

// Fills [box] for the [index]th part: a flat block; from the sixth on, where the
// colours come round again, with holes in it, so that no two look alike. [thin],
// it is slanted lines of its colour.
void _paintPart(
  Canvas canvas,
  Rect box,
  Color color,
  int index,
  Color ground, {
  bool thin = false,
}) {
  if (box.isEmpty) return;
  canvas
    ..save()
    ..clipRect(box);
  if (thin) {
    brutalPaintPattern(
      canvas,
      box,
      const BrutalShadow(fill: BrutalShadowFill.hatched, weight: 2, spacing: 6),
      color,
    );
  } else {
    canvas.drawRect(box, Paint()..color = color);
    if (index >= 5) {
      brutalPaintPattern(
        canvas,
        box,
        const BrutalShadow(
          fill: BrutalShadowFill.dotted,
          weight: 1.5,
          spacing: 6,
        ),
        ground,
      );
    }
  }
  canvas.restore();
}

// A meter's parts and the rules after them, each edge on a device pixel. With one
// picked the others are lines.
class _PartsPainter extends CustomPainter {
  const _PartsPainter({
    required this.parts,
    required this.active,
    required this.rule,
    required this.ground,
    required this.weight,
    required this.ratio,
    required this.direction,
  });

  final List<(double start, double share, Color color, int index)> parts;
  final int? active;
  final Color rule;
  final Color ground;
  final double weight;
  final double ratio;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    double snap(double x) => (x * ratio).roundToDouble() / ratio;
    final w = math.max(1 / ratio, snap(weight));
    Rect run(double from, double to) => direction == TextDirection.rtl
        ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
        : Rect.fromLTRB(from, 0, to, size.height);
    var from = 0.0;
    for (final (start, share, color, i) in parts) {
      if (share <= 0) continue;
      final to = math.min(
        math.max(from + 4, snap((start + share) * size.width)),
        size.width,
      );
      _paintPart(
        canvas,
        run(from, to),
        color,
        i,
        ground,
        thin: active != null && active != i,
      );
      if (to < size.width) {
        canvas.drawRect(run(to - w, to), Paint()..color = rule);
      }
      from = to;
    }
  }

  @override
  bool shouldRepaint(_PartsPainter old) =>
      !listEquals(old.parts, parts) ||
      old.active != active ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight ||
      old.ratio != ratio ||
      old.direction != direction;
}

// A meter's parts in words: a square of each colour, its name and its amount.
class _PartsLegend extends StatelessWidget {
  const _PartsLegend({
    required this.details,
    required this.rule,
    required this.ground,
  });

  final RawPartsMeterDetails details;
  final Color rule;
  final Color ground;

  @override
  Widget build(BuildContext context) {
    final all = [...details.parts, ?details.free];
    return LayoutBuilder(
      builder: (context, box) {
        // Two to a line where a name and its amount have the room.
        final two = box.maxWidth >= MediaQuery.textScalerOf(context).scale(380);
        final width = two
            ? (box.maxWidth - BrutalSpacing.regular) / 2
            : box.maxWidth;
        return Wrap(
          spacing: BrutalSpacing.regular,
          children: [
            for (final (i, part) in all.indexed)
              SizedBox(width: width, child: _row(context, i, part)),
          ],
        );
      },
    );
  }

  Widget _row(BuildContext context, int i, RawMeterPartDetails part) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final free = i == details.parts.length;
    final words = theme.textTheme.secondary;
    return RawPartsMeterItem(
      index: i,
      child: CustomPaint(
        // The part picked has a rule round it, as a menu's row.
        foregroundPainter: details.active == i
            ? BrutalKeyedRowPainter(c.foreground)
            : null,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.small,
              vertical: BrutalSpacing.small,
            ),
            child: Row(
              spacing: BrutalSpacing.small,
              children: [
                SizedBox.square(
                  dimension: MediaQuery.textScalerOf(context).scale(14),
                  child: CustomPaint(
                    painter: _SwatchPainter(
                      free ? ground : _blockOf(c, part, i),
                      free ? 0 : i,
                      rule: rule,
                      ground: ground,
                      weight: theme.borderWidth,
                    ),
                  ),
                ),
                // The amount goes under its name where both have no room.
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: BrutalSpacing.small,
                    children: [
                      Text(
                        part.label,
                        style: words.copyWith(color: c.foreground),
                      ),
                      Text(
                        part.valueText,
                        style: words.copyWith(
                          color: details.active == i
                              ? c.foreground
                              : c.textMuted,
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
}

class _SwatchPainter extends CustomPainter {
  const _SwatchPainter(
    this.color,
    this.index, {
    required this.rule,
    required this.ground,
    required this.weight,
  });

  final Color color;
  final int index;
  final Color rule;
  final Color ground;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    _paintPart(canvas, box, color, index, ground);
    canvas.drawRect(
      box.deflate(weight / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = weight
        ..color = rule,
    );
  }

  @override
  bool shouldRepaint(_SwatchPainter old) =>
      old.color != color ||
      old.index != index ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight;
}

// A meter's cells and the rules between them, each edge on a device pixel:
// the full ones from the reading start in [fill], the rules between two full
// cells in [ground], the others in [rule].
class _MeterCellsPainter extends CustomPainter {
  _MeterCellsPainter({
    required this.cells,
    required this.full,
    required this.fill,
    required this.rule,
    required this.ground,
    required this.weight,
    required this.ratio,
    required this.direction,
  });

  final int cells;
  final int full;
  final Color fill;
  final Color rule;
  final Color ground;
  final double weight;
  final double ratio;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    double snap(double x) => (x * ratio).roundToDouble() / ratio;
    final w = math.max(1 / ratio, snap(weight));
    final cell = (size.width - (cells - 1) * w) / cells;
    // Where the rule after cell i starts.
    double ruleAt(int i) => snap((i + 1) * cell + i * w);
    void band(double from, double to, Color colour) {
      final rect = direction == TextDirection.rtl
          ? Rect.fromLTRB(size.width - to, 0, size.width - from, size.height)
          : Rect.fromLTRB(from, 0, to, size.height);
      canvas.drawRect(rect, Paint()..color = colour);
    }

    if (full > 0) {
      band(0, full >= cells ? size.width : ruleAt(full - 1), fill);
    }
    for (var i = 0; i < cells - 1; i++) {
      final at = ruleAt(i);
      band(at, at + w, i < full - 1 ? ground : rule);
    }
  }

  @override
  bool shouldRepaint(_MeterCellsPainter old) =>
      old.cells != cells ||
      old.full != full ||
      old.fill != fill ||
      old.rule != rule ||
      old.ground != ground ||
      old.weight != weight ||
      old.ratio != ratio ||
      old.direction != direction;
}

// A disclosure inside a group: its header is a cell of the group's frame.
class _InGroup extends InheritedWidget {
  const _InGroup({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InGroup>() != null;

  @override
  bool updateShouldNotify(_InGroup oldWidget) => false;
}
