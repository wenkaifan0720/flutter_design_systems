import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  testWidgets('the group preserves shallow outer corners and insets its fill', (
    tester,
  ) async {
    const corners = BorderRadius.only(
      topLeft: Radius.circular(1),
      topRight: Radius.circular(12),
    );
    final theme = GlossThemeData.light().copyWith(
      segmentedButtonStyle: const GlossStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: corners),
        ),
      ),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: GlossTheme(
            data: theme,
            child: Center(
              child: GlossSegmentedButton<int>(
                segments: const [
                  GlossSegment(value: 0, label: Text('A')),
                  GlossSegment(value: 1, label: Text('B')),
                ],
                selected: 0,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    final faces = tester
        .widgetList<GlossSurface>(find.byType(GlossSurface))
        .map((w) => w.decoration);
    final well = faces.firstWhere((f) => f.lift < 0);
    expect(well.corners!.topLeft, const Radius.circular(1));
    expect(well.corners!.topRight, const Radius.circular(12));
    final fill = faces.firstWhere((f) => f.lift > 0 && f.corners != null);
    expect(fill.corners!.topLeft, Radius.zero);
  });
  testWidgets('a selected plate inherits the well mould', (tester) async {
    final theme = GlossThemeData.light().copyWith(
      wellStyle: GlossWell.styleFrom(borderRadius: BorderRadius.circular(12)),
    );
    await tester.pumpWidget(
      GlossApp(
        theme: theme,
        home: const Center(
          child: GlossWell(
            children: [GlossListTile(title: Text('Porcelain'), selected: true)],
          ),
        ),
      ),
    );
    final well = tester
        .widgetList<GlossSurface>(find.byType(GlossSurface))
        .firstWhere((s) => s.decoration.lift < 0);
    expect(well.decoration.corners?.topLeft, const Radius.circular(12));
    final painters = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((p) => p.painter);
    final row = painters.firstWhere(
      (p) => p.runtimeType.toString() == '_RowPainter',
    )!;
    final canvas = TestRecordingCanvas();
    row.paint(canvas, const Size(180, 48));
    final outlines = canvas.invocations
        .where((call) => call.invocation.memberName == #drawRRect)
        .map((call) => call.invocation.positionalArguments.first as RRect);
    expect(
      outlines.any((outline) => outline.left == 4 && outline.tlRadiusX == 8),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets('a tab thumb follows all four corners of its trough', (
    tester,
  ) async {
    final theme = GlossThemeData.light().copyWith(
      tabBarStyle: GlossTabBar.styleFrom(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(12),
          topRight: Radius.circular(6),
          bottomLeft: Radius.circular(2),
          bottomRight: Radius.circular(16),
        ),
      ),
    );
    await tester.pumpWidget(
      GlossApp(
        theme: theme,
        home: Center(
          child: GlossTabBar(
            tabs: const [Text('One'), Text('Two')],
            selectedIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );
    final faces = tester
        .widgetList<GlossSurface>(find.byType(GlossSurface))
        .map((w) => w.decoration);
    expect(
      faces.firstWhere((f) => f.lift > 0).corners,
      const BorderRadius.only(
        topLeft: Radius.circular(9),
        topRight: Radius.circular(3),
        bottomLeft: Radius.zero,
        bottomRight: Radius.circular(13),
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  testWidgets('a row radius overrides a bevelled parent mould', (tester) async {
    final theme = GlossThemeData.light().copyWith(
      wellStyle: GlossWell.styleFrom(
        shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
    await tester.pumpWidget(
      GlossApp(
        theme: theme,
        home: Center(
          child: GlossWell(
            children: [
              GlossListTile(
                title: const Text('Glazed'),
                selected: true,
                style: GlossListTile.styleFrom(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final painter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((widget) => widget.painter)
        .firstWhere((p) => p.runtimeType.toString() == '_RowPainter')!;
    final canvas = TestRecordingCanvas();
    painter.paint(canvas, const Size(180, 48));
    final outlines = canvas.invocations
        .where((q) => q.invocation.memberName == #drawRRect)
        .map((q) => q.invocation.positionalArguments.first as RRect);
    expect(outlines.any((r) => r.left == 4 && r.tlRadiusX == 6), isTrue);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
}
