/// Keycap's containers: what holds and arranges content, each a well cut
/// into the case (read it) with keys where something is pressed.
/// [KeycapDisclosure], [KeycapTable], [KeycapDataTable],
/// [KeycapScrollArea], [KeycapSplitView], [KeycapCarousel],
/// [KeycapReorderableList], [KeycapSwipeActions], [KeycapRefresh],
/// [KeycapTree] and [KeycapTimeline].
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

/// A row's background in a well (or a page, [KeycapWell.isPage]) for [states]:
/// a shade off its ground while pressed (by night the page's pressed shade
/// wherever the row lies: the well's own is too near the case to see), a
/// plate of modifier plastic while [selected].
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

/// A row's floor, lit from under while the keyboard's focus is on it.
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

/// A chevron that turns a quarter as [turn] goes from 0 to 1.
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

/// A section that opens and closes: its title on a row in a well, a
/// chevron turning as its content slides out under it, calmly. Built on
/// Keycap's press and ui_core's RawDisclosure; the state is its own unless
/// [expanded] is given. A screen reader hears the row expanded or not, and
/// the open content as a region named by the title. In a [KeycapAccordion]
/// its [value] makes it one of the accordion's sections.
///
/// ```dart
/// KeycapDisclosure(title: const Text('Advanced export'), child: options)
/// ```
class KeycapDisclosure extends StatefulWidget {
  /// A disclosure.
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

  /// Which section of a [KeycapAccordion] it is: the accordion keeps its
  /// open state by this value. Null: it keeps its own, and still joins the
  /// accordion's arrow keys.
  final Object? value;

  /// The title's level as a heading (1 to 6), as the page's outline places
  /// it; a [KeycapAccordion]'s sections take the accordion's. Given, or in an
  /// accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// Overrides, over [KeycapThemeData.disclosureStyle]: [RawStyle.backgroundColor] the
  /// well's background, [RawStyle.foregroundColor] the title's colour and the hinge's,
  /// [RawStyle.textStyle] the title's style, [RawStyle.padding] the space
  /// round what opens.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final KeycapStyle? style;

  /// Its title.
  final Widget title;

  /// Text under the title.
  final Widget? subtitle;

  /// What a screen reader calls it: [title]'s text when it is a [Text].
  final String? semanticLabel;

  /// What opens.
  final Widget child;

  /// Whether it is open; its own state when null.
  final bool? expanded;

  /// Called with its new state.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether it starts open (when [expanded] is null).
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

/// Sections stacked in one well's run, a key gap between them: an
/// export's options, a settings page's groups. Several may be open at once
/// ([multiple], the default) or one ([multiple] false), the open one
/// closing on its own press unless [collapsible] is false.
///
/// Give each [KeycapDisclosure] a `value`: the accordion keeps which are
/// open, from [initiallyExpanded], or the page does with [expanded] and
/// [onExpansionChanged]. Each row is a tab stop; with one focused, Up and
/// Down move to the previous and next row, Home and End to the first and
/// last, wrapping at the ends. A screen reader hears each row as a heading
/// (at [headingLevel]), expanded or collapsed. Built on ui_core's
/// RawAccordion.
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

/// A column of a [KeycapTable]: its heading, whether it holds figures
/// (set to the end, in tabular figures), its share of the width.
@immutable
class KeycapTableColumn {
  /// A column headed [label].
  const KeycapTableColumn(this.label, {this.numeric = false, this.flex = 1});

  /// Its heading: a [Text] is printed in capitals; any other widget is laid
  /// out as given.
  final Widget label;

  /// Whether it holds figures.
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

/// Rows of text under headings, in a well: the headings in the legend's
/// small capitals, the rows divided by hairlines, figures set to the end.
/// Read, never pressed.
///
/// ```dart
/// KeycapTable(columns: const [KeycapTableColumn(Text('Folder')), KeycapTableColumn(Text('Notes'), numeric: true)], rows: const [[Text('Garden'), Text('12')], [Text('Work'), Text('40')]])
/// ```
class KeycapTable extends StatelessWidget {
  /// A table.
  const KeycapTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// The columns.
  final List<KeycapTableColumn> columns;

  /// The rows, a widget per column: a [Text] is set in the body's type
  /// (figures in a numeric column at tabular widths).
  final List<List<Widget>> rows;

