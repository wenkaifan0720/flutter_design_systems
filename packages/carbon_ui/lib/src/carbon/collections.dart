/// Carbon's collections: a disclosure, a plain table and a data table, a
/// scroll area, a split view, a carousel, a reorderable list, swipe
/// actions on a row, pull to refresh and a tree.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show CarbonCheckbox;
import 'display.dart' show CarbonSpinner;
import 'icons.dart';
import 'parts/words.dart';
import 'parts/ink_layers.dart';
import 'parts/styled.dart';
import 'layer.dart';
import 'theme.dart';
import 'wayfinding.dart' show CarbonPageDots, CarbonPagination;

void _nothing(bool? _) {}

// A tree row's wash over layer-01: Carbon's layer-hover-01 under the
// pointer, layer-selected-01 (layer-selected-hover-01 under it) when chosen.
Color? _treeWash(
  CarbonColors c,
  Set<WidgetState> states, {
  bool selected = false,
}) {
  if (states.contains(WidgetState.disabled)) return null;
  final pointed =
      states.contains(WidgetState.hovered) ||
      states.contains(WidgetState.pressed);
  if (selected) return pointed ? c.layerSelectedHover01 : c.layerSelected01;
  if (pointed) return c.layerHover01;
  return null;
}

Color? _rowWash(
  CarbonColors c,
  Set<WidgetState> states, {
  bool selected = false,
}) {
  if (states.contains(WidgetState.disabled)) return null;
  final pressed = states.contains(WidgetState.pressed);
  final hovered = states.contains(WidgetState.hovered);
  if (selected) {
    return hovered || pressed
        ? c.backgroundSelectedHover
        : c.backgroundSelected;
  }
  if (pressed) return c.backgroundActive;
  if (hovered) return c.backgroundHover;
  return null;
}

Widget _rule(
  CarbonColors c, {
  double indent = 0,
  RawStyleOf? style,
  Color? color,
}) {
  final side = style?.side;
  return Padding(
    padding: EdgeInsetsDirectional.only(start: indent),
    child: SizedBox(
      height: side?.width ?? 1,
      width: double.infinity,
      child: ColoredBox(
        color: side?.style == BorderStyle.none
            ? const Color(0x00000000)
            : side?.color ?? style?.sideColor ?? color ?? c.borderSubtle01,
      ),
    ),
  );
}

