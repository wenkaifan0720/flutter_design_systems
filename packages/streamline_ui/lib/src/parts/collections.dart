import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../material/touch.dart';
import '../theme/fonts.dart';
import '../theme/theme.dart';
import 'card.dart';
import 'common.dart';

/// A column of a [StreamlineTable]: its heading, its share of the width, and
/// whether its figures line up at the end.
///
/// {@category Lists}
@immutable
class StreamlineTableColumn {
  /// A column headed [label].
  const StreamlineTableColumn(this.label, {this.flex = 1, this.numeric = false})
    : assert(flex > 0, 'flex must be positive');

  /// The heading.
  final String label;

  /// Its share of the width the columns do not need.
  final int flex;

  /// Whether its cells line up at the end, as figures do.
  final bool numeric;
}

/// A printed ledger to read: its headings in a recess across the top, an
/// engraved rule between rows.
///
/// On the page it has its own chrome frame; on a card it is printed on the
/// card's enamel. Where it is narrower than its columns need, it scrolls
/// sideways. A screen reader moves through it by row and by cell. For rows
/// that are sorted, chosen or turned by the page, see [StreamlineDataTable].
///
/// ```dart
/// StreamlineTable(
///   semanticLabel: 'Fares',
///   columns: const [
///     StreamlineTableColumn('Class', flex: 2),
///     StreamlineTableColumn('Fare', numeric: true),
///   ],
///   rows: const [
///     [Text('First'), Text('€148')],
///     [Text('Second'), Text('€92')],
///   ],
/// )
/// ```
///
/// {@category Lists}
class StreamlineTable extends StatelessWidget {
  /// A ledger of [rows] under the headings of [columns].
  const StreamlineTable({
    super.key,
    required this.columns,
    required this.rows,
    this.semanticLabel,
  });

  /// The columns.
  final List<StreamlineTableColumn> columns;

  /// The rows, a widget for each column, usually a [Text].
  final List<List<Widget>> rows;

