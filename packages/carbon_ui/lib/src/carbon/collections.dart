/// A disclosure, tables, a scroll area, a split view, a carousel, lists whose
/// rows can be moved or swiped, pulling to refresh and a tree.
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

/// A row that opens to show more, such as advanced settings. For several that
/// belong together use a [CarbonAccordion].
///
/// ```dart
/// const CarbonDisclosure(title: Text('About this edition'), child: Text('First published in 1871.'))
/// ```
///
/// {@category Lists and data}
class CarbonDisclosure extends StatefulWidget {
  /// A row titled [title] that opens to show [child].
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

  /// The title, usually a [Text].
  final Widget title;

  /// The name for a screen reader; null uses the text of [title].
  final String? semanticLabel;

  /// What it shows when it is open.
  final Widget child;

  /// Whether it is open at first. In a [CarbonAccordion] a [value] counts
  /// instead.
  final bool initiallyOpen;

  /// Called with the new state when it opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// What tells it from the others in a [CarbonAccordion], which then keeps
  /// whether it is open. With null it keeps that by itself.
  final Object? value;

  /// The level of the title as a heading for a screen reader, from 1 to 6. With
  /// null it is a heading without a level in a [CarbonAccordion], and none
  /// elsewhere.
  final int? headingLevel;

  /// Its style, over [CarbonThemeData.disclosureStyle]. `side` and `sideColor`
  /// are the lines above and below it.
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `shadows`. Also uses `mouseCursor`, `motion`, `backgroundBuilder` and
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
        // A title that is more than words says itself.
        excludeSemantics: name != null,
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

/// A list of [CarbonDisclosure]s that belong together, such as questions and
/// answers.
///
/// Several can be open at once unless [multiple] is false. For that give each a
/// `value`; one without keeps by itself whether it is open.
///
/// ```dart
/// CarbonAccordion(children: [CarbonDisclosure(title: const Text('Shipping'), child: const Text('Two to four days.'))])
/// ```
///
/// {@category Lists and data}
class CarbonAccordion extends StatelessWidget {
  /// An accordion with [children].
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

  /// The rows, usually [CarbonDisclosure]s.
  final List<Widget> children;

  /// The values of the open rows; null keeps them inside, starting with
  /// [initiallyExpanded].
  final Set<Object?>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<Object?> initiallyExpanded;

  /// Called with the values of the open rows when one opens or closes.
  final ValueChanged<Set<Object?>>? onExpansionChanged;

  /// Whether several rows can be open at once.
  final bool multiple;

  /// Whether the open row can be closed when [multiple] is false.
  final bool collapsible;

  /// Its style: the line below the last row. The theme has none for it.
  ///
  /// Uses only `sideColor` and `side`.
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
  /// A column labelled [label].
  const CarbonTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its label.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds numbers: they stand at the end.
  final bool numeric;
}

/// A table of texts. For one that sorts, filters and pages its rows, use a
/// [CarbonDataTable].
///
/// Where there is less room than [minWidth], it scrolls sideways.
///
/// ```dart
/// CarbonTable(columns: const [CarbonTableColumn('Book', flex: 2), CarbonTableColumn('Pages', numeric: true)], rows: const [['Orlando', '333']])
/// ```
///
/// {@category Lists and data}
class CarbonTable extends StatelessWidget {
  /// A table of [rows] with [columns].
  const CarbonTable({
    super.key,
    required this.columns,
    required this.rows,
    this.minWidth = 320,
    this.cellBuilder,
    this.size = CarbonTableSize.lg,
    this.style,
  });

  /// The height of a row, from 24 to 64.
  final CarbonTableSize size;

  /// The columns.
  final List<CarbonTableColumn> columns;

  /// The rows, with a text for each column.
  final List<List<String>> rows;

  /// Builds a cell from the indexes of its row and column, in place of its
  /// text.
  final Widget Function(BuildContext context, int row, int column)? cellBuilder;

