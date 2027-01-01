/// Sketch's disclosures, accordions, tables, scroll areas, split views,
/// carousels, reorderable lists, swipe rows, pull to refresh and trees.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show SketchCheckbox;
import 'display.dart' show SketchSpinner;
import 'icons.dart';
import 'parts/words.dart';
import 'parts/choice_faces.dart' show sketchChoiceOverlay;
import 'parts/ink_layers.dart';
import 'parts/spring.dart';
import 'parts/state_wash.dart';
import 'parts/state_bleed.dart';
import 'parts/styled.dart';
import 'pencil.dart';
import 'theme.dart';
import 'wayfinding.dart' show SketchPageDots, SketchPagination;

void _nothing(bool? _) {}

Color? _rowWash(
  SketchColors c,
  Set<WidgetState> states, {
  bool selected = false,
}) {
  if (states.contains(WidgetState.disabled)) return null;
  final chosen = selected ? SketchColors.mix(c.accent, 0.12, c.surface) : null;
  // The pointer's and a press's wash over the chosen row's, which stays.
  final over = sketchChoiceOverlay(c, states);
  return chosen == null || over == null
      ? over ?? chosen
      : Color.alphaBlend(over, chosen);
}

Widget _rule(SketchColors c, int seed, {double indent = 0, RawStyleOf? style}) {
  final side = style?.side;
  return Padding(
    padding: EdgeInsetsDirectional.only(start: indent),
    child: SketchRule(
      color: side?.style == BorderStyle.none
          ? const Color(0x00000000)
          : side?.color ?? style?.sideColor ?? c.hairline,
      width: side?.width ?? 1.2,
      seed: seed,
      child: const SizedBox(height: 1),
    ),
  );
}

