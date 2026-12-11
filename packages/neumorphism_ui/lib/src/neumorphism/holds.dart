// Groups and records on softly raised slabs, with engraved separators.

import 'dart:math' as math;

import 'component_themes.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'frames.dart';
import 'heads.dart';
import 'helpers/group_rows.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'rows.dart';
import 'theme.dart';
import 'helpers/out_of_use.dart';
import 'helpers/slot.dart';
import 'helpers/state_bleed.dart';
import 'helpers/moulded.dart';
import 'styled.dart';
import 'helpers/icon_slot.dart';

/// The engraved separator used by lists, with optional space on either side.
///
/// ```dart
/// NeumorphicDivider(space: 24)
/// ```
class NeumorphicDivider extends StatelessWidget {
  /// Creates a [NeumorphicDivider].
  const NeumorphicDivider({
    super.key,
    this.style,
    this.space = 16,
    this.indent = 0,
    this.endIndent = 0,
  }) : assert(space >= 2),
       assert(indent >= 0),
       assert(endIndent >= 0);

  /// The total vertical space occupied by the divider.
  final double space;

  /// The logical start inset of the line.
  final double indent;

  /// The logical end inset of the line.
  final double endIndent;

  /// The part's own style, over the theme's [NeumorphicThemeData.dividerStyle].
  ///
  /// Reads only `side` and `padding`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dividerStyle,
    ], NeumorphicStatesScope.of(context));
    final height = 2 * (look.side?.width ?? neumorphicRuleWidth);
    return ExcludeSemantics(
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.fromSTEB(
              indent,
              math.max(0.0, (space - height) / 2),
              endIndent,
              math.max(0.0, (space - height) / 2),
            ),
        child: NeumorphicEngraved(style: style),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('space', space, defaultValue: 16))
      ..add(DoubleProperty('indent', indent, defaultValue: 0))
      ..add(DoubleProperty('endIndent', endIndent, defaultValue: 0));
  }
}

/// Related rows on one slab, with a heading and an optional explanation below.
///
/// ```dart
/// NeumorphicListSection(label: Text('Account'), children: [NeumorphicListTile(title: Text('Profile'), onPressed: open)])
/// ```
class NeumorphicListSection extends StatelessWidget {
  /// Creates a [NeumorphicListSection].
  const NeumorphicListSection({
    super.key,
    this.style,
    this.label,
    this.footer,
    required this.children,
  });

  /// Frame styling before the shared card component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The text identifying this item or control.
  final Widget? label;

  /// Optional text beneath the grouped rows.
  final Widget? footer;

  /// The content widgets, in reading order.
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: NeumorphicColumn(
      gap: 8,
      children: [
        NeumorphicSlab(
          style: style,
          child: NeumorphicColumn(
            gap: 12,
            children: [
              if (label != null) NeumorphicSectionHeader(title: label!),
              // Each row is a band of the card, from its rule down to the next: its lift and its press go round the
              // whole band and follow the card's corners where it meets them.
              for (final (i, child) in children.indexed)
                NeumorphicGroupRowScope(
                  top: i == 0 && label == null,
                  bottom: i == children.length - 1,
                  gap: 12,
                  child: child,
                ),
            ],
          ),
        ),
        if (footer != null)
          neumorphicText(
            footer!,
            style: NeumorphicTheme.of(context).textTheme.caption,
          ),
      ],
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null));
  }
}

/// A heading that opens in place. The child keeps its state while it is hidden. A screen reader hears the heading
/// expanded or collapsed and the open content as a region named by it; in a [NeumorphicAccordion] its [value] makes it
/// one of the accordion's sections. Built on ui_core's RawDisclosure.
///
/// ```dart
/// NeumorphicDisclosure(title: Text('What is included?'), child: Text(details))
/// ```
class NeumorphicDisclosure extends StatefulWidget {
  /// Creates a [NeumorphicDisclosure].
  const NeumorphicDisclosure({
    super.key,
    this.style,
    this.autofocus = false,
    required this.title,
    this.subtitle,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.enabled = true,
    this.isFirst = false,
    this.focusNode,
    this.value,
    this.headingLevel,
  });

