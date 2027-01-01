/// Keycap's sections that open and close, tables, scroll area, split view,
/// carousel, reorderable list, swipe actions, refresh, tree and timeline.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'localizations.dart';
import 'parts/backlight.dart';
import 'choices.dart';
import 'feedback.dart';
import 'parts/small_key.dart';
import 'parts/spring_value.dart';
import 'theme.dart';
import 'wayfinding.dart';

// The ui_core types these parts' APIs take, through the look's barrel.
export 'package:ui_core/ui_core.dart'
    show
        RawDataTableSelection,
        RawSortDirection,
        RawDataColumn,
        RawDataTableController;
export 'package:ui_core/ui_core.dart' show RawSwipeAction;
export 'package:ui_core/ui_core.dart' show RawTreeController;

/// The background of a row in its [states].
Color _rowFloor(
  BuildContext context,
  KeycapColors c,
  Set<WidgetState> states, {
  bool selected = false,
}) {
  final page = KeycapWell.isPage(context);
  if (states.contains(WidgetState.pressed)) {
    return (page || c.brightness == Brightness.dark)
        ? c.pagePressed
        : c.wellPressed;
  }
  if (selected) {
    if (page) return c.pageSelected;
    return Color.lerp(
      c.well,
      c.modifier.top,
      c.brightness == Brightness.light ? 0.45 : 0.9,
    )!;
  }
  return (page ? c.page : c.well).withValues(alpha: 0);
}

/// The background of a row in the colour [floor], with a light while it has the
/// keyboard focus.
Decoration _rowBand(
  KeycapColors c,
  Set<WidgetState> states,
  Color floor, [
  OutlinedBorder? shape,
]) {
  final light = keycapFocusLight(c)
      .withValues(alpha: states.contains(WidgetState.focused) ? 1 : 0);
  // In a well the style shapes, a row's floor runs concentric with it.
  return KeycapLitFloor(
    color: floor,
    light: light,
    shape: shape,
    borderRadius: shape == null
        ? BorderRadius.circular(KeycapMetrics.smallKeyRadius)
        : BorderRadius.zero,
  );
}

/// An arrow that turns from pointing to the end ([turn] 0) to pointing down
/// ([turn] 1).
class _Hinge extends StatelessWidget {
  const _Hinge({required this.turn, required this.color});

  final double turn;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.rotate(
      angle: (rtl ? -1 : 1) * turn * math.pi / 2,
      child: keycapGlyph(context, RawGlyph.chevronEnd, size: 18, color: color),
    );
  }
}

