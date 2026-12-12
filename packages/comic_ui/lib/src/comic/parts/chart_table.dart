import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../holds.dart' show ComicDisclosure;
import '../ink.dart' show ComicFocusForm;
import '../knobs.dart' show ComicSpace;
import '../theme.dart';
import 'pop.dart' show comicFocusLift;
import 'style_guard.dart';

/// A cell of a chart's table as a `ComicTable` letters its cells: headings
/// in the title face, the rest in the body face, a rule under each row,
/// figures at the end.
Widget comicChartTableCell(
  BuildContext context,
  RawChartTableCellDetails cell,
) {
  final t = ComicTheme.of(context);
  final look = comicStyleOf([t.components.tableStyle], const {});
  final numeric = cell.column > 0;
  return DecoratedBox(
    decoration: BoxDecoration(
      border: Border(
        bottom:
            look.side ??
            BorderSide(
              color: look.sideColor ?? t.colors.divider,
              width: t.rule(2),
            ),
      ),
    ),
    child: Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          const EdgeInsets.all(ComicSpace.near),
      child: Text(
        cell.text,
        textAlign: numeric ? TextAlign.end : TextAlign.start,
        style: comicTextStyle(cell.isHeader ? t.type.title : t.type.body, look),
      ),
    ),
  );
}

/// How the mark the keys are on pops: lifted by [lift] off a print of
/// [ink] at [print], or ringed in [ring], [width] wide.
@immutable
class ComicKeysMark {
  /// A mark popped as given.
  const ComicKeysMark({
    required this.lift,
    required this.print,
    required this.ink,
    required this.ring,
    required this.width,
  });

  /// The mark the keys are on as the theme pops its stops.
  factory ComicKeysMark.of(BuildContext context) {
    final t = ComicTheme.of(context);
    final ring = t.focusForm == ComicFocusForm.ring;
    final dir = Directionality.of(context);
    return ComicKeysMark(
      lift: ring ? Offset.zero : -t.print.step(comicFocusLift * t.depth, dir),
      print: t.print.step(t.focus.width, dir),
      // The print takes the ink that reads best on the page: dark by day,
      // light by night.
      ink:
          t.print.focusColor ??
          [
            t.colors.nightLine,
            t.colors.onCaption,
            t.colors.text,
            t.focus.color,
          ].reduce(
            (a, b) =>
                RawPalette.contrastRatio(b, t.colors.background) >
                    RawPalette.contrastRatio(a, t.colors.background)
                ? b
                : a,
          ),
      ring: ring ? t.print.focusColor ?? t.focus.color : null,
      width: t.focus.width,
    );
  }

  /// How far the mark lifts.
  final Offset lift;

  /// Where its print stands, from where it was.
  final Offset print;

  /// The print's ink.
  final Color ink;

  /// The ring's colour where the theme rings its stops; null where they pop.
  final Color? ring;

  /// The ring's width.
  final double width;

  /// A ring round [around], when the theme rings its stops.
  void paintRing(Canvas canvas, Rect around) {
    final ring = this.ring;
    if (ring == null) return;
    canvas.drawRect(
      around.inflate(width / 2),
      Paint()
        ..color = ring
        ..strokeWidth = width
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ComicKeysMark &&
      other.lift == lift &&
      other.print == print &&
      other.ink == ink &&
      other.ring == ring &&
      other.width == width;

  @override
  int get hashCode => Object.hash(lift, print, ink, ring, width);
}

/// A chart and, on request, its readings as a table under it: a screen
/// reader's "Show data table" opens it, and with [toggle] a disclosure under
/// the chart opens and closes it for anyone.
class ComicChartTableFrame extends StatefulWidget {
  /// Frames [chart], handing it the way to open [table].
  const ComicChartTableFrame({
    super.key,
    required this.chart,
    required this.table,
    required this.toggle,
  });

  /// The chart, given what opens the table.
  final Widget Function(VoidCallback showTable) chart;

  /// The table.
  final Widget Function() table;

  /// Whether the disclosure shows before anyone asks for the table.
  final bool toggle;

  @override
  State<ComicChartTableFrame> createState() => _ComicChartTableFrameState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<Object>.has('chart', chart))
      ..add(ObjectFlagProperty<Object>.has('table', table))
      ..add(FlagProperty('toggle', value: toggle, ifTrue: 'toggle'));
  }
}

class _ComicChartTableFrameState extends State<ComicChartTableFrame> {
  var _open = false;

  @override
  Widget build(BuildContext context) => RawChartBounds(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.chart(() => setState(() => _open = true)),
        if (widget.toggle || _open) ...[
          const SizedBox(height: ComicSpace.close),
          ComicChartTableDisclosure(
            open: _open,
            onChanged: (open) => setState(() => _open = open),
            table: widget.table(),
          ),
        ],
      ],
    ),
  );
}

/// The "Show data table" disclosure, holding [table] across.
class ComicChartTableDisclosure extends StatelessWidget {
  /// A disclosure of [table], open as [open] says.
  const ComicChartTableDisclosure({
    super.key,
    required this.open,
    required this.onChanged,
    required this.table,
  });

  /// Whether it is open.
  final bool open;

  /// Called as it opens or closes.
  final ValueChanged<bool> onChanged;

  /// The table.
  final Widget table;

  @override
  Widget build(BuildContext context) => ComicDisclosure(
    expanded: open,
    onExpansionChanged: onChanged,
    title: Text(RawWidgetsLocalizations.of(context).chartShowTableLabel),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: table,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('open', value: open, ifTrue: 'open'))
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<Widget>('table', table));
  }
}
