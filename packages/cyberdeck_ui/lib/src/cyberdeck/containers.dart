/// Cyberdeck's container and data-display components: [CyberdeckDisclosure],
/// [CyberdeckAccordion],
/// [CyberdeckTable], [CyberdeckDataTable], [CyberdeckDivider],
/// [CyberdeckScrollArea], [CyberdeckSplitView], [CyberdeckCarousel],
/// [CyberdeckReorderableList], [CyberdeckSwipeActions],
/// [CyberdeckRefreshIndicator], [CyberdeckTreeView], [CyberdeckTimeline],
/// [CyberdeckAvatar], [CyberdeckAvatarGroup], [CyberdeckBadge],
/// [CyberdeckMedia], and [CyberdeckDescriptionList].
library;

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

/// A collapsible section on a cut panel, with a crisp chevron: a press on
/// its header opens it at once (no motion: the deck switches, it does not
/// slide). In a [CyberdeckAccordion] the accordion's panel holds it, a rule
/// between each, and the arrows move between the headers; its [value] names
/// it in the accordion's open set.
///
/// A screen reader hears the header as a button that says whether it is
/// expanded, a heading too in an accordion or at a [headingLevel]; what it
/// holds, open, is a region named by its title.
///
/// ```dart
/// const CyberdeckDisclosure(title: Text('Metadata'), child: Text('ISBN 978-0-441-47812-5'))
/// ```
class CyberdeckDisclosure extends StatefulWidget {
  /// A collapsible section titled [title] revealing [child].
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

  /// Header label: a [Text] is set in the label's capitals; any other widget
  /// is laid out as given.
  final Widget title;

  /// What a screen reader says for the header: [title]'s words when null.
  final String? semanticLabel;

  /// Body revealed while expanded.
  final Widget child;

  /// Whether the disclosure starts open, when it keeps its own state.
  final bool initiallyExpanded;

  /// Whether it is open, when the caller keeps it; null: it keeps its own.
  final bool? expanded;

  /// It opened (true) or closed.
  final ValueChanged<bool>? onExpansionChanged;

  /// Its name in a [CyberdeckAccordion]'s open set; null keeps its own
  /// state.
  final Object? value;

  /// The header's level as a heading to a screen reader, 1 to 6, where the
  /// page's outline places it. Null: a heading with no level in an
  /// accordion, none alone.
  final int? headingLevel;

  /// Overrides, over [CyberdeckThemeData.disclosureStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize` and `mouseCursor`.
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
    final grouped = _InAccordion.of(context);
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

// Marks the disclosures of a CyberdeckAccordion: the accordion's panel holds
// them and their headers are headings.
class _InAccordion extends InheritedWidget {
  const _InAccordion({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InAccordion>() != null;

  @override
  bool updateShouldNotify(_InAccordion old) => false;
}

/// An accordion: [children] ([CyberdeckDisclosure]s, each with its own
/// [CyberdeckDisclosure.value]) on one cut panel, a rule between each. One
/// or several open at once ([multiple]); the open one shuts again when
/// [collapsible]. Which are open is the caller's ([expanded], told through
/// [onExpansionChanged]) or the accordion's own from [initiallyExpanded].
///
/// Each header is a Tab stop; while one has the focus, Down and Up move to
/// the next and the previous header, round the ends, and Home and End to the
/// first and the last. Each is a heading to a screen reader.
///
/// ```dart
/// CyberdeckAccordion<String>(multiple: false, initiallyExpanded: const {'meta'}, children: const [CyberdeckDisclosure(value: 'meta', title: Text('Metadata'), child: Text('ISBN 978-0-441-47812-5')), CyberdeckDisclosure(value: 'loans', title: Text('Loans'), child: Text('Two out, one due Friday.'))])
/// ```
class CyberdeckAccordion<T> extends StatelessWidget {
  /// An accordion of [children].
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

  /// The disclosures, each with a value.
  final List<Widget> children;

  /// The open disclosures' values, the caller's; null: its own, from
  /// [initiallyExpanded].
  final Set<T>? expanded;

  /// The disclosures open at first, by value.
  final Set<T> initiallyExpanded;

  /// Called with the open disclosures' values after a press.
  final ValueChanged<Set<T>>? onExpansionChanged;

  /// Whether more than one may stand open.
  final bool multiple;

  /// Whether the open one may be shut again (with none open after).
  final bool collapsible;

  /// The panel's overrides, over [CyberdeckThemeData.disclosureStyle] and
  /// [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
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
          child: _InAccordion(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0)
                    SizedBox(height: 1, child: ColoredBox(color: c.rule)),
                  child,
                ],
              ],
            ),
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

/// A static cut-framed data table with condensed column headers and ruled rows.
///
/// ```dart
/// const CyberdeckTable(columns: [Text('Title'), Text('Pages')], rows: [[Text('Piranesi'), Text('272')]])
/// ```
class CyberdeckTable extends StatelessWidget {
  /// A static table with [columns] and [rows] of cells.
  const CyberdeckTable({
    super.key,
    required this.columns,
    required this.rows,
    this.style,
  });