  /// The least width of the table; where there is less room it scrolls
  /// sideways.
  final double minWidth;

  /// Its style, over [CarbonThemeData.tableStyle]. `backgroundColor` is that of
  /// the rows, `side` and `sideColor` are the lines between them.
  ///
  /// Doesn't use `iconColor`, `shape`, `borderRadius`, `corners`, `iconSize`,
  /// `shadows` and `overlayColor`.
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

/// The height of a row in a [CarbonTable].
///
/// {@category Lists and data}
enum CarbonTableSize {
  /// 24 high.
  xs,

  /// 32 high.
  sm,

  /// 40 high.
  md,

  /// 48 high, the default.
  lg,

  /// 64 high.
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

/// A column of a [CarbonDataTable].
///
/// {@category Lists and data}
class CarbonDataColumn<R> extends RawDataColumn<R> {
  /// A column labelled [label]. With a [sortKey], pressing the label sorts the
  /// rows.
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

/// Keeps the rows of a [CarbonDataTable]: how they are sorted, filtered and
/// paged, and which are selected. Dispose it yourself.
///
/// {@category Lists and data}
class CarbonTableController<R> extends RawDataTableController<R> {
  /// A controller for [rows] with [columns].
  CarbonTableController({
    required super.rows,
    required List<CarbonDataColumn<R>> super.columns,
    super.rowKey,
    super.pageSize,
    super.filter,
  });
}

/// A table that sorts, filters, selects and pages the rows of its [controller].
///
/// It is one Tab stop: Up and Down move between the rows, Space selects one,
/// Enter calls [onActivate]. When the columns don't fit, the table scrolls
/// sideways.
///
/// ```dart
/// CarbonDataTable<Map<String, String>>(controller: books, cell: (book, column) => book[column] ?? '')
/// ```
///
/// {@category Lists and data}
class CarbonDataTable<R> extends StatelessWidget {
  /// A table of the rows of [controller].
  const CarbonDataTable({
    super.key,
    required this.controller,
    required this.cell,
    this.selectable = true,
    this.onActivate,
    this.emptyText,
    this.cellBuilder,
    this.detailBuilder,
    this.style,
  });

  /// Keeps the rows, the columns and what is selected.
  final CarbonTableController<R> controller;

  /// The text of a row in the column with the given id.
  final String Function(R row, String column) cell;

  /// Builds a cell in place of the text of [cell].
  final Widget Function(BuildContext context, R row, String column)?
  cellBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with the row on Enter, or on a press when it isn't [selectable].
  final ValueChanged<R>? onActivate;

  /// Shown when there are no rows; "No results" in the reader's language when
  /// null.
  final String? emptyText;

  /// Builds what opens below a row with the arrow at its start; return null for
  /// a row that doesn't open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Its style, over [CarbonThemeData.dataTableStyle]. `iconColor` and
  /// `iconSize` are the sort arrow's, `side` and `sideColor` the lines.
  ///
  /// Doesn't use `backgroundColor`, `shape`, `borderRadius`, `corners` and
  /// `shadows`.
  final CarbonStyle? style;