/// Carbon's accordion item (`AccordionItem`): a heading the reader presses
/// to show or hide what it holds, a 1 px `border-subtle` rule over it, its
/// chevron at the end pointing down when closed and up when open. Stack
/// them in a [CarbonAccordion]; alone it draws a rule under itself too. A
/// screen reader hears a button that is expanded or collapsed; in a
/// [CarbonAccordion] a heading too, and the arrows, Home and End move
/// between the accordion's headings.
///
/// ```dart
/// const CarbonDisclosure(title: Text('About this edition'), child: Text('First published in 1871.'))
/// ```
///
/// {@category Lists and data}
class CarbonDisclosure extends StatefulWidget {
  /// A disclosure headed [title] holding [child].
  const CarbonDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyOpen = false,
    this.onOpenChanged,
    this.semanticLabel,
    this.value,
    this.headingLevel,
    this.style,
  });

  /// Its heading (a [Text] takes the label style).
  final Widget title;

  /// Its heading's name to a screen reader; null: [title]'s words.
  final String? semanticLabel;

  /// What it holds.
  final Widget child;

  /// Whether it starts open, unless a [CarbonAccordion] holds it by its
  /// [value].
  final bool initiallyOpen;

  /// Called as it opens (true) or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Which section of its [CarbonAccordion] it is: the accordion keeps it
  /// open or shut by this value (its `expanded`, `initiallyExpanded`,
  /// `multiple`). Null: it keeps its own state, even in an accordion.
  final Object? value;

  /// Its heading's level to a screen reader, 1 to 6, where the page's
  /// outline places it (an accordion under a second-level heading: 3).
  /// Null: a heading with no level in a [CarbonAccordion], none alone.
  final int? headingLevel;

  /// Overrides, over [CarbonThemeData.disclosureStyle]: the heading's overlay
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
  final CarbonStyle? style;

  @override
  State<CarbonDisclosure> createState() => _CarbonDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('title', carbonTextOf(title)))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _CarbonDisclosureState extends State<CarbonDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final level = CarbonLayer.levelOf(context);
    final layers = [widget.style, theme.disclosureStyle];
    final rest = RawStyleOf(layers, const {});
    final alone =
        context.dependOnInheritedWidgetOfExactType<_InAccordion>() == null;
    final rule = _rule(c, style: rest, color: c.borderSubtleAt(level));
    final spring = carbonSpring(rest) ?? CarbonMotion.of(context).panelSpring;
    final name = widget.semanticLabel ?? carbonTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      initiallyExpanded: widget.initiallyOpen,
      onExpansionChanged: widget.onOpenChanged,
      heading: !alone || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: name,
      motion: RawMotion.spring(
        dampingRatio: spring.dampingRatio,
        stiffness: spring.stiffness,
      ),
      layoutBuilder: (context, header, body) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [rule, header, ?body, if (alone) rule],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: name,
        excludeSemantics: true,
        mouseCursor: carbonCursor(layers),
        builder: (context, states, _) {
          final layered = RawStyleOf(layers, states);
          final off = states.contains(WidgetState.disabled);
          // Carbon's `.cds--accordion__heading`: md 40 at a desk, lg 48
          // on a phone; `layer-hover` under a pointer; the title 16 in
          // in `body-01`, the 16 chevron 16 from the end, down when
          // closed and up when open.
          return carbonLayers(
            layered,
            states,
            CarbonBackground(
              // Held, `layer-active`: a finger draws no hover, and
              // Carbon's list rows take it pressed.
              color:
                  layered.overlayColor?.resolve(states) ??
                  (off
                      ? null
                      : states.contains(WidgetState.pressed)
                      ? c.layerActiveAt(level + 1)
                      : states.contains(WidgetState.hovered)
                      ? c.layerHoverAt(level + 1)
                      : null),
              child: CarbonFocusBorder(
                shown: states.contains(WidgetState.focused),
                child: ConstrainedBox(
                  constraints: carbonConstraints(
                    layered,
                    minHeight: theme.density.height(48, least: 32),
                  ),
                  child: Padding(
                    padding: carbonPadding(
                      layered,
                      context,
                      const EdgeInsets.symmetric(
                        horizontal: CarbonSpacing.spacing05,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: CarbonSpacing.spacing03,
                            ),
                            child: carbonText(
                              widget.title,
                              style: theme.textTheme.body01
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color:
                                        layered.foregroundColor ??
                                        (off ? c.textDisabled : c.textPrimary),
                                  ),
                            ),
                          ),
                        ),
                        const SizedBox(width: CarbonSpacing.spacing05),
                        AnimatedBuilder(
                          animation: details.animation,
                          builder: (context, chevron) => Transform.rotate(
                            angle: math.pi * details.animation.value,
                            child: chevron,
                          ),
                          child: CarbonIcon(
                            CarbonIcons.chevronDown,
                            size: layered.iconSize ?? 16,
                            color:
                                layered.iconColor ??
                                (off ? c.iconDisabled : c.iconPrimary),
                          ),
                        ),
                      ],
                    ),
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
          // Carbon's open `.cds--accordion__content`: 8 over, 24 under, 16
          // in, a quarter of the width kept clear at its end from md up (48
          // under it).
          child: LayoutBuilder(
            builder: (context, box) => Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                CarbonSpacing.spacing05,
                CarbonSpacing.spacing03,
                box.maxWidth >= 672
                    ? box.maxWidth * 0.25
                    : CarbonSpacing.spacing09,
                CarbonSpacing.spacing06,
              ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.body01.copyWith(color: c.textPrimary),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Marks disclosures inside a [CarbonAccordion]: the accordion closes the
// stack with the last rule, so each disclosure draws only the one over it,
// and each heading is heard as a heading.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  @override
  bool updateShouldNotify(_InAccordion old) => false;
}

/// Carbon's accordion (`Accordion`): its [children], usually
/// [CarbonDisclosure]s, stacked, a 1 px `border-subtle` rule over each and
/// under the last.
///
/// A disclosure given a `value` is one of its sections: the accordion
/// keeps which are open ([expanded] or its own from [initiallyExpanded]),
/// one at a time unless [multiple]. One given none keeps its own state.
/// While a heading has the focus, Down and Up move to the next and the
/// previous heading, round the ends, and Home and End to the first and the
/// last; each heading stays a Tab stop.
///
/// ```dart
/// CarbonAccordion(children: [CarbonDisclosure(title: const Text('Shipping'), child: const Text('Two to four days.'))])
/// ```
///
/// {@category Lists and data}
class CarbonAccordion extends StatelessWidget {
  /// An accordion of [children].
  const CarbonAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.style,
  }) : assert(
         multiple || (expanded?.length ?? initiallyExpanded.length) <= 1,
         'one open at most when not multiple',
       );

  /// Its items, usually [CarbonDisclosure]s.
  final List<Widget> children;

  /// The values of the open sections, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<Object?>? expanded;

  /// The sections open at first while [expanded] is null.
  final Set<Object?> initiallyExpanded;

  /// Told the open sections' values as a person opens or shuts one.
  final ValueChanged<Set<Object?>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true; false:
  /// opening one shuts the one open.
  final bool multiple;

  /// Whether the open section shuts on its heading's press while only one
  /// may be open. Defaults to true.
  final bool collapsible;

  /// The closing rule ([RawStyle.side], else [RawStyle.sideColor]).
  ///
  /// Reads only `side` and `edge`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = CarbonTheme.of(context).colors;
    final layered = RawStyleOf([style], const {});
    return RawAccordion<Object?>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: _InAccordion(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...children,
            _rule(
              c,
              style: layered,
              color: c.borderSubtleAt(CarbonLayer.levelOf(context)),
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
      ..add(IterableProperty<Object?>('expanded', expanded, defaultValue: null))
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'))
      ..add(
        FlagProperty('collapsible', value: collapsible, ifFalse: 'stays open'),
      );
  }
}

/// A column of a [CarbonTable].
///
/// {@category Lists and data}
@immutable
class CarbonTableColumn {
  /// A column headed [label]; [flex] its share of the width; [numeric]
  /// figures stand at its end.
  const CarbonTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds figures.
  final bool numeric;
}

/// Carbon's data table (`DataTable`): a head row on `layer-accent` in
/// `heading-compact-01`, rows of [size] on `layer` in `body-compact-01`
/// `text-secondary`, each over a 1 px `border-subtle` rule and washed in
/// `layer-hover` under a pointer; figures stand at their column's end in
/// even widths. It scrolls sideways where the page is too narrow.
///
/// ```dart
/// CarbonTable(columns: const [CarbonTableColumn('Book', flex: 2), CarbonTableColumn('Pages', numeric: true)], rows: const [['Orlando', '333']])
/// ```
///
/// {@category Lists and data}
class CarbonTable extends StatelessWidget {
  /// A table of [rows] under [columns].
  const CarbonTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 320,
    this.cellBuilder,
    this.size = CarbonTableSize.lg,
    this.style,
  });

  /// Carbon's row height: xs 24, sm 32, md 40, lg 48 (Carbon's default), xl
  /// 64.
  final CarbonTableSize size;

  /// Its columns.
  final List<CarbonTableColumn> columns;

  /// Its rows, a cell's words per column.
  final List<List<String>> rows;

  /// What the cell at a row and a column (their indexes) shows, in place of
  /// its text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// The least width it keeps before it scrolls sideways.
  final double minWidth;

  /// Overrides, over [CarbonThemeData.tableStyle]: the cells' words
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), the lines (the ruled
  /// one under the headings and the light ones between rows:
  /// [RawStyle.side], else [RawStyle.sideColor]), each cell's space
  /// ([RawStyle.padding]) and its size. `fill`, `shape`, `borderRadius`,
  /// `corners`, `depth` and `shadows` don't apply: a plain table is ruled
  /// lines on the page, with no surface.
  ///
  /// Reads only `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final level = CarbonLayer.levelOf(context);
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final words = theme.textTheme.bodyCompact01
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.textSecondary);
    final heads = theme.textTheme.headingCompact01.copyWith(
      color: c.textPrimary,
    );
    final cell =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(horizontal: CarbonSpacing.spacing05);
    final side = layered.side;
    final rule = side?.style == BorderStyle.none
        ? const Color(0x00000000)
        : side?.color ?? layered.sideColor ?? c.borderSubtleAt(level + 1);
    final height = switch (size) {
      CarbonTableSize.xs => 24.0,
      CarbonTableSize.sm => 32.0,
      CarbonTableSize.md => 40.0,
      CarbonTableSize.lg => 48.0,
      CarbonTableSize.xl => 64.0,
    };
    Widget line(List<String> cells, {required bool head, int? row}) => Row(
      children: [
        for (final (i, col) in columns.indexed)
          Expanded(
            flex: col.flex,
            child: Padding(
              padding: cell,
              child: row != null && cellBuilder != null
                  ? carbonText(
                      cellBuilder!(context, row, i),
                      textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                      style: words.copyWith(
                        fontFeatures: col.numeric
                            ? const [FontFeature.tabularFigures()]
                            : null,
                      ),
                    )
                  : Text(
                      i < cells.length ? cells[i] : '',
                      textAlign: col.numeric ? TextAlign.end : TextAlign.start,
                      style: head
                          ? heads
                          : words.copyWith(
                              fontFeatures: col.numeric
                                  ? const [FontFeature.tabularFigures()]
                                  : null,
                            ),
                    ),
            ),
          ),
      ],
    );
    // Carbon's `DataTable`: the head row on `layer-accent` in
    // `heading-compact-01`, the rows on `layer` in `body-compact-01`
    // `text-secondary`, each over a 1 px `border-subtle` rule, 16 in;
    // `layer-hover` under a pointer.
    final table = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: ColoredBox(
            color: c.layerAccentAt(level + 1),
            child: SizedBox(
              height: height,
              child: line([for (final col in columns) col.label], head: true),
            ),
          ),
        ),
        for (final (i, r) in rows.indexed)
          _TableRow(
            height: height,
            rule: rule,
            fill: layered.backgroundColor ?? c.layerAt(level + 1),
            hover: c.layerHoverAt(level + 1),
            child: line(r, head: false, row: i),
          ),
      ],
    );
    return carbonSized(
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

/// Carbon's data table row heights.
///
/// {@category Lists and data}
enum CarbonTableSize {
  /// 24.
  xs,

  /// 32.
  sm,

  /// 40.
  md,

  /// 48, Carbon's default.
  lg,

  /// 64.
  xl,
}

// A data table row: `layer`, `layer-hover` under a pointer, the rule
// under it.
class _TableRow extends StatefulWidget {
  const _TableRow({
    required this.height,
    required this.rule,
    required this.fill,
    required this.hover,
    required this.child,
  });

  final double height;
  final Color rule;
  final Color fill;
  final Color hover;
  final Widget child;

  @override
  State<_TableRow> createState() => _TableRowState();
}

class _TableRowState extends State<_TableRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hovered = true),
    onExit: (_) => setState(() => _hovered = false),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _hovered ? widget.hover : widget.fill,
        border: Border(bottom: BorderSide(color: widget.rule)),
      ),
      child: SizedBox(height: widget.height, child: widget.child),
    ),
  );
}