  /// Column headers: a [Text] is set in the caption's capitals; any other
  /// widget is laid out as given.
  final List<Widget> columns;

  /// Rows of cells matching [columns]: a [Text] is set in the body style, one
  /// line; any other widget is laid out as given.
  final List<List<Widget>> rows;

  /// Overrides, over [CyberdeckThemeData.tableStyle] and
  /// [CyberdeckThemeData.cardStyle]: `textStyle` is the cells'.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding` and `textStyle`.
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
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: layered.backgroundColor ?? c.surface,
        shape: cyberdeckEdged(
          border,
          layered.side,
          color: layered.sideColor ?? c.edge,
          width: theme.stroke,
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: border, textDirection: dir),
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
                            theme.textTheme.caption.copyWith(
                              color: c.textMuted,
                            ),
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
      ),
    );
  }
}

/// A sortable, selectable, paginated data table built on ui_core's
/// [RawDataTable] and [RawDataTableController].
///
/// ```dart
/// CyberdeckDataTable<String>(controller: RawDataTableController(rows: const ['Piranesi'], columns: [RawDataColumn(id: 'title', label: 'Title', sortKey: (r) => r)]), cellBuilder: (context, row, col) => Text(row))
/// ```
class CyberdeckDataTable<R> extends StatelessWidget {
  /// A data table backed by [controller].
  const CyberdeckDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.style,
  });

  /// Table state controller (rows, sort, filter, pagination, selection).
  final RawDataTableController<R> controller;

  /// Builds one cell for a row and column.
  final Widget Function(BuildContext context, R row, RawDataColumn<R> column)
  cellBuilder;

  /// Whether rows show selection checkboxes.
  final bool selectable;

  /// Called when a row is activated.
  final ValueChanged<R>? onActivate;

  /// Overrides, over [CyberdeckThemeData.cardStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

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
      DecoratedBox(
        decoration: ShapeDecoration(
          color: layered.backgroundColor ?? c.surface,
          shape: cyberdeckEdged(
            border,
            layered.side,
            color: layered.sideColor ?? c.edge,
            width: theme.stroke,
          ),
        ),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: border, textDirection: dir),
          child: RawDataTable<R>(
            controller: controller,
            selectable: selectable,
            onActivate: onActivate,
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
            cellBuilder: cellBuilder,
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
      ),
    );
  }
}

/// A horizontal datum divider rule, with optional centered [label] and end
/// diamonds obeying [CyberdeckEffects.connectors].
///
/// ```dart
/// const CyberdeckDivider(label: Text('Reading notes'))
/// ```
class CyberdeckDivider extends StatelessWidget {
  /// A horizontal divider.
  const CyberdeckDivider({super.key, this.label, this.style});

  /// Optional short label centered on the rule: a [Text] is set in the
  /// caption's capitals; any other widget is laid out as given.
  final Widget? label;

  /// Overrides, over [CyberdeckThemeData.dividerStyle]: `edge` or `side`
  /// is the rule's text colour (`side`'s width its weight), `foreground` the
  /// label's, `fill` the end diamonds', `padding` round the label.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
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

/// A flat chamfered scroll area with a crisp cut scrollbar built on ui_core's
/// [RawScrollArea].
///
/// ```dart
/// CyberdeckScrollArea(controller: ScrollController(), child: const SizedBox(height: 120))
/// ```
class CyberdeckScrollArea extends StatefulWidget {
  /// A scroll area wrapping [child].
  const CyberdeckScrollArea({
    super.key,
    required this.child,
    this.controller,
    this.visibility = RawScrollbarVisibility.always,
    this.style,
  });