  /// What a screen reader calls the table.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    Widget row(List<double> widths, List<Widget> cells, {bool head = false}) =>
        Semantics(
          role: SemanticsRole.row,
          explicitChildNodes: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: head ? 38 : 44),
            child: Row(
              children: [
                Expanded(
                  child: _cells(widths, [
                    for (final cell in cells)
                      Semantics(
                        role: head
                            ? SemanticsRole.columnHeader
                            : SemanticsRole.cell,
                        child: cell,
                      ),
                  ]),
                ),
                const Gap(_endPad),
              ],
            ),
          ),
        );
    return _Sheet(
      kind: StreamlineTable,
      columns: [
        for (final c in columns) (label: c.label, flex: c.flex, extra: 8),
      ],
      builder: (context, widths) => Semantics(
        role: SemanticsRole.table,
        label: semanticLabel,
        explicitChildNodes: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkPaint(
              painter: _HeadSeat(m),
              child: row(widths, head: true, [
                for (final c in columns)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _cellPad),
                    child: Align(
                      heightFactor: 1,
                      alignment: c.numeric
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: _headingWords(
                        context,
                        c.label,
                        _headingStyle(m.theme).copyWith(color: m.colors.ink),
                      ),
                    ),
                  ),
              ]),
            ),
            for (final (i, cells) in rows.indexed)
              InkPaint(
                painter: i == 0 ? null : _RowRule(m),
                child: row(widths, [
                  for (final (j, cell) in cells.indexed)
                    _Cell(numeric: columns[j].numeric, child: cell),
                ]),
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
      ..add(IntProperty('columns', columns.length))
      ..add(IntProperty('rows', rows.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A [StreamlineDataTable]'s column: its heading, how it sorts, and whether
/// its figures line up at the end.
///
/// Words sort letter by letter by their character codes, so that "Évora"
/// comes after "Porto": give such a column a sort key without accents.
///
/// {@category Lists}
typedef StreamlineDataColumn<R> = RawDataColumn<R>;

/// What a [StreamlineDataTable] shows: its rows, sorting, filter, page and
/// the rows chosen.
///
/// {@category Lists}
typedef StreamlineDataTableController<R> = RawDataTableController<R>;

/// A printed ledger of [controller]'s page: headings that sort, and rows to
/// choose.
///
/// A heading that sorts is a small chrome key; the one the ledger is sorted
/// by is held down, its arrow showing the direction. Each row has a
/// push-latch: a chosen row stays pressed in, its latch in and lit. On the page
/// the ledger has its own chrome frame; on a card it is printed on the card's
/// enamel. Where it is narrower than its columns need, it scrolls sideways.
///
/// The arrow keys move through the rows, Space chooses one (with Shift, all
/// from the last), and Enter opens it ([onActivate]).
///
/// ```dart
/// StreamlineDataTable<Train>(
///   controller: trains,
///   cellBuilder: (context, train, column) => Text(switch (column.id) {
///     'to' => train.to,
///     _ => train.time,
///   }),
/// )
/// ```
///
/// {@category Lists}
class StreamlineDataTable<R> extends StatelessWidget {
  /// A ledger of [controller]'s page, each cell from [cellBuilder].
  const StreamlineDataTable({
    super.key,
    required this.controller,
    required this.cellBuilder,
    this.selectable = true,
    this.onActivate,
    this.flexOf,
    this.selectAllLabel,
    this.emptyLabel,
  });

  /// The rows, columns, sorting, page and choice.
  final StreamlineDataTableController<R> controller;

  /// A cell's content, usually a [Text].
  final Widget Function(
    BuildContext context,
    R row,
    StreamlineDataColumn<R> column,
  )
  cellBuilder;

  /// Whether rows can be chosen.
  final bool selectable;

  /// Called when a row is opened: by Enter, or by a press when rows are not
  /// [selectable].
  final ValueChanged<R>? onActivate;

  /// A column's share of the width; 1 when null.
  final int Function(StreamlineDataColumn<R> column)? flexOf;

  /// What a screen reader calls the latch that chooses the whole page; the
  /// reader's words for "Select all" when null.
  final String? selectAllLabel;

  /// The words where no row is left; the reader's words for "No results"
  /// when null.
  final String? emptyLabel;

  static const double _latchRoom = 52;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return _Sheet(
      kind: StreamlineDataTable,
      columns: [
        for (final c in controller.columns)
          (
            label: c.label,
            flex: flexOf?.call(c) ?? 1,
            // A heading's key has room for its arrow.
            extra: c.sortable ? 28 : 8,
          ),
      ],
      lead: selectable ? _latchRoom : 0,
      builder: (context, widths) => FocusTraversalGroup(
        // Tab runs through the latch and the headings, then the rows.
        policy: WidgetOrderTraversalPolicy(),
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) => _ledger(context, m, widths),
        ),
      ),
    );
  }

  Widget _ledger(BuildContext context, Metal m, List<double> widths) {
    final type = m.theme.textTheme;
    final words = RawWidgetsLocalizations.of(context);
    final table = RawDataTable<R>(
      controller: controller,
      selectable: selectable,
      onActivate: onActivate,
      headerRowBuilder: (context, cells) => Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: InkPaint(
          painter: _HeadSeat(m),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              children: [
                if (selectable)
                  SizedBox(
                    width: _latchRoom,
                    // Its jewel on the line of the headings' words, which
                    // stand on the keys' faces, above their front edges.
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: 1,
                      child: _PageLatch(
                        selection: controller.pageSelection,
                        label: selectAllLabel ?? words.selectAllButtonLabel,
                        onPressed: controller.pageRows.isEmpty
                            ? null
                            : controller.togglePage,
                      ),
                    ),
                  ),
                Expanded(child: _cells(widths, cells)),
                const Gap(_endPad),
              ],
            ),
          ),
        ),
      ),
      headerBuilder: (context, column, sort, states) =>
          _Heading<R>(column: column, sort: sort, states: states),
      cellBuilder: (context, row, column) => _Cell(
        numeric: column.numeric,
        child: cellBuilder(context, row, column),
      ),
      rowBuilder: (context, row, cells) => _LedgerRow(
        states: row.states,
        selected: row.selected,
        latched: selectable,
        first: row.index == 0,
        child: _cells(widths, cells),
      ),
    );
    if (controller.pageRows.isNotEmpty) return table;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        table,
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 26, horizontal: 16),
          child: Text(
            emptyLabel ?? words.noResultsLabel,
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: m.colors.inkSoft),
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('selectable', value: selectable, ifFalse: 'rows not chosen'),
    );
  }
}