  /// Overrides, over [KeycapThemeData.tableStyle]: [RawStyle.backgroundColor] the
  /// well's background.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding` and `textStyle`.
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

/// A table that sorts, selects and opens: a sortable heading is pressed
/// to sort by it (its arrow in the accent's colour), each row has a checkbox
/// key when [selectable], a pressed row's background darkens, a chosen row
/// stands on a plate of modifier plastic. The arrows move between rows;
/// Space chooses, Enter opens ([onActivate]). Built on ui_core's
/// `RawDataTable`.
///
/// ```dart
/// KeycapDataTable<String>(controller: table, cellText: (title, column) => column.id == 'title' ? title : '${title.length}')
/// ```
class KeycapDataTable<R> extends StatelessWidget {
  /// A data table over [controller].
  const KeycapDataTable({
    super.key,
    required this.controller,
    required this.cellText,
    this.selectable = true,
    this.onActivate,
    this.rowLabel,
    this.style,
  });

  /// The columns, rows, sort and selection.
  final RawDataTableController<R> controller;

  /// A cell's text.
  final String Function(R row, RawDataColumn<R> column) cellText;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Opens a row.
  final ValueChanged<R>? onActivate;

  /// A row's name, for its checkbox's label.
  final String Function(R row)? rowLabel;

  /// Overrides, over [KeycapThemeData.tableStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  static const double _box = 48;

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
    Widget cells(List<Widget> cells, {Widget? lead}) => Row(
      children: [
        if (selectable) SizedBox(width: _box, child: lead),
        for (final cell in cells) Expanded(child: cell),
      ],
    );
    return KeycapWell(
      page: true,
      backgroundColor: layered.backgroundColor,
      style: keycapWellStyle(layered),
      padding: const EdgeInsets.all(KeycapSpacing.tight),
      child: RawDataTable<R>(
        controller: controller,
        selectable: selectable,
        onActivate: onActivate,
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
    );
  }
}

/// A scrolling region with a scrollbar of its own: a small cap riding in a
/// slot cut along its end edge, shown while it scrolls or a pointer is
/// near; the region takes focus and scrolls by the arrows. Built on
/// ui_core's `RawScrollArea`.
///
/// ```dart
/// KeycapScrollArea(controller: scroll, child: SingleChildScrollView(controller: scroll, child: body))
/// ```
class KeycapScrollArea extends StatelessWidget {
  /// A scroll area over [child], a scroll view on [controller].
  const KeycapScrollArea({
    super.key,
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.semanticLabel,
    this.style,
  });

  /// Overrides for the bar's cap, over [KeycapThemeData.scrollAreaStyle],
  /// per state, as a key's: fill (its top), edge, side, shape.
  ///
  /// `textStyle` and `iconSize` don't apply: the bar has no text or glyph.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `depth` and `shadows`.
  final KeycapStyle? style;

  /// The scroll view's controller.
  final ScrollController controller;

  /// The scroll view.
  final Widget child;

  /// Which way it scrolls.
  final Axis axis;

  /// Its name, for a screen reader.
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

/// Two panes side by side (or stacked) with a seam between them that
/// moves: a hairline with a small cap on it to drag, or to step with the
/// arrows once focused. Built on ui_core's `RawSplitView`.
///
/// ```dart
/// KeycapSplitView(first: notesList, second: editor, initialFraction: 0.36)
/// ```
class KeycapSplitView extends StatelessWidget {
  /// A split view.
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

  /// Overrides, over [KeycapThemeData.splitViewStyle], per state: the
  /// handle as a key's (fill its top, edge, side, shape), [RawStyle.foregroundColor]
  /// the rule between the panes.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth`, `shadows` and `motion`.
  final KeycapStyle? style;

  /// The first pane.
  final Widget first;

  /// The second.
  final Widget second;

  /// Side by side (horizontal) or stacked.
  final Axis axis;

  /// The first pane's share; its own when null.
  final double? fraction;

  /// Its share to start.
  final double initialFraction;

  /// Called with the new share.
  final ValueChanged<double>? onChanged;

  /// The first pane's least extent.
  final double minFirst;

  /// The second's.
  final double minSecond;

  /// The seam's name, for a screen reader.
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

/// Slides one at a time in a well, with keys to the slide before and after
/// and dots for where it is. A swipe, the keys and a screen reader turn
/// them. Built on ui_core's `RawCarousel`.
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

  /// Overrides, over [KeycapThemeData.carouselStyle]: [RawStyle.backgroundColor] the
  /// well's background, [RawStyle.sideColor] its border.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final KeycapStyle? style;

  /// How many slides.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The well's height.
  final double height;

  /// Whether it wraps round.
  final bool loop;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// KeycapCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// Called with each new slide.
  final ValueChanged<int>? onPageChanged;