  /// Scrollable content.
  final Widget child;

  /// Optional external scroll controller.
  final ScrollController? controller;

  /// Scrollbar visibility policy.
  final RawScrollbarVisibility visibility;

  /// Overrides, over [CyberdeckThemeData.scrollAreaStyle]: `fill` is the
  /// track, `edge` the thumb at rest, `foreground` the thumb while dragged,
  /// hovered or focused (`overlay` by state over both), `side`'s width the
  /// bar's thickness.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay` and `side`.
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

/// A resizable two-pane split view built on ui_core's [RawSplitView].
///
/// ```dart
/// const CyberdeckSplitView(first: Text('List'), second: Text('Detail'))
/// ```
class CyberdeckSplitView extends StatelessWidget {
  /// A split view separating [first] and [second].
  const CyberdeckSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.initialFraction = 0.45,
    this.onChanged,
    this.style,
  });

  /// Leading pane.
  final Widget first;

  /// Trailing pane.
  final Widget second;

  /// Split direction.
  final Axis axis;

  /// Starting fraction of [first].
  final double initialFraction;

  /// Called as the split ratio changes.
  final ValueChanged<double>? onChanged;

  /// Overrides, over [CyberdeckThemeData.splitViewStyle]: `fill` is the
  /// divider at rest (`overlay` by state over it), `foreground` its grip,
  /// `edge` or `side` its rules, `minimumSize`'s shorter side its
  /// thickness.
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: the divider is a
  /// straight rule across the split.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `minimumSize`,
  /// `maximumSize` and `fixedSize`.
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

/// A chamfered carousel with prev/next buttons and [CyberdeckPageDots] built
/// on ui_core's [RawCarousel].
///
/// ```dart
/// CyberdeckCarousel(itemCount: 3, itemBuilder: (context, i) => Center(child: Text('Slide ${i + 1}')))
/// ```
class CyberdeckCarousel extends StatelessWidget {
  /// A carousel displaying [itemCount] pages built by [itemBuilder].
  const CyberdeckCarousel({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.height = 180,
    this.controller,
    this.semanticLabel,
    this.style,
  });

  /// Number of slides.
  final int itemCount;

  /// Builds each slide.
  final IndexedWidgetBuilder itemBuilder;

  /// Viewport height.
  final double height;

  /// Drives the carousel from outside, as a [PageController] drives a
  /// [PageView]: an app's own pager turns it ([RawCarouselController.nextPage],
  /// [RawCarouselController.animateToPage]) and reads the slide in view from
  /// [RawCarouselController.page], which a swipe moves too. The carousel starts
  /// on the controller's page. The caller disposes it, as a [PageController].
  /// ui_core's [RawCarouselController] shows a carousel with a pager of an
  /// app's own.
  ///
  /// ```dart
  /// CyberdeckCarousel(
  ///   controller: pager,
  ///   itemCount: 3,
  ///   itemBuilder: (context, index) => Text('Photo $index'),
  /// )
  /// ```
  final RawCarouselController? controller;

  /// What a screen reader calls the carousel.
  ///
  /// Null: the reader's word for it ([RawWidgetsLocalizations.carouselLabel]),
  /// in any of ui_core's languages; a string is shown as given.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.carouselStyle]: the viewport's
  /// fill, edge, side, shape and corners.
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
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
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: layered.backgroundColor ?? c.surface,
                  shape: cyberdeckEdged(
                    border,
                    layered.side,
                    color: layered.sideColor ?? c.edge,
                    width: theme.stroke,
                  ),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: border,
                    textDirection: dir,
                  ),
                  child: SizedBox(height: height, child: viewport),
                ),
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
                CyberdeckPageDots(
                  count: controls.count,
                  selectedIndex: controls.page,
                  onChanged: controls.goToPage,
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

/// A drag- and keyboard-reorderable list built on ui_core's
/// [RawReorderableList].
///
/// ```dart
/// CyberdeckReorderableList<String>(items: const ['Piranesi', 'Middlemarch'], labelOf: (s) => s, onReorder: (a, b) {})
/// ```
class CyberdeckReorderableList<T extends Object> extends StatelessWidget {
  /// A reorderable list of [items].
  const CyberdeckReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
    required this.labelOf,
    this.itemBuilder,
    this.shrinkWrap = true,
    this.style,
  });

  /// Ordered items.
  final List<T> items;

  /// Called when an item moves from index `from` to `to`.
  final void Function(int from, int to) onReorder;

  /// Each item's words: what a screen reader says and, without
  /// [itemBuilder], what the row shows.
  final String Function(T item) labelOf;

  /// Builds a row's content beside its grip; [labelOf]'s words in the body
  /// surface when null.
  final Widget Function(BuildContext context, T item, Set<WidgetState> states)?
  itemBuilder;

  /// Whether to shrink-wrap to content height.
  final bool shrinkWrap;

  /// Overrides, over [CyberdeckThemeData.reorderableListStyle]: each row's
  /// fill, rule (`edge` or `side`), padding, minimum size and words; the
  /// grip's text colour (`foreground`) and size (`iconSize`).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: its rows lie flat, edge
  /// to edge, in the list.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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

