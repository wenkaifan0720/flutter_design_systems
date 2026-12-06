import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart';

GlossThemeData rebrand(Brightness mode) =>
    GlossThemeData.from(
      gel: const Color(0xff77417c),
      brightness: mode,
      typeface: const RawTypeface(family: 'Archive Serif', capHeight: .69),
    ).copyWith(
      glyphs: RawGlyphs({
        RawGlyph.search: (_) => const ArchiveMark(key: ValueKey('finder')),
      }),
      pageTexture: GlossPageTexture.brushed,
      glaze: GlossGlaze.satin,
      wellDepth: 1.4,
      filledButtonStyle: GlossButton.styleFrom(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        side: const BorderSide(color: Color(0xff432948), width: 2),
        shadows: const [
          BoxShadow(color: Color(0x88442c44), offset: Offset(3, 3)),
        ],
      ),
    );

class ArchiveMark extends StatelessWidget {
  const ArchiveMark({super.key});
  @override
  Widget build(BuildContext context) {
    final color =
        IconTheme.of(context).color ??
        DefaultTextStyle.of(context).style.color!;
    return CustomPaint(
      size: const Size(16, 16),
      painter: _IndexMarkPainter(color),
    );
  }
}

class _IndexMarkPainter extends CustomPainter {
  const _IndexMarkPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final mark = Path()
      ..moveTo(3, 2)
      ..lineTo(12, 2)
      ..lineTo(12, 14)
      ..lineTo(7.5, 10)
      ..lineTo(3, 14)
      ..close();
    canvas.drawPath(
      mark,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawLine(
      const Offset(5, 5),
      const Offset(10, 5),
      Paint()
        ..color = color
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_IndexMarkPainter oldDelegate) =>
      oldDelegate.color != color;
}

void main() {
  testWidgets('tab and segment widths follow the app widget', (tester) async {
    const custom = SizedBox(
      width: 120,
      height: 16,
      child: ColoredBox(color: Color(0xff675034)),
    );
    await tester.pumpWidget(
      GlossApp(
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GlossTabBar(
                expand: false,
                tabs: const [custom, Text('A')],
                selectedIndex: 0,
                onTap: (_) {},
              ),
              GlossSegmentedButton<int>(
                expanded: false,
                segments: const [
                  GlossSegment(
                    value: 0,
                    label: custom,
                    semanticLabel: 'Sample',
                  ),
                  GlossSegment(value: 1, label: Text('A')),
                ],
                selected: 0,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boxes = tester
        .renderObjectList<RenderBox>(find.byWidget(custom))
        .toList();
    expect(boxes, hasLength(2));
    for (final box in boxes) {
      expect(box.size.width, 120);
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
  });
  for (final mode in Brightness.values) {
    testWidgets('app edition ${mode.name}', (tester) async {
      final theme = rebrand(mode);
      await tester.pumpWidget(
        GlossApp(
          theme: theme,
          darkTheme: theme,
          brightness: mode,
          home: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlossSearchField(),
              GlossButton.filled(
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [ArchiveMark(), Text('Index')],
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('finder')), findsOneWidget);
      final surface = tester.widget<GlossSurface>(
        find.descendant(
          of: find.byType(GlossButton),
          matching: find.byType(GlossSurface),
        ),
      );
      expect(surface.decoration.corners, BorderRadius.circular(16));
      expect(surface.decoration.side!.width, 2);
      expect(surface.decoration.shadows, const [
        BoxShadow(color: Color(0x88442c44), offset: Offset(3, 3)),
      ]);
    });
  }
}