/// A section that opens and closes with a press on its title. In a
/// [KeycapAccordion] it is one of its sections, named by its [value].
///
/// ```dart
/// KeycapDisclosure(title: const Text('Advanced export'), child: options)
/// ```
class KeycapDisclosure extends StatefulWidget {
  /// A section with [title] and [child].
  const KeycapDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.semanticLabel,
    this.expanded,
    this.onExpansionChanged,
    this.initiallyExpanded = false,
    this.style,
    this.value,
    this.headingLevel,
  });

  /// What stands for it in a [KeycapAccordion]. If null, it keeps by itself
  /// whether it is open.
  final Object? value;

  /// The level of the title as a heading, from 1 to 6, for a screen reader.
  /// Null uses that of the [KeycapAccordion]; without one the title isn't a
  /// heading.
  final int? headingLevel;

  /// The style; it overrides [KeycapThemeData.disclosureStyle].
  /// `foregroundColor` and `textStyle` are for the title, and `padding` for the
  /// space round the content.
  ///
  /// Doesn't use `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The title, usually a [Text].
  final Widget title;

  /// A second text below the title.
  final Widget? subtitle;

  /// The name for a screen reader; null uses the text of [title].
  final String? semanticLabel;

  /// The content shown while it is open.
  final Widget child;

  /// Whether it is open, if you keep the state yourself; null lets it keep its
  /// own.
  final bool? expanded;

  /// Called when it opens or closes.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it is open at first, if you don't give [expanded].
  final bool initiallyExpanded;

  @override
  State<KeycapDisclosure> createState() => _KeycapDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _KeycapDisclosureState extends State<KeycapDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.disclosureStyle], const {});
    final ink = layered.foregroundColor;
    final outline = keycapStyledOutline(theme, layered);
    final band = outline == null
        ? null
        : keycapInset(outline, const EdgeInsets.all(KeycapSpacing.hairline));
    final section = _KeycapAccordionScope.maybeOf(context);
    final words = widget.semanticLabel ?? keycapTextOf(widget.title);
    return RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: section != null || widget.headingLevel != null,
      headingLevel: widget.headingLevel ?? section?.headingLevel,
      regionLabel: words,
      // What opens keeps its state while shut, as it always has.
      maintainState: true,
      motion: theme.motion.panel,
      layoutBuilder: (context, header, body) => KeycapWell(
        page: true,
        backgroundColor: layered.backgroundColor,
        style: keycapWellStyle(layered),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [header, ?body],
        ),
      ),
      headerBuilder: (context, details) => RawButton(
        onPressed: details.toggle,
        semanticLabel: words,
        excludeSemantics: words != null,
        builder: (context, states, _) => KeycapSpringColor(
          color: _rowFloor(context, c, states),
          darken: KeycapTheme.of(context).motion.press,
          lighten: KeycapTheme.of(context).motion.colour,
          builder: (context, floor, child) => Container(
            margin: const EdgeInsets.all(KeycapSpacing.hairline),
            decoration: _rowBand(c, states, floor, band),
            child: child,
          ),
          child: ConstrainedBox(
            constraints: keycapConstraints(
              layered,
              minHeight: theme.controlHeight + 4,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.regular - 2,
                vertical: KeycapSpacing.small,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        keycapText(
                          widget.title,
                          style: theme.textTheme.body
                              .merge(layered.textStyle)
                              .copyWith(
                                color: ink ?? c.text,
                                fontWeight:
                                    layered.textStyle?.fontWeight ??
                                    FontWeight.w500,
                              ),
                        ),
                        if (widget.subtitle != null)
                          keycapText(
                            widget.subtitle!,
                            style: theme.textTheme.secondary,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: KeycapSpacing.medium),
                  AnimatedBuilder(
                    animation: details.animation,
                    builder: (context, _) => _Hinge(
                      turn: details.animation.value,
                      color: ink ?? c.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bodyBuilder: (context, details) => AnimatedBuilder(
        animation: details.animation,
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.fromLTRB(
                KeycapSpacing.regular,
                KeycapSpacing.tight,
                KeycapSpacing.regular,
                KeycapSpacing.regular,
              ),
          child: widget.child,
        ),
        builder: (context, child) {
          final v = details.animation.value;
          return ClipRect(
            child: Align(
              alignment: AlignmentDirectional.topStart,
              heightFactor: v.clamp(0.0, 1.0),
              child: Opacity(opacity: v.clamp(0.0, 1.0), child: child),
            ),
          );
        },
      ),
    );
  }
}

/// Sections that open and close, several at once or, if [multiple] is false,
/// one at a time.
///
/// Give each [KeycapDisclosure] a `value`. The accordion keeps which ones are
/// open, unless you set [expanded]. The up and down arrow keys, Home and End
/// move between the titles.
///
/// ```dart
/// KeycapAccordion<String>(multiple: false, children: const [KeycapDisclosure(value: 'export', title: Text('Export'), child: Text('PNG at 2x')), KeycapDisclosure(value: 'share', title: Text('Share'), child: Text('Anyone with the link'))])
/// ```
class KeycapAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [KeycapDisclosure]s.
  const KeycapAccordion({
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
    child: _KeycapAccordionScope(
      headingLevel: headingLevel,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: KeycapMetrics.keyGap,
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

// Tells a KeycapDisclosure it is a section of a KeycapAccordion: a heading,
// at the accordion's level.
class _KeycapAccordionScope extends InheritedWidget {
  const _KeycapAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _KeycapAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_KeycapAccordionScope>();

  @override
  bool updateShouldNotify(_KeycapAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A column of a [KeycapTable].
@immutable
class KeycapTableColumn {
  /// A column with [label].
  const KeycapTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// The label above the column. A [Text] is shown in capital letters.
  final Widget label;

  /// Whether it holds numbers, which are then at the end of the column.
  final bool numeric;

  /// Its share of the width.
  final int flex;
}

Widget _heading(BuildContext context, Widget label, {bool numeric = false}) {
  final theme = KeycapTheme.of(context);
  return keycapText(
    keycapCaps(label, locale: Localizations.maybeLocaleOf(context)),
    textAlign: numeric ? TextAlign.end : TextAlign.start,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: theme.textTheme.legend.copyWith(color: theme.colors.textMuted),
  );
}

Widget _cell(
  BuildContext context,
  Widget text, {
  bool numeric = false,
  TextStyle? style,
}) {
  final theme = KeycapTheme.of(context);
  return keycapText(
    text,
    textAlign: numeric ? TextAlign.end : TextAlign.start,
    style: theme.textTheme.body
        .merge(style)
        .copyWith(
          color: style?.color ?? theme.colors.text,
          fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
        ),
  );
}

/// A simple table. For one whose rows can be sorted and selected, use
/// [KeycapDataTable].
///
/// ```dart
/// KeycapTable(columns: const [KeycapTableColumn(Text('Folder')), KeycapTableColumn(Text('Notes'), numeric: true)], rows: const [[Text('Garden'), Text('12')], [Text('Work'), Text('40')]])
/// ```
class KeycapTable extends StatelessWidget {
  /// A table with [columns] and [rows].
  const KeycapTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// The columns, in order.
  final List<KeycapTableColumn> columns;

  /// The rows, each with a widget for every column.
  final List<List<Widget>> rows;

  /// The style; it overrides [KeycapThemeData.tableStyle]. It is for the
  /// recessed area round the table.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: KeycapSpacing.small,
          vertical: KeycapSpacing.medium,
        );
    return KeycapWell(
      page: true,
      backgroundColor: layered.backgroundColor,
      style: keycapWellStyle(layered),
      padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.small),
      child: Table(
        columnWidths: {
          for (final (i, col) in columns.indexed)
            i: FlexColumnWidth(col.flex.toDouble()),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          TableRow(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.edge)),
            ),
            children: [
              for (final col in columns)
                Padding(
                  padding: pad,
                  child: Semantics(
                    header: true,
                    child: _heading(context, col.label, numeric: col.numeric),
                  ),
                ),
            ],
          ),
          for (final (r, row) in rows.indexed)
            TableRow(
              decoration: BoxDecoration(
                border: r == rows.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.hairline)),
              ),
              children: [
                for (final (i, col) in columns.indexed)
                  Padding(
                    padding: pad,
                    child: _cell(
                      context,
                      i < row.length ? row[i] : const SizedBox.shrink(),
                      numeric: col.numeric,
                      style: layered.textStyle,
                    ),
                  ),
              ],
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

class _SortPainter extends CustomPainter {
  _SortPainter({required this.up, required this.down});

  final Color up;
  final Color down;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.2, h * 0.42)
          ..lineTo(w * 0.5, h * 0.12)
          ..lineTo(w * 0.8, h * 0.42)
          ..close(),
        Paint()..color = up,
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.2, h * 0.58)
          ..lineTo(w * 0.5, h * 0.88)
          ..lineTo(w * 0.8, h * 0.58)
          ..close(),
        Paint()..color = down,
      );
  }

  @override
  bool shouldRepaint(_SortPainter old) => old.up != up || old.down != down;
}

/// A table whose rows can be sorted, selected and shown in pages. A press on
/// the name of a column sorts by it, and with [detailBuilder] a row opens to
/// show more below it.
///
/// ```dart
/// KeycapDataTable<String>(controller: table, cellText: (title, column) => column.id == 'title' ? title : '${title.length}')
/// ```
class KeycapDataTable<R> extends StatelessWidget {
  /// A table with the rows of [controller].
  const KeycapDataTable({
    super.key,
    required this.controller,
    required this.cellText,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.rowLabel,
    this.style,
  });

  /// The rows and columns, with their sorting, selection and page.
  final RawDataTableController<R> controller;

  /// Returns the text of a cell.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// Builds more content for a row, which an arrow at its start opens below it.
  /// Null for a row without more.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be selected.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be
  /// selected.
  final ValueChanged<R>? onActivate;

  /// Returns the name of a row, for a screen reader on its checkbox.
  final String Function(R row)? rowLabel;

  /// The style; it overrides [KeycapThemeData.tableStyle]. It is for the
  /// recessed area round the table.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  static const double _box = 48;
  static const double _opener = 40;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.tableStyle], const {});
    final outline = keycapStyledOutline(theme, layered);
    final band = outline == null
        ? null
        : keycapInset(outline, const EdgeInsets.all(KeycapSpacing.tight));
    final cellPad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.symmetric(
          horizontal: KeycapSpacing.small,
          vertical: KeycapSpacing.medium,
        );
    final opens = detailBuilder != null;
    Widget cells(List<Widget> cells, {Widget? lead, Widget? opener}) => Row(
      children: [
        if (opens) SizedBox(width: _opener, child: opener),
        if (selectable) SizedBox(width: _box, child: lead),
        for (final cell in cells) Expanded(child: cell),
      ],
    );
    return KeycapWell(
      page: true,
      backgroundColor: layered.backgroundColor,
      style: keycapWellStyle(layered),
      padding: const EdgeInsets.all(KeycapSpacing.tight),
      child: _Roomy(
        least: opens
            ? controller.columns.length *
                      (MediaQuery.textScalerOf(context).scale(60) +
                          cellPad.horizontal) +
                  _opener +
                  (selectable ? _box : 0)
            : null,
        builder: (view) => RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          detailBuilder: detailBuilder,
          viewportWidth: view,
          motion: theme.motion.panel,
          // Sunk under its row, as a well in the page.
          detailRowBuilder: (context, row, detail, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(KeycapSpacing.tight),
                child: KeycapWell(
                  radius: BorderRadius.circular(theme.radius(RawCorner.small)),
                  padding: const EdgeInsetsDirectional.only(
                    // In line with the first cell's words.
                    start: _opener - KeycapSpacing.tight + KeycapSpacing.small,
                    end: KeycapSpacing.regular,
                    top: KeycapSpacing.medium,
                    bottom: KeycapSpacing.medium,
                  ),
                  child: keycapText(
                    detail,
                    style: theme.textTheme.secondary.copyWith(color: c.text),
                  ),
                ),
              ),
            ),
          ),
          headerRowBuilder: (context, header) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final page = controller.pageSelection;
              return Container(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.edge)),
                ),
                padding: const EdgeInsets.only(bottom: KeycapSpacing.tight),
                child: cells(
                  header,
                  lead: Center(
                    child: KeycapCheckbox(
                      value: switch (page) {
                        RawDataTableSelection.none => false,
                        RawDataTableSelection.some => null,
                        RawDataTableSelection.all => true,
                      },
                      tristate: true,
                      semanticLabel: _english(context)
                          ? 'Select every row on the page'
                          : RawWidgetsLocalizations.of(context)
                                .selectAllButtonLabel,
                      onChanged: (_) => controller.togglePage(),
                    ),
                  ),
                ),
              );
            },
          ),
          headerBuilder: (context, column, sort, states) {
            final legend = Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: KeycapSpacing.small,
              ),
              child: _heading(
                context,
                keycapEntryLabel(column.label, column.labelWidget),
                numeric: column.numeric,
              ),
            );
            if (!column.sortable) return legend;
            return SizedBox(
              height: theme.controlHeight - KeycapSpacing.tight,
              child: DecoratedBox(
                decoration: _rowBand(
                  c,
                  states,
                  _rowFloor(context, c, states),
                  band,
                ),
                child: Row(
                  mainAxisAlignment: column.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Flexible(child: legend),
                    CustomPaint(
                      size: const Size(10, 14),
                      painter: _SortPainter(
                        up: sort == RawSortDirection.ascending
                            ? c.accentText
                            : c.textDisabled.withValues(alpha: 0.5),
                        down: sort == RawSortDirection.descending
                            ? c.accentText
                            : c.textDisabled.withValues(alpha: 0.5),
                      ),
                    ),
                    const SizedBox(width: KeycapSpacing.tight),
                  ],
                ),
              ),
            );
          },
          cellBuilder: (context, row, column) => Padding(
            padding: cellPad,
            child: _cell(
              context,
              Text(cellText(row, column)),
              numeric: column.numeric,
              style: layered.textStyle,
            ),
          ),
          rowBuilder: (context, row, rowCells) => Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.hairline)),
            ),
            child: KeycapSpringColor(
              color: _rowFloor(context, c, row.states, selected: row.selected),
              darken: KeycapTheme.of(context).motion.press,
              lighten: KeycapTheme.of(context).motion.colour,
              builder: (context, floor, child) => DecoratedBox(
                decoration: _rowBand(c, row.states, floor, band),
                child: child,
              ),
              child: keycapSized(
                layered,
                cells(
                  rowCells,
                  opener: _open(context, row),
                  lead: Center(
                    child: KeycapCheckbox(
                      value: row.selected,
                      semanticLabel: KeycapLocalizations.of(context)
                          .selectRowLabel(rowLabel?.call(row.row)),
                      onChanged: (_) => row.toggle(),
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

  // The chevron a press opens the row by; a row with nothing inside keeps its room.
  // The row itself says whether it is open.
  Widget? _open(BuildContext context, RawDataRowDetails<R> row) =>
      switch (row.toggleExpanded) {
        null => null,
        final toggle => ExcludeSemantics(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: toggle,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: SizedBox(
                height: 36,
                child: Center(
                  child: keycapGlyph(
                    context,
                    row.isExpanded ? RawGlyph.expand : RawGlyph.chevronEnd,
                    size: 18,
                    color: KeycapTheme.of(context).colors.textMuted,
                  ),
                ),
              ),
            ),
          ),
        ),
      };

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

// A table whose rows open: where large text on a phone leaves a column no room
// for a word, it scrolls sideways, what is inside a row staying in view.
class _Roomy extends StatelessWidget {
  const _Roomy({required this.least, required this.builder});

  // The narrowest it is laid out; null: as wide as it is given.
  final double? least;
  final Widget Function(double? view) builder;

  @override
  Widget build(BuildContext context) {
    final least = this.least;
    if (least == null) return builder(null);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= least
          ? builder(null)
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(width: least, child: builder(box.maxWidth)),
            ),
    );
  }
}

/// A scrolling area with a scroll bar, which shows while the area scrolls or a
/// mouse is over it. The arrow keys, Page Up and Page Down scroll it too.
///
/// ```dart
/// KeycapScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: body))
/// ```
class KeycapScrollArea extends StatelessWidget {
  /// A scroll area round [child], which scrolls with [controller].
  const KeycapScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.scrollAreaStyle]. It is for the
  /// scroll bar.
  ///
  /// Doesn't use `minimumSize`, `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  /// The scroll controller. Give the same one to [child], and dispose it
  /// yourself.
  final ScrollController controller;

  /// The scrolling widget.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    // The slot and its cap sit the style's padding in from the bar's edge.
    final inset =
        RawStyleOf([
          style,
          theme.scrollAreaStyle,
        ], const {}).padding(Directionality.of(context)) ??
        const EdgeInsets.all(KeycapSpacing.hairline);
    return RawScrollArea(
      controller: controller,
      axis: axis,
      thickness: 10,
      semanticLabel: semanticLabel,
      trackBuilder: (context, thumb) => AnimatedOpacity(
        opacity: thumb.visible ? 1 : 0,
        duration: const Duration(milliseconds: 160),
        child: Padding(
          padding: inset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: c.well,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, thumb) {
        final face = RawStyleOf([style, theme.scrollAreaStyle], thumb.states)
            .on(
              keycapKeyDecoration(
                theme,
                KeycapKind.alpha,
                thumb.states,
                radius: 3,
              ),
              theme.shapeScheme.corners,
              RawCorner.extraSmall,
            );
        return AnimatedOpacity(
          opacity: thumb.visible ? 1 : 0,
          duration: const Duration(milliseconds: 160),
          child: Padding(
            padding: inset,
            child: KeycapCap(
              decoration: face,
              walls: (side: 1, back: 0.5, front: 2),
              seated: false,
            ),
          ),
        );
      },
      // The keyboard's focus: the backlight under the area's foot.
      frameBuilder: (context, states, area) => KeycapLit(
        lit: states.contains(WidgetState.focused),
        radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall)),
        child: area,
      ),
      // Its slot and cap are the view's one bar: the app's scroll behaviour
      // draws none of its own over it on a desktop.
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Axis>('axis', axis));
  }
}