/// A swipe-to-reveal action row built on ui_core's [RawSwipeActions].
///
/// ```dart
/// CyberdeckSwipeActions(endActions: [RawSwipeAction(label: 'Archive', onPressed: () {})], child: const Text('Piranesi'))
/// ```
class CyberdeckSwipeActions extends StatelessWidget {
  /// A swipeable wrapper around [child].
  const CyberdeckSwipeActions({
    super.key,
    required this.child,
    this.startActions = const [],
    this.endActions = const [],
    this.style,
  });

  /// Row content.
  final Widget child;

  /// Actions revealed from the reading start.
  final List<RawSwipeAction> startActions;

  /// Actions revealed from the reading end.
  final List<RawSwipeAction> endActions;

  /// Overrides, over [CyberdeckThemeData.swipeActionsStyle]: a revealed
  /// action's `fill`, words' `foreground` and `textStyle` (a destructive
  /// one keeps the danger text colours).
  ///
  /// Reads only `fill`, `foreground` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.swipeActionsStyle], const {});
    return RawSwipeActions(
      startActions: startActions,
      endActions: endActions,
      actionBuilder: (context, action, details) {
        final fill = action.isDestructiveAction
            ? c.danger
            : layered.backgroundColor ?? c.fill;
        final ink = action.isDestructiveAction
            ? c.onDanger
            : layered.foregroundColor ?? c.onFill;
        return ColoredBox(
          color: fill,
          child: Center(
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

/// A pull-to-refresh wrapper showing [CyberdeckSpinner] built on ui_core's
/// [RawRefreshIndicator].
///
/// ```dart
/// CyberdeckRefreshIndicator(onRefresh: () async {}, child: ListView(children: const [Text('Row')]))
/// ```
class CyberdeckRefreshIndicator extends StatelessWidget {
  /// A pull-to-refresh wrapper calling [onRefresh].
  const CyberdeckRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.style,
  });

  /// Async refresh callback.
  final Future<void> Function() onRefresh;

  /// Scrollable child.
  final Widget child;

  /// Overrides, over [CyberdeckThemeData.refreshIndicatorStyle], for its
  /// spinner ([CyberdeckSpinner.style]); `iconSize` is the spinner's size.
  ///
  /// Reads only `foreground`, `edge`, `side`, `minimumSize`, `maximumSize`,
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
        child: details.extent > 4
            ? cyberdeckSized(
                RawStyleOf([spinner], const {}),
                CyberdeckSpinner(size: size, style: spinner),
              )
            : const SizedBox.shrink(),
      ),
      child: child,
    );
  }
}

/// A hierarchical bus-indented tree view built on ui_core's [RawTree].
///
/// ```dart
/// CyberdeckTreeView<String>(controller: RawTreeController(roots: const ['Fiction'], childrenOf: (_) => const []), labelOf: (s) => s)
/// ```
class CyberdeckTreeView<T extends Object> extends StatelessWidget {
  /// A tree view driven by [controller].
  const CyberdeckTreeView({
    super.key,
    required this.controller,
    required this.labelOf,
    this.itemBuilder,
    this.onActivate,
    this.semanticLabel,
    this.style,
  });

  /// Tree hierarchy, expansion, and selection controller.
  final RawTreeController<T> controller;

