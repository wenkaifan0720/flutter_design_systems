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

/// A row's ground for its state: lit in the fill colour when [selected], a
/// well under a press, a lighter step under a pointer; dithered back when
/// off. The same ground a list row takes.
void pixelRowGround(
  PixelCanvas canvas,
  PixelThemeData theme,
  Set<WidgetState> states, {
  PixelRamp? selectedRamp,
  bool selected = false,
}) {
  final c = theme.colors;
  final s = PixelShape.box(canvas.width, canvas.height, PixelCorners.small);
  final pressed = states.contains(WidgetState.pressed);
  if (selected) {
    final r = selectedRamp ?? c.fill;
    canvas.shape(s, pressed ? r.shade : r.face);
    if (theme.effects.bevels) {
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

/// A heading that opens and closes what is under it: an arrow that turns
/// down, the title, and the body unrolling in three steps (at once under
/// Reduce Motion). Enter or Space toggles it; focus is the corner brackets.
///
/// In a [PixelAccordion] give it a [value]; the accordion keeps which are
/// open.
///
/// ```dart
/// PixelDisclosure(title: const Text('Shipping'), child: const PixelText('Two to four days.'))
/// ```
///
/// {@category Containers}
class PixelDisclosure extends StatelessWidget {
  /// A heading reading [title] over [child].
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

  /// The heading's words: usually a [Text].
  final Widget title;

  /// What opens under the heading: any widgets. Set its words with
  /// [PixelText], which keeps them on the grid; they take the body style.
  final Widget child;

  /// A glyph after the arrow: usually a [PixelIcon].
  final Widget? leading;

  /// What sits at the heading's end: a count, a badge. Set words with
  /// [PixelText].
  final Widget? trailing;

  /// What names it to a [PixelAccordion] round it.
  final Object? value;

  /// Whether it is open, when the caller keeps that; null: it keeps its own.
  final bool? expanded;

  /// Whether it starts open, when it keeps its own state.
  final bool initiallyExpanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it can be toggled.
  final bool enabled;

  /// Whether the body keeps its state while closed.
  final bool maintainState;

  /// Overrides, over [PixelThemeData.disclosureStyle], for each state
  /// (selected while open): the heading's words and glyphs
  /// (`foregroundColor`, `iconColor`, `textStyle`), the room inside the
  /// heading and the body (`padding`, 3 art pixels of its own) and the
  /// cursor (`mouseCursor`).
  ///
  /// Reads only `foregroundColor`, `iconColor`, `padding`, `textStyle` and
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
              (left: 3, top: 3, right: 3, bottom: 3);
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
                minSize: (0, 20),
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
        final room =
            look.artPadding(grid, Directionality.of(context)) ??
            (left: 3, top: 3, right: 3, bottom: 3);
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

/// Disclosures stacked in one frame, a dotted rule between them. The
/// arrows move between their headings, Home and End go to the ends; with
/// [multiple] false, opening one closes the others.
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
  /// An accordion of [children], each a [PixelDisclosure] with a value.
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

  /// The disclosures, in order.
  final List<Widget> children;

  /// The values that are open, when the caller keeps them.
  final Set<T>? expanded;

  /// The values that start open, when it keeps its own.
  final Set<T> initiallyExpanded;

  /// Called with the open values when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may be open.
  final bool multiple;

  /// Whether the last open one may close.
  final bool collapsible;

  /// Whether a frame is drawn round them.
  final bool framed;

  /// Overrides, over [PixelThemeData.disclosureStyle]: the frame's face
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`), its outline and
  /// the rules between (`sideColor`) and its corners (`corners`).
  ///
  /// Reads only `backgroundColor`, `sideColor`, `corners` and `slots`.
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
                effects: theme.effects,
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
  /// A column headed [label], taking [flex] shares of the width.
  const PixelTableColumn(this.label, {this.flex = 1, this.numeric = false});

  /// Its heading.
  final String label;

  /// Its share of the table's width.
  final int flex;

  /// Whether it holds numbers: set at the end.
  final bool numeric;
}

/// A plain table: headings over a whole rule, rows parted by dotted rules,
/// numbers at the end of their column. A screen reader hears a table, its
/// column headers, rows and cells.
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
  /// A table of [rows] under [columns].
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

  /// The rows: each a cell a column.
  final List<List<Widget>> rows;

  /// Whether every other row sits on a dithered band.
  final bool striped;

  /// What a screen reader calls the table.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.tableStyle]: the cells' words
  /// (`foregroundColor`, `textStyle`), the rule under the headings
  /// (`sideColor`) and each cell's room (`padding`, 3 by 2 art pixels of its
  /// own).
  ///
  /// Reads only `foregroundColor`, `sideColor`, `padding` and `textStyle`.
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
        (left: 3, top: 2, right: 3, bottom: 2);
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

/// The data and view of a [PixelDataTable]: filter, sort, selection, page.
///
/// {@category Containers}
typedef PixelDataTableController<R> = RawDataTableController<R>;

/// A table over a [PixelDataTableController]: a press on a heading sorts by
/// its column (an arrow shows which way), a press on a row selects it. The
/// rows take one tab stop: Up and Down move, Space selects, Shift selects a
/// run, Enter opens a row ([onActivate]).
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
    this.flexOf,
    this.style,
  });

  /// The rows, columns, sort, selection and page.
  final PixelDataTableController<R> controller;

  /// A cell's words: usually a [Text].
  final Widget Function(BuildContext context, R row, PixelDataColumn<R> column)
  cellBuilder;

  /// Whether rows can be selected: a box at each row's start, one over
  /// them for the page.
  final bool selectable;

  /// Called when a row is opened (Enter).
  final ValueChanged<R>? onActivate;

  /// A column's share of the width; null: one each.
  final int Function(PixelDataColumn<R> column)? flexOf;

  /// Overrides, over [PixelThemeData.dataTableStyle], for each row's state:
  /// a selected row's face (`backgroundColor`, or a whole
  /// `PixelStyleSlots.ramp`), the cells' words (`foregroundColor`,
  /// `textStyle`), the rule under the headings (`sideColor`), each cell's
  /// room (`padding`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `sideColor`,
  /// `padding`, `textStyle`, `mouseCursor` and `slots`.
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
        (left: 3, top: 2, right: 3, bottom: 2);
    final pad = EdgeInsets.fromLTRB(
      room.left * u,
      room.top * u,
      room.right * u,
      room.bottom * u,
    );
    int flex(PixelDataColumn<R> column) => flexOf?.call(column) ?? 1;
    // [onFill]: in a selected row, whose face is the fill colour, the box
    // turns light and its mark takes the fill.
    Widget box(RawDataTableSelection mark, {bool onFill = false}) => PixelPaint(
      size: (10, 10),
      painter: (canvas) {
        canvas.well(
          colors: c,
          effects: theme.effects,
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
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => RawDataTable<R>(
        controller: controller,
        selectable: selectable,
        onActivate: onActivate,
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
                if (selectable)
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: 3 * u,
                      end: 2 * u,
                    ),
                    child: RawButton(
                      onPressed: controller.togglePage,
                      semanticLabel: PixelLocalizations.of(context)
                          .selectAllLabel,
                      role: RawButtonRole.checkbox,
                      checked:
                          controller.pageSelection == RawDataTableSelection.all,
                      mixed:
                          controller.pageSelection ==
                          RawDataTableSelection.some,
                      builder: (context, states, _) => RawTapTargetPadding(
                        child: PixelFocusMark(
                          shown: states.contains(WidgetState.focused),
                          child: box(controller.pageSelection),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: PixelFlexRow(
                    flexes: [
                      for (final column in controller.columns) flex(column),
                    ],
                    children: cells,
                  ),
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
                          RawSortDirection.ascending =>
                            PixelIcons.sortAscending,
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
                ),
                foregroundPainter: (canvas) {
                  if (!last && !row.selected) {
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
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: ink),
                    child: Row(
                      children: [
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
                          child: PixelFlexRow(
                            flexes: [
                              for (final column in controller.columns)
                                flex(column),
                            ],
                            children: cells,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selectable', value: selectable, ifFalse: 'no selection'),
    );
  }
}

/// The open and closed nodes of a [PixelTree].
///
/// {@category Containers}
typedef PixelTreeController<T extends Object> = RawTreeController<T>;

/// A tree: rows stepped in by their depth, an arrow on those that open.
/// One tab stop; Up and Down move, Right opens, Left closes or goes to the
/// parent, Enter chooses.
///
/// ```dart
/// PixelTree<String>(controller: folders, labelOf: (node) => node)
/// ```
///
/// {@category Containers}
class PixelTree<T extends Object> extends StatelessWidget {
  /// The open rows of [controller].
  const PixelTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.iconOf,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The nodes, which are open and which chosen.
  final PixelTreeController<T> controller;

  /// A node's words.
  final String Function(T node) labelOf;

  /// A node's glyph, given whether it is open; null: none.
  final Widget? Function(T node, {required bool expanded})? iconOf;

  /// Called when a node is opened (Enter, a press on a leaf).
  final ValueChanged<T>? onActivate;

  /// What a screen reader calls the tree.
  final String? semanticLabel;

  /// Overrides, over [PixelThemeData.treeStyle], for each row's state: a
  /// selected row's face (`backgroundColor`, or a whole
  /// `PixelStyleSlots.ramp`), its words and glyphs (`foregroundColor`,
  /// `iconColor`, `textStyle`) and the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle`, `mouseCursor` and `slots`.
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
              minSize: (0, 16),
              painter: (canvas) => pixelRowGround(
                canvas,
                theme,
                item.states,
                selected: item.selected,
                selectedRamp: ramp,
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  (3 + item.row.depth * 8) * u,
                  2 * u,
                  3 * u,
                  2 * u,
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

/// A list whose rows can be dragged into a new order by their handle (or,
/// with [longPressToDrag], by a long press anywhere). The handle is a tab
/// stop: Space lifts a row, the arrows move it, and a screen reader hears
/// where it landed. A lifted row rides on a drop.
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
  /// A list of [items] in an order [onReorder] changes.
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

  /// The rows' values, in order.
  final List<T> items;

  /// Called to move the row at an index to another.
  final void Function(int from, int to) onReorder;

  /// A row's name: its words when [itemBuilder] is null, and what a screen
  /// reader says as it moves.
  final String Function(T item) labelOf;

  /// A row's content, before its handle; null: [labelOf]'s words.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// What tells rows apart; null: the item itself.
  final Object Function(T item)? keyOf;

  /// Whether a long press anywhere on a row lifts it.
  final bool longPressToDrag;

  /// Whether the list is as tall as its rows (inside another scroll view).
  final bool shrinkWrap;

  /// Its scroll controller.
  final ScrollController? controller;

  /// Overrides, over [PixelThemeData.reorderableListStyle], for each
  /// handle's state: a lifted row's face (`backgroundColor`, or a whole
  /// `PixelStyleSlots.ramp`), the rows' words (`foregroundColor`,
  /// `textStyle`), the handle's glyph (`iconColor`) and the cursor
  /// (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
  /// `textStyle`, `mouseCursor` and `slots`.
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
          effects: theme.effects,
          ramp: base.ramp(c.surface),
          corner: PixelCorners.small,
        ),
        child: child,
      ),
      itemBuilder: (context, item, reorder) => PixelPaint(
        minSize: (0, 20),
        foregroundPainter: (canvas) {
          if (reorder.index < reorder.count - 1) {
            canvas.dots(0, canvas.height - 1, canvas.width, c.textFaint);
          }
        },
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

/// An action behind a row of [PixelSwipeActions].
///
/// {@category Containers}
typedef PixelSwipeAction = RawSwipeAction;

/// Opens and closes a [PixelSwipeActions] from outside.
///
/// {@category Containers}
typedef PixelSwipeActionsController = RawSwipeActionsController;

/// A row that slides aside to show actions behind it: keys in the fill
/// colour, the danger colour for one that destroys. A full swipe runs the
/// outer action; a screen reader gets each as an action of the row.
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
  /// [child] over [startActions] and [endActions].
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

  /// The actions a swipe toward the end shows at the start.
  final List<PixelSwipeAction> startActions;

  /// The actions a swipe toward the start shows at the end.
  final List<PixelSwipeAction> endActions;

  /// Whether a full swipe runs the outer action.
  final bool fullSwipe;

  /// Opens and closes it from outside.
  final PixelSwipeActionsController? controller;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onOpenChanged;

  /// Overrides, over [PixelThemeData.swipeActionsStyle], for each action's
  /// state: its face (`backgroundColor`, or a whole `PixelStyleSlots.ramp`),
  /// its words and glyph (`foregroundColor`, `iconColor`, `textStyle`) and
  /// the cursor (`mouseCursor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `iconColor`,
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
              if (theme.effects.bevels) {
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

/// Pull to refresh: a pull on [child] (a scroll view) draws a tile down
/// whose eight pips light one by one as the pull nears its mark; let go
/// past it and the pips chase round until [onRefresh] ends. A screen reader
/// gets a "Refresh" action and hears it start and end.
///
/// ```dart
/// PixelRefreshIndicator(onRefresh: reload, child: ListView(children: rows))
/// ```
///
/// {@category Containers}
class PixelRefreshIndicator extends StatelessWidget {
  /// Refreshes [child] with [onRefresh].
  const PixelRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.refreshLabel,
    this.style,
  });

  /// Loads again; the indicator stays until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// What a screen reader calls the action; the localized "Refresh" when
  /// null.
  final String? refreshLabel;

  /// Overrides, over [PixelThemeData.refreshIndicatorStyle]: the tile's
  /// face (`backgroundColor`, or a whole `PixelStyleSlots.ramp`) and its pips
  /// (`foregroundColor`).
  ///
  /// Reads only `backgroundColor`, `foregroundColor` and `slots`.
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

/// A [PixelRefreshIndicator]'s tile: eight pips that light with
/// [progress] while dragged and chase round while refreshing.
///
/// {@category Containers}
class PixelRefreshPips extends StatefulWidget {
  /// The tile in [mode] at [progress].
  const PixelRefreshPips({
    super.key,
    required this.mode,
    required this.progress,
    this.ramp,
    this.ink,
  });

  /// Where the pull stands.
  final RawRefreshIndicatorMode mode;

  /// The pull as a share of its mark.
  final double progress;

  /// The tile's ramp; the surface's when null.
  final PixelRamp? ramp;

  /// The lit pips' colour; the link colour when null.
  final Color? ink;

  /// How many of the eight pips a pull at [progress] lights.
  static int litAt(double progress) =>
      (progress.clamp(0.0, 1.0) * 8).floor().clamp(0, 8);

  @override
  State<PixelRefreshPips> createState() => _PixelRefreshPipsState();
}

class _PixelRefreshPipsState extends State<PixelRefreshPips>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: PixelMotion.standard.frames(8),
  );

  bool get _spins => widget.mode == RawRefreshIndicatorMode.refresh;

  void _sync() {
    if (_spins && !PixelMotion.reducedIn(context)) {
      if (!_turn.isAnimating) _turn.repeat();
    } else {
      _turn.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PixelRefreshPips oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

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
    final ink = widget.ink ?? c.linkText;
    return PixelPaint(
      size: (20, 20),
      repaint: _turn,
      painter: (canvas) {
        canvas.window(
          colors: c,
          effects: theme.effects,
          ramp: widget.ramp,
          corner: PixelCorners.medium,
          raised: false,
        );
        final head = (_turn.value * 8).floor() % 8;
        final lit = switch (widget.mode) {
          RawRefreshIndicatorMode.inactive => 0,
          RawRefreshIndicatorMode.drag => PixelRefreshPips.litAt(
            widget.progress,
          ),
          _ => 8,
        };
        for (final (i, (x, y)) in _at.indexed) {
          final on = _spins && _turn.isAnimating ? (i - head) % 8 < 3 : i < lit;
          canvas.rect(x, y, 2, 2, on ? ink : c.textFaint);
        }
      },
    );
  }
}

/// The heading over a section of a page or a list: small words in the
/// quiet ink over a dotted rule, a key or a count at its end.
///
/// ```dart
/// PixelSectionHeader(Text('Today'))
/// ```
///
/// {@category Containers}
class PixelSectionHeader extends StatelessWidget {
  /// A heading reading [text].
  const PixelSectionHeader(
    this.text, {
    super.key,
    this.trailing,
    this.ruled = true,
    this.style,
  });

  /// The heading: usually a [Text].
  final Widget text;

  /// A text key or a count at its end.
  final Widget? trailing;

  /// Whether a dotted rule runs under it.
  final bool ruled;

  /// Overrides, over [PixelThemeData.sectionHeaderStyle]: the words
  /// (`foregroundColor`, `textStyle`), the rule (`sideColor`) and the room
  /// round them (`padding`).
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
    return Column(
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
  }
}

/// A group of rows under one heading: the rows in a sunk well, a dotted
/// rule between them, a note under the group.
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
  /// The rows [children] under [header].
  const PixelListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows: usually [PixelListTile]s.
  final List<Widget> children;

  /// The group's name, over it.
  final Widget? header;

  /// A note under the group.
  final Widget? footer;

  /// Overrides, over [PixelThemeData.sectionHeaderStyle]: the heading's and
  /// the note's words (`foregroundColor`, `textStyle`) and the rules
  /// between the rows (`sideColor`).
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
            effects: theme.effects,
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
