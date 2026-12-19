// A dialog stands 440 wide by default; a style's maximumSize or fixedSize
// width sets it wider (a picture in a viewer), still a margin in from the
// screen's edges.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

Future<double> _width(WidgetTester tester, GlossStyle? style) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(1440, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    GlossApp(
      home: Builder(
        builder: (context) => GlossButton(
          onPressed: () => showGlossDialog<void>(
            context: context,
            builder: (_) => GlossDialog(
              style: style,
              title: const Text('studio-map-v3.png'),
              content: const SizedBox(height: 200),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
  // The panel: the dialog's outermost porcelain surface.
  return tester
      .getSize(
        find
            .descendant(
              of: find.byType(GlossDialog),
              matching: find.byType(GlossSurface),
            )
            .first,
      )
      .width;
}

void main() {
  testWidgets('440 by default', (tester) async {
    expect(await _width(tester, null), 440);
  });

  testWidgets("a style's maximumSize width sets it", (tester) async {
    expect(
      await _width(
        tester,
        const GlossStyle(
          maximumSize: WidgetStatePropertyAll(Size(760, double.infinity)),
        ),
      ),
      760,
    );
  });

  testWidgets("a style's fixedSize width sets it", (tester) async {
    expect(
      await _width(
        tester,
        const GlossStyle(
          fixedSize: WidgetStatePropertyAll(Size.fromWidth(600)),
        ),
      ),
      600,
    );
  });
}
