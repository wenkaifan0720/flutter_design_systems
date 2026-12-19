// LedgerFileUpload's slip reads as under a pointer while a file is dragged over it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

/// The part as it paints, and its size, with a file dragged over it or not.
Future<(Size, List<int>)> _paint(
  WidgetTester tester, {
  required bool dragging,
}) async {
  final key = GlobalKey();
  tester.view
    ..physicalSize = const Size(500, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    LedgerApp(
      currency: 'USD',
      debugShowCheckedModeBanner: false,
      home: Center(
        child: SizedBox(
          width: 360,
          child: RepaintBoundary(
            key: key,
            child: LedgerFileUpload(
              labelText: 'Receipts',
              onPick: () {},
              dragging: dragging,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final box = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List().toList();
  });
  return (box.size, bytes!);
}

void main() {
  setUpAll(ledgerLoadFonts);

  testWidgets('a file dragged over it lights it, in place', (tester) async {
    final (restSize, rest) = await _paint(tester, dragging: false);
    final (overSize, over) = await _paint(tester, dragging: true);
    expect(overSize, restSize);
    expect(over, isNot(equals(rest)));
    final (_, again) = await _paint(tester, dragging: false);
    expect(again, equals(rest));
  });
}
