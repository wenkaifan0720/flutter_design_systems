/// Sketch's collections: a disclosure, a plain table and a data table, a
/// scroll area, a split view, a carousel, a reorderable list, swipe
/// actions on a row, pull to refresh and a tree.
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

/// A disclosure: a heading the reader presses to show or hide what it
/// holds, a pencil chevron at its end turning down when open. A screen
/// reader hears a button that is expanded or collapsed, and the open content
/// as a region named by the heading. In a [SketchAccordion] its [value] makes
/// it one of the accordion's sections. Built on ui_core's RawDisclosure.
///
/// ```dart
/// const SketchDisclosure(title: Text('About this edition'), child: Text('First published in 1871.'))
/// ```
///
/// {@category Lists and data}
class SketchDisclosure extends StatefulWidget {
  /// A disclosure headed [title] holding [child].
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

  /// Which section of a [SketchAccordion] it is: the accordion keeps its open
  /// state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The heading's level (1 to 6), as the page's outline places it; a
  /// [SketchAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// Its heading, in the hand (a [Text] takes the label style).
  final Widget title;

  /// Its heading's name to a screen reader; null: [title]'s text.
  final String? semanticLabel;

  /// What it holds.
  final Widget child;

  /// Whether it starts open.
  final bool initiallyOpen;

  /// Called as it opens (true) or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Overrides, over [SketchThemeData.disclosureStyle]: the heading's overlay
  /// under a pointer or a press ([RawStyle.overlayColor]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its chevron
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its space
  /// ([RawStyle.padding]) and size, its cursor and the layers under and over
  /// it; the line at its foot ([RawStyle.side], else [RawStyle.sideColor]) and
  /// the spring it opens on ([RawStyle.motion]). `fill`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows` don't apply: a
  /// disclosure is a heading over a line, with no surface.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `mouseCursor`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
          excludeSemantics: true,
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

/// Sections one under another on the page, a pencil line under each: a
/// recipe's steps, a book's notes. Several may be open at once ([multiple],
/// the default) or one ([multiple] false), the open one closing on its own
/// press unless [collapsible] is false.
///
/// Give each [SketchDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each heading is a tab stop; with one focused, Up
/// and Down move to the previous and next heading, Home and End to the
/// first and last, wrapping at the ends. A screen reader hears each as a
/// heading (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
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

  /// The sections, top to bottom.
  final List<Widget> children;

  /// The values of the open sections, when the page holds them; null keeps
  /// them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false)
  /// closes on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own
  /// `headingLevel` wins.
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
  /// A column headed [label]; [flex] its share of the width; [numeric]
  /// figures stand at its end.
  const SketchTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds figures.
  final bool numeric;
}

/// A plain table: small headings in the pencil's grey, a ruled line under
/// them, a light line between rows; figures stand at their column's end in
/// even widths. It scrolls sideways where the page is too narrow.
///
/// ```dart
/// SketchTable(columns: const [SketchTableColumn('Book', flex: 2), SketchTableColumn('Pages', numeric: true)], rows: const [['Orlando', '333']])
/// ```
///
/// {@category Lists and data}
class SketchTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const SketchTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 320,
    this.cellBuilder,
    this.style,
  });

  /// Its columns.
  final List<SketchTableColumn> columns;

  /// Its rows, a cell's text per column.
  final List<List<String>> rows;

  /// What the cell at a row and a column (their indexes) shows, in place of
  /// its text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// The least width it keeps before it scrolls sideways.
  final double minWidth;

  /// Overrides, over [SketchThemeData.tableStyle]: the cells' text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the lines (the ruled
  /// one under the headings and the light ones between rows:
  /// [RawStyle.side], else [RawStyle.sideColor]), each cell's space
  /// ([RawStyle.padding]) and its size. `fill`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows` don't apply: a plain table is ruled
  /// lines on the page, with no surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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

/// A column of a [SketchDataTable]: [flex] its share of the width.
///
/// {@category Lists and data}
class SketchDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] headed [label]; with [sortKey] its heading sorts.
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

