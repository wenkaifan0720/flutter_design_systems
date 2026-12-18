// Reading at length: a paragraph in the body face and a dense table.
import 'package:pixel_art_ui/pixel_art_ui.dart';

import '../held.dart';

const _para =
    'The field guide goes to print on Friday. Before then, every specimen caption needs a second read: '
    'check the Latin names against the museum list, keep each caption under forty words, and flag any '
    'photograph we still need to license. The walking route changed after the footbridge closed, so the '
    'map on page twelve is out of date; Sam has the new survey and will redraw it this week. If a caption '
    'depends on the old route, mark it in the margin rather than rewriting it now, and we will settle them '
    'together on Thursday afternoon.';

const _rows = [
  ('Proof the studio map', 'Open studio', 'Maya', 'Nov 20', '3.5', 1),
  ('Edit the walking route', 'Field guide', 'Sam', 'Nov 20', '2.0', 0),
  ('Confirm the print workshop', 'Workshop series', 'Noor', 'Nov 20', '0.5', 2),
  ('Frame the entryway prints', 'Open studio', 'Inez', 'Nov 21', '4.0', 0),
  ('Check the specimen captions', 'Field guide', 'Leo', 'Nov 21', '6.5', 3),
  ('Send the materials list', 'Workshop series', 'Maya', 'Nov 22', '1.0', 2),
  ('Hang the courtyard signs', 'Open studio', 'Sam', 'Nov 23', '2.5', 0),
  ('Sequence the photographs', 'Field guide', 'Noor', 'Nov 24', '3.0', 1),
];

const _statuses = ['Open', 'Active', 'Done', 'Late'];

/// The reading sheet.
class ReadingSheet extends StatelessWidget {
  /// The sheet.
  const ReadingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final cap = theme.textTheme.caption.copyWith(color: c.textMuted);
    final body = theme.textTheme.body.copyWith(color: c.text);
    Widget tag(int s) {
      final r = [c.well, c.info, c.success, c.danger][s];
      return PixelPaint(
        painter: (canvas) {
          final sh = PixelShape.box(
            canvas.width,
            canvas.height,
            PixelCorners.small,
          );
          canvas
            ..shape(sh, r.face)
            ..runs(sh.outline(), r.edge);
        },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: grid.art(3),
            vertical: grid.art(1),
          ),
          child: PixelText(
            _statuses[s],
            style: theme.textTheme.label.copyWith(
              color: s == 0 ? c.text : r.onFace,
            ),
            maxLines: 1,
          ),
        ),
      );
    }

    // The chosen row is lit in the fill colour, as a table's chosen row.
    TextStyle ink(int row) =>
        row == 2 ? body.copyWith(color: c.fill.onFace) : body;
    const flex = [50, 30, 20, 20, 14, 20];
    Widget row(List<Widget> cells, {Color? fill}) => PixelPaint(
      painter: fill == null
          ? null
          : (canvas) => canvas.rect(0, 0, canvas.width, canvas.height, fill),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grid.art(5),
          vertical: grid.art(3),
        ),
        child: Row(
          children: [
            for (var i = 0; i < cells.length; i++) ...[
              if (i == 5) const PixelGapX(6),
              Expanded(flex: flex[i], child: cells[i]),
            ],
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetTitle('Pixel · reading and data · ${c.isDark ? 'night' : 'day'}'),
        SizedBox(
          width: grid.art(280),
          child: PixelCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PixelText(
                  'Notes for the print run',
                  style: theme.textTheme.title.copyWith(color: c.text),
                ),
                const PixelGapY(4),
                PixelText(_para, style: body),
              ],
            ),
          ),
        ),
        const PixelGapY(10),
        // Wider than a phone, and wider with the reader's text: the table
        // keeps its columns and scrolls sideways.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: MediaQuery.textScalerOf(context).scale(grid.art(520)),
            child: PixelCard(
              padding: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  row([
                    Row(
                      children: [
                        PixelText('Task', style: cap),
                        const PixelGapX(2),
                        PixelIcon(PixelIcons.sortDescending, color: c.text),
                      ],
                    ),
                    PixelText('Project', style: cap),
                    PixelText('Owner', style: cap),
                    PixelText('Due', style: cap),
                    PixelText('Hours', style: cap, textAlign: TextAlign.end),
                    PixelText('Status', style: cap),
                  ]),
                  PixelPaint(
                    minSize: (0, 1),
                    painter: (canvas) =>
                        canvas.rect(0, 0, canvas.width, 1, c.edge),
                  ),
                  for (final (i, r) in _rows.indexed) ...[
                    if (i > 0) const PixelDivider(),
                    row([
                      PixelText(r.$1, style: ink(i), maxLines: 1),
                      PixelText(r.$2, style: ink(i), maxLines: 1),
                      PixelText(r.$3, style: ink(i), maxLines: 1),
                      PixelText(r.$4, style: ink(i), maxLines: 1),
                      PixelText(
                        r.$5,
                        style: ink(i),
                        maxLines: 1,
                        textAlign: TextAlign.end,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: tag(r.$6),
                      ),
                    ], fill: i == 2 ? c.fill.face : null),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
