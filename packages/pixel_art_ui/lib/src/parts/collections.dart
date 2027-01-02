import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/motion.dart';
import '../grid/shape.dart';
import '../icons/icons.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'focus.dart';
import 'kit.dart';
import 'localizations.dart';
import 'title_line.dart';

MouseCursor _cursor(List<PixelStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) => PixelStyleOf(layers, states).cursor(pixelClickCursor(states)),
    );

/// Draws the background of a row for its [states], as a list row has it.
void pixelRowGround(
  PixelCanvas canvas,
  PixelThemeData theme,
  Set<WidgetState> states, {
  PixelRamp? selectedRamp,
  PixelRelief? relief,
  bool selected = false,
}) {
  final c = theme.colors;
  final s = PixelShape.box(canvas.width, canvas.height, PixelCorners.small);
  final pressed = states.contains(WidgetState.pressed);
  if (selected) {
    final r = selectedRamp ?? c.fill;
    canvas.shape(s, pressed ? r.shade : r.face);
    if ((relief ?? theme.relief).bevels) {
      final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
      canvas
        ..runs(light, r.light)
        ..runs(shade, r.shade);
    }
  } else if (pressed) {
    canvas.shape(s, c.well.face);
    final (light, _) = s.bevel(rtl: canvas.rtl);
    canvas.runs(light, c.well.band);
  } else if (states.contains(WidgetState.hovered)) {
    canvas.shape(s, Color.lerp(c.surface.face, c.surface.light, 0.5)!);
  }
  if (states.contains(WidgetState.disabled)) {
    canvas.dither(0, 0, canvas.width, canvas.height, c.background, 8);
  }
}