  /// Its name, for a screen reader.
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

/// Rows in a well that can be put in order: drag a row by its grip (or
/// long-press it); while carried it lifts out as a panel of keycap
/// plastic. A screen reader's actions and the keys move a row up or down
/// one. Built on ui_core's `RawReorderableList`.
///
/// ```dart
/// KeycapReorderableList<String>(items: folders, title: (f) => f, onReorder: (from, to) => setState(() => move(from, to)))
/// ```
class KeycapReorderableList<T extends Object> extends StatelessWidget {
  /// A reorderable list of [items].
  const KeycapReorderableList({
    super.key,
    required this.items,
    required this.title,
    required this.onReorder,
    this.subtitle,
    this.itemBuilder,
    this.style,
  });

  /// Overrides, over [KeycapThemeData.reorderableListStyle]: [RawStyle.backgroundColor]
  /// the well's background, [RawStyle.sideColor] the rules between rows,
  /// [RawStyle.foregroundColor] and [RawStyle.textStyle] a row's text.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
  final KeycapStyle? style;

  /// The rows.
  final List<T> items;

  /// A row's text: what a screen reader hears, and what the row shows
  /// unless [itemBuilder] gives it a widget.
  final String Function(T item) title;

  /// A row's text as a widget, in place of [title]'s and [subtitle]'s: set
  /// in the row's text style.
  final Widget Function(BuildContext context, T item)? itemBuilder;

  /// Text under a row's.
  final String? Function(T item)? subtitle;

  /// Called to move a row from one place to another.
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

/// A row with actions under it, uncovered by a swipe: each action a slab
/// of key plastic as tall as the row (the danger plastic for one that
/// destroys), its text printed on it; a full swipe runs the first. Built
/// on ui_core's `RawSwipeActions`.
///
/// ```dart
/// KeycapSwipeActions(endActions: [RawSwipeAction(label: 'Delete', isDestructiveAction: true, onPressed: delete)], child: row)
/// ```
class KeycapSwipeActions extends StatelessWidget {
  /// [child] with actions under it.
  const KeycapSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// Overrides for the action keys, over
  /// [KeycapThemeData.swipeActionsStyle], per state (a destructive action
  /// is in error): [RawStyle.backgroundColor] the key's top, [RawStyle.foregroundColor] its
  /// text, [RawStyle.textStyle] their style.
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final KeycapStyle? style;

  /// The row.
  final Widget child;

  /// The actions under its start edge.
  final List<RawSwipeAction> startActions;

  /// The actions under its end edge.
  final List<RawSwipeAction> endActions;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionExtent: 88,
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
          child: Center(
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

/// A list refreshed by a pull: a small key comes down with the pull, its
/// arc filling, and turns while the refresh runs. Built on ui_core's
/// `RawRefreshIndicator`.
///
/// ```dart
/// KeycapRefresh(onRefresh: sync, child: ListView(children: rows))
/// ```
class KeycapRefresh extends StatelessWidget {
  /// [child], a scroll view, refreshed by [onRefresh].
  const KeycapRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Overrides, over [KeycapThemeData.refreshStyle]: the key it turns on,
  /// as a key's (fill its top, edge, side, shape); [RawStyle.foregroundColor]
  /// the spinner's arc.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  /// Refreshes; the key turns until it completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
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
        return Center(
          child: SizedBox.fromSize(
            size: cap,
            child: KeycapCap(
              decoration: face,
              walls: theme.profile.walls(cap.height),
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
        );
      },
      child: child,
    );
  }
}

/// Nested rows in a well that open and close (folders in folders): a
/// chevron turning beside each row with rows under it, a pressed row's
/// background darkening, the chosen row on a plate of modifier plastic. The
/// arrows move, open and close. Built on ui_core's `RawTree`.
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

  /// The rows and which are open and chosen.
  final RawTreeController<T> controller;

  /// A row's text.
  final String Function(T node) labelOf;

  /// Opens a row.
  final ValueChanged<T>? onActivate;

  /// Its name, for a screen reader.
  final String? semanticLabel;

  /// A row's glyph.
  final Widget Function(T node, bool expanded)? iconOf;

  /// A row's text as a widget, in place of [labelOf]'s (which a screen
  /// reader and the type-ahead still read), set in the row's text style.
  final Widget Function(BuildContext context, T node)? itemBuilder;