/// Two panes with a line between them that can be dragged to change their
/// sizes. The arrow keys move it too.
///
/// ```dart
/// KeycapSplitView(first: notesList, second: editor, initialFraction: 0.36)
/// ```
class KeycapSplitView extends StatelessWidget {
  /// [first] and [second] side by side, or one above the other.
  const KeycapSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.4,
    this.onChanged,
    this.minFirst = 200,
    this.minSecond = 280,
    this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.splitViewStyle]. It is for the
  /// handle, and `foregroundColor` is for the line.
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `motion`.
  final KeycapStyle? style;

  /// The pane at the start, or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Whether they are side by side ([Axis.horizontal]) or one above the other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1; null keeps it inside.
  final double? fraction;

  /// The share of the space that the first pane has at first, from 0 to 1.
  final double initialFraction;

  /// Called with the new share of the first pane while the line moves.
  final ValueChanged<double>? onChanged;

  /// The smallest width of the first pane, or its smallest height.
  final double minFirst;

  /// The smallest width of the second pane, or its smallest height.
  final double minSecond;

  /// The name of the line for a screen reader; null uses a text in the user's
  /// language.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      dividerThickness: 12,
      hitExtent: 16,
      semanticLabel:
          semanticLabel ??
          RawWidgetsLocalizations.of(context).splitViewHandleLabel,
      dividerBuilder: (context, states, axis) {
        final across = axis == Axis.horizontal;
        final held =
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.dragged);
        final handleStates = {...states, if (held) WidgetState.pressed};
        final layered = RawStyleOf([style, theme.splitViewStyle], handleStates);
        final face = layered.on(
          keycapKeyDecoration(theme, KeycapKind.alpha, handleStates, radius: 4),
          theme.shapeScheme.corners,
          RawCorner.extraSmall,
        );
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: across ? 1 : double.infinity,
              height: across ? double.infinity : 1,
              child: ColoredBox(color: layered.foregroundColor ?? c.edge),
            ),
            SizedBox.fromSize(
              size: keycapControlSize(
                layered,
                across ? const Size(10, 36) : const Size(36, 10),
              ),
              child: AnimatedKeycapCap(
                motion: layered.motion,
                decoration: face,
                walls: (side: 1.5, back: 1, front: 2.5),
                seated: false,
                child: const SizedBox.expand(),
              ),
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
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null));
  }
}