/// A column of a [CarbonDataTable]: [flex] its share of the width.
///
/// {@category Lists and data}
class CarbonDataColumn<R> extends RawDataColumn<R> {
  /// A column [id] headed [label]; with [sortKey] its heading sorts.
  const CarbonDataColumn({
    required super.id,
    required super.label,
    super.sortKey,
    super.numeric,
    this.flex = 1,
  });

  /// Its share of the width.
  final int flex;
}

/// What a [CarbonDataTable] shows: its rows, sorted, filtered, paged and
/// chosen. The caller makes it, keeps it and disposes it.
///
/// {@category Lists and data}
class CarbonTableController<R> extends RawDataTableController<R> {
  /// A controller of [rows] under [columns].
  CarbonTableController({
    required super.rows,
    required List<CarbonDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A data table: headings that sort on a press (an arrow by the one the
/// rows are sorted by), a rule under them, rows washed under the
/// pointer and in the text colour when chosen, a box at each row's start with
/// [selectable], page keys under it when it pages.
///
/// ```dart
/// CarbonDataTable<Map<String, String>>(controller: books, cell: (book, column) => book[column] ?? '')
/// ```
///
/// {@category Lists and data}
class CarbonDataTable<R> extends StatelessWidget {
  /// A table over [controller]; [cell] gives a cell's words.
  const CarbonDataTable({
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
  final CarbonTableController<R> controller;

  /// A cell's words for a row and a column's id.
  final String Function(R row, String column) cell;

  /// What a cell shows, in place of [cell]'s words, for a row and a
  /// column's id.
  final Widget Function(BuildContext context, R row, String column)?
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called when a row is opened (Enter, a double press).
  final ValueChanged<R>? onActivate;

  /// What it says with no rows; null: the app's "No results".
  final String? emptyText;

  /// Overrides, over [CarbonThemeData.dataTableStyle]: the overlay on a
  /// heading or a row under a pointer, a press or a choice
  /// ([RawStyle.overlayColor]), the cells' words ([RawStyle.foregroundColor],
  /// [RawStyle.textStyle]), the sort arrow ([RawStyle.iconColor],
  /// [RawStyle.iconSize]), the lines ([RawStyle.side], else
  /// [RawStyle.sideColor]), each cell's space ([RawStyle.padding]) and its size.
  /// `fill`, `shape`, `borderRadius`, `corners`, `depth` and `shadows`
  /// don't apply: a data table is ruled rows on the page, with no surface.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
    final body = t.body01
        .merge(rest.textStyle)
        .copyWith(color: rest.foregroundColor ?? c.textPrimary);
    int flex(RawDataColumn<R> col) => col is CarbonDataColumn<R> ? col.flex : 1;
    final pad = carbonPadding(
      rest,
      context,
      const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing04,
        vertical: CarbonSpacing.spacing04,
      ),
    );
    final side = rest.side;
    const box = 48.0;
    Widget mark(bool? value) => IgnorePointer(
      child: ExcludeSemantics(
        child: CarbonCheckbox(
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
      headerBuilder: (context, column, sort, states) => CarbonBackground(
        color: wash(states),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawTapTargets.of(context).touch.height,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CarbonSpacing.spacing04,
              vertical: CarbonSpacing.spacing03,
            ),
            child: Row(
              mainAxisAlignment: column.numeric
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
              children: [
                Flexible(
                  child: CarbonFocusBorder(
                    shown: states.contains(WidgetState.focused),
                    child: Text(
                      column.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.label01.copyWith(
                        color: sort != null ? c.textPrimary : c.textSecondary,
                      ),
                    ),
                  ),
                ),
                if (column.sortable && sort != null) ...[
                  const SizedBox(width: CarbonSpacing.spacing02),
                  carbonGlyph(
                    context,
                    switch (sort) {
                      RawSortDirection.ascending => RawGlyph.sortAscending,
                      RawSortDirection.descending => RawGlyph.sortDescending,
                    },
                    size: rest.iconSize ?? 16,
                    color: rest.iconColor ?? c.interactive,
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
                      mouseCursor: carbonCursor(const []),
                      builder: (context, states, _) => SizedBox(
                        width: box,
                        child: Center(
                          child: CarbonFocusBorder(
                            shown: states.contains(WidgetState.focused),
                            child: mark(switch (page) {
                              RawDataTableSelection.all => true,
                              RawDataTableSelection.some => null,
                              RawDataTableSelection.none => false,
                            }),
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
            CarbonRule(
              color: side?.style == BorderStyle.none
                  ? const Color(0x00000000)
                  : side?.color ?? rest.sideColor ?? c.borderStrong01,
              width: side?.width ?? 1.2,
              child: const SizedBox(height: 1),
            ),
          ],
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: switch (cellBuilder) {
          final build? => carbonText(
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
          if (row.index > 0) _rule(c, style: rest),
          CarbonBackground(
            color: wash(row.states, selected: row.selected),
            child: CarbonFocusBorder(
              shown: row.states.contains(WidgetState.focused),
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
      builder: (context, _) => carbonSized(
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
                padding: const EdgeInsets.all(CarbonSpacing.spacing05),
                child: Text(
                  emptyText ?? words.noResultsLabel,
                  style: t.helperText01.copyWith(color: c.textSecondary),
                ),
              ),
            if (controller.pageSize != null && controller.pageCount > 1) ...[
              const SizedBox(height: CarbonSpacing.spacing04),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: CarbonSpacing.spacing04,
                runSpacing: CarbonSpacing.spacing03,
                children: [
                  Text(
                    selectable && controller.selectedCount > 0
                        ? words.selectedRowCountTitle(controller.selectedCount)
                        : words.positionLabel(
                            controller.page + 1,
                            controller.pageCount,
                          ),
                    style: t.helperText01.copyWith(color: c.textSecondary),
                  ),
                  CarbonPagination(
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

/// A scroll area: [child] scrolling inside a hairline frame, its thumb a
/// square bar at the edge that shows while it moves and under the pointer.
/// The box takes the keys (the arrows and Page keys scroll it); after a
/// key the focus rule runs along its foot.
///
/// ```dart
/// CarbonScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: ListBody(children: notes)))
/// ```
///
/// {@category Lists and data}
class CarbonScrollArea extends StatelessWidget {
  /// A scroll area over [controller].
  const CarbonScrollArea({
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

  /// Overrides, over [CarbonThemeData.scrollAreaStyle]: the thumb's text colour
  /// ([RawStyle.foregroundColor], for its state: dragged, hovered), the box's
  /// fill ([RawStyle.backgroundColor]), its line ([RawStyle.side], else
  /// [RawStyle.sideColor], for its state: focused), its outline
  /// ([RawStyle.shape], [RawStyle.borderRadius] or [RawStyle.corners]),
  /// [RawStyle.shadows], the space inside its line ([RawStyle.padding]) and
  /// its size.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.scrollAreaStyle];
    return carbonSized(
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
            // The thumb is a square bar, as every Carbon plane is.
            child: CarbonFrame(
              decoration: CarbonDecoration(
                fill:
                    RawStyleOf(layers, thumb.states).foregroundColor ??
                    (thumb.states.contains(WidgetState.dragged) ||
                            thumb.states.contains(WidgetState.hovered)
                        ? c.textSecondary
                        : c.textPlaceholder),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        frameBuilder: (context, states, area) {
          final layered = RawStyleOf(layers, states);
          // After a key: the focus rule along the area's foot, never a ring.
          return CarbonFocusBorder(
            shown: states.contains(WidgetState.focused),
            child: CarbonFrame(
              decoration: carbonStyledDecoration(
                theme,
                layered,
                CarbonDecoration(edge: c.borderSubtle01, stroke: theme.stroke),
                corners: const RawCorners.all(RawCorner.none),
                size: const Size(320, 240),
              ),
              child: Padding(
                padding: carbonPadding(
                  layered,
                  context,
                  const EdgeInsets.all(2),
                ),
                child: area,
              ),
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

/// A split view: two panes and a rule between them with a short
/// grip; a drag on it, or the arrows once it has the keys, moves the line.
///
/// ```dart
/// CarbonSplitView(first: shelves, second: book, minFirst: 200)
/// ```
///
/// {@category Lists and data}
class CarbonSplitView extends StatelessWidget {
  /// [first] and [second] split along [axis].
  const CarbonSplitView({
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

  /// What a screen reader calls the line; null: the app's words.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.splitViewStyle]: the line's text colour and
  /// weight ([RawStyle.side], else [RawStyle.sideColor], for its state: hovered,
  /// dragged, focused), its grip ([RawStyle.iconColor]), its cursor and the
  /// split view's size. `fill`, `shape`, `borderRadius`, `corners`,
  /// `depth`, `shadows` and `padding` don't apply: a split view is two
  /// panes and a line.
  ///
  /// Reads only `iconColor`, `edge`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `mouseCursor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.splitViewStyle];
    return carbonSized(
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
          final focused = states.contains(WidgetState.focused);
          final lit =
              focused ||
              states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged);
          // The keys' focus in the theme's `focus` (white at night), as
          // every focus outline; a pointer's in `interactive`.
          final ink = focused ? c.focus : c.interactive;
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
                        (lit ? ink : c.borderSubtle01),
              grip: layered.iconColor ?? (lit ? ink : c.borderStrong01),
              vertical: across,
              lit: lit,
              width: side?.width,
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
    required this.lit,
    this.width,
  });

  final Color color;
  final Color grip;
  final bool vertical;
  final bool lit;
  final double? width;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.center(Offset.zero);
    // Hovered, dragged or focused, the seam thickens to 2 px.
    final w = switch (width) {
      null => lit ? 2.0 : 1.0,
      final given => lit ? given + 1 : given,
    };
    final pen = Paint()..color = color;
    canvas.drawRect(
      vertical
          ? Rect.fromLTWH(mid.dx - w / 2, 0, w, size.height)
          : Rect.fromLTWH(0, mid.dy - w / 2, size.width, w),
      pen,
    );
    // The grip: three short square bars across the seam.
    pen.color = grip;
    for (var i = -1; i <= 1; i++) {
      canvas.drawRect(
        vertical
            ? Rect.fromCenter(
                center: Offset(mid.dx, mid.dy + i * 4),
                width: 8,
                height: 1.5,
              )
            : Rect.fromCenter(
                center: Offset(mid.dx + i * 4, mid.dy),
                width: 1.5,
                height: 8,
              ),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_SplitPainter old) =>
      old.width != width ||
      old.color != color ||
      old.grip != grip ||
      old.vertical != vertical ||
      old.lit != lit;
}

/// A carousel: slides one at a time in a frame, keys back and on
/// and page dots under it. A swipe, the arrows and a screen reader turn
/// it.
///
/// ```dart
/// CarbonCarousel(itemCount: covers.length, itemBuilder: (context, i) => covers[i], semanticLabel: 'New this week')
/// ```
///
/// {@category Lists and data}
class CarbonCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const CarbonCarousel({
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
  /// CarbonCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called as a slide comes to rest.
  final ValueChanged<int>? onPageChanged;

  /// Overrides, over [CarbonThemeData.carouselStyle]: the frame round the
  /// slides (its fill [RawStyle.backgroundColor], its line [RawStyle.side] or
  /// [RawStyle.sideColor], its outline [RawStyle.shape], [RawStyle.borderRadius]
  /// or [RawStyle.corners], the slides cut to it, and [RawStyle.shadows]),
  /// the space between the line and the slides ([RawStyle.padding]), the
  /// keys' glyphs ([RawStyle.iconColor], [RawStyle.iconSize]) and its size.
  ///
  /// Reads only `fill`, `iconColor`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `iconSize` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final layered = RawStyleOf([style, theme.carouselStyle], const {});
    final direction = Directionality.of(context);
    final room = carbonPadding(layered, context, const EdgeInsets.all(3));
    final inset = room.resolve(direction);
    final glyphSize = layered.iconSize;
    final glyph = layered.iconColor;
    return carbonSized(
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
                  final ink = carbonStyledDecoration(
                    theme,
                    layered,
                    // Focused, Carbon's focus outline: 2 px of `focus`.
                    CarbonDecoration(
                      edge: controls.focused ? c.focus : c.borderStrong01,
                      stroke: controls.focused ? 2 : theme.stroke,
                    ),
                    corners: const RawCorners.all(RawCorner.none),
                    size: const Size(320, 180),
                  );
                  return CarbonFrame(
                    decoration: ink,
                    child: Padding(
                      padding: room,
                      child: ClipPath(
                        clipBehavior: carbonShaped(layered)
                            ? Clip.antiAlias
                            : Clip.hardEdge,
                        clipper: CarbonDecorationClipper(
                          carbonNested(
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
            const SizedBox(height: CarbonSpacing.spacing03),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CarbonIconButton(
                  onPressed: controls.previous,
                  semanticLabel: words.previousPageTooltip,
                  icon: carbonGlyph(
                    context,
                    RawGlyph.chevronStart,
                    size: glyphSize,
                    color: glyph,
                  ),
                ),
                Flexible(
                  child: CarbonPageDots(
                    pageCount: controls.count,
                    page: controls.page.clamp(
                      0,
                      math.max(0, controls.count - 1),
                    ),
                    onPageChanged: controls.goToPage,
                  ),
                ),
                CarbonIconButton(
                  onPressed: controls.next,
                  semanticLabel: words.nextPageTooltip,
                  icon: carbonGlyph(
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
/// CarbonReorderableList<String>(items: queue, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
///
/// {@category Lists and data}
class CarbonReorderableList<T extends Object> extends StatelessWidget {
  /// [items] in order.
  const CarbonReorderableList({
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

  /// Overrides, over [CarbonThemeData.reorderableListStyle]: the rows'
  /// words ([RawStyle.foregroundColor], [RawStyle.textStyle]), each row's space
  /// ([RawStyle.padding]) and least size ([RawStyle.minimumSize]), the grip ([RawStyle.iconColor], [RawStyle.iconSize]) and
  /// its cursor ([RawStyle.mouseCursor]), the lines between rows
  /// ([RawStyle.side], else [RawStyle.sideColor]), and the row lifted in a drag
  /// (its fill [RawStyle.backgroundColor], its outline [RawStyle.shape],
  /// [RawStyle.borderRadius] or [RawStyle.corners], and [RawStyle.shadows]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor` and `shadows`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
      // The lifted row: a plane with a rule round it, inside its own box (no
      // tilt, no shadow), so it paints over nothing but the gap it fills;
      // grabbing for the whole drag, wherever the pointer takes it.
      proxyDecorator: (child, index, animation) => MouseRegion(
        cursor: SystemMouseCursors.grabbing,
        // The row's own grip (a grab) never shows through while it is held.
        child: IgnorePointer(
          child: CarbonFrame(
            decoration: carbonStyledDecoration(
              theme,
              layered,
              CarbonDecoration(
                fill: CarbonLayer.nextOf(context),
                edge: c.borderStrong01,
              ),
              corners: const RawCorners.all(RawCorner.none),
              size: Size(320, rowHeight),
            ),
            child: child,
          ),
        ),
      ),
      // Every row is the same height, its rule between it and the row above
      // drawn inside its own box: a lifted row fits the gap it leaves and
      // the gap it opens, and no row paints over another.
      itemBuilder: (context, item, reorder) => Stack(
        children: [
          DefaultTextStyle.merge(
            style: theme.textTheme.body01
                .merge(layered.textStyle)
                .copyWith(color: layered.foregroundColor ?? c.textPrimary),
            child: ConstrainedBox(
              constraints: carbonConstraints(layered, minHeight: rowHeight),
              child: Row(
                children: [
                  // The grip is the row's second Tab stop: Carbon's focus
                  // border stands inside its box while the keyboard holds it.
                  reorder.buildHandle(
                    (context, states, _) => CarbonFocusBorder(
                      shown: states.contains(WidgetState.focused),
                      child: _Grip(
                        cursor: layered.mouseCursor,
                        builder: (context, held) => SizedBox(
                          width: 48,
                          height: rowHeight,
                          child: carbonGlyph(
                            context,
                            RawGlyph.dragHandle,
                            size: layered.iconSize ?? 20,
                            color:
                                layered.iconColor ??
                                (held || states.contains(WidgetState.focused)
                                    ? c.textPrimary
                                    : c.textSecondary),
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
          if (reorder.index > 0)
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: _rule(c, indent: 48, style: layered),
            ),
        ],
      ),
    );
  }
}

/// An action behind a [CarbonSwipeRow].
///
/// {@category Lists and data}
@immutable
class CarbonSwipeAction {
  /// An action named [label] that does [onPressed].
  const CarbonSwipeAction({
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

  /// Whether it destroys something: on the danger text colour.
  final bool isDestructiveAction;
}

/// A row with actions behind it: a swipe from the end shows [endActions]
/// (from the start, [startActions]) as coloured panels; a full swipe runs the
/// outermost. A screen reader and the keys reach them as the row's
/// actions.
///
/// ```dart
/// CarbonSwipeRow(endActions: [CarbonSwipeAction(label: 'Remove', onPressed: remove, isDestructiveAction: true)], child: row)
/// ```
///
/// {@category Lists and data}
class CarbonSwipeRow extends StatelessWidget {
  /// [child] with actions behind it.
  const CarbonSwipeRow({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions a swipe from the start shows.
  final List<CarbonSwipeAction> startActions;

  /// The actions a swipe from the end shows.
  final List<CarbonSwipeAction> endActions;

  /// Overrides, over [CarbonThemeData.swipeActionsStyle]: each action's
  /// fill ([RawStyle.backgroundColor]; a destructive one keeps the danger text colour) and its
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
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.swipeActionsStyle];
    final rest = RawStyleOf(layers, const {});
    final spring = carbonSpring(rest) ?? CarbonMotion.of(context).panelSpring;
    RawSwipeAction raw(CarbonSwipeAction a) => RawSwipeAction(
      label: a.label,
      onPressed: a.onPressed,
      isDestructiveAction: a.isDestructiveAction,
      data: a,
    );
    final width = rest.fixedSize?.width;
    return carbonSized(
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
          final given = action.data! as CarbonSwipeAction;
          final layered = RawStyleOf(layers, details.states);
          final fill = given.isDestructiveAction
              ? c.supportError
              : layered.backgroundColor ?? c.interactive;
          final on = given.isDestructiveAction
              ? c.textOnColor
              : layered.foregroundColor ?? c.textOnColor;
          final room = layered.padding(Directionality.of(context));
          final face = Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (given.icon != null)
                  carbonIconAt(
                    given.icon!,
                    size: layered.iconSize ?? 20,
                    color: layered.iconColor ?? on,
                  ),
                Text(
                  given.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.label01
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
                    ? CarbonColors.mix(fill, 0.85, c.textPrimary)
                    : fill),
            child: CarbonFocusBorder(
              shown: details.states.contains(WidgetState.focused),
              child: room == null ? face : Padding(padding: room, child: face),
            ),
          );
        },
        // The row's paper is the plane it stands on, so at rest a swipe row
        // is the plain row.
        child: ColoredBox(
          color: c.layerAt(CarbonLayer.levelOf(context)),
          child: child,
        ),
      ),
    );
  }
}

/// Pull to refresh: pulled down at its top, a circle draws itself
/// round as the pull grows, turns while [onRefresh] runs, and leaves a
/// tick. A screen reader gets a refresh action and hears when it is done.
///
/// ```dart
/// CarbonPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Lists and data}
class CarbonPullToRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const CarbonPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// What a pull does; the circle turns until it completes.
  final Future<void> Function() onRefresh;

  /// A scroll view.
  final Widget child;

  /// Overrides, over [CarbonThemeData.refreshIndicatorStyle]: the circle
  /// (its text colour [RawStyle.foregroundColor], its track [RawStyle.side] or
  /// [RawStyle.sideColor], its size, as [CarbonSpinner.style] reads them) and the
  /// tick it leaves ([RawStyle.iconColor], [RawStyle.iconSize]). `fill`,
  /// `shape`, `borderRadius`, `corners`, `depth`, `shadows` and `padding`
  /// don't apply: the mark stands alone over the list.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `iconSize`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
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
            RawRefreshIndicatorMode.refresh => CarbonSpinner(
              size: sized ? null : 24,
              style: own,
            ),
            RawRefreshIndicatorMode.done => carbonGlyph(
              context,
              RawGlyph.check,
              size: layered.iconSize ?? 22,
              color: layered.iconColor ?? c.supportSuccess,
            ),
            RawRefreshIndicatorMode.inactive => const SizedBox.shrink(),
            _ => CarbonSpinner(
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

/// What a [CarbonTree] shows: its roots, what each holds, which are open
/// and which chosen. The caller makes it and disposes it.
///
/// {@category Lists and data}
class CarbonTreeController<T extends Object> extends RawTreeController<T> {
  /// A tree of [roots]; [childrenOf] gives what a node holds.
  CarbonTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

// A tree level's indent, and the chevron's column at each row's start:
// the guide under a parent's chevron stands clear of its children's wash.
/// Carbon's tree view: rows 32 high on layer-01, their words in
/// body-compact-01 and text-secondary, 40 in and 16 more a level, a caret
/// before each node that holds others; the chosen node in text-primary on
/// layer-selected-01 with a 4 px interactive rule at its start. The arrows
/// walk it (Right opens, Left closes); Enter opens a node's page.
///
/// ```dart
/// CarbonTree<String>(controller: shelves, labelOf: (shelf) => shelf)
/// ```
///
/// {@category Lists and data}
class CarbonTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller].
  const CarbonTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// Its nodes.
  final CarbonTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's glyph; null: none (an [Icon] is redrawn with square caps).
  final Widget? Function(T node)? iconOf;

  /// Called when a node is opened.
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Overrides, over [CarbonThemeData.treeStyle], for each row's state
  /// (hovered, pressed, selected, focused): its overlay ([RawStyle.overlayColor]),
  /// its text ([RawStyle.foregroundColor], [RawStyle.textStyle]), its chevron
  /// and glyph ([RawStyle.iconColor], [RawStyle.iconSize]), its space
  /// ([RawStyle.padding]) and size ([RawStyle.minimumSize] over 32 of its
  /// own), the chosen node's rule ([RawStyle.sideColor]) and the caret's cursor.
  /// `fill`, `side`, `shape`, `borderRadius`, `corners`, `depth` and
  /// `shadows` don't apply: a tree's rows are tints on layer-01, with no
  /// surface.
  ///
  /// Reads only `foreground`, `iconColor`, `edge`, `overlay`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize` and `mouseCursor`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final layers = [style, theme.treeStyle];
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
        final lit =
            item.selected ||
            item.states.contains(WidgetState.hovered) ||
            item.states.contains(WidgetState.pressed);
        final ink =
            layered.foregroundColor ?? (lit ? c.textPrimary : c.textSecondary);
        // Carbon's tree view: 32 rows on layer-01, the words 40 in and 16
        // more a level, a caret in a 24 square 12 in before a node that
        // holds others; the chosen node on layer-selected-01 with a 4 px
        // interactive rule at its start.
        return ConstrainedBox(
          constraints: carbonConstraints(layered, minHeight: 32),
          child: CarbonFocusBorder(
            shown: item.states.contains(WidgetState.focused),
            child: ColoredBox(
              color: c.layer01,
              child: CarbonFrame(
                decoration: CarbonDecoration(
                  fill:
                      layered.overlayColor?.resolve(states) ??
                      _treeWash(c, item.states, selected: item.selected),
                  rules: [
                    if (item.selected)
                      CarbonLine(
                        side: CarbonSide.start,
                        color: layered.sideColor ?? c.interactive,
                        width: 4,
                      ),
                  ],
                ),
                child: Padding(
                  padding: carbonPadding(
                    layered,
                    context,
                    EdgeInsetsDirectional.only(
                      start: 12.0 + 16 * item.row.depth,
                      end: 16,
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 24,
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
                                          ? 0
                                          : (rtl ? 1 : -1) * math.pi / 2,
                                      child: CarbonIcon(
                                        CarbonIcons.caretDown,
                                        size: layered.iconSize ?? 16,
                                        color:
                                            layered.iconColor ??
                                            (lit
                                                ? c.iconPrimary
                                                : c.iconSecondary),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: CarbonSpacing.spacing02),
                      if (icon != null) ...[
                        carbonIconAt(
                          icon,
                          size: layered.iconSize ?? 16,
                          color:
                              layered.iconColor ??
                              (lit ? c.iconPrimary : c.iconSecondary),
                        ),
                        const SizedBox(width: CarbonSpacing.spacing03),
                      ],
                      Expanded(
                        // 7 above and below the words: 32 at 100 %, more
                        // with larger text.
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Text(
                            labelOf(item.row.node),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyCompact01
                                .merge(layered.textStyle)
                                .copyWith(color: ink),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// A row's grip, as RawRangeSlider's thumb has its cursor: a grab under the
// pointer, grabbing from the press on (the lifted row carries grabbing for
// the rest of the drag); [cursor], a style's, resolved for the hovered and
// pressed states, stands over it. The row it stands in leaves the tree when
// the drag lifts it, so a release may come after it is gone.
class _Grip extends StatefulWidget {
  const _Grip({required this.builder, this.cursor});

  final Widget Function(BuildContext context, bool held) builder;
  final MouseCursor? cursor;

  @override
  State<_Grip> createState() => _GripState();
}

class _GripState extends State<_Grip> {
  bool _hovered = false;
  bool _pressed = false;

  void _set({bool? hovered, bool? pressed}) {
    if (!mounted) return;
    setState(() {
      _hovered = hovered ?? _hovered;
      _pressed = pressed ?? _pressed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (_hovered) WidgetState.hovered,
      if (_pressed) WidgetState.pressed,
    };
    return MouseRegion(
      cursor: switch (widget.cursor) {
        null =>
          _pressed ? SystemMouseCursors.grabbing : SystemMouseCursors.grab,
        final cursor => WidgetStateProperty.resolveAs<MouseCursor>(
          cursor,
          states,
        ),
      },
      onEnter: (_) => _set(hovered: true),
      onExit: (_) => _set(hovered: false),
      child: Listener(
        onPointerDown: (_) => _set(pressed: true),
        onPointerUp: (_) => _set(pressed: false),
        onPointerCancel: (_) => _set(pressed: false),
        child: widget.builder(context, _hovered || _pressed),
      ),
    );
  }
}
