/// Containers, lists and tables, such as [CyberdeckDisclosure],
/// [CyberdeckTable] and [CyberdeckAvatar].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'choices.dart' show CyberdeckCheckIndicator;
import 'feedback.dart' show CyberdeckSpinner;
import 'cut.dart';
import 'label.dart';
import 'lists.dart' show CyberdeckTagTone;
import 'theme.dart';
import 'touched.dart';
import 'wayfinding.dart' show CyberdeckPageDots;
import 'whole_words.dart';

/// A row that opens and closes what is below it. In a [CyberdeckAccordion] give
/// it a [value].
///
/// ```dart
/// const CyberdeckDisclosure(title: Text('Metadata'), child: Text('ISBN 978-0-441-47812-5'))
/// ```
class CyberdeckDisclosure extends StatefulWidget {
  /// A row with [title] that opens [child].
  const CyberdeckDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.expanded,
    this.onExpansionChanged,
    this.value,
    this.headingLevel,
    this.semanticLabel,
    this.style,
  }) : assert(
         headingLevel == null || (headingLevel >= 1 && headingLevel <= 6),
         'a heading level is 1 to 6',
       );

  /// The title. A [Text] is written in capitals.
  final Widget title;

  /// The name for a screen reader; null reads the [title].
  final String? semanticLabel;

  /// What it opens.
  final Widget child;

  /// Whether it is open at first, if you don't give [expanded].
  final bool initiallyExpanded;

  /// Whether it is open, if you keep the state yourself; null lets it keep its
  /// own.
  final bool? expanded;

  /// Called with whether it is open now.
  final ValueChanged<bool>? onExpansionChanged;

  /// What identifies it in an accordion.
  final Object? value;

  /// The level of its heading for a screen reader, from 1 to 6. Null is a
  /// heading without a level in an accordion, and none elsewhere.
  final int? headingLevel;

  /// Its style, over [CyberdeckThemeData.disclosureStyle] and
  /// [CyberdeckThemeData.cardStyle]. Also uses `overlayColor`, `iconSize` and
  /// `mouseCursor`.
  final CyberdeckStyle? style;

  @override
  State<CyberdeckDisclosure> createState() => _CyberdeckDisclosureState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'initiallyExpanded',
          value: initiallyExpanded,
          ifTrue: 'initially expanded',
        ),
      )
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onExpansionChanged',
          onExpansionChanged,
        ),
      )
      ..add(DiagnosticsProperty<Object>('value', value, defaultValue: null))
      ..add(IntProperty('headingLevel', headingLevel, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

class _CyberdeckDisclosureState extends State<CyberdeckDisclosure> {
  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final panel = _InAccordion.of(context);
    final grouped = panel != null;
    final layered = RawStyleOf([
      widget.style,
      theme.disclosureStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    // In an accordion a header is a square row of the accordion's panel:
    // its pips stand at the row's corners.
    final rowBorder = grouped ? const RoundedRectangleBorder() : border;
    final fg = layered.foregroundColor;
    final name = widget.semanticLabel ?? cyberdeckSemanticLabelOf(widget.title);
    final section = RawDisclosure(
      value: widget.value,
      expanded: widget.expanded,
      initiallyExpanded: widget.initiallyExpanded,
      onExpansionChanged: widget.onExpansionChanged,
      heading: grouped || widget.headingLevel != null,
      headingLevel: widget.headingLevel,
      regionLabel: name,
      motion: RawMotion.none,
      layoutBuilder: (context, header, body) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [header, ?body],
      ),
      headerBuilder: (context, details) => RawButton(
        mouseCursor: cyberdeckCursor([widget.style, theme.disclosureStyle]),
        onPressed: details.toggle,
        // The name in place of the title's own words, not beside them.
        semanticLabel: name,
        excludeSemantics: name != null,
        builder: (context, states, _) {
          final focused = states.contains(WidgetState.focused);
          final hovered = states.contains(WidgetState.hovered);
          final pressed = states.contains(WidgetState.pressed);
          return RawTapTargetPadding(
            child: CyberdeckPips(
              shown: focused,
              color: c.focus,
              border: rowBorder,
              spec: const CyberdeckPipSpec.cut(10),
              // The wash keeps to the panel's cut corners. The pips stand in
              // them, over the clip.
              child: ClipPath(
                clipper: _HeaderClipper(
                  panel?.border ?? border,
                  dir,
                  isFirst: panel?.isFirst ?? true,
                  isLast: (panel?.isLast ?? true) && !details.isExpanded,
                ),
                child: ColoredBox(
                  // Held, twice the pointer's wash: a finger draws no hover.
                  color: cyberdeckOverlay(
                    layered,
                    states,
                    pressed
                        ? c.text.withValues(alpha: 0.12)
                        : hovered
                        ? c.text.withValues(alpha: 0.06)
                        : c.surface.withValues(alpha: 0),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(dir) ??
                        const EdgeInsets.symmetric(
                          horizontal: CyberdeckSpacing.regular,
                          vertical: CyberdeckSpacing.medium,
                        ),
                    child: Row(
                      children: [
                        cyberdeckGlyph(
                          context,
                          details.isExpanded
                              ? RawGlyph.expand
                              : RawGlyph.chevronEnd,
                          size: layered.iconSize ?? 16,
                          color: fg ?? c.lineText,
                        ),
                        const SizedBox(width: CyberdeckSpacing.small),
                        Expanded(
                          child: cyberdeckText(
                            context,
                            widget.title,
                            caps: true,
                            inherit: false,
                            style: cyberdeckTextOf(
                              cyberdeckLabelStyle(
                                context,
                                fg == null
                                    ? theme.textTheme.label
                                    : theme.textTheme.label.copyWith(color: fg),
                              ),
                              layered.textStyle,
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
      bodyBuilder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 1, child: ColoredBox(color: c.rule)),
          Padding(
            padding: const EdgeInsets.all(CyberdeckSpacing.regular),
            child: widget.child,
          ),
        ],
      ),
    );
    if (grouped) return section;
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? c.rule,
            width: theme.stroke,
          ),
        ),
        child: section,
      ),
    );
  }
}

// Marks a disclosure of a CyberdeckAccordion: the accordion's panel, of the shape
// [border], holds it, and its header is a heading.
class _InAccordion extends InheritedWidget {
  const _InAccordion({
    required this.border,
    required this.isFirst,
    required this.isLast,
    required super.child,
  });

  final OutlinedBorder border;
  final bool isFirst;
  final bool isLast;

  static _InAccordion? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>();

  @override
  bool updateShouldNotify(_InAccordion old) =>
      old.border != border || old.isFirst != isFirst || old.isLast != isLast;
}

// A header's part of a panel of the shape [border]: with the panel's upper
// corners where it is the first in it, and the lower ones where it is the last.
class _HeaderClipper extends CustomClipper<Path> {
  const _HeaderClipper(
    this.border,
    this.direction, {
    required this.isFirst,
    required this.isLast,
  });

  final OutlinedBorder border;
  final TextDirection direction;
  final bool isFirst;
  final bool isLast;

  @override
  Path getClip(Size size) {
    // The panel goes on past the header, further than a corner reaches.
    final on = size.longestSide;
    return border.getOuterPath(
      Rect.fromLTRB(
        0,
        isFirst ? 0 : -on,
        size.width,
        isLast ? size.height : size.height + on,
      ),
      textDirection: direction,
    );
  }

  @override
  bool shouldReclip(_HeaderClipper old) =>
      old.border != border ||
      old.direction != direction ||
      old.isFirst != isFirst ||
      old.isLast != isLast;
}

/// Several [CyberdeckDisclosure]s below each other, of which one or, with
/// [multiple], several can be open.
///
/// Give each a [CyberdeckDisclosure.value]. With a keyboard, the arrow keys
/// move between them.
///
/// ```dart
/// CyberdeckAccordion<String>(multiple: false, initiallyExpanded: const {'meta'}, children: const [CyberdeckDisclosure(value: 'meta', title: Text('Metadata'), child: Text('ISBN 978-0-441-47812-5')), CyberdeckDisclosure(value: 'loans', title: Text('Loans'), child: Text('Two out, one due Friday.'))])
/// ```
class CyberdeckAccordion<T> extends StatelessWidget {
  /// A list of [children].
  const CyberdeckAccordion({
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
         'every section of a multiple accordion can shut',
       );

  /// The sections, each with a value.
  final List<Widget> children;

  /// The open sections, if you keep the state yourself; null lets it keep its
  /// own.
  final Set<T>? expanded;

  /// The sections that are open at first, if you don't give [expanded].
  final Set<T> initiallyExpanded;

  /// Called with the open sections when one opens or closes.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether several can be open at once.
  final bool multiple;

  /// Whether the open one can be closed, where only one can be open.
  final bool collapsible;

  /// The style of the panel, over [CyberdeckThemeData.disclosureStyle] and
  /// [CyberdeckThemeData.cardStyle]. Doesn't use `foregroundColor`, `padding`
  /// and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.disclosureStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return RawAccordion<T>(
      expanded: expanded,
      initiallyExpanded: initiallyExpanded,
      onExpansionChanged: onExpansionChanged,
      multiple: multiple,
      collapsible: collapsible,
      child: cyberdeckSized(
        layered,
        DecoratedBox(
          decoration: ShapeDecoration(
            color: layered.backgroundColor ?? c.surface,
            shape: cyberdeckEdged(
              border,
              layered.side,
              color: layered.sideColor ?? c.rule,
              width: theme.stroke,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  SizedBox(height: 1, child: ColoredBox(color: c.rule)),
                _InAccordion(
                  border: border,
                  isFirst: i == 0,
                  isLast: i == children.length - 1,
                  child: child,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

/// A table to read. For one that can be sorted or whose rows can be chosen, use
/// a [CyberdeckDataTable].
///
/// ```dart
/// const CyberdeckTable(columns: [Text('Title'), Text('Pages')], rows: [[Text('Piranesi'), Text('272')]])
/// ```
class CyberdeckTable extends StatelessWidget {
  /// A table with [rows] and [columns].
  const CyberdeckTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// The titles of the columns. A [Text] is written in capitals.
  final List<Widget> columns;

  /// The rows, each with a cell for every column. A [Text] is on one line.
  final List<List<Widget>> rows;

  /// Its style, over [CyberdeckThemeData.tableStyle] and
  /// [CyberdeckThemeData.cardStyle]. `textStyle` is for the cells. Doesn't use
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.tableStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final cellPad =
        layered.padding(dir) ??
        const EdgeInsets.symmetric(
          horizontal: CyberdeckSpacing.regular,
          vertical: CyberdeckSpacing.medium,
        );
    return cyberdeckRowsPanel(
      context,
      color: layered.backgroundColor ?? c.surface,
      shape: cyberdeckEdged(
        border,
        layered.side,
        color: layered.sideColor ?? c.edge,
        width: theme.stroke,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: c.well,
              border: Border(
                bottom: BorderSide(
                  color: c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.regular,
                vertical: CyberdeckSpacing.small,
              ),
              child: Row(
                children: [
                  for (final col in columns)
                    Expanded(
                      child: cyberdeckText(
                        context,
                        col,
                        caps: true,
                        inherit: false,
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(color: c.textMuted),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (final (i, row) in rows.indexed)
            DecoratedBox(
              decoration: BoxDecoration(
                border: i == rows.length - 1
                    ? null
                    : Border(bottom: BorderSide(color: c.rule)),
              ),
              child: Padding(
                padding: cellPad,
                child: Row(
                  children: [
                    for (final cell in row)
                      Expanded(
                        child: cyberdeckText(
                          context,
                          cell,
                          style: cyberdeckTextOf(
                            layered.foregroundColor == null
                                ? theme.textTheme.body
                                : theme.textTheme.body.copyWith(
                                    color: layered.foregroundColor,
                                  ),
                            layered.textStyle,
                          ),
                          overflow: TextOverflow.ellipsis,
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

/// A table that can be sorted by its columns, with pages and rows that can be
/// chosen or opened. For a plain one, use a [CyberdeckTable].
///
/// ```dart
/// CyberdeckDataTable<String>(controller: RawDataTableController(rows: const ['Piranesi'], columns: [RawDataColumn(id: 'title', label: 'Title', sortKey: (r) => r)]), cellBuilder: (context, row, col) => Text(row))
/// ```
class CyberdeckDataTable<R> extends StatelessWidget {
  /// A table of what [controller] has.
  const CyberdeckDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.detailBuilder,
    this.selectable = true,
    this.onActivate,
    this.style,
  });

  /// The rows and the columns, with their sorting, the page that is shown and
  /// the chosen rows.
  final RawDataTableController<R> controller;

  /// Builds a cell.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Builds what is shown below a row when it is opened with the arrow at its
  /// start; null for a row without that.
  final Widget? Function(BuildContext context, R row)? detailBuilder;

  /// Whether rows can be chosen, with a checkbox before each.
  final bool selectable;

  /// Called with a row on Enter, or when it is pressed if rows can't be chosen.
  final ValueChanged<R>? onActivate;

  /// Its style, over [CyberdeckThemeData.cardStyle]. Doesn't use
  /// `foregroundColor`.
  final CyberdeckStyle? style;

  // The chevron's room at a row's start.
  static const double _opener = 36;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([
      style,
      theme.dataTableStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      cyberdeckRowsPanel(
        context,
        color: layered.backgroundColor ?? c.surface,
        shape: cyberdeckEdged(
          border,
          layered.side,
          color: layered.sideColor ?? c.edge,
          width: theme.stroke,
        ),
        child: RawDataTable<R>(
          controller: controller,
          selectable: selectable,
          onActivate: onActivate,
          detailBuilder: detailBuilder,
          motion: CyberdeckMotion.of(context, own: layered.motion).travel,
          // On the well, a lit bar along its start as far as the row reaches.
          detailRowBuilder: (context, row, detail, animation) => SizeTransition(
            sizeFactor: animation,
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: double.infinity,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.well,
                  border: BorderDirectional(
                    start: BorderSide(
                      color: c.brightness == Brightness.dark
                          ? c.fill
                          : c.fillEdge,
                      width: 3,
                    ),
                    bottom: BorderSide(color: c.rule),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: CyberdeckSpacing.regular + _opener,
                    end: CyberdeckSpacing.regular,
                    top: CyberdeckSpacing.medium,
                    bottom: CyberdeckSpacing.regular,
                  ),
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.secondary.copyWith(color: c.text),
                    child: detail,
                  ),
                ),
              ),
            ),
          ),
          headerRowBuilder: (context, cells) => DecoratedBox(
            decoration: BoxDecoration(
              color: c.well,
              border: Border(
                bottom: BorderSide(
                  color: c.fillEdge,
                  width: theme.stroke * 1.5,
                ),
              ),
            ),
            child: Padding(
              padding:
                  layered.padding(dir) ??
                  const EdgeInsets.symmetric(
                    horizontal: CyberdeckSpacing.regular,
                    vertical: CyberdeckSpacing.small,
                  ),
              child: Row(
                children: [
                  if (detailBuilder != null) const SizedBox(width: _opener),
                  if (selectable) const SizedBox(width: 36),
                  for (final cell in cells) Expanded(child: cell),
                ],
              ),
            ),
          ),
          // A heading that sorts answers as a row does: the text's ink
          // over it under the pointer and a press, the keys' pips round it.
          headerBuilder: (context, col, sort, states) => CyberdeckPips(
            shown: states.contains(WidgetState.focused),
            color: c.focus,
            border: const RoundedRectangleBorder(),
            spec: const CyberdeckPipSpec.cut(4),
            child: ColoredBox(
              // The keys' heading takes the pointer's wash too: its pips
              // alone are small on a wide column.
              color: cyberdeckTouchedFill(c, {
                ...states,
                if (states.contains(WidgetState.focused)) WidgetState.hovered,
              }, c.well.withValues(alpha: 0)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: col.numeric
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  children: [
                    Flexible(
                      child: DefaultTextStyle(
                        style: cyberdeckLabelStyle(
                          context,
                          theme.textTheme.caption.copyWith(
                            color: sort != null || cyberdeckTouched(states)
                                ? c.text
                                : c.textMuted,
                          ),
                        ),
                        child: cyberdeckCaps(
                          context,
                          col.labelWidget ?? Text(col.label),
                        ),
                      ),
                    ),
                    if (sort != null) ...[
                      const SizedBox(width: CyberdeckSpacing.tight),
                      cyberdeckGlyph(
                        context,
                        sort == RawSortDirection.ascending
                            ? RawGlyph.sortAscending
                            : RawGlyph.sortDescending,
                        size: 14,
                        color: c.lineText,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // Numbers stand at their column's end, under their heading.
          cellBuilder: (context, row, column) => column.numeric
              ? Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: cellBuilder(context, row, column),
                )
              : cellBuilder(context, row, column),
          rowBuilder: (context, row, cells) {
            final sel = row.selected;
            // Under the pointer or a press a row takes the text's ink, as
            // a list's row; the chosen row keeps its block.
            final fill = sel
                ? c.fill
                : cyberdeckTouchedFill(c, row.states, c.surface);
            final ink = sel ? c.onFill : c.text;
            return DecoratedBox(
              decoration: BoxDecoration(
                color: fill,
                border: Border(bottom: BorderSide(color: c.rule)),
              ),
              child: Padding(
                padding:
                    layered.padding(dir) ??
                    const EdgeInsets.symmetric(
                      horizontal: CyberdeckSpacing.regular,
                      vertical: CyberdeckSpacing.small,
                    ),
                child: DefaultTextStyle(
                  style: cyberdeckTextOf(
                    theme.textTheme.body.copyWith(color: ink),
                    layered.textStyle,
                  ),
                  child: Row(
                    children: [
                      if (detailBuilder != null)
                        SizedBox(
                          width: _opener,
                          child: switch (row.toggleExpanded) {
                            null => null,
                            final toggle => _opens(
                              context,
                              row.isExpanded,
                              ink,
                              toggle,
                            ),
                          },
                        ),
                      if (selectable)
                        SizedBox(
                          width: 36,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: CyberdeckCheckIndicator(
                              value: sel,
                              states: row.states,
                            ),
                          ),
                        ),
                      for (final cell in cells) Expanded(child: cell),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // The chevron a press opens the row by; the row itself says whether it is open.
  Widget _opens(
    BuildContext context,
    bool open,
    Color ink,
    VoidCallback toggle,
  ) => ExcludeSemantics(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: toggle,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          height: 32,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: cyberdeckGlyph(
              context,
              open ? RawGlyph.expand : RawGlyph.chevronEnd,
              size: 18,
              color: ink,
            ),
          ),
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('selectable', value: selectable, ifTrue: 'selectable'))
      ..add(ObjectFlagProperty<ValueChanged<R>>.has('onActivate', onActivate))
      ..add(
        ObjectFlagProperty<Widget? Function(BuildContext context, R row)>.has(
          'detailBuilder',
          detailBuilder,
        ),
      );
  }
}

/// A line between two sections, with an optional [label] in it.
///
/// ```dart
/// const CyberdeckDivider(label: Text('Reading notes'))
/// ```
class CyberdeckDivider extends StatelessWidget {
  /// A line, with [label] in the middle if there is one.
  const CyberdeckDivider({super.key, this.label, this.style});

  /// The label. A [Text] is written in capitals.
  final Widget? label;

  /// Its style, over [CyberdeckThemeData.dividerStyle]: `sideColor` or `side`
  /// is the line, `foregroundColor` the label, `backgroundColor` the marks at
  /// its ends and `padding` the space around the label. Doesn't use `shape`,
  /// `borderRadius` and `corners`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.dividerStyle], const {});
    final showNodes = theme.effects.connectors;
    final side = layered.side;
    final rule = side?.color ?? layered.sideColor ?? c.rule;
    final weight = side?.width ?? 1.0;
    if (label == null) {
      return ExcludeSemantics(
        child: SizedBox(
          height: layered.minimumSize?.height ?? 8,
          width: double.infinity,
          child: CustomPaint(
            painter: _DividerPainter(
              ruleColor: rule,
              nodeColor: layered.backgroundColor ?? cyberdeckRailColor(c),
              showNodes: showNodes,
              weight: weight,
            ),
          ),
        ),
      );
    }
    return cyberdeckSized(
      layered,
      Row(
        children: [
          Expanded(
            child: SizedBox(
              height: weight,
              child: ColoredBox(color: rule),
            ),
          ),
          Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsets.symmetric(horizontal: CyberdeckSpacing.small),
            child: cyberdeckText(
              context,
              label!,
              caps: true,
              inherit: false,
              style: cyberdeckTextOf(
                cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(
                    color: layered.foregroundColor ?? c.textMuted,
                  ),
                ),
                layered.textStyle,
              ),
            ),
          ),
          Expanded(
            child: SizedBox(
              height: weight,
              child: ColoredBox(color: rule),
            ),
          ),
        ],
      ),
    );
  }
}

class _DividerPainter extends CustomPainter {
  const _DividerPainter({
    required this.ruleColor,
    required this.nodeColor,
    required this.showNodes,
    this.weight = 1,
  });

  final Color ruleColor;
  final Color nodeColor;
  final bool showNodes;
  final double weight;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final inset = showNodes ? 6.0 : 0.0;
    canvas.drawLine(
      Offset(inset, cy),
      Offset(size.width - inset, cy),
      Paint()
        ..color = ruleColor
        ..strokeWidth = weight,
    );
    if (!showNodes) return;
    final p = Paint()..color = nodeColor;
    paintCyberdeckDiamond(canvas, Offset(2.5, cy), 2.5, p);
    paintCyberdeckDiamond(canvas, Offset(size.width - 2.5, cy), 2.5, p);
  }

  @override
  bool shouldRepaint(_DividerPainter old) =>
      old.ruleColor != ruleColor ||
      old.nodeColor != nodeColor ||
      old.showNodes != showNodes ||
      old.weight != weight;
}

/// A scroll view with a scroll bar that can be dragged.
///
/// ```dart
/// CyberdeckScrollArea(controller: ScrollController(), child: const SizedBox(height: 120))
/// ```
class CyberdeckScrollArea extends StatefulWidget {
  /// A scroll bar for [child].
  const CyberdeckScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.visibility = RawScrollbarVisibility.always,
    this.style,
  });

  /// The scroll view.
  final Widget child;

  /// The scroll controller; null creates one.
  final ScrollController? controller;

  /// When the scroll bar is visible.
  final RawScrollbarVisibility visibility;

  /// Its style, over [CyberdeckThemeData.scrollAreaStyle]: `backgroundColor` is
  /// behind the bar, `sideColor` the bar, `foregroundColor` the bar while it is
  /// used, and the width of `side` its thickness. Uses only `backgroundColor`,
  /// `foregroundColor`, `sideColor`, `overlayColor` and `side`.
  final CyberdeckStyle? style;

  @override
  State<CyberdeckScrollArea> createState() => _CyberdeckScrollAreaState();
}

class _CyberdeckScrollAreaState extends State<CyberdeckScrollArea> {
  ScrollController? _own;

  // Whether the keys hold the area: the frame is built with it, and the
  // thumb, laid out after the frame, reads it.
  bool _keyed = false;

  ScrollController get _controller =>
      widget.controller ?? (_own ??= ScrollController());

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([widget.style, theme.scrollAreaStyle], const {});
    return RawScrollArea(
      controller: _controller,
      visibility: widget.visibility,
      thickness: layered.side?.width ?? 10,
      // The keys on the area: pips stand at its corners, and the thumb the
      // arrows move lights.
      frameBuilder: (context, states, area) {
        _keyed = states.contains(WidgetState.focused);
        return CyberdeckPips(
          shown: _keyed,
          color: c.focus,
          border: const RoundedRectangleBorder(),
          spec: const CyberdeckPipSpec.cut(10),
          child: area,
        );
      },
      trackBuilder: (context, details) =>
          ColoredBox(color: layered.backgroundColor ?? c.well),
      thumbBuilder: (context, details) {
        final active =
            _keyed ||
            details.states.contains(WidgetState.dragged) ||
            details.states.contains(WidgetState.hovered);
        return ColoredBox(
          color: cyberdeckOverlay(
            layered,
            details.states,
            active
                ? layered.foregroundColor ??
                      (c.brightness == Brightness.dark ? c.fill : c.fillEdge)
                : layered.sideColor ?? c.edge,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Two panes with a line between them that can be dragged, or moved with the
/// arrow keys.
///
/// ```dart
/// const CyberdeckSplitView(first: Text('List'), second: Text('Detail'))
/// ```
class CyberdeckSplitView extends StatelessWidget {
  /// The panes [first] and [second].
  const CyberdeckSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.45,
    this.onChanged,
    this.style,
  });

  /// The pane at the start, or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Whether the panes are beside each other or below each other.
  final Axis axis;

  /// The share of the first pane at first, from 0 to 1.
  final double initialFraction;

  /// Called with the new share of the first pane.
  final ValueChanged<double>? onChanged;

  /// The style of the line, over [CyberdeckThemeData.splitViewStyle]:
  /// `backgroundColor` is the line, `foregroundColor` its handle, `sideColor`
  /// or `side` its edges, and the shorter side of `minimumSize` its thickness.
  /// Doesn't use `shape`, `borderRadius`, `corners`, `padding` and `textStyle`.
  /// Also uses `overlayColor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.splitViewStyle], const {});
    final rule = layered.side ?? BorderSide(color: layered.sideColor ?? c.rule);
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      initialFraction: initialFraction,
      onChanged: onChanged,
      dividerThickness: cyberdeckIndicatorSize(
        layered,
        Size.square(layered.minimumSize?.shortestSide ?? 6),
      ).shortestSide,
      dividerBuilder: (context, states, dividerAxis) {
        final active =
            states.contains(WidgetState.dragged) ||
            states.contains(WidgetState.focused) ||
            states.contains(WidgetState.hovered);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: cyberdeckOverlay(
              layered,
              states,
              active ? c.fill : layered.backgroundColor ?? c.well,
            ),
            border: dividerAxis == Axis.horizontal
                ? Border.symmetric(vertical: rule)
                : Border.symmetric(horizontal: rule),
          ),
          child: Center(
            child: SizedBox(
              width: dividerAxis == Axis.horizontal ? 2 : 24,
              height: dividerAxis == Axis.horizontal ? 24 : 2,
              child: ColoredBox(
                color: active ? c.onFill : layered.foregroundColor ?? c.edge,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pictures or cards of which one is shown at a time, with buttons and dots
/// below to change it. It can be swiped, and the arrow keys change it too.
///
/// ```dart
/// CyberdeckCarousel(itemCount: 3, itemBuilder: (context, i) => Center(child: Text('Slide ${i + 1}')))
/// ```
class CyberdeckCarousel extends StatelessWidget {
  /// A carousel of [itemCount] slides, built by [itemBuilder].
  const CyberdeckCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 180,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// How many slides there are.
  final int itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder itemBuilder;

  /// The height of a slide.
  final double height;

  /// Changes the slide from outside, and says which one is shown. Dispose it
  /// yourself.
  ///
  /// ```dart
  /// CyberdeckCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// The name for a screen reader; null takes
  /// [RawWidgetsLocalizations.carouselLabel], in the app's language.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.carouselStyle]. Doesn't use
  /// `foregroundColor`, `padding` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.carouselStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final cut = cyberdeckCut(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    ).defaultCut;
    final words = RawWidgetsLocalizations.of(context);
    return cyberdeckSized(
      layered,
      RawCarousel(
        itemCount: itemCount,
        itemBuilder: itemBuilder,
        semanticLabel: semanticLabel,
        controller: controller,
        layoutBuilder: (context, viewport, controls) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // The keys on the slides: pips at the frame's cut corners.
            CyberdeckPips(
              shown: controls.focused,
              color: c.focus,
              border: border,
              spec: CyberdeckPipSpec.cut(cut),
              child: cyberdeckRowsPanel(
                context,
                color: layered.backgroundColor ?? c.surface,
                shape: cyberdeckEdged(
                  border,
                  layered.side,
                  color: layered.sideColor ?? c.edge,
                  width: theme.stroke,
                ),
                child: SizedBox(height: height, child: viewport),
              ),
            ),
            const SizedBox(height: CyberdeckSpacing.small),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CyberdeckIconButton(
                  icon: cyberdeckGlyph(context, RawGlyph.chevronStart),
                  semanticLabel: words.previousPageTooltip,
                  onPressed: controls.previous,
                ),
                // Many pages in a narrow window: their dots come closer
                // rather than run over the keys.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: CyberdeckPageDots(
                      count: controls.count,
                      selectedIndex: controls.page,
                      onChanged: controls.goToPage,
                    ),
                  ),
                ),
                CyberdeckIconButton(
                  icon: cyberdeckGlyph(context, RawGlyph.chevronEnd),
                  semanticLabel: words.nextPageTooltip,
                  onPressed: controls.next,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A list whose rows can be put in another order: with a handle, or with the
/// keyboard.
///
/// ```dart
/// CyberdeckReorderableList<String>(items: const ['Piranesi', 'Middlemarch'], labelOf: (s) => s, onReorder: (a, b) {})
/// ```
class CyberdeckReorderableList<T extends Object> extends StatelessWidget {
  /// A list of [items].
  const CyberdeckReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.shrinkWrap = true,
    this.style,
  });

  /// The items in their order.
  final List<T> items;

  /// Called to move the item at `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// The text of an item, for its row and for a screen reader.
  final String Function(T item) labelOf;

  /// Builds what is in a row beside the handle; null shows the [labelOf] text.
  final Widget Function(BuildContext context, T item, Set<WidgetState> states)?
  itemBuilder;

  /// Whether the list is as high as its rows, and doesn't scroll by itself.
  final bool shrinkWrap;

  /// The style of the rows, over [CyberdeckThemeData.reorderableListStyle]:
  /// `foregroundColor` and `iconSize` are for the handle. Doesn't use `shape`,
  /// `borderRadius` and `corners`. Also uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.reorderableListStyle], const {});
    return RawReorderableList<T>(
      items: items,
      onReorder: onReorder,
      labelOf: labelOf,
      shrinkWrap: shrinkWrap,
      itemBuilder: (context, item, reorder) => cyberdeckSized(
        layered,
        DecoratedBox(
          decoration: BoxDecoration(
            color: layered.backgroundColor ?? c.surface,
            border: Border(
              bottom:
                  layered.side ??
                  BorderSide(color: layered.sideColor ?? c.rule),
            ),
          ),
          child: Padding(
            padding:
                layered.padding(dir) ??
                const EdgeInsets.symmetric(
                  horizontal: CyberdeckSpacing.medium,
                  vertical: CyberdeckSpacing.small,
                ),
            child: Row(
              children: [
                reorder.buildHandle(
                  (context, states, _) => RawTapTargetPadding(
                    // The keys on the grip: pips stand round it, a little
                    // out from its dots, and take no room in the row.
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        cyberdeckGlyph(
                          context,
                          RawGlyph.dragHandle,
                          size: layered.iconSize ?? 18,
                          color: states.contains(WidgetState.focused)
                              ? c.focus
                              : layered.foregroundColor ?? c.textMuted,
                        ),
                        Positioned(
                          left: -4,
                          top: -4,
                          right: -4,
                          bottom: -4,
                          child: CyberdeckPips(
                            shown: states.contains(WidgetState.focused),
                            color: c.focus,
                            border: cyberdeckBorder(
                              theme,
                              RawCorner.extraSmall,
                            ),
                            spec: const CyberdeckPipSpec.cut(4),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: CyberdeckSpacing.small),
                Expanded(
                  child: DefaultTextStyle.merge(
                    style: cyberdeckTextOf(
                      theme.textTheme.body,
                      layered.textStyle,
                    ),
                    child:
                        itemBuilder?.call(context, item, const {}) ??
                        Text(labelOf(item)),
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

/// A row that is swiped to show actions behind it.
///
/// ```dart
/// CyberdeckSwipeActions(endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})], child: const Text('Piranesi'))
/// ```
class CyberdeckSwipeActions extends StatelessWidget {
  /// The row [child] with actions behind it.
  const CyberdeckSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// The row.
  final Widget child;

  /// The actions at the start.
  final List<RawSwipeAction> startActions;

  /// The actions at the end.
  final List<RawSwipeAction> endActions;

  /// The style of the actions, over [CyberdeckThemeData.swipeActionsStyle].
  /// Uses only `backgroundColor`, `foregroundColor` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.swipeActionsStyle], const {});
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionExtent: _SwipedWords.width,
      actionBuilder: (context, action, details) {
        final fill = action.isDestructiveAction
            ? c.danger
            : layered.backgroundColor ?? c.fill;
        final ink = action.isDestructiveAction
            ? c.onDanger
            : layered.foregroundColor ?? c.onFill;
        return ColoredBox(
          color: fill,
          child: _SwipedWords(
            child: DefaultTextStyle(
              style: cyberdeckTextOf(
                cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(color: ink),
                ),
                layered.textStyle,
              ),
              child: cyberdeckCaps(
                context,
                action.labelWidget ?? Text(action.label),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// The label of an action behind a row. It has the place it will have when the
/// row is open, and the row uncovers it: in the room that shows it would be
/// broken letter by letter. A label too long for it is set smaller.
class _SwipedWords extends StatelessWidget {
  const _SwipedWords({required this.child});

  /// The width of an action.
  static const double width = 80;

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
    child: OverflowBox(
      minWidth: width,
      maxWidth: width,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.tight,
          ),
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    ),
  );
}

/// Refreshes a list when somebody pulls it down at its top.
///
/// ```dart
/// CyberdeckRefreshIndicator(onRefresh: () async {}, child: ListView(children: const [Text('Row')]))
/// ```
class CyberdeckRefreshIndicator extends StatelessWidget {
  /// Refreshes [child] with [onRefresh].
  const CyberdeckRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Called to refresh the list. It is shown as loading until the Future
  /// completes.
  final Future<void> Function() onRefresh;

  /// The scroll view.
  final Widget child;

  /// The style of its [CyberdeckSpinner], over
  /// [CyberdeckThemeData.refreshIndicatorStyle]: `iconSize` is its size. Uses
  /// only `foregroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final spinner =
        style?.merge(theme.refreshIndicatorStyle) ??
        theme.refreshIndicatorStyle;
    final size = RawStyleOf([spinner], const {}).iconSize ?? 24;
    return RawRefreshIndicator(
      onRefresh: onRefresh,
      indicatorBuilder: (context, details) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: details.extent > 4
              ? cyberdeckSized(
                  RawStyleOf([spinner], const {}),
                  CyberdeckSpinner(size: size, style: spinner),
                )
              : const SizedBox.shrink(),
        ),
      ),
      child: child,
    );
  }
}

/// Rows with other rows inside, such as folders.
///
/// ```dart
/// CyberdeckTreeView<String>(controller: RawTreeController(roots: const ['Fiction'], childrenOf: (_) => const []), labelOf: (s) => s)
/// ```
class CyberdeckTreeView<T extends Object> extends StatelessWidget {
  /// A tree of what [controller] has.
  const CyberdeckTreeView({
    super.key,
    required this.controller,
    required this.labelOf,
    this.itemBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// The rows, with those that are open or chosen.
  final RawTreeController<T> controller;

  /// The label of a row, which a screen reader reads too.
  final String Function(T node) labelOf;

  /// Builds what is in a row after its arrow; null shows the [labelOf] text.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  itemBuilder;

  /// Called when a row is opened with Enter, or when one without rows inside is
  /// pressed.
  final ValueChanged<T>? onActivate;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the rows, over [CyberdeckThemeData.treeStyle]. Doesn't use
  /// `sideColor`, `side`, `shape`, `borderRadius` and `corners`. Also uses
  /// `overlayColor` and `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    return RawTree<T>(
      controller: controller,
      labelOf: labelOf,
      onActivate: onActivate,
      semanticLabel: semanticLabel,
      rowBuilder: (context, item) {
        final states = item.states;
        final layered = RawStyleOf([style, theme.treeStyle], states);
        final sel = item.selected;
        final focused = states.contains(WidgetState.focused);
        final hovered = states.contains(WidgetState.hovered);
        final surface = layered.backgroundColor ?? c.surface;
        // A wash over the row's own surface, never see-through; held, the
        // deepest (a finger draws no hover).
        final rest = states.contains(WidgetState.pressed)
            ? Color.alphaBlend(c.text.withValues(alpha: 0.12), surface)
            : focused
            ? Color.alphaBlend(c.text.withValues(alpha: 0.08), surface)
            : hovered
            ? Color.alphaBlend(c.text.withValues(alpha: 0.05), surface)
            : surface;
        final restInk = layered.foregroundColor ?? c.text;
        final chosen = cyberdeckChosen(theme, rest: rest, restColor: restInk);
        final fill = cyberdeckOverlay(
          layered,
          states,
          sel ? chosen.fill : rest,
        );
        final ink = sel ? chosen.ink : restInk;
        final pad = layered.padding(dir);
        return ConstrainedBox(
          constraints: cyberdeckConstraints(layered, minHeight: 40),
          child: CustomPaint(
            foregroundPainter: sel ? chosen.mark : null,
            child: ColoredBox(
              color: fill,
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start:
                      (pad?.left ?? CyberdeckSpacing.medium) +
                      item.row.depth * 20.0,
                  end: pad?.right ?? CyberdeckSpacing.medium,
                  top: pad?.top ?? CyberdeckSpacing.small,
                  bottom: pad?.bottom ?? CyberdeckSpacing.small,
                ),
                child: Row(
                  children: [
                    if (item.hasChildren)
                      GestureDetector(
                        onTap: item.toggle,
                        child: cyberdeckGlyph(
                          context,
                          item.expanded ? RawGlyph.expand : RawGlyph.chevronEnd,
                          size: layered.iconSize ?? 16,
                          color: sel ? ink : c.lineText,
                        ),
                      )
                    else
                      SizedBox(width: layered.iconSize ?? 16),
                    const SizedBox(width: CyberdeckSpacing.small),
                    Expanded(
                      child: DefaultTextStyle.merge(
                        style: cyberdeckTextOf(
                          theme.textTheme.body.copyWith(
                            color: ink,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                          ),
                          layered.textStyle,
                        ),
                        child:
                            itemBuilder?.call(context, item.row.node, states) ??
                            Text(labelOf(item.row.node)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// An event of a [CyberdeckTimeline].
@immutable
class CyberdeckTimelineItem {
  /// An event with [title].
  const CyberdeckTimelineItem({
    required this.title,
    this.time,
    this.detail,
    this.active = false,
    this.mark,
  });

  /// What happened.
  final Widget title;

  /// When it happened.
  final Widget? time;

  /// More text below the title.
  final Widget? detail;

  /// Whether it is highlighted, such as the current one.
  final bool active;

  /// A mark in place of the usual one, such as a `CyberdeckWorkMark`. It is 20
  /// wide with the normal text size.
  final Widget? mark;
}

/// Events below each other along a line, such as the history of an order.
///
/// ```dart
/// const CyberdeckTimeline(items: [CyberdeckTimelineItem(title: Text('Started Piranesi'), time: Text('NOV 20'), active: true)])
/// ```
class CyberdeckTimeline extends StatelessWidget {
  /// A timeline with [items].
  const CyberdeckTimeline({super.key, required this.items, this.style});

  /// The events, from the top.
  final List<CyberdeckTimelineItem> items;

  /// Its style, over [CyberdeckThemeData.timelineStyle]: `sideColor` or `side`
  /// is the line, `backgroundColor` the mark of an active event,
  /// `foregroundColor` the others, and `textStyle` is for the titles. Doesn't
  /// use `shape`, `borderRadius` and `corners`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
    final markSize = MediaQuery.textScalerOf(context).scale(20);
    final rail = items.any((item) => item.mark != null)
        ? math.max(24.0, markSize + 4)
        : 24.0;
    return cyberdeckSized(
      layered,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, item) in items.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: rail,
                    child: CustomPaint(
                      painter: _TimelineNodePainter(
                        nodeColor: item.active
                            ? layered.backgroundColor ??
                                  (c.brightness == Brightness.dark
                                      ? c.fill
                                      : c.fillEdge)
                            : layered.foregroundColor ?? cyberdeckRailColor(c),
                        railColor:
                            layered.side?.color ?? layered.sideColor ?? c.rule,
                        railWidth: layered.side?.width ?? 1.5,
                        isFirst: i == 0,
                        isLast: i == items.length - 1,
                        mark: item.mark == null ? null : markSize,
                      ),
                      child: item.mark == null
                          ? null
                          : Align(
                              alignment: Alignment.topCenter,
                              child: item.mark,
                            ),
                    ),
                  ),
                  const SizedBox(width: CyberdeckSpacing.small),
                  Expanded(
                    child: Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          EdgeInsets.only(
                            bottom: i == items.length - 1
                                ? 0
                                : CyberdeckSpacing.regular,
                          ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: cyberdeckText(
                                  context,
                                  item.title,
                                  style: cyberdeckTextOf(
                                    theme.textTheme.bodyStrong,
                                    layered.textStyle,
                                  ),
                                ),
                              ),
                              if (item.time != null)
                                cyberdeckText(
                                  context,
                                  item.time!,
                                  style: theme.textTheme.mono.copyWith(
                                    fontSize: 11,
                                    color: c.textMuted,
                                  ),
                                ),
                            ],
                          ),
                          if (item.detail != null) ...[
                            const SizedBox(height: CyberdeckSpacing.tight),
                            cyberdeckText(
                              context,
                              item.detail!,
                              style: theme.textTheme.secondary,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineNodePainter extends CustomPainter {
  const _TimelineNodePainter({
    required this.nodeColor,
    required this.railColor,
    this.railWidth = 1.5,
    required this.isFirst,
    required this.isLast,
    this.mark,
  });

  final Color nodeColor;
  final Color railColor;
  final double railWidth;
  final bool isFirst;
  final bool isLast;

  /// The height of a mark of your own, if there is one.
  final double? mark;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 10.0;
    final rail = Paint()
      ..color = railColor
      ..strokeWidth = railWidth;
    if (mark case final mark?) {
      if (!isLast) {
        canvas.drawLine(Offset(cx, mark + 2), Offset(cx, size.height), rail);
      }
      return;
    }
    if (!isFirst) canvas.drawLine(Offset(cx, 0), Offset(cx, cy - 5), rail);
    if (!isLast) {
      canvas.drawLine(Offset(cx, cy + 5), Offset(cx, size.height), rail);
    }
    paintCyberdeckDiamond(
      canvas,
      Offset(cx, cy),
      4.5,
      Paint()..color = nodeColor,
    );
  }

  @override
  bool shouldRepaint(_TimelineNodePainter old) =>
      old.nodeColor != nodeColor ||
      old.railColor != railColor ||
      old.railWidth != railWidth ||
      old.isFirst != isFirst ||
      old.isLast != isLast ||
      old.mark != mark;
}

/// The picture or the initials of a person.
///
/// ```dart
/// const CyberdeckAvatar(initials: 'UL')
/// ```
class CyberdeckAvatar extends StatelessWidget {
  /// An avatar with [initials], or with [child].
  const CyberdeckAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.style,
  });

  /// One or two letters.
  final String? initials;

  /// A picture or an icon in place of the initials.
  final Widget? child;

  /// Its width.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [CyberdeckThemeData.avatarStyle] and
  /// [CyberdeckThemeData.tagStyle]. Doesn't use `padding`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.avatarStyle,
      theme.tagStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.small,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      Semantics(
        label: semanticLabel ?? initials,
        // The name in place of the initials drawn, not beside them.
        excludeSemantics: child == null,
        child: SizedBox.square(
          dimension: size,
          child: cyberdeckRowsPanel(
            context,
            color: layered.backgroundColor ?? c.well,
            shape: cyberdeckEdged(
              border,
              layered.side,
              color: layered.sideColor ?? c.edge,
              width: theme.stroke * 1.5,
            ),
            child: Center(
              child:
                  child ??
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: size / 8),
                    // Large text stays inside the tile.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        theme.textTheme.lettering.capitals
                            // Each letter on its own: initials are not a word.
                            ? [
                                for (final letter
                                    in (initials ?? '').characters.toList())
                                  upperCaseFor(
                                    letter,
                                    Localizations.maybeLocaleOf(context),
                                  ),
                              ].join()
                            : initials ?? '',
                        style: cyberdeckTextOf(
                          theme.textTheme.mono.copyWith(
                            // By default a third of the size, kept between 11
                            // and 18 px; a text style's size as given.
                            fontSize: (size * 0.35).clamp(11.0, 18.0),
                            fontWeight: FontWeight.w700,
                            color: layered.foregroundColor ?? c.text,
                          ),
                          layered.textStyle,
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

/// The pictures of several people beside each other, and how many more there
/// are.
///
/// ```dart
/// const CyberdeckAvatarGroup(avatars: [CyberdeckAvatar(initials: 'UL'), CyberdeckAvatar(initials: 'SC')], overflowCount: 3)
/// ```
class CyberdeckAvatarGroup extends StatelessWidget {
  /// A group of [avatars].
  const CyberdeckAvatarGroup({
    super.key,
    required this.avatars,
    this.overflowCount = 0,
    this.size = 36,
    this.spacing = CyberdeckSpacing.tight,
    this.style,
  });

  /// The avatars.
  final List<CyberdeckAvatar> avatars;

  /// How many more there are; 0 for none.
  final int overflowCount;

  /// The size of the one that says how many more there are.
  final double size;

  /// The space between them, also between two rows.
  final double spacing;

  /// The style of the one that says how many more there are, as that of
  /// [CyberdeckAvatar]. Doesn't use `padding`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final rest = RawWidgetsLocalizations.of(context)
        .formatDecimal(overflowCount);
    return RawWrap(
      spacing: spacing,
      runSpacing: spacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...avatars,
        if (overflowCount > 0)
          CyberdeckAvatar(
            // The sign before the figure right to left too.
            initials: '\u2066+$rest\u2069',
            semanticLabel: '+$rest',
            size: size,
            style: style,
          ),
      ],
    );
  }
}

/// A small number, such as how many messages are new.
///
/// ```dart
/// const CyberdeckBadge(count: 6)
/// ```
class CyberdeckBadge extends StatelessWidget {
  /// A badge with [count] or [label].
  const CyberdeckBadge({
    super.key,
    this.count,
    this.label,
    this.tone = CyberdeckTagTone.fill,
    this.style,
  });

  /// The number.
  final int? count;

  /// What is shown in place of [count].
  final Widget? label;

  /// What it means; it decides the colour.
  final CyberdeckTagTone tone;

  /// Its style, over [CyberdeckThemeData.badgeStyle] and
  /// [CyberdeckThemeData.tagStyle].
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.badgeStyle,
      theme.tagStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final (fill, ink, edge) = switch (tone) {
      CyberdeckTagTone.fill => (c.fill, c.onFill, c.fillEdge),
      CyberdeckTagTone.danger => (c.danger, c.onDanger, c.danger),
      CyberdeckTagTone.info => (c.surface, c.info, c.info),
      CyberdeckTagTone.success => (c.surface, c.success, c.success),
      CyberdeckTagTone.warning => (c.surface, c.warning, c.warning),
      CyberdeckTagTone.neutral => (c.surface, c.text, c.edge),
    };
    final text =
        label ??
        Text(RawWidgetsLocalizations.of(context).formatDecimal(count ?? 0));
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? fill,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? edge,
            width: theme.stroke,
          ),
        ),
        child: Padding(
          padding:
              layered.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.small,
                vertical: CyberdeckSpacing.tight,
              ),
          child: cyberdeckText(
            context,
            text,
            style: cyberdeckTextOf(
              theme.textTheme.mono.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: layered.foregroundColor ?? ink,
              ),
              layered.textStyle,
            ),
          ),
        ),
      ),
    );
  }
}

/// A picture in a frame. While there is none, or if it can't be loaded, the
/// frame shows its name.
///
/// ```dart
/// const CyberdeckMedia(image: AssetImage('assets/cover.webp'), semanticLabel: 'Book cover', aspectRatio: 3 / 4)
/// ```
class CyberdeckMedia extends StatelessWidget {
  /// A frame for [image].
  const CyberdeckMedia({
    super.key,
    required this.semanticLabel,
    this.image,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// What the picture shows, for a screen reader. It is also shown while there
  /// is no picture.
  final String semanticLabel;

  /// The picture; null shows its name.
  final ImageProvider? image;

  /// Its width divided by its height.
  final double aspectRatio;

  /// How the picture fits into the frame.
  final BoxFit fit;

  /// Its style, over [CyberdeckThemeData.mediaStyle] and
  /// [CyberdeckThemeData.cardStyle]. `foregroundColor`, `textStyle` and
  /// `iconSize` are for a frame without a picture. Doesn't use `padding`. Also
  /// uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.mediaStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final fallback = ColoredBox(
      color: layered.backgroundColor ?? c.well,
      // Large words on a small plate: the whole of it is set smaller.
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(CyberdeckSpacing.tight),
          child: CyberdeckWholeWords(
            fitsHeight: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                cyberdeckGlyph(
                  context,
                  CyberdeckGlyph.image,
                  size: layered.iconSize ?? 24,
                  color: c.textFaint,
                ),
                const SizedBox(height: CyberdeckSpacing.tight),
                Text(
                  theme.textTheme.lettering.capitals
                      ? upperCaseFor(
                          semanticLabel,
                          Localizations.maybeLocaleOf(context),
                        )
                      : semanticLabel,
                  semanticsLabel: semanticLabel,
                  textAlign: TextAlign.center,
                  style: cyberdeckTextOf(
                    theme.textTheme.mono.copyWith(
                      fontSize: 11,
                      color: layered.foregroundColor ?? c.textMuted,
                    ),
                    layered.textStyle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Widget content = fallback;
    if (image case final picture?) {
      content = Image(
        image: picture,
        fit: fit,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stack) => fallback,
      );
    }
    return cyberdeckSized(
      layered,
      Semantics(
        image: true,
        label: semanticLabel,
        // Without its picture the plate prints the same words.
        excludeSemantics: true,
        child: AspectRatio(
          aspectRatio: aspectRatio,
          child: cyberdeckRowsPanel(
            context,
            color: layered.backgroundColor ?? c.well,
            shape: cyberdeckEdged(
              border,
              layered.side,
              color: layered.sideColor ?? c.edge,
              width: theme.stroke,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// A name and its value in a [CyberdeckDescriptionList].
@immutable
class CyberdeckDescriptionEntry {
  /// The [value] of [term].
  const CyberdeckDescriptionEntry({required this.term, required this.value});

  /// The name. A [Text] is written in capitals.
  final Widget term;

  /// The value.
  final Widget value;
}

/// Names with a value for each, such as the details of a booking.
///
/// ```dart
/// const CyberdeckDescriptionList(entries: [CyberdeckDescriptionEntry(term: Text('Pages'), value: Text('304'))])
/// ```
class CyberdeckDescriptionList extends StatelessWidget {
  /// A list of [entries].
  const CyberdeckDescriptionList({
    super.key,
    required this.entries,
    this.style,
  });

  /// The lines in their order.
  final List<CyberdeckDescriptionEntry> entries;

  /// Its style, over [CyberdeckThemeData.descriptionListStyle] and
  /// [CyberdeckThemeData.cardStyle]. `padding` is that of each line;
  /// `foregroundColor` and `textStyle` are for the values.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.descriptionListStyle,
      theme.cardStyle,
    ], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    return cyberdeckSized(
      layered,
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? c.rule,
            width: theme.stroke,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, entry) in entries.indexed)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: i == entries.length - 1
                      ? null
                      : Border(bottom: BorderSide(color: c.rule)),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: CyberdeckSpacing.regular,
                        vertical: CyberdeckSpacing.medium,
                      ),
                  // A value goes under its term where large text leaves it no
                  // room beside it.
                  child: RawBesideOrUnder(
                    spacing: CyberdeckSpacing.medium,
                    underSpacing: CyberdeckSpacing.tight,
                    end: cyberdeckText(
                      context,
                      entry.value,
                      style: cyberdeckTextOf(
                        theme.textTheme.mono.copyWith(
                          fontWeight: FontWeight.w700,
                          color: layered.foregroundColor ?? c.text,
                        ),
                        layered.textStyle,
                      ),
                    ),
                    child: cyberdeckText(
                      context,
                      entry.term,
                      caps: true,
                      inherit: false,
                      style: cyberdeckLabelStyle(
                        context,
                        theme.textTheme.caption.copyWith(color: c.textMuted),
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
}