/// Slides shown one at a time, with buttons for the previous and the next one
/// and a dot for each. A swipe moves it too.
///
/// ```dart
/// KeycapCarousel(itemCount: 3, itemBuilder: (context, i) => KeycapMedia(image: tipImages[i], semanticLabel: tips[i]))
/// ```
class KeycapCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides.
  const KeycapCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 200,
    this.loop = false,
    this.controller,
    this.onPageChanged,
    this.semanticLabel,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.carouselStyle]. It is for the
  /// recessed area round the slides.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `textStyle`, `depth` and
  /// `shadows`.
  final KeycapStyle? style;

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The height.
  final double height;

  /// Whether the first slide follows the last.
  final bool loop;

  /// Moves the carousel from outside, as a [PageController] does with a
  /// [PageView], and tells which slide is shown. You create it and dispose it.
  ///
  /// ```dart
  /// KeycapCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with the index of the slide that comes into view.
  final ValueChanged<int>? onPageChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.carouselStyle], const {});
    const inset = KeycapSpacing.tight;
    final direction = Directionality.of(context);
    final pad = layered.padding(direction) ?? const EdgeInsets.all(inset);
    // The slide's clip runs concentric with the well it sits in.
    final outline = keycapStyledOutline(theme, layered);
    final tall = keycapControlSize(layered, Size(0, height)).height;
    return RawCarousel(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      loop: loop,
      onPageChanged: onPageChanged,
      controller: controller,
      semanticLabel: semanticLabel,
      layoutBuilder: (context, viewport, controls) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          keycapSized(
            layered,
            SizedBox(
              height: tall,
              child: KeycapWell(
                borderColor: controls.focused ? keycapFocusLight(c) : null,
                backgroundColor: layered.backgroundColor,
                style: keycapWellStyle(layered),
                padding: pad,
                child: outline == null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(
                          math.max(
                            0.0,
                            KeycapTheme.of(context).radius(RawCorner.medium) -
                                pad.resolve(direction).top,
                          ),
                        ),
                        child: viewport,
                      )
                    : ClipPath(
                        clipper: ShapeBorderClipper(
                          shape: keycapInset(outline, pad),
                          textDirection: direction,
                        ),
                        child: viewport,
                      ),
              ),
            ),
          ),
          const SizedBox(height: KeycapSpacing.small),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KeycapSmallKey(
                icon: keycapGlyph(context, RawGlyph.chevronStart),
                semanticLabel: _english(context)
                    ? 'Previous slide'
                    : RawWidgetsLocalizations.of(context).previousPageTooltip,
                onPressed: controls.previous,
                side: 40,
              ),
              const SizedBox(width: KeycapSpacing.small),
              KeycapPageDots(
                pageCount: math.max(controls.count, 1),
                page: controls.page.clamp(0, math.max(controls.count - 1, 0)),
                onPageChanged: controls.goToPage,
              ),
              const SizedBox(width: KeycapSpacing.small),
              KeycapSmallKey(
                icon: keycapGlyph(context, RawGlyph.chevronEnd),
                semanticLabel: _english(context)
                    ? 'Next slide'
                    : RawWidgetsLocalizations.of(context).nextPageTooltip,
                onPressed: controls.next,
                side: 40,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RawCarouselController>(
        'controller',
        controller,
        defaultValue: null,
      ),
    );
    properties.add(IntProperty('itemCount', itemCount));
  }
}