  /// A node's words: what a screen reader and type-ahead read and, without
  /// [itemBuilder], what the row shows.
  final String Function(T node) labelOf;

  /// Builds a row's content after its chevron; [labelOf]'s words in the
  /// body style when null.
  final Widget Function(BuildContext context, T node, Set<WidgetState> states)?
  itemBuilder;

  /// Called when a node is activated.
  final ValueChanged<T>? onActivate;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.treeStyle]: a row's fill, words,
  /// padding, minimum size and chevron size; `overlay` by state over the
  /// row.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle` and `iconSize`.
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

/// One event entry in a [CyberdeckTimeline].
@immutable
class CyberdeckTimelineItem {
  /// A timeline event with [title], optional [time] and [detail].
  const CyberdeckTimelineItem({
    required this.title,
    this.time,
    this.detail,
    this.active = false,
  });

  /// Event heading: a [Text] is set in the strong body style; any other
  /// widget is laid out as given.
  final Widget title;

  /// Optional timestamp, in the monospace surface.
  final Widget? time;

  /// Optional supporting body line.
  final Widget? detail;

  /// Highlights the node diamond in the fill text colour.
  final bool active;
}

/// A vertical bus-spine timeline with 4-point diamond event nodes.
///
/// ```dart
/// const CyberdeckTimeline(items: [CyberdeckTimelineItem(title: Text('Started Piranesi'), time: Text('NOV 20'), active: true)])
/// ```
class CyberdeckTimeline extends StatelessWidget {
  /// A timeline plotting [items].
  const CyberdeckTimeline({super.key, required this.items, this.style});

  /// Ordered timeline entries.
  final List<CyberdeckTimelineItem> items;

  /// Overrides, over [CyberdeckThemeData.timelineStyle]: `edge` or `side`
  /// is the spine (`side`'s width its weight), `fill` an active event's
  /// diamond, `foreground` the others', `textStyle` the headings'.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.timelineStyle], const {});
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
                    width: 24,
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
  });

  final Color nodeColor;
  final Color railColor;
  final double railWidth;
  final bool isFirst;
  final bool isLast;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 10.0;
    final rail = Paint()
      ..color = railColor
      ..strokeWidth = railWidth;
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
      old.isLast != isLast;
}

/// A 45° cut octagonal avatar badge displaying initials or an image slot.
///
/// ```dart
/// const CyberdeckAvatar(initials: 'UL')
/// ```
class CyberdeckAvatar extends StatelessWidget {
  /// An avatar displaying [initials] or [child].
  const CyberdeckAvatar({
    super.key,
    this.initials,
    this.child,
    this.size = 40,
    this.semanticLabel,
    this.style,
  });

  /// Short 1–2 letter initials.
  final String? initials;

  /// Optional custom image or glyph child.
  final Widget? child;

  /// Outer square size.
  final double size;

  /// Screen-reader label.
  final String? semanticLabel;

  /// Overrides, over [CyberdeckThemeData.avatarStyle] and
  /// [CyberdeckThemeData.tagStyle]: `textStyle` is the initials'.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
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
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.backgroundColor ?? c.well,
              shape: cyberdeckEdged(
                border,
                layered.side,
                color: layered.sideColor ?? c.edge,
                width: theme.stroke * 1.5,
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: Center(
                child:
                    child ??
                    Text(
                      theme.textTheme.lettering.capitals
                          // Each letter on its own: initials are not a word.
                          ? [
                              for (final letter in (initials ?? '').characters)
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
    );
  }
}

/// A stepped row of [CyberdeckAvatar]s with an optional `+N` overflow badge.
///
/// ```dart
/// const CyberdeckAvatarGroup(avatars: [CyberdeckAvatar(initials: 'UL'), CyberdeckAvatar(initials: 'SC')], overflowCount: 3)
/// ```
class CyberdeckAvatarGroup extends StatelessWidget {
  /// A group displaying [avatars] and optional [overflowCount].
  const CyberdeckAvatarGroup({
    super.key,
    required this.avatars,
    this.overflowCount = 0,
    this.size = 36,
    this.spacing = CyberdeckSpacing.tight,
    this.style,
  });

  /// Visible avatars.
  final List<CyberdeckAvatar> avatars;

  /// Remaining count shown as `+N`.
  final int overflowCount;

  /// Diameter for the overflow tile.
  final double size;

  /// The space between avatars, and between runs.
  final double spacing;

  /// Overrides for the `+N` tile ([CyberdeckAvatar.style]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: spacing,
    runSpacing: spacing,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ...avatars,
      if (overflowCount > 0)
        CyberdeckAvatar(
          initials:
              '+${RawWidgetsLocalizations.of(context).formatDecimal(overflowCount)}',
          size: size,
          style: style,
        ),
    ],
  );
}

