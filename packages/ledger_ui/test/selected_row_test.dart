// The selected row of a list.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

final _shot = GlobalKey();

void main() {
  testWidgets('a screen reader is told, and it has a background', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      RepaintBoundary(
        key: _shot,
        child: LedgerApp(
          currency: 'USD',
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: const Alignment(-0.5, -1),
            child: SizedBox(
              width: 320,
              child: LedgerRows(
                children: [
                  LedgerRow(
                    title: const Text('Ada'),
                    selected: true,
                    onTap: () {},
                  ),
                  LedgerRow(title: const Text('Ben'), onTap: () {}),
                  const LedgerRow(title: Text('Mia'), selected: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(
      t.getSemantics(find.text('Ada')),
      isSemantics(label: 'Ada', isSelected: true, hasTapAction: true),
    );
    expect(
      t.getSemantics(find.text('Ben')),
      isSemantics(label: 'Ben', hasSelectedState: false),
    );
    expect(
      t.getSemantics(find.text('Mia')),
      isSemantics(label: 'Mia', isSelected: true),
    );
    final [chosen, other, before] = await _pixels(t, [
      for (final name in ['Ada', 'Ben'])
        t.getCenter(
          find.ancestor(of: find.text(name), matching: find.byType(LedgerRow)),
        ),
      t.getRect(find.text('Ada')).centerLeft - const Offset(4, 0),
    ]);
    final theme = LedgerTheme.of(t.element(find.text('Ada')));
    expect(chosen, isSameColorAs(theme.selectedFill));
    expect(other, isNot(isSameColorAs(theme.selectedFill)));
    expect(before, isSameColorAs(theme.selectedFill));
    handle.dispose();
  });
}

// The colours of the pixels drawn at [points].
Future<List<Color>> _pixels(WidgetTester t, List<Offset> points) async {
  final box = t.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final data = (await t.runAsync(() async {
    final image = await box.toImage();
    final bytes = await image.toByteData();
    final width = image.width;
    image.dispose();
    return (bytes!, width);
  }))!;
  return [
    for (final p in points)
      () {
        final at = (p.dy.floor() * data.$2 + p.dx.floor()) * 4;
        final b = data.$1;
        return Color.fromARGB(
          b.getUint8(at + 3),
          b.getUint8(at),
          b.getUint8(at + 1),
          b.getUint8(at + 2),
        );
      }(),
  ];
}