  /// The least width of the table: 160 for each column, or less where every
  /// text still fits.
  static double _leastWidth<R>(
    List<RawDataColumn<R>> columns, {
    double Function(RawDataColumn<R> column)? wordsOf,
  }) {
    int flex(RawDataColumn<R> c) => c is CarbonDataColumn<R> ? c.flex : 1;
    final shares = columns.fold(0, (sum, c) => sum + flex(c));
    final share = columns.fold(0.0, (most, c) {
      final full = c.numeric ? 88.0 : 160.0;
      return math.max(most, math.min(full, wordsOf?.call(c) ?? full) / flex(c));
    });
    return math.min(160.0 * columns.length, share * shares);
  }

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
    final chevrons = detailBuilder == null ? 0.0 : box;
    final lead = chevrons + (selectable ? box : 0);
    Widget mark(bool? value) => IgnorePointer(
      child: ExcludeSemantics(
        child: CarbonCheckbox(
          value: value,
          tristate: true,
          onChanged: _nothing,
        ),
      ),
    );
    Widget tableAt({double? view}) => RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      viewportWidth: view,
      motion: const RawMotion.timed(
        duration: CarbonMotion.moderate01,
        curve: CarbonMotion.standardCurve,
      ),
      // Carbon's expanded row: a layer up from the rows, its content where the
      // first column's starts.
      detailRowBuilder: (context, row, detail, animation) => SizeTransition(
        sizeFactor: animation,
        alignment: Alignment.topCenter,
        child: ColoredBox(
          color: CarbonLayer.nextOf(context),
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                (view == null || view >= 480 ? lead : 0) +
                    CarbonSpacing.spacing04,
                CarbonSpacing.spacing05,
                CarbonSpacing.spacing05,
                CarbonSpacing.spacing06,
              ),
              child: CarbonLayer.above(
                context,
                child: DefaultTextStyle.merge(style: body, child: detail),
              ),
            ),
          ),
        ),
      ),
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
      cellBuilder: (context, row, column) {
        final content = switch (cellBuilder) {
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
        };
        return Padding(
          padding: pad,
          // In large text a number gets smaller before it goes on two lines.
          child:
              column.numeric && MediaQuery.textScalerOf(context).scale(1) > 1.5
              ? FittedBox(fit: BoxFit.scaleDown, child: content)
              : content,
        );
      },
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
    // What [column] takes with its heading and each of its cells on one line; a
    // cell that isn't words may be as wide as it likes.
    double wordsOf(RawDataColumn<R> column) {
      double line(String text, TextStyle style) =>
          TextPainter.computeMaxIntrinsicWidth(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
          ).ceilToDouble();
      var most =
          line(column.label, t.label01) +
          2 * CarbonSpacing.spacing04 +
          (column.sortable
              ? CarbonSpacing.spacing02 + (rest.iconSize ?? 16)
              : 0);
      for (final row in controller.pageRows) {
        final (text, style) = switch (cellBuilder) {
          null => (cell(row, column.id), body),
          final build => switch (build(context, row, column.id)) {
            final Text words => (carbonTextOf(words), body.merge(words.style)),
            _ => (null, body),
          },
        };
        if (text == null) return double.infinity;
        most = math.max(most, line(text, style) + pad.horizontal);
      }
      return most;
    }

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
                double leastAt({double Function(RawDataColumn<R>)? wordsOf}) =>
                    _leastWidth(controller.columns, wordsOf: wordsOf) + lead;
                if (!constraints.hasBoundedWidth ||
                    constraints.maxWidth >= leastAt()) {
                  return tableAt();
                }
                // Only now are the words measured: short columns fit a phone.
                final least = leastAt(wordsOf: wordsOf);
                if (constraints.maxWidth >= least) return tableAt();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: least,
                    child: tableAt(view: constraints.maxWidth),
                  ),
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
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      );
  }
}

// The chevron at a row's start: down while the row is closed, up once it is
// open. The row itself says which, and opens by the arrow keys.
class _RowChevron extends StatelessWidget {
  const _RowChevron({required this.isOpen, required this.onTap});

  final bool isOpen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: AnimatedRotation(
          turns: isOpen ? .5 : 0,
          duration: rawReduceMotionOf(context)
              ? Duration.zero
              : CarbonMotion.moderate01,
          curve: CarbonMotion.standardCurve,
          child: CarbonIcon(
            CarbonIcons.chevronDown,
            size: 16,
            color: CarbonTheme.of(context).colors.iconPrimary,
          ),
        ),
      ),
    ),
  );
}