/// A compact 45° cut numeric count badge in Share Tech Mono.
///
/// ```dart
/// const CyberdeckBadge(count: 6)
/// ```
class CyberdeckBadge extends StatelessWidget {
  /// A badge displaying [count] or [label].
  const CyberdeckBadge({
    super.key,
    this.count,
    this.label,
    this.tone = CyberdeckTagTone.fill,
    this.style,
  });

  /// Numeric count to display.
  final int? count;

  /// Optional custom short content in place of [count]: a [Text] is set in
  /// the monospace surface; any other widget is laid out as given.
  final Widget? label;

  /// Semantic color tone.
  final CyberdeckTagTone tone;

  /// Overrides, over [CyberdeckThemeData.badgeStyle] and
  /// [CyberdeckThemeData.tagStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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

/// A chamfered frame for a picture: [image] cut to the frame's corners, or,
/// while there is none or it fails to load, a schematic plate naming it.
///
/// ```dart
/// const CyberdeckMedia(image: AssetImage('assets/cover.webp'), semanticLabel: 'Book cover', aspectRatio: 3 / 4)
/// ```
class CyberdeckMedia extends StatelessWidget {
  /// A frame for [image], heard as [semanticLabel].
  const CyberdeckMedia({
    super.key,
    required this.semanticLabel,
    this.image,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
    this.style,
  });

  /// What the picture shows, for a screen reader; the plate's caption while
  /// there is no picture.
  final String semanticLabel;

  /// The picture; null shows the plate.
  final ImageProvider? image;

  /// Frame aspect ratio.
  final double aspectRatio;

  /// Image fit inside the cut frame.
  final BoxFit fit;

  /// Overrides, over [CyberdeckThemeData.mediaStyle] and
  /// [CyberdeckThemeData.cardStyle]: the plate's glyph (`iconSize`) and
  /// caption (`foreground`, `textStyle`).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle` and
  /// `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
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
      child: Center(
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
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: layered.backgroundColor ?? c.well,
              shape: cyberdeckEdged(
                border,
                layered.side,
                color: layered.sideColor ?? c.edge,
                width: theme.stroke,
              ),
            ),
            child: ClipPath(
              clipper: ShapeBorderClipper(shape: border, textDirection: dir),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// One key-value specification row in a [CyberdeckDescriptionList].
@immutable
class CyberdeckDescriptionEntry {
  /// A key-value entry pairing [term] with [value].
  const CyberdeckDescriptionEntry({required this.term, required this.value});

  /// Left-hand key label: a [Text] is set in the caption's capitals; any
  /// other widget is laid out as given.
  final Widget term;

  /// Right-hand value readout, in the monospace surface.
  final Widget value;
}

/// A ruled key-value specification list framed in a flat cut container.
///
/// ```dart
/// const CyberdeckDescriptionList(entries: [CyberdeckDescriptionEntry(term: Text('Pages'), value: Text('304'))])
/// ```
class CyberdeckDescriptionList extends StatelessWidget {
  /// A description list showing [entries].
  const CyberdeckDescriptionList({
    super.key,
    required this.entries,
    this.style,
  });

  /// Ordered key-value rows.
  final List<CyberdeckDescriptionEntry> entries;

  /// Overrides, over [CyberdeckThemeData.descriptionListStyle] and
  /// [CyberdeckThemeData.cardStyle]: `padding` is each row's,
  /// `foreground` and `textStyle` the values'.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `textStyle`.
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
                  child: Row(
                    children: [
                      Expanded(
                        child: cyberdeckText(
                          context,
                          entry.term,
                          caps: true,
                          inherit: false,
                          style: cyberdeckLabelStyle(
                            context,
                            theme.textTheme.caption.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: CyberdeckSpacing.medium),
                      cyberdeckText(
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
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