  /// Which section of a [NeumorphicAccordion] it is: the accordion keeps its open state by this value. Null: it keeps
  /// its own, and still joins the accordion's arrow keys.
  final Object? value;

  /// The heading's level (1 to 6), as the page's outline places it; a [NeumorphicAccordion]'s sections take the
  /// accordion's. Given, or in an accordion, a screen reader hears the title as a heading too.
  final int? headingLevel;

  /// The primary heading.
  final Widget title;

  /// Supporting text displayed with the primary content.
  final Widget? subtitle;

  /// The content placed inside this component.
  final Widget child;

  /// The initial open state when expanded is not controlled.
  final bool initiallyExpanded;

  /// The controlled open state, or null to keep local state.
  final bool? expanded;

  /// Reports when the user requests a different open state.
  final ValueChanged<bool>? onExpansionChanged;

  /// Whether the control accepts user interaction.
  final bool enabled;

  /// No rule above, whatever its list says. False (the default) asks the list ([NeumorphicListPosition]):
  /// [NeumorphicList] and [NeumorphicRailSet] tell their first row.
  final bool isFirst;

  /// An optional externally owned focus node.
  final FocusNode? focusNode;

  /// Whether the control takes focus when it first appears.
  final bool autofocus;

  /// The part's own style, over the theme's [NeumorphicThemeData.disclosureStyle].
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;
  @override
  State<NeumorphicDisclosure> createState() => _NeumorphicDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'initiallyExpanded',
          initiallyExpanded,
          defaultValue: false,
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: true))
      ..add(DiagnosticsProperty<bool>('isFirst', isFirst, defaultValue: false))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null));
  }
}

class _NeumorphicDisclosureState extends State<NeumorphicDisclosure> {
  final _ownFocus = FocusNode();
  FocusNode get _headFocus => widget.focusNode ?? _ownFocus;