// How far a cell's words stand in from its sides, and the last column from
// the sheet's edge.
const double _cellPad = 11;
const double _endPad = 8;

TextStyle _headingStyle(StreamlineThemeData theme) =>
    theme.textTheme.overline.copyWith(letterSpacing: 1.4);

// A heading's [label] in capitals where the language has them, or [given]
// in its place.
Widget _headingWords(
  BuildContext context,
  String label,
  TextStyle style, [
  Widget? given,
]) {
  final shown = StreamlineTheme.of(context).textTheme
      .caps(label, Localizations.maybeLocaleOf(context));
  return DefaultTextStyle.merge(
    style: streamlineScriptStyle(style, shown),
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    child: given ?? Text(shown, semanticsLabel: shown == label ? null : label),
  );
}

// A row's [cells], each as wide as its column.
Widget _cells(List<double> widths, List<Widget> cells) => Row(
  children: [
    for (final (i, cell) in cells.indexed)
      SizedBox(width: widths[i], child: cell),
  ],
);

/// A column as a [_Sheet] measures it: its heading, its share of the width,
/// and what its heading takes beside its words.
typedef _SheetColumn = ({String label, int flex, double extra});

/// A ledger's sheet: in its own chrome frame on the page, printed on the
/// card's enamel on a card. Its columns share the width it is given; where
/// they need more, it slides sideways.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.kind,
    required this.columns,
    required this.builder,
    this.lead = 0,
  });

  // The kind of part it is drawn for, whose choice to sit in a seat it
  // follows (StreamlineMerges.byKind).
  final Type kind;

  final List<_SheetColumn> columns;

  /// Room before the first column.
  final double lead;

  final Widget Function(BuildContext context, List<double> widths) builder;

  // Each column's least width: its heading, or some five ems of words.
  List<double> _least(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final locale = Localizations.maybeLocaleOf(context);
    final words = MediaQuery.textScalerOf(context).scale(15.5) * 4.6;
    return [
      for (final c in columns)
        math.max(
          words + 2 * _cellPad,
          widestLabel(
            context,
            [theme.textTheme.caps(c.label, locale)],
            _headingStyle(theme),
            2 * _cellPad + c.extra,
          ),
        ),
    ];
  }

  // Where not every column fits in [room], an edge between two columns would
  // make the ledger look whole: the columns before it are widened a little,
  // until the edge cuts one, so it is seen to go on.
  static void _cutOne(List<double> widths, double room) {
    var before = 0.0;
    for (var i = 0; i < widths.length; i++) {
      if (before + widths[i] < room) {
        before += widths[i];
        continue;
      }
      final shown = (room - before) / widths[i];
      if (shown >= 0.3 && shown <= 0.8) return;
      final cut = shown > 0.8 ? i : i - 1;
      if (cut < 1) return;
      if (cut < i) before -= widths[cut];
      final more = (room - 0.72 * widths[cut] - before) / cut;
      for (var j = 0; j < cut; j++) {
        widths[j] += math.max(0, more);
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final shapes = Metal.of(context).theme.shapes;
    final seated = streamlineSeated(context, kind);
    final least = _least(context);
    final need = least.fold(lead + _endPad, (sum, w) => sum + w);
    final shares = columns.fold<int>(0, (n, c) => n + c.flex);
    Widget framed(Widget sheet) => seated
        ? sheet
        : StreamlineCard(padding: const EdgeInsets.all(8), child: sheet);
    return LayoutBuilder(
      builder: (context, box) {
        // On the page the card keeps 8 px round the ledger.
        final room = box.maxWidth - (seated ? 0 : 16);
        final spare = room.isFinite ? math.max(0.0, room - need) : 0.0;
        final widths = [
          for (final (i, c) in columns.indexed)
            least[i] + spare * c.flex / shares,
        ];
        // Two layouts round to the same pixel.
        if (room.isFinite && room >= need - 0.01) {
          return framed(builder(context, widths));
        }
        if (room.isFinite) {
          // The window shows 4 px of the card's margin past the ledger.
          _cutOne(widths, room + (seated ? 0 : 4) - lead);
        }
        final held = SizedBox(
          width: widths.fold<double>(lead + _endPad, (sum, w) => sum + w),
          child: builder(context, widths),
        );
        if (!room.isFinite) return framed(held);
        if (seated) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(_HeadSeat.radius),
            child: _SlidesUnder(child: held),
          );
        }
        return StreamlineCard(
          padding: const EdgeInsets.all(4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(math.max(0, shapes.card - 4)),
            child: _SlidesUnder(padding: const EdgeInsets.all(4), child: held),
          ),
        );
      },
    );
  }
}