/// A section that opens and closes with a press on its title. In a
/// [SketchAccordion] it is one of its sections, named by its [value].
///
/// ```dart
/// const SketchDisclosure(title: Text('About this edition'), child: Text('First published in 1871.'))
/// ```
///
/// {@category Lists and data}
class SketchDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const SketchDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyOpen = false,
    this.onOpenChanged,
    this.semanticLabel,
    this.style,
    this.value,
    this.headingLevel,
  });

  /// What stands for it in a [SketchAccordion]. If null, it keeps by itself
  /// whether it is open.
  final Object? value;

  /// The level of the title as a heading, from 1 to 6, for a screen reader.
  /// Null uses that of the [SketchAccordion]; without one the title isn't a
  /// heading.
  final int? headingLevel;

  /// The title, usually a [Text].
  final Widget title;

  /// The name for a screen reader; null uses the text of [title].
  final String? semanticLabel;

  /// The content shown while it is open.
  final Widget child;

  /// Whether it is open at first.
  final bool initiallyOpen;

  /// Called with the new state when it opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// The style; it overrides [SketchThemeData.disclosureStyle]. `side` is the
  /// line at the bottom. `backgroundColor`, `shape`, `borderRadius`, `corners`
  /// and `shadows` do nothing.
  final SketchStyle? style;

  @override
  State<SketchDisclosure> createState() => _SketchDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', sketchStringOf(title)))
      ..add(FlagProperty('initiallyOpen', value: initiallyOpen, ifTrue: 'open'))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onOpenChanged',
          onOpenChanged,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _SketchDisclosureState extends State<SketchDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [widget.style, theme.disclosureStyle];
    final rest = RawStyleOf(layers, const {});
    final spring = sketchSpring(rest) ?? SketchMotion.of(context).panelSpring;
    final section = _SketchAccordionScope.maybeOf(context);
    final words = widget.semanticLabel ?? sketchStringOf(widget.title);
    // Unstyled, the title stays 8 in from the rules as the body's words do,
    // and the row's wash reaches 12 round it, past the rules' ends by 4.
    final bleed =
        RawStyleOf(layers, const {}).padding(Directionality.of(context)) == null
        ? SketchSpacing.medium - SketchSpacing.small
        : 0.0;
    return RawDisclosure(
      value: widget.value,
      initiallyExpanded: widget.initiallyOpen,
      onExpansionChanged: widget.onOpenChanged,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // What it holds stays put (what was typed in it) while it is shut.
      maintainState: true,
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      layoutBuilder: (context, header, body) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          ?body,
          _rule(
            c,
            sketchSeed('rule${sketchStringOf(widget.title)}'),
            style: rest,
          ),
        ],
      ),
      headerBuilder: (context, details) => StateBleed(
        by: bleed,
        child: RawButton(
          onPressed: details.toggle,
          semanticLabel: words,
          // A title that is no plain text says its own words.
          excludeSemantics: words != null,
          mouseCursor: sketchCursor(layers),
          builder: (context, states, _) {
            final layered = RawStyleOf(layers, states);
            return sketchLayers(
              layered,
              states,
              SketchHandHighlight(
                color:
                    layered.overlayColor?.resolve(states) ??
                    _rowWash(c, states),
                seed: sketchSeed(sketchStringOf(widget.title)),
                child: ConstrainedBox(
                  constraints: sketchConstraints(
                    layered,
                    minHeight: math.max(
                      48,
                      RawTapTargets.of(context).touch.height,
                    ),
                  ),
                  child: Padding(
                    padding: sketchPadding(
                      layered,
                      context,
                      const EdgeInsets.all(SketchSpacing.medium),
                    ),
                    child: Row(
                      spacing: SketchSpacing.small,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: SketchScribble(
                              shown: states.contains(WidgetState.focused),
                              seed: sketchSeed(sketchStringOf(widget.title)),
                              child: sketchSlotText(
                                widget.title,
                                style: theme.textTheme.label
                                    .merge(layered.textStyle)
                                    .copyWith(
                                      color: layered.foregroundColor ?? c.text,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        // The pencil chevron turns down as what it holds opens.
                        AnimatedBuilder(
                          animation: details.animation,
                          builder: (context, chevron) => Transform.rotate(
                            angle: math.pi / 2 * details.animation.value,
                            child: chevron,
                          ),
                          child: sketchGlyph(
                            context,
                            RawGlyph.chevronEnd,
                            size: layered.iconSize ?? 20,
                            color: layered.iconColor ?? c.textMuted,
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
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        builder: (context, child) => ClipRect(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            heightFactor: details.animation.value.clamp(0.0, 1.0),
            child: child,
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            SketchSpacing.small,
            SketchSpacing.tight,
            SketchSpacing.small,
            SketchSpacing.medium,
          ),
          child: DefaultTextStyle.merge(
            style: theme.textTheme.body.copyWith(color: c.text),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Sections that open and close, several at once or, if [multiple] is false,
/// one at a time.
///
/// Give each [SketchDisclosure] a `value`. The accordion keeps which ones are
/// open, unless you set [expanded]. The up and down arrow keys, Home and End
/// move between the titles.
///
/// ```dart
/// SketchAccordion<String>(multiple: false, children: const [SketchDisclosure(value: 'notes', title: Text('Notes'), child: Text('First published in 1871.')), SketchDisclosure(value: 'about', title: Text('About'), child: Text('Two volumes.'))])
/// ```
///
/// {@category Lists and data}
class SketchAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [SketchDisclosure]s.
  const SketchAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.headingLevel,
  });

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

  /// The level of the titles as headings, from 1 to 6. A section's own
  /// `headingLevel` comes first.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _SketchAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('expanded', expanded, defaultValue: null))
      ..add(
        IterableProperty<T>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: const <Never>{},
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<Set<T>>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty(
          'collapsible',
          value: collapsible,
          ifFalse: 'not collapsible',
        ),
      )
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

// Tells a SketchDisclosure it is a section of a SketchAccordion: a heading,
// at the accordion's level.
class _SketchAccordionScope extends InheritedWidget {
  const _SketchAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _SketchAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SketchAccordionScope>();

  @override
  bool updateShouldNotify(_SketchAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A column of a [SketchTable].
///
/// {@category Lists and data}
@immutable
class SketchTableColumn {
  /// A column with [label].
  const SketchTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds numbers, which are then at the end of the column.
  final bool numeric;
}

/// A simple table. For one whose rows can be sorted and selected, use
/// [SketchDataTable].
///
/// ```dart
/// SketchTable(columns: const [SketchTableColumn('Book', flex: 2), SketchTableColumn('Pages', numeric: true)], rows: const [['Orlando', '333']])
/// ```
///
/// {@category Lists and data}
class SketchTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const SketchTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 320,
    this.cellBuilder,
    this.style,
  });

  /// The columns, in order.
  final List<SketchTableColumn> columns;

  /// The rows, each with a text for every column.
  final List<List<String>> rows;

  /// Builds the content of a cell in place of its text; null shows the text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// The smallest width of the table. If there is less space, it scrolls
  /// sideways.
  final double minWidth;

  /// The style; it overrides [SketchThemeData.tableStyle]. `side` is for the
  /// lines. `backgroundColor`, `shape`, `borderRadius`, `corners` and `shadows`
  /// do nothing.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `iconSize`, `mouseCursor`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.text);
    final cell = layered.padding(Directionality.of(context));
    final side = layered.side;
    Widget line(List<String> cells, {required bool head, int? row}) => Padding(
      padding: cell == null
          ? const EdgeInsets.symmetric(vertical: SketchSpacing.small)
          : EdgeInsets.zero,
      child: Row(
        children: [
          for (final (i, col) in columns.indexed)
            Expanded(
              flex: col.flex,
              child: Padding(
                padding:
                    cell ??
                    const EdgeInsets.symmetric(
                      horizontal: SketchSpacing.medium,
                    ),
                child: row != null && cellBuilder != null
                    ? sketchSlotText(
                        cellBuilder!(context, row, i),
                        textAlign: col.numeric
                            ? TextAlign.end
                            : TextAlign.start,
                        style: words.copyWith(
                          fontFeatures: col.numeric
                              ? const [FontFeature.tabularFigures()]
                              : null,
                        ),
                      )
                    : Text(
                        i < cells.length ? cells[i] : '',
                        textAlign: col.numeric
                            ? TextAlign.end
                            : TextAlign.start,
                        style: head
                            ? theme.textTheme.labelSmall.copyWith(
                                color: c.textMuted,
                              )
                            : words.copyWith(
                                fontFeatures: col.numeric
                                    ? const [FontFeature.tabularFigures()]
                                    : null,
                              ),
                      ),
              ),
            ),
        ],
      ),
    );
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: line([for (final col in columns) col.label], head: true),
        ),
        SketchRule(
          color: side?.style == BorderStyle.none
              ? const Color(0x00000000)
              : side?.color ?? layered.sideColor ?? c.pencil,
          width: side?.width ?? 1.2,
          seed: 0x7468,
          child: const SizedBox(height: 1),
        ),
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) _rule(c, i, style: layered),
          line(r, head: false, row: i),
        ],
      ],
    );
    return sketchSized(
      layered,
      LayoutBuilder(
        builder: (context, box) =>
            !box.hasBoundedWidth || box.maxWidth >= minWidth
            ? table
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: minWidth, child: table),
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

/// A column of a [SketchDataTable].
///
/// {@category Lists and data}
class SketchDataColumn<R> extends RawDataColumn<R> {
  /// A column with [label], which can be sorted when it has a [sortKey].
  const SketchDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// The rows of a [SketchDataTable], with their sorting, filter, selection and
/// page. You create it and dispose it.
///
/// {@category Lists and data}
class SketchTableController<R> extends RawDataTableController<R> {
  /// A controller for [rows] and [columns].
  SketchTableController({
    required super.rows,
    required List<SketchDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table whose rows can be sorted, selected and shown in pages. A press on
/// the name of a column sorts by it, and with [detailBuilder] a row opens to
/// show more below it.
///
/// ```dart
/// SketchDataTable<Map<String, String>>(controller: books, cell: (book, column) => book[column] ?? '')
/// ```
///
/// {@category Lists and data}
class SketchDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const SketchDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.emptyText,
    this.cellBuilder,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final SketchTableController<R> controller;

  /// The text of a cell, by its row and the id of its column.
  final String Function(R row, String column) cell;

  /// Builds the content of a cell in place of the text from [cell].
  final Widget Function(BuildContext context, R row, String column)?
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called with a row on Enter, or on a press when rows aren't [selectable].
  final ValueChanged<R>? onActivate;

  /// Builds what shows below a row when it is open; null for a row that can't
  /// be opened. An arrow at the start of the row, or the left and right arrow
  /// keys, open and close it.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The text of an empty table; null says "No results" in the user's language.
  final String? emptyText;

  /// The style; it overrides [SketchThemeData.dataTableStyle]. `overlayColor`
  /// is for hovered, pressed and selected rows, `iconColor` for the arrow of
  /// the sorting, and `side` for the lines. `backgroundColor`, `shape`,
  /// `borderRadius`, `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final t = theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final layers = [style, theme.dataTableStyle];
    final rest = RawStyleOf(layers, const {});
    Color? wash(Set<WidgetState> states, {bool selected = false}) =>
        rest.overlayColor?.resolve({
          ...states,
          if (selected) WidgetState.selected,
        }) ??
        _rowWash(c, states, selected: selected);
    final body = t.body
        .merge(rest.textStyle)
        .copyWith(color: rest.foregroundColor ?? c.text);
    int flex(RawDataColumn<R> col) => col is SketchDataColumn<R> ? col.flex : 1;
    final pad = sketchPadding(
      rest,
      context,
      const EdgeInsets.symmetric(
        horizontal: SketchSpacing.medium,
        vertical: SketchSpacing.medium,
      ),
    );
    final side = rest.side;
    const box = 48.0;
    Widget mark(bool? value) => IgnorePointer(
      child: ExcludeSemantics(
        child: SketchCheckbox(
          value: value,
          tristate: true,
          onChanged: _nothing,
        ),
      ),
    );
    // The chevrons' column, at the rows' start: a finger's width.
    final chevrons = detailBuilder == null
        ? 0.0
        : RawTapTargets.of(context).touch.width;
    Widget table({double? width}) => RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      viewportWidth: width,
      motion: theme.motion.state,
      // Under its row, a note in the margin's line: it starts where the row's
      // words do.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: chevrons / 2 - 1,
            end: SketchSpacing.medium,
            bottom: SketchSpacing.medium,
          ),
          child: SketchRule(
            color: c.accent,
            side: AxisDirection.left,
            width: theme.stroke,
            seed: 0x64657461,
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start:
                    chevrons / 2 +
                    1 +
                    (selectable ? box : 0) +
                    pad.resolve(Directionality.of(context)).left,
                top: SketchSpacing.small,
                bottom: SketchSpacing.small,
              ),
              child: SizedBox(
                width: double.infinity,
                child: sketchSlotText(detail, style: body),
              ),
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) => SketchHandHighlight(
        color: wash(states),
        seed: 0x6864 + column.hashCode % 97,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).touch.height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SketchSpacing.medium,
              vertical: SketchSpacing.small,
            ),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: SketchScribble(
                    shown: states.contains(WidgetState.focused),
                    seed: sketchSeed(column.id),
                    child: Text(
                      column.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelSmall.copyWith(
                        color: sort != null ? c.text : c.textMuted,
                      ),
                    ),
                  ),
                ),
                if (column.sortable && sort != null) ...[
                  const SizedBox(width: SketchSpacing.tight),
                  sketchGlyph(
                    context,
                    switch (sort) {
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                    },
                    size: rest.iconSize ?? 16,
                    color: rest.iconColor ?? c.accent,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      headerRowBuilder: (context, cells) {
        final page = controller.pageSelection;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (chevrons > 0) SizedBox(width: chevrons),
                  if (selectable)
                    RawButton(
                      onPressed: controller.pageRows.isEmpty
                          ? null
                          : controller.togglePage,
                      semanticLabel: words.selectedLabel,
                      role: RawButtonRole.checkbox,
                      checked: page == RawDataTableSelection.all,
                      mixed: page == RawDataTableSelection.some,
                      builder: (context, states, _) => SizedBox(
                        width: box,
                        // The page's check takes the pointer's wash and the press's, as a checkbox does: its mark is
                        // a still checkbox, so the wash is laid here.
                        child: Center(
                          child: SketchStateLayer(
                            color: sketchChoiceOverlay(c, states),
                            child: SketchScribble(
                              shown: states.contains(WidgetState.focused),
                              seed: 0x616c,
                              child: mark(switch (page) {
                                RawDataTableSelection.all => true,
                                RawDataTableSelection.some => null,
                                RawDataTableSelection.none => false,
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
                  for (final (i, cellWidget) in cells.indexed)
                    Expanded(
                      flex: flex(controller.columns[i]),
                      child: cellWidget,
                    ),
                ],
              ),
            ),
            SketchRule(
              color: side?.style == BorderStyle.none
                  ? const Color(0x00000000)
                  : side?.color ?? rest.sideColor ?? c.pencil,
              width: side?.width ?? 1.2,
              seed: 0x6864,
              child: const SizedBox(height: 1),
            ),
          ],
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: switch (cellBuilder) {
          final build? => sketchSlotText(
            build(context, row, column.id),
            textAlign: column.numeric ? TextAlign.end : TextAlign.start,
            style: body.copyWith(
              fontFeatures: column.numeric
                  ? const [FontFeature.tabularFigures()]
                  : null,
            ),
          ),
          null => Text(
            cell(row, column.id),
            textAlign: column.numeric ? TextAlign.end : TextAlign.start,
            style: body.copyWith(
              fontFeatures: column.numeric
                  ? const [FontFeature.tabularFigures()]
                  : null,
            ),
          ),
        },
      ),
      rowBuilder: (context, row, cells) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (row.index > 0) _rule(c, row.index, style: rest),
          SketchHandHighlight(
            color: wash(row.states, selected: row.selected),
            seed: row.index + 0x7277,
            child: SketchScribble(
              shown: row.states.contains(WidgetState.focused),
              seed: row.index + 0x7277,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (chevrons > 0)
                      SizedBox(
                        width: chevrons,
                        child: switch (row.toggleExpanded) {
                          null => null,
                          final toggle => _RowChevron(
                            isOpen: row.isExpanded,
                            onTap: toggle,
                          ),
                        },
                      ),
                    if (selectable)
                      SizedBox(
                        width: box,
                        child: Center(child: mark(row.selected)),
                      ),
                    for (final (i, cellWidget) in cells.indexed)
                      Expanded(
                        flex: flex(controller.columns[i]),
                        child: Align(
                          alignment: controller.columns[i].numeric
                              ? AlignmentDirectional.centerEnd
                              : AlignmentDirectional.centerStart,
                          widthFactor: 1,
                          child: cellWidget,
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
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => sketchSized(
        rest,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                // A column of numbers needs less than one of words. The width is
                // split by the columns' shares, so the one that needs most for
                // its share sets the least, more of it in larger text.
                final grown = MediaQuery.textScalerOf(context).scale(16) / 16;
                var sum = 0.0, shares = 0, share = 0.0;
                for (final column in controller.columns) {
                  final own = flex(column);
                  sum += column.numeric ? 120 : 160;
                  shares += own;
                  share = math.max(
                    share,
                    (column.numeric ? 60 + 30 * grown : 80 + 40 * grown) / own,
                  );
                }
                final least =
                    math.max(sum, share * shares) +
                    (selectable ? box : 0) +
                    chevrons;
                if (!constraints.hasBoundedWidth ||
                    constraints.maxWidth >= least) {
                  return table();
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: least,
                    child: table(width: constraints.maxWidth),
                  ),
                );
              },
            ),
            if (controller.pageRows.isEmpty)
              Padding(
                padding: const EdgeInsets.all(SketchSpacing.regular),
                child: Text(
                  emptyText ?? words.noResultsLabel,
                  style: t.bodySmall.copyWith(color: c.textMuted),
                ),
              ),
            if (controller.pageSize != null && controller.pageCount > 1) ...[
              const SizedBox(height: SketchSpacing.medium),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: SketchSpacing.medium,
                runSpacing: SketchSpacing.small,
                children: [
                  Text(
                    selectable && controller.selectedCount > 0
                        ? words.selectedRowCountTitle(controller.selectedCount)
                        : words.positionLabel(
                            controller.page + 1,
                            controller.pageCount,
                          ),
                    style: t.bodySmall.copyWith(color: c.textMuted),
                  ),
                  SketchPagination(
                    page: controller.page + 1,
                    pageCount: controller.pageCount,
                    onPageChanged: (p) => controller.goToPage(p - 1),
                  ),
                ],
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
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The chevron at a row's start, which turns down as the row opens. The row
// itself says whether it is open, and opens by the arrow keys.
class _RowChevron extends StatefulWidget {
  const _RowChevron({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  State<_RowChevron> createState() => _RowChevronState();
}

class _RowChevronState extends State<_RowChevron> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final turn = Directionality.of(context) == TextDirection.rtl
        ? -math.pi / 2
        : math.pi / 2;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          child: Center(
            child: SizedBox.square(
              dimension: 32,
              child: SketchFrame(
                seed: 0x63686576,
                decoration: SketchDecoration(
                  round: true,
                  overlay: _pressed
                      ? c.pressOverlay
                      : _hovered
                      ? c.hoverOverlay
                      : null,
                ),
                child: Center(
                  child: SketchSpringValue(
                    value: widget.isOpen ? 1 : 0,
                    spring: theme.motion.stateSpring,
                    builder: (context, t, child) =>
                        Transform.rotate(angle: turn * t, child: child),
                    child: sketchGlyph(
                      context,
                      RawGlyph.chevronEnd,
                      size: 18,
                      color: _hovered || widget.isOpen ? c.text : c.textMuted,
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
}

/// A scrolling area with an outline and a scroll bar. The arrow keys, Page Up
/// and Page Down scroll it too.
///
/// ```dart
/// SketchScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: ListBody(children: notes)))
/// ```
///
/// {@category Lists and data}
class SketchScrollArea extends StatelessWidget {
  /// A scroll area round [child], which scrolls with [controller].
  const SketchScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller of [child]. You create it and dispose it.
  final ScrollController controller;

  /// The scrolling widget. Give it [controller] too.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.scrollAreaStyle].
  /// `foregroundColor` is for the scroll bar.
  ///
  /// Doesn't use `iconColor`, `overlayColor`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    return sketchSized(
      RawStyleOf(layers, const {}),
      RawScrollArea(
        controller: controller,
        axis: axis,
        semanticLabel: semanticLabel,
        thickness: 10,
        thumbBuilder: (context, thumb) => AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 150),
          child: Padding(
            padding: const EdgeInsets.all(2),
            // The thumb is a pill laid by hand, as any paper with no line is.
            child: SketchFrame(
              seed: sketchSeed('thumb$semanticLabel'),
              decoration: SketchDecoration(
                fill:
                    RawStyleOf(layers, thumb.states).foregroundColor ??
                    (thumb.states.contains(WidgetState.dragged) ||
                            thumb.states.contains(WidgetState.hovered)
                        ? c.textMuted
                        : c.disabledLine),
                round: true,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        frameBuilder: (context, states, area) {
          final layered = RawStyleOf(layers, states);
          return SketchFrame(
            seed: sketchSeed('scroll$semanticLabel'),
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                edge: states.contains(WidgetState.focused)
                    ? c.accent
                    : c.hairline,
                emphasis: states.contains(WidgetState.focused) ? 1 : 0,
                stroke: theme.stroke,
              ),
              corners: const RawCorners.all(RawCorner.none),
              size: const Size(320, 240),
            ),
            child: Padding(
              padding: sketchPadding(layered, context, const EdgeInsets.all(2)),
              child: area,
            ),
          );
        },
        // The area draws its own thumb: the app's scroll behaviour draws none
        // over it (one bar to a scroll view).
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: child,
        ),
      ),
    );
  }
}

/// Two panes with a line between them that can be dragged to change their
/// sizes. The arrow keys move it too.
///
/// ```dart
/// SketchSplitView(first: shelves, second: book, minFirst: 200)
/// ```
///
/// {@category Lists and data}
class SketchSplitView extends StatelessWidget {
  /// [first] and [second], divided along [axis].
  const SketchSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.5,
    this.minFirst = 120,
    this.minSecond = 120,
    this.onChanged,
    this.semanticLabel,
    this.style,
  });

  /// The pane at the start, or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Whether they are side by side ([Axis.horizontal]) or one above the other.
  final Axis axis;

  /// The share of the space that the first pane has at first, from 0 to 1.
  final double initialFraction;

  /// The smallest width of the first pane, or its smallest height.
  final double minFirst;

  /// The smallest width of the second pane, or its smallest height.
  final double minSecond;

  /// Called with the new share of the first pane while the line moves.
  final ValueChanged<double>? onChanged;

  /// The name of the line for a screen reader; null uses a text in the user's
  /// language.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.splitViewStyle]. `side` is the
  /// line, and `iconColor` is for its handle.
  ///
  /// Uses only `iconColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `mouseCursor`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitViewStyle];
    return sketchSized(
      RawStyleOf(layers, const {}),
      RawSplitView(
        first: first,
        second: second,
        axis: axis,
        initialFraction: initialFraction,
        minFirst: minFirst,
        minSecond: minSecond,
        onChanged: onChanged,
        semanticLabel:
            semanticLabel ??
            RawWidgetsLocalizations.of(context).splitViewHandleLabel,
        dividerThickness: 1,
        hitExtent: 16,
        dividerBuilder: (context, states, axis) {
          final lit =
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged) ||
              states.contains(WidgetState.focused);
          final across = axis == Axis.horizontal;
          final layered = RawStyleOf(layers, states);
          final side = layered.side;
          final cursor = layered.mouseCursor;
          final line = CustomPaint(
            painter: _SplitPainter(
              color: side?.style == BorderStyle.none
                  ? const Color(0x00000000)
                  : side?.color ??
                        layered.sideColor ??
                        (lit ? c.accent : c.hairline),
              grip: layered.iconColor ?? (lit ? c.accent : c.pencil),
              vertical: across,
              emphasis: states.contains(WidgetState.focused),
              width: side?.width,
              roughness: theme.effects.line,
            ),
          );
          return cursor == null
              ? line
              : MouseRegion(cursor: cursor, child: line);
        },
      ),
    );
  }
}

class _SplitPainter extends CustomPainter {
  const _SplitPainter({
    required this.color,
    required this.grip,
    required this.vertical,
    required this.emphasis,
    required this.roughness,
    this.width,
  });

  final Color color;
  final Color grip;
  final bool vertical;
  final bool emphasis;
  final double roughness;
  final double? width;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(0x7370);
    final p = Path();
    final mid = size.center(Offset.zero);
    if (vertical) {
      SketchPencil.stroke(
        p,
        r,
        Offset(mid.dx, 0),
        Offset(mid.dx, size.height),
        1.4 * roughness,
        0,
      );
    } else {
      SketchPencil.stroke(
        p,
        r,
        Offset(0, mid.dy),
        Offset(size.width, mid.dy),
        1.4 * roughness,
        0,
      );
    }
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = switch (width) {
        null => emphasis ? 2 : 1.2,
        final w => emphasis ? w + 0.8 : w,
      };
    SketchPencil.ink(canvas, p, pen);
    final g = Path();
    for (var i = -1; i <= 1; i++) {
      if (vertical) {
        final y = mid.dy + i * 5;
        SketchPencil.stroke(
          g,
          r,
          Offset(mid.dx - 4, y),
          Offset(mid.dx + 4, y),
          0.4 * roughness,
          0,
        );
      } else {
        final x = mid.dx + i * 5;
        SketchPencil.stroke(
          g,
          r,
          Offset(x, mid.dy - 4),
          Offset(x, mid.dy + 4),
          0.4 * roughness,
          0,
        );
      }
    }
    canvas.drawPath(
      g,
      pen
        ..color = grip
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(_SplitPainter old) =>
      old.width != width ||
      old.color != color ||
      old.grip != grip ||
      old.vertical != vertical ||
      old.emphasis != emphasis ||
      old.roughness != roughness;
}

/// Slides shown one at a time, with buttons for the previous and the next one
/// and a dot for each. A swipe moves it too.
///
/// ```dart
/// SketchCarousel(itemCount: covers.length, itemBuilder: (context, i) => covers[i], semanticLabel: 'New this week')
/// ```
///
/// {@category Lists and data}
class SketchCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const SketchCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.semanticLabel,
    this.controller,
    this.onPageChanged,
    this.style,
  });

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of a slide divided by its height.
  final double aspectRatio;

  /// The name for a screen reader; null says "Carousel" in the user's language.
  final String? semanticLabel;

  /// Moves the carousel from outside, as a [PageController] does with a
  /// [PageView], and tells which slide is shown. You create it and dispose it.
  ///
  /// ```dart
  /// SketchCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that comes into view.
  final ValueChanged<int>? onPageChanged;

  /// The style; it overrides [SketchThemeData.carouselStyle]. It is for the
  /// frame round the slides. `iconColor` and `iconSize` are for the arrows.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `textStyle`, `mouseCursor`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.carouselStyle], const {});
    final direction = Directionality.of(context);
    final room = sketchPadding(layered, context, const EdgeInsets.all(3));
    final inset = room.resolve(direction);
    final glyphSize = layered.iconSize;
    final glyph = layered.iconColor;
    return sketchSized(
      layered,
      RawCarousel(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        semanticLabel: semanticLabel ?? words.carouselLabel,
        onPageChanged: onPageChanged,
        controller: controller,
        layoutBuilder: (context, viewport, controls) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: Builder(
                builder: (context) {
                  final ink = sketchDecoration(
                    theme,
                    layered,
                    SketchDecoration(
                      edge: controls.focused ? c.accent : c.pencil,
                      emphasis: controls.focused ? 1 : 0,
                      stroke: theme.stroke,
                    ),
                    corners: const RawCorners.all(RawCorner.none),
                    size: const Size(320, 180),
                  );
                  return SketchFrame(
                    seed: 0x6361,
                    decoration: ink,
                    child: Padding(
                      padding: room,
                      child: ClipPath(
                        clipBehavior: sketchShaped(layered)
                            ? Clip.antiAlias
                            : Clip.hardEdge,
                        clipper: SketchDecorationClipper(
                          sketchNested(
                            ink,
                            math.min(
                              math.min(inset.left, inset.right),
                              math.min(inset.top, inset.bottom),
                            ),
                            direction,
                          ),
                          direction,
                        ),
                        child: viewport,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: SketchSpacing.small),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SketchIconButton(
                  onPressed: controls.previous,
                  semanticLabel: words.previousPageTooltip,
                  icon: sketchGlyph(
                    context,
                    RawGlyph.chevronStart,
                    size: glyphSize,
                    color: glyph,
                  ),
                ),
                Flexible(
                  child: SketchPageDots(
                    pageCount: controls.count,
                    page: controls.page.clamp(
                      0,
                      math.max(0, controls.count - 1),
                    ),
                    onPageChanged: controls.goToPage,
                  ),
                ),
                SketchIconButton(
                  onPressed: controls.next,
                  semanticLabel: words.nextPageTooltip,
                  icon: sketchGlyph(
                    context,
                    RawGlyph.chevronEnd,
                    size: glyphSize,
                    color: glyph,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A list whose rows can be moved. Drag a row by the handle at its start, or
/// anywhere after a long press. A screen reader has actions to move it up and
/// down.
///
/// ```dart
/// SketchReorderableList<String>(items: queue, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
///
/// {@category Lists and data}
class SketchReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const SketchReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// Builds the row of an item.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of an item, for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list is only as high as its rows.
  final bool shrinkWrap;

  /// The style; it overrides [SketchThemeData.reorderableListStyle].
  /// `backgroundColor`, `shape` and `shadows` are for the row that is dragged,
  /// `side` for the lines between the rows, and `iconColor` and `mouseCursor`
  /// for the handle.
  ///
  /// Doesn't use `overlayColor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.reorderableListStyle], const {});
    final rowHeight = math.max(
      layered.minimumSize?.height ?? 52.0,
      RawTapTargets.of(context).touch.height,
    );
    final room = layered.padding(Directionality.of(context));
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      proxyDecorator: (child, index, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, _) => Transform.rotate(
          angle: -0.01 * animation.value,
          child: SketchFrame(
            seed: index + 0x7072,
            decoration: sketchDecoration(
              theme,
              layered,
              SketchDecoration(
                fill: c.raised,
                edge: c.pencil,
                stroke: theme.stroke,
              ),
              corners: const RawCorners.all(RawCorner.none),
              size: Size(320, rowHeight),
            ),
            child: child,
          ),
        ),
      ),
      itemBuilder: (context, item, reorder) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (reorder.index > 0)
            _rule(c, reorder.index, indent: 48, style: layered),
          DefaultTextStyle.merge(
            style: theme.textTheme.body
                .merge(layered.textStyle)
                .copyWith(color: layered.foregroundColor ?? c.text),
            child: ConstrainedBox(
              constraints: sketchConstraints(layered, minHeight: rowHeight),
              child: Row(
                children: [
                  reorder.buildHandle(
                    (context, states, _) => MouseRegion(
                      cursor: layered.mouseCursor ?? SystemMouseCursors.grab,
                      child: SizedBox(
                        width: 48,
                        height: rowHeight,
                        // The keyboard's focus: a short pencil zigzag under
                        // the grip, as under a glyph key's glyph.
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              sketchGlyph(
                                context,
                                RawGlyph.dragHandle,
                                size: layered.iconSize ?? 20,
                                color: layered.iconColor ?? c.textMuted,
                              ),
                              SketchScribble(
                                shown: states.contains(WidgetState.focused),
                                seed: reorder.index + 0x6772,
                                gap: 2,
                                band: 2.6,
                                child: const SizedBox(width: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: room == null
                        ? itemBuilder(context, item)
                        : Padding(
                            padding: room,
                            child: itemBuilder(context, item),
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
}

/// An action behind a [SketchSwipeRow].
///
/// {@category Lists and data}
@immutable
class SketchSwipeAction {
  /// An action with [label].
  const SketchSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its text.
  final String label;

  /// What it does.
  final VoidCallback onPressed;

  /// Its icon.
  final Widget? icon;

  /// Whether it destroys something. It is then red.
  final bool isDestructiveAction;
}

/// A row with actions behind it, which a swipe shows. A long swipe runs the
/// action at the edge. A screen reader has them as actions of the row.
///
/// ```dart
/// SketchSwipeRow(endActions: [SketchSwipeAction(label: 'Remove', onPressed: remove, isDestructiveAction: true)], child: row)
/// ```
///
/// {@category Lists and data}
class SketchSwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const SketchSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start, which a swipe toward the end shows.
  final List<SketchSwipeAction> startActions;

  /// The actions at the end, which a swipe toward the start shows.
  final List<SketchSwipeAction> endActions;

  /// The style; it overrides [SketchThemeData.swipeActionsStyle]. It is for the
  /// actions, and `fixedSize` sets their width and the height of the row. An action that destroys
  /// something is always red. `side`, `shape`, `borderRadius`, `corners` and
  /// `shadows` do nothing.
  ///
  /// Doesn't use `sideColor`, `mouseCursor`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.swipeActionsStyle];
    final rest = RawStyleOf(layers, const {});
    final spring = sketchSpring(rest) ?? SketchMotion.of(context).panelSpring;
    RawSwipeAction raw(SketchSwipeAction a) => RawSwipeAction(
      label: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    final width = rest.fixedSize?.width;
    final sizes = sketchConstraints(rest);
    return ConstrainedBox(
      constraints: width == null || !width.isFinite
          ? sizes
          // The width is that of an action; the row keeps its own.
          : BoxConstraints(
              minWidth: rest.minimumSize?.width ?? 0,
              maxWidth: rest.maximumSize?.width ?? double.infinity,
              minHeight: sizes.minHeight,
              maxHeight: sizes.maxHeight,
            ),
      child: RawSwipeActions(
        motion: RawMotion.spring(
          dampingRatio: spring.dampingRatio,
          stiffness: spring.stiffness,
        ),
        startActions: [for (final a in startActions) raw(a)],
        endActions: [for (final a in endActions) raw(a)],
        actionExtent: width != null && width.isFinite ? width : 88,
        actionBuilder: (context, action, details) {
          final given = action.data! as SketchSwipeAction;
          final layered = RawStyleOf(layers, details.states);
          final fill = given.isDestructiveAction
              ? c.danger
              : layered.backgroundColor ?? c.accent;
          final on = given.isDestructiveAction
              ? c.onDanger
              : layered.foregroundColor ?? c.onAccent;
          final room = layered.padding(Directionality.of(context));
          final face = Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (given.icon != null)
                  sketchIconAt(
                    given.icon!,
                    size: layered.iconSize ?? 20,
                    color: layered.iconColor ?? on,
                  ),
                Text(
                  given.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall
                      .merge(layered.textStyle)
                      .copyWith(color: on),
                ),
              ],
            ),
          );
          return ColoredBox(
            color:
                layered.overlayColor?.resolve(details.states) ??
                (details.states.contains(WidgetState.pressed)
                    ? SketchColors.mix(fill, 0.85, c.text)
                    : fill),
            child: SketchScribble(
              shown: details.states.contains(WidgetState.focused),
              color: on,
              seed: details.index,
              child: room == null ? face : Padding(padding: room, child: face),
            ),
          );
        },
        child: ColoredBox(color: c.surface, child: child),
      ),
    );
  }
}

/// Refreshes a list when it is pulled down. A circle shows how far it is
/// pulled, turns while [onRefresh] runs and ends with a check mark. A screen
/// reader has an action to refresh.
///
/// ```dart
/// SketchPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Lists and data}
class SketchPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const SketchPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Refreshes the list. The circle turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scrolling list.
  final Widget child;

  /// The style; it overrides [SketchThemeData.refreshIndicatorStyle].
  /// `foregroundColor` and `side` are for the circle, as in
  /// [SketchSpinner.style], and `iconColor` and `iconSize` for the check mark.
  /// `backgroundColor`, `shape`, `borderRadius`, `corners`, `shadows` and
  /// `padding` do nothing.
  ///
  /// Doesn't use `overlayColor`, `textStyle`, `mouseCursor`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final own =
        style?.merge(theme.refreshIndicatorStyle) ??
        theme.refreshIndicatorStyle;
    final layered = RawStyleOf([own], const {});
    final sized =
        own?.fixedSize != null ||
        own?.minimumSize != null ||
        own?.maximumSize != null;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: switch (details.mode) {
              RawRefreshIndicatorMode.refresh => SketchSpinner(
                size: sized ? null : 24,
                style: own,
              ),
              RawRefreshIndicatorMode.done => sketchGlyph(
                context,
                RawGlyph.check,
                size: layered.iconSize ?? 22,
                color: layered.iconColor ?? c.success,
              ),
              RawRefreshIndicatorMode.inactive => const SizedBox.shrink(),
              _ => SketchSpinner(
                size: sized ? null : 24,
                value: details.progress.clamp(0.0, 1.0),
                style: own,
              ),
            },
          ),
        ),
      ),
      child: child,
    );
  }
}

/// The nodes of a [SketchTree], and which are open and selected. You create it
/// and dispose it.
///
/// {@category Lists and data}
class SketchTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller for the nodes in [roots]; [childrenOf] returns the nodes
  /// inside a node.
  SketchTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

// A tree level's indent, and the chevron's column at each row's start:
// the guide under a parent's chevron stands clear of its children's wash.
const double _treeIndent = 22;
const double _treeChevron = 32;

/// A tree: rows that open to show the rows inside them. The arrow keys move
/// through it and open and close the rows, and Enter calls [onActivate].
///
/// ```dart
/// SketchTree<String>(controller: shelves, labelOf: (shelf) => shelf)
/// ```
///
/// {@category Lists and data}
class SketchTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller].
  const SketchTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, and which are open and selected.
  final SketchTreeController<T> controller;

  /// A node's text.
  final String Function(T node) labelOf;

  /// The icon of a node; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with a node on Enter, or on a press on a node with nothing inside;
  /// null makes Enter open and close it.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style; it overrides [SketchThemeData.treeStyle]. `side` is for the
  /// lines that show the levels. `backgroundColor`, `shape`, `borderRadius`,
  /// `corners` and `shadows` do nothing.
  ///
  /// Doesn't use `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layers = [style, theme.treeStyle];
    final rowHeight = math.max(40.0, theme.controlHeight - 4);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final icon = iconOf?.call(item.row.node);
        final states = {
          ...item.states,
          if (item.selected) WidgetState.selected,
        };
        final layered = RawStyleOf(layers, states);
        final guide = layered.side;
        // Every depth: one row height (growing with the text) and one wash
        // inset; the indent moves only where the row starts. Each
        // ancestor's guide stands under its chevron's middle, clear of the
        // row's wash, so a child's words start right of its parent's.
        return ConstrainedBox(
          constraints: sketchConstraints(layered, minHeight: rowHeight),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var d = 0; d < item.row.depth; d++)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: _treeChevron / 2 - 0.5,
                    ),
                    child: SizedBox(
                      width: _treeIndent - _treeChevron / 2 + 0.5,
                      child: SketchRule(
                        color: guide?.style == BorderStyle.none
                            ? const Color(0x00000000)
                            : guide?.color ?? layered.sideColor ?? c.hairline,
                        width: guide?.width ?? 1.2,
                        side: AxisDirection.left,
                        seed: d * 13 + item.row.position,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                Expanded(
                  child: SketchHandHighlight(
                    color:
                        layered.overlayColor?.resolve(states) ??
                        _rowWash(c, item.states, selected: item.selected),
                    seed: item.row.position + 0x7472,
                    radius: 4,
                    // Room above and below the words, so the focus zigzag
                    // under them stays inside the wash at any text size.
                    child: Padding(
                      padding: sketchPadding(
                        layered,
                        context,
                        const EdgeInsets.symmetric(vertical: 7),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: _treeChevron,
                            child: item.hasChildren
                                ? MouseRegion(
                                    cursor:
                                        layered.mouseCursor ??
                                        SystemMouseCursors.click,
                                    child: GestureDetector(
                                      onTap: item.toggle,
                                      behavior: HitTestBehavior.opaque,
                                      excludeFromSemantics: true,
                                      child: Center(
                                        child: Transform.rotate(
                                          angle: item.expanded
                                              ? (rtl ? -1 : 1) * math.pi / 2
                                              : 0,
                                          child: sketchGlyph(
                                            context,
                                            RawGlyph.chevronEnd,
                                            size: layered.iconSize ?? 18,
                                            color:
                                                layered.iconColor ??
                                                c.textMuted,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          if (icon != null) ...[
                            sketchIconAt(
                              icon,
                              size: layered.iconSize ?? 18,
                              color:
                                  layered.iconColor ??
                                  (item.selected ? c.accent : c.textMuted),
                            ),
                            const SizedBox(width: SketchSpacing.small),
                          ],
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: SketchScribble(
                                shown: item.states.contains(
                                  WidgetState.focused,
                                ),
                                seed: sketchSeed(labelOf(item.row.node)),
                                child: Text(
                                  labelOf(item.row.node),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.body
                                      .copyWith(
                                        fontWeight: item.selected
                                            ? FontWeight.w600
                                            : null,
                                      )
                                      .merge(layered.textStyle)
                                      .copyWith(
                                        color:
                                            layered.foregroundColor ??
                                            (item.selected ? c.accent : c.text),
                                      ),
                                ),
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
          ),
        );
      },
    );
  }
}