  @override
  void dispose() {
    _ownFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final motion = NeumorphicMotion.of(context);
    final section = _NeumorphicAccordionScope.maybeOf(context);
    final enabled =
        widget.enabled &&
        (widget.expanded == null || widget.onExpansionChanged != null);
    // The rule over the head takes the style's side.
    final rule = neumorphicStyleOf([
      widget.style,
      t.disclosureStyle,
    ], const {}).side;
    final words = neumorphicStringOf(widget.title);
    // Unstyled, the title and the chevron stay on the column's keylines and
    // the head's raised slab (hover, focus, press) reaches the head's padding
    // past them on each side.
    final bleed =
        neumorphicStyleOf([
              widget.style,
              t.disclosureStyle,
            ], const {}).padding(Directionality.of(context)) ==
            null
        ? 14.0
        : 0.0;
    return NeumorphicRuled(
      rule: !NeumorphicListPosition.isFirst(context, widget.isFirst),
      style: rule == null
          ? null
          : NeumorphicStyle(side: WidgetStatePropertyAll(rule)),
      child: RawDisclosure(
        value: widget.value,
        expanded: widget.expanded,
        initiallyExpanded: widget.initiallyExpanded,
        onExpansionChanged: widget.onExpansionChanged,
        enabled: enabled,
        heading: section != null || widget.headingLevel != null,
        headingLevel: widget.headingLevel ?? section?.headingLevel,
        regionLabel: words,
        // The child keeps its state (what was typed in it) while it is hidden.
        maintainState: true,
        motion: RawMotion.timed(duration: motion.move, curve: motion.enter),
        layoutBuilder: (context, header, body) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [header, ?body],
        ),
        headerBuilder: (context, details) => StateBleed(
          by: bleed,
          child: NeumorphicTap(
            autofocus: widget.autofocus,
            semanticLabel: [
              ?words,
              ?neumorphicStringOf(widget.subtitle),
            ].join(', '),
            focusNode: _headFocus,
            onPressed: details.toggle,
            style: widget.style,
            themeStyle: t.disclosureStyle,
            child: NeumorphicOutOfUse(
              off: !enabled,
              // On the column's keyline, as every ruled row's words are: 6 in, its title would stand off the rows
              // beside it.
              child: Builder(
                builder: (context) {
                  final look = neumorphicStyleOf(
                    [widget.style, t.disclosureStyle],
                    {
                      ...NeumorphicStatesScope.of(context),
                      if (details.isExpanded) WidgetState.selected,
                    },
                  );
                  return Padding(
                    padding:
                        look.padding(Directionality.of(context)) ??
                        const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              neumorphicText(
                                widget.title,
                                style: t.textTheme.title
                                    .merge(look.textStyle)
                                    .copyWith(color: look.foregroundColor),
                              ),
                              if (widget.subtitle != null)
                                neumorphicText(
                                  widget.subtitle!,
                                  style: t.textTheme.caption
                                      .merge(look.textStyle)
                                      .copyWith(color: look.foregroundColor),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        AnimatedRotation(
                          turns: details.isExpanded ? .5 : 0,
                          duration: motion.move,
                          child: neumorphicGlyph(
                            context,
                            RawGlyph.expand,
                            color: look.foregroundColor ?? t.colors.text,
                            size: look.iconSize ?? 20,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        bodyBuilder: (context, details) => AnimatedBuilder(
          animation: details.animation,
          // The body comes down from under the head: cut along its foot while it moves, never at its sides or once
          // open, where a raised part inside casts past the body's box. One clip throughout, off once open: a tree
          // that changed shape would drop the body's state (what was typed in it).
          builder: (context, child) {
            final value = details.animation.value.clamp(0.0, 1.0);
            return ClipRect(
              clipper: const _FootCut(),
              clipBehavior: value >= 1 ? Clip.none : Clip.hardEdge,
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: value,
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: DefaultTextStyle.merge(
              style: t.textTheme.body,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sections one under another, a rule between them, as a [NeumorphicList]'s rows: a settings page's groups, a help
/// page's questions. Several may be open at once ([multiple], the default) or one ([multiple] false), the open one
/// closing on its own press unless [collapsible] is false.
///
/// Give each [NeumorphicDisclosure] a `value`: the accordion keeps which are open, from [initiallyExpanded], or the page
/// does with [expanded] and [onExpansionChanged]. Each heading is a tab stop; with one focused, Up and Down move to the
/// previous and next heading, Home and End to the first and last, wrapping at the ends. A screen reader hears each as a
/// heading (at [headingLevel]), expanded or collapsed. Built on ui_core's RawAccordion.
///
/// ```dart
/// NeumorphicAccordion<String>(multiple: false, children: const [NeumorphicDisclosure(value: 'shipping', title: Text('Shipping'), child: Text('Three days.')), NeumorphicDisclosure(value: 'returns', title: Text('Returns'), child: Text('Thirty days.'))])
/// ```
class NeumorphicAccordion<T> extends StatelessWidget {
  /// An accordion of [children], usually [NeumorphicDisclosure]s.
  const NeumorphicAccordion({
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

  /// The values of the open sections, when the page holds them; null keeps them here, from [initiallyExpanded].
  final Set<T>? expanded;

  /// The sections open on first build, when the page does not hold them.
  final Set<T> initiallyExpanded;

  /// Told the open sections' values as a person opens or closes one.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several sections may be open at once. Defaults to true.
  final bool multiple;

  /// Whether the open section of a one-open accordion ([multiple] false) closes on its own press. Defaults to true.
  final bool collapsible;

  /// The sections' level as headings, 1 to 6; a disclosure's own `headingLevel` wins.
  final int? headingLevel;

  @override
  Widget build(BuildContext context) => RawAccordion<T>(
    expanded: expanded,
    initiallyExpanded: initiallyExpanded,
    onExpansionChanged: onExpansionChanged,
    multiple: multiple,
    collapsible: collapsible,
    child: _NeumorphicAccordionScope(
      headingLevel: headingLevel,
      child: NeumorphicList(children: children),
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

// Tells a NeumorphicDisclosure it is a section of a NeumorphicAccordion: a heading, at the accordion's level.
class _NeumorphicAccordionScope extends InheritedWidget {
  const _NeumorphicAccordionScope({
    required this.headingLevel,
    required super.child,
  });

  final int? headingLevel;

  static _NeumorphicAccordionScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NeumorphicAccordionScope>();

  @override
  bool updateShouldNotify(_NeumorphicAccordionScope old) =>
      headingLevel != old.headingLevel;
}

/// A cut along a box's foot alone: above it and to its sides, what is painted shows.
class _FootCut extends CustomClipper<Rect> {
  const _FootCut();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.width, size.width * 2, size.height);

  @override
  bool shouldReclip(_FootCut oldClipper) => false;
}

/// One column, whose flex controls its share of the table's width.
@immutable
class NeumorphicTableColumn {
  /// Creates a [NeumorphicTableColumn].
  const NeumorphicTableColumn({
    required this.label,
    this.numeric = false,
    this.flex = 1,
  }) : assert(flex > 0);

  /// The text identifying this item or control.
  final Widget label;

  /// Whether to align the column as numeric data.
  final bool numeric;

  /// The relative width of the column in the wide layout.
  final int flex;
}

/// Cells in column order. Short rows leave empty cells; a row can open a record.
@immutable
class NeumorphicTableRow {
  /// Creates a [NeumorphicTableRow].
  const NeumorphicTableRow(
    this.cells, {
    this.onPressed,
    this.selected = false,
    this.key,
    this.semanticLabel,
  });

  /// Cell content in column order; each entry is text or a widget.
  final List<Object> cells;

  /// Called when the item is activated.
  final VoidCallback? onPressed;

  /// Whether this item is selected.
  final bool selected;

  /// The identity of this item when building its widget.
  final Key? key;

  /// An optional accessible name for the whole row.
  final String? semanticLabel;
}

/// Records in columns, becoming labelled cards when width or text size needs it.
///
/// ```dart
/// NeumorphicTable(columns: const [NeumorphicTableColumn(label: Text('Item')), NeumorphicTableColumn(label: Text('Paid'), numeric: true)], rows: const [NeumorphicTableRow(['Dinner', '84.00'])])
/// ```
class NeumorphicTable extends StatelessWidget {
  /// Creates a [NeumorphicTable].
  const NeumorphicTable({
    super.key,
    this.style,
    required this.columns,
    required this.rows,
    this.semanticLabel,
    this.stackBelow = 520,
  });

  /// Frame styling before the shared card component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final NeumorphicStyle? style;

  /// The column descriptions, in display order.
  final List<NeumorphicTableColumn> columns;

  /// The table records, in display order.
  final List<NeumorphicTableRow> rows;

  /// The text identifying this item or control.
  final String? semanticLabel;

  /// The width below which rows become labelled vertical records.
  final double stackBelow;

  Widget _cell(BuildContext context, Object? cell, int index) {
    final column = columns[index];
    final t = NeumorphicTheme.of(context);
    final style = column.numeric ? t.textTheme.body.tabular : t.textTheme.body;
    return Align(
      alignment: column.numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: DefaultTextStyle.merge(
        style: style,
        child: cell is Widget
            ? cell
            : Text(
                cell?.toString() ?? '',
                textAlign: column.numeric ? TextAlign.end : TextAlign.start,
              ),
      ),
    );
  }

  /// A value in a labelled card: its own width, at the end of its line.
  Widget _stackedValue(BuildContext context, Object? cell, int index) {
    final t = NeumorphicTheme.of(context);
    return DefaultTextStyle.merge(
      style: columns[index].numeric
          ? t.textTheme.body.tabular
          : t.textTheme.body,
      child: cell is Widget
          ? cell
          : Text(cell?.toString() ?? '', textAlign: TextAlign.end),
    );
  }

  String _spoken(NeumorphicTableRow row) =>
      row.semanticLabel ??
      [
        for (var i = 0; i < row.cells.length && i < columns.length; i++)
          if (row.cells[i] is! Widget)
            '${neumorphicStringOf(columns[i].label) ?? ''}: ${row.cells[i]}',
      ].join(', ');
  Widget _row(
    BuildContext context,
    NeumorphicTableRow row,
    Widget content, {
    required bool first,
  }) {
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: content,
    );
    final face = row.selected
        ? NeumorphicSurface(
            style: style,
            themeStyle: NeumorphicTheme.of(context).cardStyle,
            cast: NeumorphicSurfaceLevel.groove,
            outlined: true,
            child: body,
          )
        : body;
    return NeumorphicRuled(
      key: row.key,
      rule: !first,
      child: row.onPressed == null
          ? Semantics(selected: row.selected, child: face)
          : NeumorphicTap(
              onPressed: row.onPressed,
              semanticLabel: _spoken(row),
              selected: row.selected,
              child: face,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      columns.isNotEmpty || rows.isEmpty,
      'Rows need at least one column.',
    );
    assert(
      rows.every((row) => row.cells.length <= columns.length),
      'A row has more cells than columns.',
    );
    final t = NeumorphicTheme.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: LayoutBuilder(
        builder: (context, box) {
          if (columns.isEmpty) return const SizedBox.shrink();
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          final threshold =
              (columns.length * 140.0).clamp(stackBelow, double.infinity) *
              scale;
          final stacked = !box.hasBoundedWidth || box.maxWidth < threshold;
          Widget line(List<Widget> cells) => Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(flex: columns[i].flex, child: cells[i]),
              ],
            ],
          );
          return NeumorphicColumn(
            gap: 0,
            children: [
              if (!stacked)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  child: line([
                    for (final column in columns)
                      Semantics(
                        header: true,
                        child: neumorphicText(
                          column.label,
                          style: t.textTheme.caption,
                          textAlign: column.numeric
                              ? TextAlign.end
                              : TextAlign.start,
                        ),
                      ),
                  ]),
                ),
              for (var r = 0; r < rows.length; r++)
                _row(
                  context,
                  rows[r],
                  // A labelled card: each column's name and its value share a line, the value at the end, and
                  // the value drops under its name only when the two can't fit.
                  stacked
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < columns.length; i++) ...[
                              if (i > 0) const SizedBox(height: 8),
                              NeumorphicSplit(
                                start: neumorphicText(
                                  columns[i].label,
                                  style: t.textTheme.caption,
                                ),
                                end: _stackedValue(
                                  context,
                                  i < rows[r].cells.length
                                      ? rows[r].cells[i]
                                      : null,
                                  i,
                                ),
                              ),
                            ],
                          ],
                        )
                      : line([
                          for (var i = 0; i < columns.length; i++)
                            _cell(
                              context,
                              i < rows[r].cells.length
                                  ? rows[r].cells[i]
                                  : null,
                              i,
                            ),
                        ]),
                  // Stacked records are ruled apart as rows are: unruled, every record after a chosen one
                  // floated loose on the wall.
                  first: r == 0,
                ),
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
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(IterableProperty<NeumorphicTableColumn>('columns', columns))
      ..add(IterableProperty<NeumorphicTableRow>('rows', rows))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DoubleProperty('stackBelow', stackBelow, defaultValue: 520));
  }
}