/// An area of a page that scrolls by itself, such as a long list in a frame. It
/// has a scroll bar, and the arrow keys scroll it.
///
/// Give [child] the same [controller].
///
/// ```dart
/// CarbonScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: ListBody(children: notes)))
/// ```
///
/// {@category Lists and data}
class CarbonScrollArea extends StatelessWidget {
  /// An area that scrolls [child].
  const CarbonScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The scroll controller of [child]. Dispose it yourself.
  final ScrollController controller;

  /// The scroll view, with [controller] as its controller.
  final Widget child;

  /// The direction it scrolls in.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.scrollAreaStyle]. `foregroundColor` is
  /// the scroll bar's colour.
  ///
  /// Doesn't use `iconColor`, `textStyle`, `iconSize` and `overlayColor`.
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

/// Two panes with a divider that can be dragged, such as a list beside its
/// details. The arrow keys move the divider too.
///
/// ```dart
/// CarbonSplitView(first: shelves, second: book, minFirst: 200)
/// ```
///
/// {@category Lists and data}
class CarbonSplitView extends StatelessWidget {
  /// [first] and [second] with a divider between them.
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

  /// The first pane, at the start or at the top.
  final Widget first;

  /// The second pane.
  final Widget second;

  /// Whether the panes stand side by side or below each other.
  final Axis axis;

  /// The first pane's share at first, from 0 to 1.
  final double initialFraction;

  /// The least size of the first pane.
  final double minFirst;

  /// The least size of the second pane.
  final double minSecond;

  /// Called with the first pane's new share.
  final ValueChanged<double>? onChanged;

  /// The divider's name for a screen reader; null uses a standard one.
  final String? semanticLabel;

  /// Its style, over [CarbonThemeData.splitViewStyle]. `side` and `sideColor`
  /// are the divider, `iconColor` its grip.
  ///
  /// Uses only `iconColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`,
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
          // The keys' focus in the theme's `focus` (white in dark mode), as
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

/// A carousel: one slide at a time, turned with a swipe, the arrow keys or the
/// buttons below.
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

  /// How many slides there are.
  final int itemCount;

  /// Builds the slide with an index.
  final IndexedWidgetBuilder itemBuilder;

  /// The width of the slides divided by their height.
  final double aspectRatio;

  /// The name for a screen reader; null uses a standard one.
  final String? semanticLabel;

  /// Turns the slides from elsewhere, as a [PageController] does for a
  /// [PageView]. Dispose it yourself.
  ///
  /// ```dart
  /// CarbonCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that shows.
  final ValueChanged<int>? onPageChanged;

  /// Its style, over [CarbonThemeData.carouselStyle]: the frame around the
  /// slides. `iconColor` and `iconSize` are for the arrows below.
  ///
  /// Doesn't use `foregroundColor`, `textStyle` and `overlayColor`.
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

/// A list whose rows can be moved: by the grip at their start, with a long
/// press, or with the keyboard.
///
/// ```dart
/// CarbonReorderableList<String>(items: queue, onReorder: move, labelOf: (t) => t, itemBuilder: (context, t) => Text(t))
/// ```
///
/// {@category Lists and data}
class CarbonReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const CarbonReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.itemBuilder,
    required this.labelOf,
    this.shrinkWrap = true,
    this.style,
  });

  /// The items, in their order.
  final List<T> items;

  /// Called with the old and the new index of an item. The new one counts
  /// without the item: remove it first, then insert it there.
  final void Function(int from, int to) onReorder;

  /// Builds a row, after its grip.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// The name of an item for a screen reader.
  final String Function(T item) labelOf;

  /// Whether it is as tall as its rows, for a page that scrolls. Otherwise it
  /// scrolls itself.
  final bool shrinkWrap;

  /// Its style, over [CarbonThemeData.reorderableListStyle]. `backgroundColor`,
  /// the shape and the shadows are for a row while it is dragged, `iconColor`,
  /// `iconSize` and `mouseCursor` for the grip, `side` and `sideColor` for the
  /// lines.
  ///
  /// Doesn't use `overlayColor`. Also uses `mouseCursor`.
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
            child: _LiftedRow(child: child),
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
              child: _RowLine(child: _rule(c, indent: 48, style: layered)),
            ),
        ],
      ),
    );
  }
}