/// What a [SketchDataTable] shows: its rows, sorted, filtered, paged and
/// chosen. The caller makes it, keeps it and disposes it.
///
/// {@category Lists and data}
class SketchTableController<R> extends RawDataTableController<R> {
  /// A controller of [rows] under [columns].
  SketchTableController({
    required super.rows,
    required List<SketchDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A data table: headings that sort on a press (an arrow by the one the
/// rows are sorted by), a pencil rule under them, rows shaded under the
/// pointer and in the accent when chosen, a box at each row's start with
/// [selectable], page keys under it when it pages.
///
/// ```dart
/// SketchDataTable<Map<String, String>>(controller: books, cell: (book, column) => book[column] ?? '')
/// ```
///
/// {@category Lists and data}
class SketchDataTable<R> extends StatelessWidget {
  /// A table over [controller]; [cell] gives a cell's text.
  const SketchDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
    this.cellBuilder,
    this.style,
  });

  /// Its rows and columns.
  final SketchTableController<R> controller;

  /// A cell's text for a row and a column's id.
  final String Function(R row, String column) cell;

  /// What a cell shows, in place of [cell]'s text, for a row and a
  /// column's id.
  final Widget Function(BuildContext context, R row, String column)?
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called when a row is opened (Enter, a double press).
  final ValueChanged<R>? onActivate;

  /// What it says with no rows; null: the app's "No results".
  final String? emptyText;

  /// Overrides, over [SketchThemeData.dataTableStyle]: the overlay on a
  /// heading or a row under a pointer, a press or a choice
  /// ([RawStyle.overlayColor]), the cells' text ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the sort arrow ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the lines ([RawStyle.side], else
  /// [RawStyle.sideColor]), each cell's space ([RawStyle.padding]) and its size.
  /// `fill`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a data table is ruled rows on the page, with no surface.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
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
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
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
                final least =
                    160.0 * controller.columns.length + (selectable ? box : 0);
                if (!constraints.hasBoundedWidth ||
                    constraints.maxWidth >= least) {
                  return table;
                }
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(width: least, child: table),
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
    properties.add(
      FlagProperty('selectable', value: selectable, ifTrue: 'selectable'),
    );
  }
}

/// A scroll area: [child] scrolling inside a pencil box, its thumb a soft
/// pencil bar at the edge that shows while it moves and under the pointer.
/// The box takes the keys (the arrows and Page keys scroll it); after a
/// key its line is drawn twice in the accent.
///
/// ```dart
/// SketchScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: ListBody(children: notes)))
/// ```
///
/// {@category Lists and data}
class SketchScrollArea extends StatelessWidget {
  /// A scroll area over [controller].
  const SketchScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// Its scroll position; the caller makes it and disposes it.
  final ScrollController controller;

  /// What scrolls: a scroll view on [controller].
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.scrollAreaStyle]: the thumb's colour
  /// ([RawStyle.foregroundColor], for its state: dragged, hovered), the box's
  /// paper ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor], for its state: focused), its outline
  /// ([RawStyle.shape], [RawStyle.borderRadius] or [RawStyle.corners]),
  /// [RawStyle.shadows], the space inside its line ([RawStyle.padding]) and
  /// its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `shadows`.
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

/// A split view: two panes and a pencil line between them with a short
/// grip; a drag on it, or the arrows once it has the keys, moves the line.
///
/// ```dart
/// SketchSplitView(first: shelves, second: book, minFirst: 200)
/// ```
///
/// {@category Lists and data}
class SketchSplitView extends StatelessWidget {
  /// [first] and [second] split along [axis].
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

  /// The start (or top) pane.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Which way the panes stand.
  final Axis axis;

  /// Where the line starts, 0 to 1.
  final double initialFraction;

  /// The first pane's least size.
  final double minFirst;

  /// The second pane's least size.
  final double minSecond;

  /// Called as the line moves.
  final ValueChanged<double>? onChanged;

  /// What a screen reader calls the line; null: the app's text.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.splitViewStyle]: the line's colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor], for its state: hovered,
  /// dragged, focused), its grip ([RawStyle.iconColor]), its cursor and the
  /// split view's size. `fill`, `shape`, `borderRadius`, `corners`,
  /// `depth`, `shadows` and `padding` don't apply: a split view is two
  /// panes and a line.
  ///
  /// Reads only `iconColor`, `edge`, `side`, `minimumSize`, `maximumSize`,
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
    canvas.drawPath(p, pen);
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

/// A carousel: slides one at a time in a pencil frame, keys back and on
/// and page dots under it. A swipe, the arrows and a screen reader turn
/// it.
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

  /// Builds slide i.
  final IndexedWidgetBuilder itemBuilder;

  /// The slides' width over their height.
  final double aspectRatio;

  /// What a screen reader calls it; null: the app's word for a carousel.
  final String? semanticLabel;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// SketchCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called as a slide comes to rest.
  final ValueChanged<int>? onPageChanged;

  /// Overrides, over [SketchThemeData.carouselStyle]: the frame round the
  /// slides (its paper [RawStyle.backgroundColor], its line [RawStyle.side] or
  /// [RawStyle.sideColor], its outline [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners], the slides cut to it, and [RawStyle.shadows]),
  /// the space between the line and the slides ([RawStyle.padding]), the
  /// keys' glyphs ([RawStyle.iconColor], [RawStyle.iconSize]) and its size.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize` and `shadows`.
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

/// A list the reader puts in order: each row with a grip at its start
/// (drag it, or a long press anywhere on the row); a screen reader and the
/// keys move a row up and down through its actions.
///
/// ```dart
/// SketchReorderableList<String>(items: queue, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
///
/// {@category Lists and data}
class SketchReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order.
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