/// A title that opens and closes what is under it.
///
/// In a [PixelAccordion] give it a [value].
///
/// ```dart
/// PixelDisclosure(title: const Text('Shipping'), child: const PixelText('Two to four days.'))
/// ```
///
/// {@category Containers}
class PixelDisclosure extends StatelessWidget {
  /// A row titled [title] that opens to show [child].
  const PixelDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.trailing,
    this.value,
    this.expanded,
    this.initiallyExpanded = false,
    this.onExpansionChanged,
    this.enabled = true,
    this.maintainState = false,
    this.style,
  });

  /// The title.
  final Widget title;

  /// What it shows when it is open. Use [PixelText] for its text.
  final Widget child;

  /// An icon before the title, after the arrow.
  final Widget? leading;

  /// Something at the end of the title, such as a count.
  final Widget? trailing;

  /// The value that stands for it in a [PixelAccordion].
  final Object? value;

  /// Whether it is open; when null, it keeps this itself.
  final bool? expanded;

  /// Whether it is open at first, when [expanded] is null.
  final bool initiallyExpanded;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be opened and closed.
  final bool enabled;

  /// Whether [child] keeps its state while it is hidden.
  final bool maintainState;

  /// Its style, over [PixelThemeData.disclosureStyle].
  ///
  /// Uses only `foregroundColor`, `iconColor`, `padding`, `textStyle` and
  /// `mouseCursor`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final layers = [style, theme.disclosureStyle];
    final lead = leading;
    final trail = trailing;
    return RawDisclosure(
      value: value,
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      enabled: enabled,
      heading: true,
      maintainState: maintainState,
      motion: theme.motion.travel(3),
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        mouseCursor: _cursor(layers),
        builder: (context, states, _) {
          final look = PixelStyleOf(layers, {
            ...states,
            if (details.isExpanded) WidgetState.selected,
          });
          final off = states.contains(WidgetState.disabled);
          final ink = off ? c.textFaint : look.words(c.text);
          final glyph = off ? c.textFaint : look.glyph(c.textMuted);
          final room =
              look.artPadding(grid, Directionality.of(context)) ??
              pixelRoom(theme, (left: 3, top: 3, right: 3, bottom: 3));
          final words = pixelLabel(
            title,
            style: look.text(theme.textTheme.label),
            color: ink,
            maxLines: 2,
          );
          return RawTapTargetPadding(
            minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
            child: PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              gap: -2,
              child: PixelPaint(
                minSize: (0, pixelLeast(theme, 20)),
                painter: (canvas) => pixelRowGround(
                  canvas,
                  theme,
                  states.difference(const {WidgetState.disabled}),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    room.left * u,
                    room.top * u,
                    room.right * u,
                    room.bottom * u,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: glyph),
                    child: Row(
                      children: [
                        PixelIcon(
                          details.isExpanded
                              ? PixelIcons.expand
                              : PixelIcons.chevronEnd,
                        ),
                        const PixelGapX(3),
                        if (lead != null) ...[lead, const PixelGapX(3)],
                        Expanded(
                          child: trail == null
                              ? words
                              : PixelTitleLine(
                                  gap: grid.art(3),
                                  title: words,
                                  end: DefaultTextStyle.merge(
                                    style: theme.textTheme.caption.copyWith(
                                      color: off ? c.textFaint : c.textMuted,
                                    ),
                                    child: trail,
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
      ),
      bodyBuilder: (context, details) {
        final look = PixelStyleOf(layers, const {});
        // Under the heading in every density.
        final sides = pixelRoom(theme, (left: 3, top: 3, right: 3, bottom: 3));
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            (left: sides.left, top: 3, right: sides.right, bottom: 3);
        return AnimatedBuilder(
          animation: details.animation,
          builder: (context, body) => PixelReveal(
            fraction: const PixelSteps(3)
                .transform(details.animation.value.clamp(0.0, 1.0)),
            child: body,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              (room.left + 15) * u,
              u,
              room.right * u,
              (room.bottom + 1) * u,
            ),
            child: DefaultTextStyle.merge(
              style: theme.textTheme.body.copyWith(color: c.textMuted),
              child: child,
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

/// Sections that open and close under their titles, such as questions with
/// their answers.
///
/// The arrow keys move between the titles. It remembers what is open; to keep
/// that yourself, set [expanded] and change it in [onExpansionChanged].
///
/// ```dart
/// PixelAccordion<String>(children: [
///   PixelDisclosure(value: 'ship', title: const Text('Shipping'), child: const PixelText('Two to four days.')),
///   PixelDisclosure(value: 'back', title: const Text('Returns'), child: const PixelText('Within thirty days.')),
/// ])
/// ```
///
/// {@category Containers}
class PixelAccordion<T> extends StatelessWidget {
  /// An accordion with [children].
  const PixelAccordion({
    super.key,
    required this.children,
    this.expanded,
    this.initiallyExpanded = const {},
    this.onExpansionChanged,
    this.multiple = true,
    this.collapsible = true,
    this.framed = true,
    this.style,
  });

  /// The disclosures, each with a value.
  final List<Widget> children;

  /// The values of the open rows; null keeps them inside, starting with
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The values of the rows that are open at first, when [expanded] is null.
  final Set<T> initiallyExpanded;

  /// Called with the values of the open rows when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections can be open at once.
  final bool multiple;

  /// Whether the last open one can be closed.
  final bool collapsible;

  /// Whether it has a background and an outline.
  final bool framed;

  /// Its style, over [PixelThemeData.disclosureStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `corners` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final look = PixelStyleOf([style, theme.disclosureStyle], const {});
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0)
            PixelPaint(
              minSize: (0, 1),
              painter: (canvas) => canvas.dots(
                0,
                0,
                canvas.width,
                look.sideColor ?? c.textFaint,
              ),
            ),
          child,
        ],
      ],
    );
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: framed
          ? PixelPaint(
              painter: (canvas) => canvas.window(
                colors: c,
                effects: look.relief(theme.relief),
                ramp: look.ramp(c.surface),
                corner: look.cornerSteps(
                  PixelCorners.medium,
                  height: canvas.height,
                ),
                raised: false,
              ),
              child: Padding(padding: EdgeInsets.all(2 * u), child: column),
            )
          : column,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(FlagProperty('multiple', value: multiple, ifFalse: 'one open'));
  }
}

/// A column of a [PixelTable].
///
/// {@category Containers}
@immutable
class PixelTableColumn {
  /// A column with the heading [label].
  const PixelTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the width.
  final int flex;

  /// Whether it holds numbers, which are aligned at the end.
  final bool numeric;
}

/// A table of text. Its columns share the width.
///
/// ```dart
/// PixelTable(
///   columns: const [PixelTableColumn('Task', flex: 2), PixelTableColumn('Hours', numeric: true)],
///   rows: const [[Text('Map'), Text('3')], [Text('Print'), Text('1')]],
/// )
/// ```
///
/// {@category Containers}
class PixelTable extends StatelessWidget {
  /// A table of [rows] with [columns].
  const PixelTable({
    super.key,
    required this.columns,
    required this.rows,
    this.striped = false,
    this.semanticLabel,
    this.style,
  });

  /// The columns, in order.
  final List<PixelTableColumn> columns;

  /// The rows. Each needs a cell for every column.
  final List<List<Widget>> rows;

  /// Whether every second row has a background.
  final bool striped;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.tableStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final look = PixelStyleOf([style, theme.tableStyle], const {});
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        pixelRoom(theme, (left: 3, top: 2, right: 3, bottom: 2));
    final rule = look.outline(c.edge);
    Widget cell(int i, Widget child, {required bool header}) => KeyedSubtree(
      child: Semantics(
        role: header ? SemanticsRole.columnHeader : SemanticsRole.cell,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            room.left * u,
            room.top * u,
            room.right * u,
            room.bottom * u,
          ),
          child: pixelLabel(
            child,
            style: look.text(
              header ? theme.textTheme.caption : theme.textTheme.body,
            ),
            color: header ? c.textMuted : look.words(c.text),
            maxLines: header ? 2 : 3,
            alignment: columns[i].numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
          ),
        ),
      ),
    );
    return Semantics(
      role: SemanticsRole.table,
      label: semanticLabel,
      explicitChildNodes: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            role: SemanticsRole.row,
            explicitChildNodes: true,
            child: PixelPaint(
              foregroundPainter: (canvas) =>
                  canvas.rect(0, canvas.height - 1, canvas.width, 1, rule),
              child: Padding(
                padding: EdgeInsets.only(bottom: u),
                child: PixelFlexRow(
                  flexes: [for (final column in columns) column.flex],
                  children: [
                    for (final (i, column) in columns.indexed)
                      cell(i, Text(column.label), header: true),
                  ],
                ),
              ),
            ),
          ),
          for (final (r, row) in rows.indexed)
            Semantics(
              role: SemanticsRole.row,
              explicitChildNodes: true,
              child: PixelPaint(
                painter: (canvas) {
                  if (striped && r.isOdd) {
                    canvas.rect(
                      0,
                      0,
                      canvas.width,
                      canvas.height - 1,
                      Color.lerp(c.background, c.well.band, 0.6)!,
                    );
                  }
                },
                foregroundPainter: (canvas) {
                  if (r < rows.length - 1) {
                    canvas.dots(
                      0,
                      canvas.height - 1,
                      canvas.width,
                      c.textFaint,
                    );
                  }
                },
                child: Padding(
                  padding: EdgeInsets.only(bottom: u),
                  child: PixelFlexRow(
                    flexes: [for (final column in columns) column.flex],
                    children: [
                      for (final (i, child) in row.indexed)
                        cell(i, child, header: false),
                    ],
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
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length));
  }
}

/// A column of a [PixelDataTable].
///
/// {@category Containers}
typedef PixelDataColumn<R> = RawDataColumn<R>;

/// The rows and columns of a [PixelDataTable], with their order, filter,
/// selection and page.
///
/// {@category Containers}
typedef PixelDataTableController<R> = RawDataTableController<R>;

/// A table whose rows can be sorted, selected, filtered and paged. With
/// [detailBuilder] a row opens to show more.
///
/// ```dart
/// PixelDataTable<Task>(
///   controller: tasks,
///   cellBuilder: (context, task, column) => Text(column.id == 'name' ? task.name : task.hours),
/// )
/// ```
///
/// {@category Containers}
class PixelDataTable<R> extends StatelessWidget {
  /// A table over [controller].
  const PixelDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.detailBuilder,
    this.flexOf,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final PixelDataTableController<R> controller;

  /// Builds the content of a cell, such as a [Text].
  final Widget Function(BuildContext context, R row, PixelDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Builds what a row shows when it is open; null for a row with nothing to
  /// show.
  ///
  /// The row has an arrow at the start, and the left and right arrow keys open
  /// and close it. The [controller] knows which rows are open.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// The share of the width that a column gets. When null, all are equal,
  /// unless the text needs more space.
  final int Function(PixelDataColumn<R> column)? flexOf;

  /// Its style, over [PixelThemeData.dataTableStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `padding`,
  /// `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final u = grid.unit;
    final layers = [style, theme.dataTableStyle];
    final base = PixelStyleOf(layers, const {});
    final room =
        base.artPadding(grid, Directionality.of(context)) ??
        pixelRoom(theme, (left: 3, top: 2, right: 3, bottom: 2));
    final pad = EdgeInsets.fromLTRB(
      room.left * u,
      room.top * u,
      room.right * u,
      room.bottom * u,
    );
    // The arrows' column at the rows' start, a finger's width, and the boxes'.
    final arrows = detailBuilder == null
        ? 0
        : grid.ceil(RawTapTargets.of(context).touch.width);
    final lead = arrows + (selectable ? 15 : 0);
    // [onFill]: in a selected row, whose face is the fill colour, the box
    // turns light and its mark takes the fill.
    Widget box(RawDataTableSelection mark, {bool onFill = false}) => PixelPaint(
      size: (10, 10),
      painter: (canvas) {
        canvas.well(
          colors: c,
          effects: base.relief(theme.relief),
          corner: PixelCorners.small,
          fill: mark == RawDataTableSelection.none
              ? null
              : (onFill ? c.fill.onFace : c.fill.face),
          edge: onFill ? c.fill.edge : null,
        );
        final glyph = switch (mark) {
          RawDataTableSelection.all => PixelIcons.check,
          RawDataTableSelection.some => PixelIcons.indeterminate,
          RawDataTableSelection.none => null,
        };
        if (glyph != null) {
          final b = glyph.bitmap;
          canvas.bitmap(
            b,
            (10 - b.width) ~/ 2,
            (10 - b.height) ~/ 2,
            onFill ? c.fill.face : c.fill.onFace,
          );
        }
      },
    );
    Widget table(
      BuildContext context,
      List<int> flexes, {
      double? viewport,
    }) => RawDataTable<R>(
      viewportWidth: viewport,
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      detailBuilder: detailBuilder,
      motion: theme.motion.travel(3),
      // A plate sunk under its row, its words in line with the first
      // column's; narrow, from the table's start.
      detailRowBuilder: (context, row, detail, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => PixelReveal(
          fraction: const PixelSteps(3)
              .transform(animation.value.clamp(0.0, 1.0)),
          child: child,
        ),
        child: LayoutBuilder(
          builder: (context, box) => PixelPaint(
            painter: (canvas) => canvas
              ..rect(0, 0, canvas.width, canvas.height, c.well.shade)
              ..rect(0, 0, canvas.width, 1, c.well.band),
            foregroundPainter: (canvas) =>
                canvas.dots(0, canvas.height - 1, canvas.width, c.textFaint),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                (room.left + (box.maxWidth < grid.art(220) ? 0 : lead)) * u,
                4 * u,
                room.right * u,
                5 * u,
              ),
              child: SizedBox(
                width: double.infinity,
                child: DefaultTextStyle.merge(
                  style: base
                      .text(theme.textTheme.body)
                      .copyWith(color: base.words(c.text)),
                  child: detail,
                ),
              ),
            ),
          ),
        ),
      ),
      mouseCursor: _cursor(layers),
      headerRowBuilder: (context, cells) => PixelPaint(
        foregroundPainter: (canvas) => canvas.rect(
          0,
          canvas.height - 1,
          canvas.width,
          1,
          base.outline(c.edge),
        ),
        child: Padding(
          padding: EdgeInsets.only(bottom: u),
          child: Row(
            children: [
              if (arrows > 0) PixelGapX(arrows),
              if (selectable)
                Padding(
                  padding: EdgeInsetsDirectional.only(start: 3 * u, end: 2 * u),
                  child: RawButton(
                    onPressed: controller.togglePage,
                    semanticLabel: PixelLocalizations.of(context)
                        .selectAllLabel,
                    role: RawButtonRole.checkbox,
                    checked:
                        controller.pageSelection == RawDataTableSelection.all,
                    mixed:
                        controller.pageSelection == RawDataTableSelection.some,
                    builder: (context, states, _) => RawTapTargetPadding(
                      child: PixelFocusMark(
                        shown: states.contains(WidgetState.focused),
                        child: box(controller.pageSelection),
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: PixelFlexRow(flexes: flexes, children: cells),
              ),
            ],
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) {
        final lit =
            states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed);
        final ink = sort != null || lit ? c.text : c.textMuted;
        return RawTapTargetPadding(
          child: PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            gap: -2,
            child: PixelPaint(
              painter: (canvas) {
                if (states.contains(WidgetState.pressed)) {
                  canvas.dither(
                    0,
                    0,
                    canvas.width,
                    canvas.height,
                    c.key.shade,
                    6,
                  );
                }
              },
              child: Padding(
                padding: pad,
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child:
                          column.labelWidget ??
                          pixelLabel(
                            Text(column.label),
                            style: base.text(theme.textTheme.caption),
                            color: ink,
                          ),
                    ),
                    if (column.sortable) ...[
                      const PixelGapX(2),
                      PixelIcon(switch (sort) {
                        RawSortDirection.ascending => PixelIcons.sortAscending,
                        RawSortDirection.descending =>
                          PixelIcons.sortDescending,
                        null => PixelIcons.sortable,
                      }, color: sort == null ? c.textFaint : c.linkText),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
      cellBuilder: (context, row, column) => Padding(
        padding: pad,
        child: Builder(
          builder: (context) => pixelLabel(
            cellBuilder(context, row, column),
            style: base.text(theme.textTheme.body),
            color: DefaultTextStyle.of(context).style.color ?? c.text,
            maxLines: 2,
            alignment: column.numeric
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
          ),
        ),
      ),
      rowBuilder: (context, row, cells) {
        final look = PixelStyleOf(layers, row.states);
        final ramp = look.ramp(c.fill);
        final ink = row.selected ? ramp.onFace : look.words(c.text);
        final last = row.index == controller.pageRows.length - 1;
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: PixelFocusMark(
            shown: row.states.contains(WidgetState.focused),
            gap: -2,
            child: PixelPaint(
              painter: (canvas) => pixelRowGround(
                canvas,
                theme,
                row.states,
                selected: row.selected,
                selectedRamp: ramp,
                relief: look.relief(theme.relief),
              ),
              foregroundPainter: (canvas) {
                if (!last && !row.selected) {
                  canvas.dots(0, canvas.height - 1, canvas.width, c.textFaint);
                }
              },
              child: Padding(
                padding: EdgeInsets.only(bottom: u),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: ink),
                  child: Row(
                    children: [
                      if (arrows > 0)
                        SizedBox(
                          width: arrows * u,
                          child: switch (row.toggleExpanded) {
                            null => null,
                            final toggle => _RowArrow(
                              isOpen: row.isExpanded,
                              color: row.selected ? ink : null,
                              onTap: toggle,
                            ),
                          },
                        ),
                      if (selectable)
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: 3 * u,
                            end: 2 * u,
                          ),
                          child: ExcludeSemantics(
                            child: box(
                              row.selected
                                  ? RawDataTableSelection.all
                                  : RawDataTableSelection.none,
                              onFill: row.selected,
                            ),
                          ),
                        ),
                      Expanded(
                        child: PixelFlexRow(flexes: flexes, children: cells),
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
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final share = flexOf;
        if (share != null) {
          return table(context, [for (final c in controller.columns) share(c)]);
        }
        return LayoutBuilder(
          builder: (context, box) {
            final (shares, wide) = _shares(
              context,
              controller.columns,
              grid.floor(box.maxWidth) - lead,
              room.left + room.right,
              base.text(theme.textTheme.caption),
            );
            if (wide == null) return table(context, shares);
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: (wide + lead) * u,
                child: table(context, shares, viewport: box.maxWidth),
              ),
            );
          },
        );
      },
    );
  }

  // Each column's share of [width], in art pixels, and how wide they are
  // together where that is more than there is. Columns are equal while a word
  // of ordinary length and each heading stand whole in them; then numbers take
  // what they and their headings need, and words the rest.
  static (List<int>, int?) _shares<R>(
    BuildContext context,
    List<PixelDataColumn<R>> columns,
    int width,
    int room,
    TextStyle heading,
  ) {
    final scale = PixelTheme.textScaleOf(context);
    final word = (36 * scale).ceil() + room;
    if (width >= word * columns.length) {
      return ([for (final _ in columns) 1], null);
    }
    final grid = PixelGrid.of(context);
    final least = [
      for (final column in columns)
        math.max(
          column.numeric ? (32 * scale).ceil() + room : word,
          grid.ceil(pixelWordsWidth(context, column.label, heading)) +
              room +
              (column.sortable ? 2 + PixelIcons.sortable.width : 0),
        ),
    ];
    final all = least.fold(0, (a, b) => a + b);
    if (all >= width) return (least, all == width ? null : all);
    final wordy = columns.where((column) => !column.numeric).length;
    final spare = (width - all) ~/ (wordy == 0 ? columns.length : wordy);
    return (
      [
        for (final (i, column) in columns.indexed)
          least[i] + (wordy == 0 || !column.numeric ? spare : 0),
      ],
      null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        FlagProperty('selectable', value: selectable, ifFalse: 'no selection'),
      )
      ..add(ObjectFlagProperty.has('detailBuilder', detailBuilder));
  }
}

// The arrow at a row's start, which turns down as the row opens: a glyph alone
// at rest, on loose pixels under a pointer. The row itself says whether it is
// open, and opens by the arrow keys.
class _RowArrow extends StatefulWidget {
  const _RowArrow({
    required this.isOpen,
    required this.color,
    required this.onTap,
  });

  final bool isOpen;
  final Color? color;
  final VoidCallback onTap;

  @override
  State<_RowArrow> createState() => _RowArrowState();
}

class _RowArrowState extends State<_RowArrow> {
  bool _down = false, _over = false;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    final lit = _down || _over;
    return ExcludeSemantics(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _over = true),
        onExit: (_) => setState(() => _over = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          onTap: widget.onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).sizeOn().height,
            ),
            child: Center(
              child: PixelPaint(
                painter: (canvas) {
                  if (!lit) return;
                  canvas.ditherShape(
                    PixelShape.box(
                      canvas.width,
                      canvas.height,
                      PixelCorners.small,
                    ),
                    c.key.shade,
                    _down ? 8 : 4,
                  );
                },
                child: Padding(
                  padding: EdgeInsets.all(PixelGrid.of(context).art(1)),
                  child: PixelIcon(
                    widget.isOpen ? PixelIcons.expand : PixelIcons.chevronEnd,
                    color: widget.color ?? (lit ? c.text : c.textMuted),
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

/// The items of a [PixelTree], and which of them are open and selected.
///
/// {@category Containers}
typedef PixelTreeController<T extends Object> = RawTreeController<T>;

/// A list of items inside items, such as folders and files, which can be opened
/// and closed.
///
/// ```dart
/// PixelTree<String>(controller: folders, labelOf: (node) => node)
/// ```
///
/// {@category Containers}
class PixelTree<T extends Object> extends StatelessWidget {
  /// A tree of the items in [controller].
  const PixelTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The items, and which of them are open and selected.
  final PixelTreeController<T> controller;

  /// The label of an item.
  final String Function(T node) labelOf;

  /// Builds the icon of an item, given whether it is open; null for none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when an item is opened with Enter, or when one with nothing inside
  /// is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [PixelThemeData.treeStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `textStyle`,
  /// `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final layers = [style, theme.treeStyle];
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      mouseCursor: _cursor(layers),
      rowBuilder: (context, item) {
        final look = PixelStyleOf(layers, item.states);
        final ramp = look.ramp(c.fill);
        final up = pixelRoom(theme, (left: 3, top: 2, right: 3, bottom: 2)).top;
        final off = item.states.contains(WidgetState.disabled);
        final ink = off
            ? c.textFaint
            : (item.selected ? ramp.onFace : look.words(c.text));
        final glyph = off
            ? c.textFaint
            : (item.selected ? ramp.onFace : look.glyph(c.textMuted));
        final icon = iconOf?.call(item.row.node, expanded: item.expanded);
        return RawTapTargetPadding(
          minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
          child: PixelFocusMark(
            shown: item.states.contains(WidgetState.focused),
            gap: -2,
            child: PixelPaint(
              minSize: (0, pixelLeast(theme, 16)),
              painter: (canvas) => pixelRowGround(
                canvas,
                theme,
                item.states,
                selected: item.selected,
                selectedRamp: ramp,
                relief: look.relief(theme.relief),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  (3 + item.row.depth * 8) * u,
                  up * u,
                  3 * u,
                  up * u,
                ),
                child: IconTheme.merge(
                  data: IconThemeData(color: glyph),
                  child: Row(
                    children: [
                      if (item.hasChildren)
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: item.toggle,
                          child: PixelIcon(
                            item.expanded
                                ? PixelIcons.expand
                                : PixelIcons.chevronEnd,
                          ),
                        )
                      else
                        const PixelGapX(12),
                      const PixelGapX(2),
                      if (icon != null) ...[icon, const PixelGapX(3)],
                      Expanded(
                        child: pixelLabel(
                          Text(labelOf(item.row.node)),
                          style: look.text(theme.textTheme.label),
                          color: ink,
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      StringProperty('semanticLabel', semanticLabel, defaultValue: null),
    );
  }
}

/// A list whose rows the user can put in another order: with the handle, with a
/// long press on a row, or with the keyboard on the handle.
///
/// It doesn't change your list: do that in [onReorder].
///
/// ```dart
/// PixelReorderableList<String>(
///   items: steps,
///   labelOf: (step) => step,
///   onReorder: (from, to) => setState(() => steps.insert(to, steps.removeAt(from))),
/// )
/// ```
///
/// {@category Containers}
class PixelReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const PixelReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.keyOf,
    this.longPressToDrag = true,
    this.shrinkWrap = true,
    this.controller,
    this.style,
  });

  /// The items, in order.
  final List<T> items;

  /// Called to move the item at `from` to `to`. Remove it from your list first,
  /// then insert it at `to`.
  final void Function(int from, int to) onReorder;

  /// The name of an item. It is the content of the row when [itemBuilder] is
  /// null, and a screen reader reads it.
  final String Function(T item) labelOf;

  /// Builds the content of a row, without its handle.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// The key of an item, different for each; the item itself when null.
  final Object Function(T item)? keyOf;

  /// Whether a long press on a row moves it. When false, only the handle does.
  final bool longPressToDrag;

  /// Whether it is as tall as its rows; when false, it fills its parent and
  /// scrolls.
  final bool shrinkWrap;

  /// The scroll controller.
  final ScrollController? controller;

  /// Its style, over [PixelThemeData.reorderableListStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `textStyle`, `mouseCursor` and `slots`. The background and the border are
  /// those of a row that is being moved.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final u = PixelGrid.of(context).unit;
    final layers = [style, theme.reorderableListStyle];
    final base = PixelStyleOf(layers, const {});
    Widget row(BuildContext context, T item, Widget handle) => Padding(
      padding: EdgeInsets.all(3 * u),
      child: Row(
        children: [
          Expanded(
            child:
                itemBuilder?.call(context, item) ??
                pixelLabel(
                  Text(labelOf(item)),
                  style: base.text(theme.textTheme.body),
                  color: base.words(c.text),
                ),
          ),
          const PixelGapX(3),
          handle,
        ],
      ),
    );
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      keyOf: keyOf,
      longPressToDrag: longPressToDrag,
      shrinkWrap: shrinkWrap,
      controller: controller,
      mouseCursor: WidgetStateMouseCursor.resolveWith(
        (states) => PixelStyleOf(layers, states).cursor(
          states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : (states.contains(WidgetState.dragged)
                    ? SystemMouseCursors.grabbing
                    : SystemMouseCursors.grab),
        ),
      ),
      proxyDecorator: (child, index, animation) => PixelPaint(
        painter: (canvas) => canvas.window(
          colors: c,
          effects: base.relief(theme.relief),
          ramp: base.ramp(c.surface),
          corner: PixelCorners.small,
        ),
        child: _HeldRow(child: child),
      ),
      itemBuilder: (context, item, reorder) => _RowLine(
        // None under the last one.
        color: reorder.index < reorder.count - 1 ? c.textFaint : null,
        child: row(
          context,
          item,
          reorder.buildHandle((context, states, _) {
            final look = PixelStyleOf(layers, states);
            final held =
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.dragged);
            final lit = held || states.contains(WidgetState.hovered);
            return PixelFocusMark(
              shown: states.contains(WidgetState.focused),
              child: PixelPaint(
                size: (14, 14),
                painter: (canvas) {
                  if (lit) {
                    canvas.ditherShape(
                      PixelShape.box(14, 14, PixelCorners.small),
                      c.key.shade,
                      held ? 8 : 4,
                    );
                  }
                  canvas.bitmap(
                    PixelIcons.dragHandle.bitmap,
                    1,
                    1,
                    look.glyph(lit ? c.text : c.textMuted),
                  );
                },
              ),
            );
          }),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

// The row that is lifted out of a [PixelReorderableList].
class _HeldRow extends InheritedWidget {
  const _HeldRow({required super.child});

  @override
  bool updateShouldNotify(_HeldRow old) => false;
}

// A row of a [PixelReorderableList] with the dots under it. They stay in the
// list as the row is lifted.
class _RowLine extends StatelessWidget {
  const _RowLine({required this.color, required this.child});

  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final held = context.dependOnInheritedWidgetOfExactType<_HeldRow>() != null;
    return PixelPaint(
      minSize: (0, 20),
      foregroundPainter: (canvas) {
        if (color case final color? when !held) {
          canvas.dots(0, canvas.height - 1, canvas.width, color);
        }
      },
      child: child,
    );
  }
}

/// An action of a [PixelSwipeActions].
///
/// {@category Containers}
typedef PixelSwipeAction = RawSwipeAction;

/// Opens and closes a [PixelSwipeActions] from outside.
///
/// {@category Containers}
typedef PixelSwipeActionsController = RawSwipeActionsController;

/// A row that shows actions when it is swiped to the side.
///
/// Not everybody finds them, so put them in another place too. A screen reader
/// has them as actions of the row.
///
/// ```dart
/// PixelSwipeActions(
///   endActions: [PixelSwipeAction(label: 'Delete', isDestructiveAction: true, onPressed: delete)],
///   child: PixelListTile(title: const Text('Draft')),
/// )
/// ```
///
/// {@category Containers}
class PixelSwipeActions extends StatelessWidget {
  /// [child] with actions behind it.
  const PixelSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.fullSwipe = true,
    this.controller,
    this.onOpenChanged,
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start of the row, with the outermost first.
  final List<PixelSwipeAction> startActions;

  /// The actions at the end of the row, with the outermost first.
  final List<PixelSwipeAction> endActions;

  /// Whether a long swipe runs the outermost action.
  final bool fullSwipe;

  /// Opens and closes it from outside; null creates one.
  final PixelSwipeActionsController? controller;

  /// Called with true when it opens and false when it closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Its style, over [PixelThemeData.swipeActionsStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`,
  /// `textStyle`, `mouseCursor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.swipeActionsStyle];
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      fullSwipe: fullSwipe,
      controller: controller,
      onOpenChanged: onOpenChanged,
      // Wide enough for a short word at any text size: four ems.
      actionExtent: grid.ceilExtent(
        math.max(grid.art(40), 4.0 * (theme.textTheme.caption.fontSize ?? 12)),
      ),
      motion: theme.motion.travel(3),
      mouseCursor: _cursor(layers),
      actionBuilder: (context, action, details) {
        final look = PixelStyleOf(layers, details.states);
        final ramp = look.ramp(action.isDestructiveAction ? c.danger : c.fill);
        final pressed = details.states.contains(WidgetState.pressed);
        final hovered = details.states.contains(WidgetState.hovered);
        final ink = look.words(ramp.onFace);
        final lead = action.leading;
        return PixelFocusMark(
          shown: details.states.contains(WidgetState.focused),
          gap: -3,
          child: PixelPaint(
            painter: (canvas) {
              final s = PixelShape.box(canvas.width, canvas.height);
              canvas.shape(
                s,
                pressed || details.armed
                    ? ramp.shade
                    : (hovered
                          ? Color.lerp(ramp.face, ramp.light, 0.5)!
                          : ramp.face),
              );
              if (look.relief(theme.relief).bevels) {
                final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
                canvas
                  ..runs(light, pressed ? ramp.band : ramp.light)
                  ..runs(shade, ramp.shade);
              }
              canvas.runs(s.outline(), ramp.edge);
            },
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(grid.art(2)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (lead != null) ...[
                      pixelTinted(lead, look.glyph(ink)),
                      const PixelGapY(1),
                    ],
                    action.labelWidget ??
                        pixelLabel(
                          Text(action.label),
                          style: look.text(theme.textTheme.caption),
                          color: ink,
                          alignment: Alignment.center,
                        ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      // A row that is a button offers the actions on its own node; one with
      // no node of its own takes the swipe row's.
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('startActions', startActions.length))
      ..add(IntProperty('endActions', endActions.length));
  }
}

/// A list that is loaded again when the user pulls it down at its top.
///
/// ```dart
/// PixelRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Containers}
class PixelRefreshIndicator extends StatelessWidget {
  /// A list that calls [onRefresh].
  const PixelRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Loads the list again. The indicator is shown until the `Future` completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The name of the action for a screen reader; in the app's language when
  /// null.
  final String? refreshLabel;

  /// Its style, over [PixelThemeData.refreshIndicatorStyle].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.refreshIndicatorStyle], const {});
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      refreshLabel: refreshLabel,
      triggerDistance: grid.art(40),
      restExtent: grid.art(28),
      indicatorBuilder: (context, details) => SizedBox(
        height: details.extent,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.bottomCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: grid.art(4)),
              child: PixelRefreshPips(
                mode: details.mode,
                progress: details.progress,
                ramp: look.ramp(theme.colors.surface),
                relief: look.relief(theme.relief),
                ink: look.words(theme.colors.linkText),
              ),
            ),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// What a [PixelRefreshIndicator] shows while it is pulled and while it loads:
/// eight dots on a small card.
///
/// {@category Containers}
class PixelRefreshPips extends StatelessWidget {
  /// The dots in [mode], with [progress].
  const PixelRefreshPips({
    super.key,
    required this.mode,
    required this.progress,
    this.ramp,
    this.relief,
    this.ink,
  });

  /// Whether it is being pulled or loads.
  final RawRefreshIndicatorMode mode;

  /// How far it is pulled. At 1 it loads when it is let go.
  final double progress;

  /// The colours of the card; [PixelColors.surface] when null.
  final PixelRamp? ramp;

  /// How far the card stands out; as in the theme when null.
  final PixelRelief? relief;

  /// The colour of the dots that are on; that of a link when null.
  final Color? ink;

  /// How many of the eight dots are on at [progress].
  static int litAt(double progress) =>
      (progress.clamp(0.0, 1.0) * 8).floor().clamp(0, 8);

  // The pips, clockwise from the top, in a 20 by 20 tile.
  static const _at = [
    (9, 3),
    (13, 5),
    (15, 9),
    (13, 13),
    (9, 15),
    (5, 13),
    (3, 9),
    (5, 5),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final ink = this.ink ?? c.linkText;
    final moves =
        mode == RawRefreshIndicatorMode.refresh &&
        !PixelMotion.reducedIn(context);
    return RawLoopBuilder(
      time: PixelMotion.standard.frames(8),
      steps: 8,
      running: moves,
      builder: (context, turn, _) => PixelPaint(
        size: (20, 20),
        painter: (canvas) {
          canvas.window(
            colors: c,
            effects: relief ?? theme.relief,
            ramp: ramp,
            corner: PixelCorners.medium,
            raised: false,
          );
          final head = (turn * 8).round();
          final lit = switch (mode) {
            RawRefreshIndicatorMode.inactive => 0,
            RawRefreshIndicatorMode.drag => PixelRefreshPips.litAt(progress),
            _ => 8,
          };
          for (final (i, (x, y)) in _at.indexed) {
            final on = moves ? (i - head) % 8 < 3 : i < lit;
            canvas.rect(x, y, 2, 2, on ? ink : c.textFaint);
          }
        },
      ),
    );
  }
}

/// A heading above a list or a section of a page.
///
/// ```dart
/// PixelSectionHeader(Text('Today'))
/// ```
///
/// {@category Containers}
class PixelSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const PixelSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.ruled = true,
    this.style,
  });

  /// The heading, such as a [Text].
  final Widget text;

  /// Something at the end, such as a count or a button.
  final Widget? trailing;

  /// Whether it has a dotted line under it.
  final bool ruled;

  /// Its style, over [PixelThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding` and `textStyle`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final look = PixelStyleOf([style, theme.sectionHeaderStyle], const {});
    final grid = PixelGrid.of(context);
    final room =
        look.artPadding(grid, Directionality.of(context)) ??
        (left: 0, top: 2, right: 0, bottom: ruled ? 2 : 1);
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(room.left),
            grid.art(room.top),
            grid.art(room.right),
            grid.art(room.bottom),
          ),
          // The key drops under the words where both do not fit.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: grid.art(4),
            runSpacing: grid.art(1),
            children: [
              Semantics(
                header: true,
                child: pixelLabel(
                  text,
                  style: look.text(theme.textTheme.caption),
                  color: look.words(c.textMuted),
                ),
              ),
              ?trailing,
            ],
          ),
        ),
        if (ruled)
          PixelPaint(
            minSize: (0, 1),
            painter: (canvas) {
              final ink = look.outline(c.textFaint);
              for (var x = 0; x < canvas.width; x += 2) {
                canvas.startRect(x, 0, 1, 1, ink);
              }
            },
          ),
      ],
    );
    // For the contents of a page.
    final name = switch (text) {
      final Text words => words.data ?? words.textSpan?.toPlainText(),
      _ => null,
    };
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }
}

/// Rows in one box with lines between them, and an optional title above and
/// text below.
///
/// ```dart
/// PixelListGroup(
///   header: Text('Delivery'),
///   children: [PixelListTile(title: Text('Email'), onTap: choose)],
/// )
/// ```
///
/// {@category Containers}
class PixelListGroup extends StatelessWidget {
  /// A group of [children].
  const PixelListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows, in order.
  final List<Widget> children;

  /// The title above the rows.
  final Widget? header;

  /// A small text below the rows.
  final Widget? footer;

  /// Its style, over [PixelThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `sideColor`, `padding`, `textStyle` and
  /// `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.sectionHeaderStyle], const {});
    final rule = look.outline(c.textFaint);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[
          PixelSectionHeader(header!, ruled: false, style: style),
          const PixelGapY(1),
        ],
        PixelPaint(
          painter: (canvas) => canvas.well(
            colors: c,
            effects: look.relief(theme.relief),
            corner: PixelCorners.small,
          ),
          child: Padding(
            padding: EdgeInsets.all(grid.art(1)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0)
                    PixelPaint(
                      minSize: (0, 1),
                      painter: (canvas) {
                        for (var x = 0; x < canvas.width; x += 2) {
                          canvas.startRect(x, 0, 1, 1, rule);
                        }
                      },
                    ),
                  child,
                ],
              ],
            ),
          ),
        ),
        if (footer != null) ...[
          const PixelGapY(2),
          // A note may run to several lines.
          pixelLabel(
            footer!,
            style: look.text(theme.textTheme.caption),
            color: look.words(c.textMuted),
            maxLines: null,
          ),
        ],
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}