// The row that is lifted out of a [CarbonReorderableList].
class _LiftedRow extends InheritedWidget {
  const _LiftedRow({required super.child});

  @override
  bool updateShouldNotify(_LiftedRow oldWidget) => false;
}

// The line above a row of a [CarbonReorderableList]. It stays in the list as the row is
// lifted.
class _RowLine extends StatelessWidget {
  const _RowLine({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Visibility.maintain(
    visible: context.dependOnInheritedWidgetOfExactType<_LiftedRow>() == null,
    child: child,
  );
}

/// An action behind a row, for a [CarbonSwipeRow].
///
/// {@category Lists and data}
@immutable
class CarbonSwipeAction {
  /// An action labelled [label].
  const CarbonSwipeAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;

  /// An icon above the label.
  final Widget? icon;

  /// Whether it deletes something: it is red.
  final bool isDestructiveAction;
}

/// A row with actions behind it, which a swipe to the side shows; a long swipe
/// calls the outermost one right away. The arrow keys show them too, and a
/// screen reader lists them for the row.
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

  /// The actions at the start of the row.
  final List<CarbonSwipeAction> startActions;

  /// The actions at the end of the row.
  final List<CarbonSwipeAction> endActions;

  /// The style of an action, over [CarbonThemeData.swipeActionsStyle].
  /// `backgroundColor` and `foregroundColor` don't count for one that deletes.
  /// The width of `fixedSize` is that of an action, 88 when null.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius`, `corners` and
  /// `shadows`. Also uses `motion`.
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

/// Refreshes a list when it is pulled down.
///
/// ```dart
/// CarbonPullToRefresh(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Lists and data}
class CarbonPullToRefresh extends StatelessWidget {
  /// Pulling to refresh for [child].
  const CarbonPullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Called to refresh; a spinner shows until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The spinner's style, over [CarbonThemeData.refreshIndicatorStyle], as
  /// [CarbonSpinner.style]. `iconColor` and `iconSize` are for the tick at the
  /// end.
  ///
  /// Uses only `foregroundColor`, `iconColor`, `sideColor`, `side`,
  /// `minimumSize`, `maximumSize`, `fixedSize` and `iconSize`.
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
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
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
      ),
      child: child,
    );
  }
}

/// Keeps the items of a [CarbonTree]: which are open and which are selected.
/// Dispose it yourself.
///
/// {@category Lists and data}
class CarbonTreeController<T extends Object> extends RawTreeController<T> {
  /// A controller with [roots] at the top.
  CarbonTreeController({
    required super.roots,
    required super.childrenOf,
    super.expanded,
  });
}

// A tree level's indent, and the chevron's column at each row's start:
// the guide under a parent's chevron stands clear of its children's wash.
/// A tree of rows that open to show others, such as folders with files.
///
/// It is one Tab stop: Up and Down move, Right opens a row, Left closes it,
/// Space selects it and Enter calls [onActivate].
///
/// ```dart
/// CarbonTree<String>(controller: shelves, labelOf: (shelf) => shelf)
/// ```
///
/// {@category Lists and data}
class CarbonTree<T extends Object> extends StatelessWidget {
  /// A tree of the items of [controller].
  const CarbonTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// Keeps the items, and which are open and selected.
  final CarbonTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// The icon of an item; null for none.
  final Widget? Function(T node)? iconOf;

  /// Called with an item on Enter, or when one with nothing inside is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of its rows, over [CarbonThemeData.treeStyle]. `sideColor` is
  /// the line at the start of the selected one.
  ///
  /// Doesn't use `backgroundColor`, `side`, `shape`, `borderRadius`, `corners`
  /// and `shadows`. Also uses `mouseCursor`.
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
