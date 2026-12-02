// The family's RTL floor for chevrons: a part's chevron points where it
// means in both reading directions, in both states. A collapsed disclosure
// points to the reading end (> LTR, < RTL) and down when open; a select's
// and a split button's arrow points down shut and up open; previous points
// to the reading start and next to the reading end; a row that opens a page
// points to the reading end. The direction is read from what is painted: the
// glyph's own heading carried through every flip and turn above it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

final _heading = <IconData, Offset>{
  LucideIcons.chevronRight: const Offset(1, 0),
  LucideIcons.chevronLeft: const Offset(-1, 0),
  LucideIcons.chevronDown: const Offset(0, 1),
  LucideIcons.chevronUp: const Offset(0, -1),
};

/// Where each chevron under [part] points on the screen, in tree order:
/// left, right, up or down.
List<String> _pointing(WidgetTester t, Finder part) {
  final out = <String>[];
  for (final e
      in find.descendant(of: part, matching: find.byType(Icon)).evaluate()) {
    final heading = _heading[(e.widget as Icon).icon];
    if (heading == null) continue;
    final glyph = t.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byWidget(e.widget),
        matching: find.byType(RichText),
      ),
    );
    final m = glyph.getTransformTo(null).storage;
    final x = m[0] * heading.dx + m[4] * heading.dy;
    final y = m[1] * heading.dx + m[5] * heading.dy;
    out.add(
      x.abs() > y.abs() ? (x > 0 ? 'right' : 'left') : (y > 0 ? 'down' : 'up'),
    );
  }
  return out;
}

Future<void> _pump(WidgetTester t, TextDirection d, Widget part) async {
  t.view.physicalSize = const Size(900, 700);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    LedgerApp(
      currency: 'USD',
      home: Directionality(
        textDirection: d,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(width: 420, child: part),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  for (final d in TextDirection.values) {
    final rtl = d == TextDirection.rtl;
    final start = rtl ? 'right' : 'left';
    final end = rtl ? 'left' : 'right';

    testWidgets(
      '${d.name}: a disclosure points to the reading end, down open',
      (t) async {
        await _pump(
          t,
          d,
          const LedgerDisclosure(title: Text('Fees'), child: Text('Card fee')),
        );
        final part = find.byType(LedgerDisclosure);
        expect(_pointing(t, part), [end]);
        await t.tap(find.text('Fees'));
        await t.pumpAndSettle();
        expect(_pointing(t, part), ['down']);
      },
    );

    testWidgets('${d.name}: a select points down shut and up open', (t) async {
      await _pump(
        t,
        d,
        LedgerSelect<int>(
          labelText: 'Month',
          value: 1,
          items: const [
            LedgerSelectItem(value: 1, label: 'October'),
            LedgerSelectItem(value: 2, label: 'November'),
          ],
          onChanged: (_) {},
        ),
      );
      final part = find.byType(LedgerSelect<int>);
      expect(_pointing(t, part), ['down']);
      await t.tap(find.text('October'));
      await t.pumpAndSettle();
      expect(_pointing(t, part), ['up']);
    });

    testWidgets('${d.name}: a split button points down shut and up open', (
      t,
    ) async {
      await _pump(
        t,
        d,
        LedgerSplitButton(
          const Text('Export'),
          onPressed: () {},
          actions: [LedgerSplitAction(label: 'As CSV', onPressed: () {})],
        ),
      );
      final part = find.byType(LedgerSplitButton);
      expect(_pointing(t, part), ['down']);
      await t.tap(find.descendant(of: part, matching: find.byType(Icon)).last);
      await t.pumpAndSettle();
      expect(_pointing(t, part), ['up']);
    });

    testWidgets('${d.name}: a carousel goes back to the start, on to the end', (
      t,
    ) async {
      await _pump(
        t,
        d,
        LedgerCarousel(
          semanticLabel: 'Highlights',
          itemCount: 3,
          itemBuilder: (context, i) => Text('Slide $i'),
        ),
      );
      expect(_pointing(t, find.byType(LedgerCarousel)), [start, end]);
    });

    testWidgets('${d.name}: pagination goes back to the start, on to the end', (
      t,
    ) async {
      await _pump(
        t,
        d,
        LedgerPagination(page: 2, pageCount: 9, onChanged: (_) {}),
      );
      expect(_pointing(t, find.byType(LedgerPagination)), [start, end]);
    });

    testWidgets(
      '${d.name}: a setting row that opens points to the reading end',
      (t) async {
        await _pump(
          t,
          d,
          LedgerSettingRow(
            icon: const Icon(LucideIcons.gauge),
            title: const Text('Monthly limit'),
            value: const Text(r'\$2,000'),
            onTap: () {},
          ),
        );
        expect(_pointing(t, find.byType(LedgerSettingRow)), [end]);
      },
    );
  }
}