/// A cell's words, two lines at most, figures lined up at the end.
class _Cell extends StatelessWidget {
  const _Cell({required this.numeric, required this.child});

  final bool numeric;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _cellPad, vertical: 11),
    child: Align(
      alignment: numeric
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: DefaultTextStyle.merge(
        style: StreamlineTheme.of(context).textTheme.body.copyWith(
          fontFeatures: numeric ? const [FontFeature.tabularFigures()] : null,
        ),
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        child: child,
      ),
    ),
  );
}

/// A sheet wider than its window: it slides sideways, and where it goes on
/// under the window's edge, that edge shades it.
class _SlidesUnder extends StatefulWidget {
  const _SlidesUnder({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  State<_SlidesUnder> createState() => _SlidesUnderState();
}

class _SlidesUnderState extends State<_SlidesUnder> {
  // How much of the sheet lies past each edge, in reading order.
  final ValueNotifier<(double, double)> _hidden = ValueNotifier((0, 0));

  @override
  void dispose() {
    _hidden.dispose();
    super.dispose();
  }

  bool _moved(ScrollMetrics metrics) {
    if (metrics.axis == Axis.horizontal) {
      _hidden.value = (metrics.extentBefore, metrics.extentAfter);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (n) => _moved(n.metrics),
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) => _moved(n.metrics),
          child: InkPaint(
            foregroundPainter: _EdgeShade(
              _hidden,
              night: Metal.of(context).night,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: widget.padding,
              child: widget.child,
            ),
          ),
        ),
      );
}

class _EdgeShade extends CustomPainter {
  _EdgeShade(this.hidden, {required this.night, required this.rtl})
    : super(repaint: hidden);

  final ValueListenable<(double, double)> hidden;
  final bool night;
  final bool rtl;

  @override
  void paint(Canvas c, Size s) {
    final (before, after) = hidden.value;
    final (left, right) = rtl ? (after, before) : (before, after);
    void edge(double past, Alignment from, Alignment to, Rect at) {
      final k = (past / 24).clamp(0.0, 1.0);
      if (k <= 0) return;
      c.drawRect(
        at,
        Paint()
          ..shader = LinearGradient(
            begin: from,
            end: to,
            colors: [
              Color.fromRGBO(0, 0, 0, (night ? 0.72 : 0.36) * k),
              Color.fromRGBO(0, 0, 0, (night ? 0.24 : 0.09) * k),
              const Color(0x00000000),
            ],
            stops: const [0, 0.35, 1],
          ).createShader(at),
      );
    }

    const deep = 26.0;
    edge(
      left,
      Alignment.centerLeft,
      Alignment.centerRight,
      Rect.fromLTWH(0, 0, deep, s.height),
    );
    edge(
      right,
      Alignment.centerRight,
      Alignment.centerLeft,
      Rect.fromLTWH(s.width - deep, 0, deep, s.height),
    );
  }