  /// Called with an item's old place and its new one.
  final void Function(int from, int to) onReorder;

  /// Builds an item's row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// An item's name, for a screen reader.
  final String Function(T item) labelOf;

  /// Whether the list sizes itself to its rows.
  final bool shrinkWrap;

  /// Overrides, over [SketchThemeData.reorderableListStyle]: the rows'
  /// text ([RawStyle.foregroundColor], [RawStyle.textStyle]), each row's space
  /// ([RawStyle.padding]) and least size ([RawStyle.minimumSize], over the
  /// minimum touch target), the grip ([RawStyle.iconColor], [RawStyle.iconSize]) and
  /// its cursor ([RawStyle.mouseCursor]), the lines between rows
  /// ([RawStyle.side], else [RawStyle.sideColor]), and the row lifted in a drag
  /// (its paper [RawStyle.backgroundColor], its outline [RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], and [RawStyle.shadows]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and `shadows`.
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
  /// An action named [label] that does [onPressed].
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

  /// Its glyph, over the text.
  final Widget? icon;

  /// Whether it destroys something: on the danger colour.
  final bool isDestructiveAction;
}

/// A row with actions behind it: a swipe from the end shows [endActions]
/// (from the start, [startActions]) as inked panels; a full swipe runs the
/// outermost. A screen reader and the keys reach them as the row's
/// actions.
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

  /// The actions a swipe from the start shows.
  final List<SketchSwipeAction> startActions;

  /// The actions a swipe from the end shows.
  final List<SketchSwipeAction> endActions;

  /// Overrides, over [SketchThemeData.swipeActionsStyle]: each action's
  /// paper ([RawStyle.backgroundColor]; a destructive one keeps the danger colour) and its
  /// overlay when pressed ([RawStyle.overlayColor]), its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), its width
  /// ([RawStyle.fixedSize]), the space inside it ([RawStyle.padding]), the
  /// spring the row slides on ([RawStyle.motion]) and the row's size.
  /// `side`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: the actions are panels cut by the row's edge.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `overlay`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize` and
  /// `motion`.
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
    return sketchSized(
      rest,
      RawSwipeActions(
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

/// Pull to refresh: pulled down at its top, a pencil circle draws itself
/// round as the pull grows, turns while [onRefresh] runs, and leaves a
/// tick. A screen reader gets a refresh action and hears when it is done.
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

  /// What a pull does; the circle turns until it completes.
  final Future<void> Function() onRefresh;

  /// A scroll view.
  final Widget child;

  /// Overrides, over [SketchThemeData.refreshIndicatorStyle]: the circle
  /// (its colour [RawStyle.foregroundColor], its track [RawStyle.side] or
  /// [RawStyle.sideColor], its size, as [SketchSpinner.style] reads them) and the
  /// tick it leaves ([RawStyle.iconColor], [RawStyle.iconSize]). `fill`,
  /// `shape`, `borderRadius`, `corners`, `depth`, `shadows` and `padding`
  /// don't apply: the mark stands alone over the list.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `iconSize`.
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
        child: Center(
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
      child: child,
    );
  }
}

/// What a [SketchTree] shows: its roots, what each holds, which are open
/// and which chosen. The caller makes it and disposes it.
///
/// {@category Lists and data}
class SketchTreeController<T extends Object> extends RawTreeController<T> {
  /// A tree of [roots]; [childrenOf] gives what a node holds.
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

/// A tree: each level indented with a faint pencil guide, a chevron by
/// each node that holds others, the chosen node shaded in the accent. The
/// arrows walk it (Right opens, Left closes); Enter opens a node's page.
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

  /// Its nodes.
  final SketchTreeController<T> controller;

  /// A node's text.
  final String Function(T node) labelOf;

  /// A node's glyph; null: none (an [Icon] is redrawn in pencil).
  final Widget? Function(T node)? iconOf;

  /// Called when a node is opened.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [SketchThemeData.treeStyle], for each row's state
  /// (hovered, pressed, selected, focused): its overlay ([RawStyle.overlayColor]),
  /// its text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its chevron
  /// and glyph ([RawStyle.iconColor], [RawStyle.iconSize]), its space
  /// ([RawStyle.padding]) and size ([RawStyle.minimumSize] over 40 of its
  /// own), the guides down each level ([RawStyle.side], else
  /// [RawStyle.sideColor]) and the chevron's cursor. `fill`, `shape`,
  /// `borderRadius`, `corners`, `depth` and `shadows` don't apply: a
  /// tree's rows are shaded rows on the page, with no surface.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `mouseCursor`.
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