  /// Overrides, over [KeycapThemeData.treeStyle]: [RawStyle.backgroundColor] the
  /// well's background; per row state (a chosen row is selected)
  /// [RawStyle.foregroundColor] the text colour and [RawStyle.textStyle] their
  /// style.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `depth`.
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

/// Where an entry of a [KeycapTimeline] stands.
enum KeycapTimelineState {
  /// It happened.
  done,

  /// It is under way.
  current,

  /// It is to come.
  upcoming,
}

/// One entry of a [KeycapTimeline].
@immutable
class KeycapTimelineEntry {
  /// An entry titled [title].
  const KeycapTimelineEntry({
    required this.title,
    this.detail,
    this.time,
    this.state = KeycapTimelineState.done,
    this.semanticLabel,
  });

  /// What happened.
  final Widget title;

  /// More about it.
  final Widget? detail;

  /// When.
  final Widget? time;

  /// What a screen reader hears of it before its state: its [Text]s' text
  /// when null.
  final String? semanticLabel;

  /// Where it stands.
  final KeycapTimelineState state;
}

/// What happened, in order (a note's history, a sync's steps): each entry
/// a small mark on a slot cut down the start edge, done marks a tab of
/// accent plastic, the current one ringed in the accent, the slot lit as
/// far as it has gone. Each entry is one node to a screen reader.
///
/// ```dart
/// KeycapTimeline(entries: const [KeycapTimelineEntry(title: Text('Created'), time: Text('9:02')), KeycapTimelineEntry(title: Text('Synced'), state: KeycapTimelineState.current)])
/// ```
class KeycapTimeline extends StatelessWidget {
  /// A timeline of [entries].
  const KeycapTimeline({super.key, required this.entries, this.style});

  /// Overrides, over [KeycapThemeData.timelineStyle]: [RawStyle.backgroundColor] a
  /// done entry's tab and the lane as far as the work has gone,
  /// [RawStyle.sideColor] the current entry's ring, [RawStyle.textStyle] the
  /// entries' titles.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final KeycapStyle? style;

  /// The entries, first to last.
  final List<KeycapTimelineEntry> entries;

  static const double _rail = 28;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final tab = layered.backgroundColor ?? c.accent.top;
    final mark = keycapControlSize(layered, const Size.square(22));
    final rail = math.max(_rail, mark.width + 6);
    final outline = keycapStyledOutline(theme, layered, RawCorner.extraSmall);
    final well = keycapWellStyle(layered);
    Color lane(KeycapTimelineState s) =>
        s == KeycapTimelineState.upcoming ? c.well : tab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in entries.indexed)
          Semantics(
            container: true,
            label: [
              ?(e.semanticLabel ?? keycapTextOf(e.title)),
              if (e.semanticLabel == null) ...[
                ?keycapTextOf(e.detail),
                ?keycapTextOf(e.time),
              ],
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
            child: ExcludeSemantics(
              child: IntrinsicHeight(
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
                              top: mark.height / 2 + 1,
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
                              height: mark.height / 2 + 1,
                              child: SizedBox(
                                width: 4,
                                child: ColoredBox(color: lane(e.state)),
                              ),
                            ),
                          SizedBox.fromSize(
                            size: mark,
                            child: switch (e.state) {
                              KeycapTimelineState.done => DecoratedBox(
                                decoration: outline == null
                                    ? BoxDecoration(
                                        color: tab,
                                        borderRadius: BorderRadius.circular(6),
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
                                radius: BorderRadius.circular(6),
                                style: well,
                                borderColor: layered.sideColor ?? c.accentText,
                              ),
                              KeycapTimelineState.upcoming => KeycapWell(
                                radius: BorderRadius.circular(6),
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
                                          e.state ==
                                              KeycapTimelineState.upcoming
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

// [title], and [time] at the end of its line, or under it where it doesn't fit.
Widget _titleWithTime(Widget title, Widget? time) => time == null
    ? title
    : _TitleTime(
        title: title,
        time: time,
        gap: KeycapSpacing.small,
        drop: KeycapSpacing.hairline,
      );

/// A timeline entry's [title] with its [time] at the end of its line, the two on
/// one baseline, while the title keeps room there for its longest word; when
/// it doesn't, the time on a line of its own under the title, at its start, so
/// a long time (a date in words, at twice the text) never runs past the entry.
class _TitleTime extends MultiChildRenderObjectWidget {
  _TitleTime({
    required Widget title,
    required Widget time,
    required this.gap,
    required this.drop,
  }) : super(children: [title, time]);

  /// The room between the two beside each other.
  final double gap;

  /// The room between the two, one under the other.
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