  @override
  bool hitTest(Offset position) => false;

  @override
  bool shouldRepaint(_EdgeShade old) =>
      old.hidden != hidden || old.night != night || old.rtl != rtl;
}

/// The recess the headings stand in, across the ledger's top: its edge is
/// shade alone, inside the ledger's one frame.
class _HeadSeat extends CustomPainter {
  _HeadSeat(this.m);

  static const double radius = 13;

  final Metal m;

  @override
  void paint(Canvas c, Size s) {
    final r = rr(Offset.zero & s, radius);
    c.rrect(r, Ink(darken(m.enamel, m.night ? 0.24 : 0.13)));
    innerShadowAll(
      c,
      r,
      2.6,
      Color.fromRGBO(0, 0, 0, m.night ? 0.6 : 0.34),
      dy: 1.6,
    );
  }

  @override
  bool shouldRepaint(_HeadSeat old) => old.m != m;
}

/// A column's heading: engraved in the seat, or on a small chrome key when
/// it sorts.
class _Heading<R> extends StatelessWidget {
  const _Heading({
    required this.column,
    required this.sort,
    required this.states,
  });

  final StreamlineDataColumn<R> column;
  final RawSortDirection? sort;
  final Set<WidgetState> states;

  // Held, the key stays down only a third of the way, so the headings still
  // read as one line; the shade it sits in says the rest.
  static const double _rest = 1 / 3;