class _Grip extends StatelessWidget {
  const _Grip({this.focused = false});

  // Whether the keyboard's focus is on it and shows.
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    // A finger's floor square on every input, so a row keeps one height.
    final side = RawTapTargets.of(context).touch;
    return MouseRegion(
      cursor: SystemMouseCursors.grab,
      child: SizedBox(
        width: side.width,
        height: side.height,
        // The keyboard's focus: the backlight under the grip's glyph.
        child: KeycapLit(
          lit: focused,
          light: KeycapLight.legend,
          inset: EdgeInsets.symmetric(
            horizontal: (side.width - 22) / 2,
            vertical: (side.height - 22) / 2,
          ),
          child: Center(
            child: keycapGlyph(
              context,
              RawGlyph.dragHandle,
              size: 18,
              color: c.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// A list whose rows can be moved, each with a handle. A long press on a row
/// moves it too, and so do the arrow keys.
///
/// ```dart
/// KeycapReorderableList<String>(items: folders, title: (f) => f, onReorder: (from, to) => setState(() => move(from, to)))
/// ```
class KeycapReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const KeycapReorderableList({
    super.key,
    required this.items,
    required this.title,
    required this.onReorder,
    this.subtitle,
    this.itemBuilder,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.reorderableListStyle].
  /// `sideColor` is for the lines between the rows, and `foregroundColor` and
  /// `textStyle` for their text.
  ///
  /// Doesn't use `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The rows, in order.
  final List<T> items;

  /// Returns the text of a row.
  final String Function(T item) title;

  /// Builds the content of a row in place of [title] and [subtitle]. A screen
  /// reader still reads [title].
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Returns a second text below the first one; null shows none.
  final String? Function(T item)? subtitle;

  /// Called with the old and the new index of a row that was moved.
  final void Function(int oldIndex, int newIndex) onReorder;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.reorderableListStyle], const {});
    final words = theme.textTheme.body
        .merge(layered.textStyle)
        .copyWith(color: layered.foregroundColor ?? c.text);
    return KeycapWell(
      page: true,
      backgroundColor: layered.backgroundColor,
      style: keycapWellStyle(layered),
      child: RawReorderableList<T>(
        items: items,
        onReorder: onReorder,
        labelOf: title,
        shrinkWrap: true,
        proxyDecorator: (child, index, animation) => AnimatedBuilder(
          animation: animation,
          builder: (context, child) => KeycapPanel(
            radius: BorderRadius.circular(theme.radius(RawCorner.extraSmall)),
            elevated: animation.value > 0.05,
            child: child!,
          ),
          child: child,
        ),
        itemBuilder: (context, item, reorder) {
          final sub = subtitle?.call(item);
          return Container(
            decoration: BoxDecoration(
              border: reorder.index == reorder.count - 1
                  ? null
                  : Border(
                      bottom: BorderSide(
                        color: layered.sideColor ?? c.hairline,
                      ),
                    ),
            ),
            constraints: keycapConstraints(
              layered,
              minHeight: theme.controlHeight + 8,
            ),
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsetsDirectional.only(start: KeycapSpacing.regular),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (itemBuilder case final build?)
                        keycapText(build(context, item), style: words)
                      else ...[
                        Text(title(item), style: words),
                        if (sub != null)
                          Text(sub, style: theme.textTheme.secondary),
                      ],
                    ],
                  ),
                ),
                reorder.buildHandle(
                  (context, states, _) =>
                      _Grip(focused: states.contains(WidgetState.focused)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

/// A row that shows actions when it is swiped. A swipe all the way runs the
/// first action. A screen reader has the actions too.
///
/// ```dart
/// KeycapSwipeActions(endActions: [RawSwipeAction(label: 'Delete', isDestructiveAction: true, onPressed: delete)], child: row)
/// ```
class KeycapSwipeActions extends StatelessWidget {
  /// [child] with [startActions] and [endActions] behind it.
  const KeycapSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.swipeActionsStyle]. It is for the
  /// actions. Uses only `backgroundColor`, `foregroundColor`, `side`, `shape`,
  /// `borderRadius`, `corners` and `textStyle`.
  final KeycapStyle? style;

  /// The row, such as a `KeycapListTile`.
  final Widget child;

  /// The actions that a swipe towards the end shows.
  final List<RawSwipeAction> startActions;

  /// The actions that a swipe towards the start shows.
  final List<RawSwipeAction> endActions;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionExtent: _SwipedWords.width,
      actionBuilder: (context, action, details) {
        final cap = action.isDestructiveAction ? c.danger : c.modifier;
        final pressed = details.states.contains(WidgetState.pressed);
        final s = RawStyleOf(
          [style, theme.swipeActionsStyle],
          {
            ...details.states,
            if (action.isDestructiveAction) WidgetState.error,
          },
        );
        final top = s.backgroundColor;
        final colour = top == null
            ? (pressed ? cap.wall : cap.top)
            : (pressed ? Color.lerp(top, const Color(0xFF000000), 0.12)! : top);
        final focused = details.states.contains(WidgetState.focused);
        final outline = keycapStyledOutline(theme, s, RawCorner.extraSmall);
        final side = s.side;
        // The keyboard's focus: the action's own face lit along its front.
        return DecoratedBox(
          decoration: KeycapLitFloor(
            color: colour,
            light: cap.legend.withValues(alpha: focused ? 0.7 : 0),
            shape: outline == null && side == null
                ? null
                : (outline ?? const RoundedRectangleBorder()).copyWith(
                    side: side,
                  ),
          ),
          child: _SwipedWords(
            child: keycapEntryLabel(
              action.label,
              action.labelWidget,
              style: theme.textTheme.label
                  .merge(s.textStyle)
                  .copyWith(
                    color: s.foregroundColor ?? cap.legend,
                    fontWeight: details.armed
                        ? FontWeight.w700
                        : s.textStyle?.fontWeight,
                  ),
            ),
          ),
        );
      },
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

/// The words of an action behind a row. They have the place they will have when
/// the row is open, and the row uncovers them: in the room that shows they would
/// be broken letter by letter. Words too long for it are set smaller.
class _SwipedWords extends StatelessWidget {
  const _SwipedWords({required this.child});

  /// The width of an action.
  static const double width = 88;

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: OverflowBox(
      minWidth: width,
      maxWidth: width,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: KeycapSpacing.tight),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}

/// Refreshes a list when it is pulled down. A ring shows how far, and turns
/// while [onRefresh] runs.
///
/// ```dart
/// KeycapRefresh(onRefresh: sync, child: ListView(children: rows))
/// ```
class KeycapRefresh extends StatelessWidget {
  /// [child], refreshed by [onRefresh].
  const KeycapRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// The style; it overrides [KeycapThemeData.refreshStyle]. It is for the
  /// small surface behind the ring, and `foregroundColor` is for the ring.
  ///
  /// Doesn't use `padding` and `textStyle`.
  final KeycapStyle? style;

  /// Refreshes the content; the ring turns until the Future completes.
  final Future<void> Function() onRefresh;

  /// The scrolling widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) {
        final mode = details.mode;
        if (mode == RawRefreshIndicatorMode.inactive) {
          return const SizedBox.shrink();
        }
        final turning =
            mode == RawRefreshIndicatorMode.refresh ||
            mode == RawRefreshIndicatorMode.done;
        final layered = RawStyleOf([style, theme.refreshStyle], const {});
        final face = layered.on(
          keycapKeyDecoration(theme, KeycapKind.alpha, const {}),
          theme.shapeScheme.corners,
        );
        final cap = keycapControlSize(layered, const Size.square(40));
        // It grows with the pull, whole: in less than its height it would be
        // pressed flat.
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(KeycapSpacing.small),
              child: SizedBox.fromSize(
                size: cap,
                child: KeycapCap(
                  decoration: face,
                  walls: keycapWalls(theme, cap.height),
                  seated: false,
                  child: Center(
                    child: KeycapSpinner(
                      size: 22,
                      color: layered.foregroundColor,
                      value: turning ? null : details.progress.clamp(0.0, 1.0),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// A tree: rows that open to show the rows inside them. The arrow keys move
/// through it and open and close the rows, and Enter calls [onActivate].
///
/// ```dart
/// KeycapTree<String>(controller: tree, labelOf: (folder) => folder, onActivate: open)
/// ```
class KeycapTree<T extends Object> extends StatelessWidget {
  /// A tree over [controller].
  const KeycapTree({
    super.key,
    required this.controller,
    required this.labelOf,
    this.onActivate,
    this.semanticLabel,
    this.iconOf,
    this.itemBuilder,
    this.style,
  });

  /// The rows, and which are open and selected.
  final RawTreeController<T> controller;

  /// Returns the text of a row.
  final String Function(T node) labelOf;

  /// Called with a row on Enter, or when a row with nothing inside is pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The icon of a row.
  final Widget Function(T node, bool expanded)? iconOf;

  /// Builds the content of a row in place of the text from [labelOf]. A screen
  /// reader still reads that text.
  final Widget Function(BuildContext context, T node)? itemBuilder;

  /// The style; it overrides [KeycapThemeData.treeStyle]. `backgroundColor` is
  /// for the recessed area round the rows, and `foregroundColor` and
  /// `textStyle` for their text.
  ///
  /// Doesn't use `overlayColor` and `shadows`. Also uses `iconSize`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.treeStyle], const {});
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(KeycapSpacing.tight);
    final outline = keycapStyledOutline(theme, layered);
    final band = outline == null ? null : keycapInset(outline, pad);
    final rowHeight = keycapControlSize(
      layered,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          math.max(
            theme.controlHeight - KeycapSpacing.tight,
            theme.tapTargets.touch.height,
          ),
          theme.textTheme.body,
        ),
      ),
    ).height;
    return KeycapWell(
      page: true,
      backgroundColor: layered.backgroundColor,
      style: keycapWellStyle(layered),
      padding: pad,
      child: RawTree<T>(
        controller: controller,
        labelOf: labelOf,
        onActivate: onActivate,
        semanticLabel: semanticLabel,
        rowBuilder: (context, item) => KeycapSpringColor(
          color: _rowFloor(context, c, item.states, selected: item.selected),
          darken: KeycapTheme.of(context).motion.press,
          lighten: KeycapTheme.of(context).motion.colour,
          builder: (context, floor, child) => DecoratedBox(
            decoration: _rowBand(c, item.states, floor, band),
            child: child,
          ),
          // A row is a finger's target at least (40), and its disclosure a
          // 40 square, at every density; it grows with its words.
          child: SizedBox(
            height: rowHeight,
            child: Row(
              children: [
                SizedBox(width: item.row.depth * 20.0),
                SizedBox(
                  width: theme.tapTargets.touch.width,
                  child: item.hasChildren
                      ? GestureDetector(
                          onTap: item.toggle,
                          behavior: HitTestBehavior.opaque,
                          child: Center(
                            child: KeycapSpringValue(
                              value: item.expanded ? 1 : 0,
                              spring: KeycapTheme.of(context).motion.panel,
                              builder: (context, v, _) =>
                                  _Hinge(turn: v, color: c.textMuted),
                            ),
                          ),
                        )
                      : null,
                ),
                if (iconOf != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 18,
                      color: c.textMuted,
                    ),
                    child: iconOf!(item.row.node, item.expanded),
                  ),
                  const SizedBox(width: KeycapSpacing.small),
                ],
                Expanded(
                  child: RawCapCenter(
                    child: Builder(
                      builder: (context) {
                        final row = RawStyleOf(
                          [style, theme.treeStyle],
                          {
                            ...item.states,
                            if (item.selected) WidgetState.selected,
                          },
                        );
                        return keycapText(
                          itemBuilder?.call(context, item.row.node) ??
                              Text(labelOf(item.row.node)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body
                              .merge(row.textStyle)
                              .copyWith(
                                color:
                                    row.foregroundColor ??
                                    (item.selected ? c.latchedLegend : c.text),
                                fontWeight: item.selected
                                    ? FontWeight.w600
                                    : row.textStyle?.fontWeight,
                              ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: KeycapSpacing.medium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The state of a [KeycapTimelineEntry].
enum KeycapTimelineState {
  /// Done.
  done,

  /// Happening now.
  current,

  /// Still to come.
  upcoming,
}

/// One entry of a [KeycapTimeline].
@immutable
class KeycapTimelineEntry {
  /// An entry with [title].
  const KeycapTimelineEntry({
    required this.title,
    this.detail,
    this.time,
    this.state = KeycapTimelineState.done,
    this.semanticLabel,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// A second text below the title.
  final Widget? detail;

  /// The time, as text.
  final Widget? time;

  /// The name for a screen reader, which reads the [state] after it; null reads
  /// the texts.
  final String? semanticLabel;

  /// Whether it is done, current or still to come.
  final KeycapTimelineState state;

  /// A small widget in place of the dot, such as a `KeycapWorkMark`, 20 wide at
  /// the normal text size. A screen reader then reads the name of that widget
  /// and not the [state].
  final Widget? mark;
}

/// Events in order along a line, each with a dot, which is filled if it has
/// happened.
///
/// ```dart
/// KeycapTimeline(entries: const [KeycapTimelineEntry(title: Text('Created'), time: Text('9:02')), KeycapTimelineEntry(title: Text('Synced'), state: KeycapTimelineState.current)])
/// ```
class KeycapTimeline extends StatelessWidget {
  /// A timeline with [entries].
  const KeycapTimeline({super.key, required this.entries, this.style});

  /// The style; it overrides [KeycapThemeData.timelineStyle]. `backgroundColor`
  /// is for what is done, `sideColor` for the ring of the current entry, and
  /// `textStyle` for the titles.
  ///
  /// Doesn't use `foregroundColor`, `overlayColor`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The entries, in order.
  final List<KeycapTimelineEntry> entries;

  static const double _rail = 28;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final tab = layered.backgroundColor ?? c.accent.top;
    final mark = keycapControlSize(layered, const Size.square(22));
    final marked = MediaQuery.textScalerOf(context).scale(20);
    final rail = math.max(
      math.max(_rail, mark.width + 6),
      entries.any((e) => e.mark != null) ? marked + 8 : 0.0,
    );
    final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
    final well = keycapWellStyle(layered);
    Color lane(KeycapTimelineState s) =>
        s == KeycapTimelineState.upcoming ? c.well : tab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          _entrySemantics(
            e,
            [
              ?(e.semanticLabel ?? keycapTextOf(e.title)),
              if (e.semanticLabel == null) ...[
                ?keycapTextOf(e.detail),
                ?keycapTextOf(e.time),
              ],
              if (e.mark == null)
                switch (e.state) {
                  KeycapTimelineState.done => KeycapLocalizations.of(
                    context,
                  ).doneLabel,
                  KeycapTimelineState.current => KeycapLocalizations.of(
                    context,
                  ).underWayLabel,
                  KeycapTimelineState.upcoming => KeycapLocalizations.of(
                    context,
                  ).toComeLabel,
                },
            ].join(', '),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: rail,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        if (i < entries.length - 1)
                          Positioned(
                            top: e.mark == null
                                ? mark.height / 2 + 1
                                : marked + 2,
                            bottom: 0,
                            child: SizedBox(
                              width: 4,
                              child: ColoredBox(
                                color: lane(entries[i + 1].state),
                              ),
                            ),
                          ),
                        if (i > 0)
                          Positioned(
                            top: 0,
                            height: e.mark == null ? mark.height / 2 + 1 : 0,
                            child: SizedBox(
                              width: 4,
                              child: ColoredBox(color: lane(e.state)),
                            ),
                          ),
                        if (e.mark case final own?)
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: own,
                          )
                        else
                          SizedBox.fromSize(
                            size: mark,
                            child: switch (e.state) {
                              KeycapTimelineState.done => DecoratedBox(
                                decoration: outline == null
                                    ? BoxDecoration(
                                        color: tab,
                                        borderRadius: BorderRadius.circular(
                                          keycapSmallCorner(theme, mark.height),
                                        ),
                                      )
                                    : ShapeDecoration(
                                        color: tab,
                                        shape: outline,
                                      ),
                                child: keycapGlyph(
                                  context,
                                  RawGlyph.check,
                                  size: 14,
                                  color: c.accent.legend,
                                ),
                              ),
                              KeycapTimelineState.current => KeycapWell(
                                radius: BorderRadius.circular(
                                  keycapSmallCorner(theme, mark.height),
                                ),
                                style: well,
                                borderColor: layered.sideColor ?? c.accentText,
                              ),
                              KeycapTimelineState.upcoming => KeycapWell(
                                radius: BorderRadius.circular(
                                  keycapSmallCorner(theme, mark.height),
                                ),
                                style: well,
                              ),
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: KeycapSpacing.medium),
                  Expanded(
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          EdgeInsets.only(
                            bottom: i == entries.length - 1
                                ? 0
                                : KeycapSpacing.large,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _titleWithTime(
                            keycapText(
                              e.title,
                              style: theme.textTheme.body
                                  .merge(layered.textStyle)
                                  .copyWith(
                                    color:
                                        e.state == KeycapTimelineState.upcoming
                                        ? c.textMuted
                                        : c.text,
                                    fontWeight:
                                        e.state == KeycapTimelineState.current
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                  ),
                            ),
                            e.time == null
                                ? null
                                : keycapText(
                                    e.time!,
                                    style: theme.textTheme.figure,
                                  ),
                          ),
                          if (e.detail != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: KeycapSpacing.hairline,
                              ),
                              child: keycapText(
                                e.detail!,
                                style: theme.textTheme.secondary,
                              ),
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
    );
  }

  // One entry's words: composed for it, or its own with its mark's.
  static Widget _entrySemantics(
    KeycapTimelineEntry entry,
    String words,
    Widget child,
  ) => entry.mark == null || entry.semanticLabel != null
      ? Semantics(
          container: true,
          label: words,
          child: ExcludeSemantics(child: child),
        )
      : MergeSemantics(child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('entries', entries.length));
  }
}

// [title], and [time] at the end of its line, or under it where it doesn't fit.
Widget _titleWithTime(Widget title, Widget? time) => time == null
    ? title
    : _TitleTime(
        title: title,
        time: time,
        gap: KeycapSpacing.small,
        drop: KeycapSpacing.hairline,
      );

/// A title with its time at the end of its line, or below it where there is no
/// space.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The space between them side by side.
  final double gap;

  /// The space between them one above the other.
  final double drop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleTime(gap, drop, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderTitleTime renderObject) {
    renderObject
      ..gap = gap
      ..drop = drop
      ..direction = Directionality.of(context);
  }
}

class _TitleTimeSlot extends ContainerBoxParentData<RenderBox> {}

class _RenderTitleTime extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TitleTimeSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TitleTimeSlot> {
  _RenderTitleTime(this._gap, this._drop, this._direction);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _drop;
  set drop(double value) {
    if (value == _drop) return;
    _drop = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TitleTimeSlot) {
      child.parentData = _TitleTimeSlot();
    }
  }

  RenderBox get _first => firstChild!;
  RenderBox get _second => lastChild!;

  // Whether the second stands beside the first at [width]: while the first
  // keeps room there for its longest word.
  bool _beside(double width) =>
      _first.getMinIntrinsicWidth(double.infinity) +
          _gap +
          _second.getMaxIntrinsicWidth(double.infinity) <=
      width;

  @override
  double computeMinIntrinsicWidth(double height) => math.max(
    _first.getMinIntrinsicWidth(double.infinity),
    _second.getMinIntrinsicWidth(double.infinity),
  );

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _first.getMaxIntrinsicWidth(double.infinity) +
      _gap +
      _second.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _arrange(BoxConstraints(maxWidth: width), dry: true).size.height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _arrange(constraints, dry: true).size;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _arrange(constraints, dry: true, baselineOf: baseline).baseline;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToFirstActualBaseline(baseline);

  @override
  void performLayout() {
    size = _arrange(constraints, dry: false).size;
  }

  // The two at [constraints], laid out and placed, or, [dry], measured: beside,
  // the second at its own width and the first in the rest; else a line each,
  // at the start; with [baselineOf], the first's baseline from the top, dry.
  ({Size size, double? baseline}) _arrange(
    BoxConstraints constraints, {
    required bool dry,
    TextBaseline? baselineOf,
  }) {
    final baseline = baselineOf ?? TextBaseline.alphabetic;
    Size lay(RenderBox child, BoxConstraints at) => dry
        ? child.getDryLayout(at)
        : (child..layout(at, parentUsesSize: true)).size;
    double? line(RenderBox child, BoxConstraints at) => dry
        ? child.getDryBaseline(at, baseline)
        : child.getDistanceToBaseline(baseline, onlyReal: true);
    final width = constraints.maxWidth;
    final bounded = width.isFinite;
    final ltr = _direction == TextDirection.ltr;
    final BoxConstraints firstAt;
    final Offset firstTo, secondTo;
    final Size box;
    if (!bounded || _beside(width)) {
      final secondAt = BoxConstraints(maxWidth: width);
      final second = lay(_second, secondAt);
      firstAt = bounded
          ? BoxConstraints.tightFor(
              width: math.max(0, width - _gap - second.width),
            )
          : const BoxConstraints();
      final first = lay(_first, firstAt);
      final double firstY, secondY;
      final a = line(_first, firstAt) ?? first.height;
      final b = line(_second, secondAt) ?? second.height;
      final above = math.max(a, b);
      firstY = above - a;
      secondY = above - b;
      box = Size(
        bounded ? width : first.width + _gap + second.width,
        math.max(firstY + first.height, secondY + second.height),
      );
      firstTo = Offset(ltr ? 0 : box.width - first.width, firstY);
      secondTo = Offset(ltr ? box.width - second.width : 0, secondY);
    } else {
      firstAt = BoxConstraints(maxWidth: width);
      final first = lay(_first, firstAt);
      final second = lay(_second, BoxConstraints(maxWidth: width));
      box = Size(width, first.height + _drop + second.height);
      firstTo = Offset(ltr ? 0 : width - first.width, 0);
      secondTo = Offset(ltr ? 0 : width - second.width, first.height + _drop);
    }
    if (!dry) {
      (_first.parentData! as _TitleTimeSlot).offset = firstTo;
      (_second.parentData! as _TitleTimeSlot).offset = secondTo;
    }
    final firstLine = dry && baselineOf != null ? line(_first, firstAt) : null;
    return (
      size: constraints.constrain(box),
      baseline: firstLine == null ? null : firstLine + firstTo.dy,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}

// Whether the reader's language is English, where Keycap keeps its own
// words; another language takes ui_core's or Material's.
bool _english(BuildContext context) =>
    (Localizations.maybeLocaleOf(context)?.languageCode ?? 'en') == 'en';