  static double _travel(PV v) =>
      Metal.keyDepth(v, v.on * _rest).clamp(0.0, 7.0) - 4;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final base = _headingStyle(theme);
    Widget words(TextStyle style) =>
        _headingWords(context, column.label, style, column.labelWidget);
    final align = column.numeric
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart;
    if (!column.sortable) {
      return Padding(
        // On one line with the legends of the keys beside it.
        padding: const EdgeInsets.fromLTRB(_cellPad, 0, _cellPad, 8),
        child: Align(
          alignment: align,
          child: words(base.copyWith(color: theme.colors.ink)),
        ),
      );
    }
    final grown = math.max(
      0.0,
      MediaQuery.textScalerOf(context).scale(11.5) - 11.5,
    );
    // A mouse anywhere over the heading lights its key.
    return PartHover(
      child: Padding(
        // The legend lines up with the words under it.
        padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 8),
        child: Align(
          alignment: align,
          child: SizedBox(
            height: 36 + grown * 1.3,
            child: MetalPart(
              states: states,
              on: sort == null ? 0 : 1,
              onDuration: const Duration(milliseconds: 120),
              offDuration: const Duration(milliseconds: 380),
              onCurve: Curves.easeOutCubic,
              offCurve: Curves.easeOutBack,
              travel: _travel,
              paint: (c, s, v) {
                // The slot it stands in.
                final slot = rr(Offset.zero & s, 8);
                c.rrect(slot.inflate(1.2), Ink(m.colors.well));
                final key = Offset.zero & s;
                m.pianoKey(c, key, v, v.on * _rest, first: true, last: true);
                final held = v.on.clamp(0.0, 1.0);
                if (held <= 0) return;
                final down = Metal.keyDepth(v, held * _rest);
                final face = RRect.fromLTRBAndCorners(
                  key.left,
                  key.top + down,
                  key.right,
                  key.bottom - 8 + down,
                  topLeft: const Radius.circular(8),
                  topRight: const Radius.circular(8),
                  bottomLeft: const Radius.circular(5),
                  bottomRight: const Radius.circular(5),
                );
                c.rrect(
                  face,
                  Ink(
                    Color.fromRGBO(
                      0,
                      0,
                      0,
                      (m.night ? 0.2 : Metal.heldShadeDay * 0.75) * held,
                    ),
                  ),
                );
                innerShadowTop(c, face, 5, Color.fromRGBO(0, 0, 0, 0.4 * held));
              },
              // Held down, the legend is lit from behind through the key.
              builder: (context, v) {
                final style = m
                    .pianoLegend(v.on.clamp(0.0, 1.0), size: base.fontSize)
                    .copyWith(letterSpacing: base.letterSpacing);
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: words(style)),
                      const Gap(5),
                      IconTheme.merge(
                        data: IconThemeData(size: 13, color: style.color),
                        child: theme.glyphs.build(context, switch (sort) {
                          RawSortDirection.ascending => RawGlyph.sortAscending,
                          RawSortDirection.descending =>
                            RawGlyph.sortDescending,
                          null => RawGlyph.sortable,
                        }),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// The push-latch at a size for rows: latched in and lit, or, with [on]
/// 0.5, half way with a lit dash on a dark jewel.
class _RowLatch extends StatelessWidget {
  const _RowLatch({required this.on, required this.states});

  final double on;
  final Set<WidgetState> states;

  static const double _scale = 0.7;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    // The latch drawn at its own size and fitted: the pointer's place on it
    // scales with it.
    return SizedBox.square(
      dimension: 40 * _scale,
      child: FittedBox(
        child: SizedBox.square(
          dimension: 40,
          child: MetalPart(
            states: states,
            on: on,
            paint: (c, s, v) => m.latch(
              c,
              s,
              v,
              v.on,
              lit: on == 0.5 ? 0 : v.on,
              mixed: on == 0.5 ? 1 : 0,
            ),
          ),
        ),
      ),
    );
  }
}

/// The latch over the rows': it chooses the whole page.
class _PageLatch extends StatelessWidget {
  const _PageLatch({
    required this.selection,
    required this.label,
    required this.onPressed,
  });

  final RawDataTableSelection selection;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    role: RawButtonRole.checkbox,
    checked: selection == RawDataTableSelection.all,
    mixed: selection == RawDataTableSelection.some,
    semanticLabel: label,
    onPressed: onPressed,
    minimumSize: const Size.square(44),
    builder: (context, states, _) => _RowLatch(
      states: states,
      on: switch (selection) {
        RawDataTableSelection.all => 1,
        RawDataTableSelection.some => 0.5,
        RawDataTableSelection.none => 0,
      },
    ),
  );
}

/// A ledger's row: a flush plate under its engraved rule.
class _LedgerRow extends StatelessWidget {
  const _LedgerRow({
    required this.states,
    required this.selected,
    required this.latched,
    required this.first,
    required this.child,
  });

  final Set<WidgetState> states;
  final bool selected;
  final bool latched;
  final bool first;
  final Widget child;

  // A chosen row stays pressed in, not as far as a finger presses it.
  static const double _sunk = 0.5;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    return InkPaint(
      painter: first ? null : _RowRule(m),
      child: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: MetalPart(
          states: states,
          on: selected ? 1 : 0,
          travel: (v) => math.max(1.8 * v.press, _sunk * v.on.clamp(0.0, 1.0)),
          paint: (c, s, v) => m.flush(
            c,
            rr((Offset.zero & s).deflate(1), m.theme.shapes.row - 2),
            v,
            latch: _sunk * v.on.clamp(0.0, 1.0),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Row(
              children: [
                if (latched)
                  SizedBox(
                    width: StreamlineDataTable._latchRoom,
                    child: Center(
                      // The row is the button; its latch goes in with it.
                      child: _RowLatch(
                        on: selected ? 1 : 0,
                        states: {
                          if (states.contains(WidgetState.pressed))
                            WidgetState.pressed,
                        },
                      ),
                    ),
                  ),
                Expanded(child: child),
                const Gap(_endPad),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowRule extends CustomPainter {
  _RowRule(this.m);

  final Metal m;

  @override
  void paint(Canvas c, Size s) =>
      m.groove(c, const Offset(10, 0), s.width - 20);

  @override
  bool shouldRepaint(_RowRule old) => old.m != m;
}
