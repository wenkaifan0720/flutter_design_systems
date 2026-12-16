// The gallery holds on a phone and a desktop, by day and by night, right to
// left and at 200% text, and passes ui_core's shared checks; every preset
// keeps its words readable.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:streamline_ui_example/main.dart';
import 'package:ui_core_test/ui_core_test.dart';

Future<void> _pump(
  WidgetTester tester, {
  required double width,
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool rtl = false,
  StreamlineEffects? effects,
}) async {
  tester.view
    ..physicalSize = Size(width, 2400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StreamlineApp(
      brightness: brightness,
      effects: effects,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),
      home: const Gallery(),
    ),
  );
  await tester.pumpAndSettle();
}

// ui_core_test 2.2.2 does not see letter spacing that a span inherits: it reads
// a stat's figures, one span per part, as cut by half the display line's 2.4,
// where nothing is drawn.
const double _tracking = 1.25;

void main() {
  setUpAll(streamlineLoadFonts);

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('${brightness.name} at $width: the shared checks', (
        tester,
      ) async {
        await _pump(tester, width: width, brightness: brightness);
        for (final check in const <DesignCheck>[
          DesignCheckableCheck(label: 'Streamline'),
          DesignTextFieldNameCheck(label: 'Streamline'),
          DesignTapTargetCheck(label: 'Streamline'),
          DesignCursorCheck(label: 'Streamline'),
          DesignControlNodesCheck(label: 'Streamline'),
          DesignFieldSemanticsCheck(label: 'Streamline'),
          DesignTooltipNodeCheck(label: 'Streamline'),
          DesignFaceInsetCheck(label: 'Streamline'),
          DesignShadowClipCheck(label: 'Streamline'),
          DesignOverflowCheck(label: 'Streamline'),
          DesignWordBreakCheck(label: 'Streamline'),
          DesignClipCheck(label: 'Streamline', tolerance: _tracking),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
      });
    }
  }

  for (final rtl in [false, true]) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('200% text at $width${rtl ? ', right to left' : ''}', (
        tester,
      ) async {
        await _pump(tester, width: width, textScale: 2, rtl: rtl);
        for (final check in const <DesignCheck>[
          DesignOverflowCheck(label: 'Streamline at 200%'),
          DesignWordBreakCheck(label: 'Streamline at 200%'),
          DesignClipCheck(label: 'Streamline at 200%', tolerance: _tracking),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
      });
    }
  }

  testWidgets('every icon is drawn at the size it asks for', (tester) async {
    await _pump(tester, width: 1440);
    final icons = find.byType(StreamlineIcon, skipOffstage: false);
    expect(icons, findsWidgets);
    final stretched = <String>[];
    for (final icon in icons.evaluate()) {
      final glyph = find.descendant(
        of: find.byWidget(icon.widget, skipOffstage: false),
        matching: find.bySubtype<CustomPaint>(skipOffstage: false),
        skipOffstage: false,
      );
      for (final paint in glyph.evaluate()) {
        final asked = (paint.widget as CustomPaint).size;
        if (paint.size != asked) stretched.add('$asked drawn ${paint.size}');
      }
    }
    expect(stretched, isEmpty);
  });

  for (final (name, effects) in const [
    ('vivid', StreamlineEffects.vivid),
    ('standard', StreamlineEffects.standard),
    ('quiet', StreamlineEffects.quiet),
    ('plain', StreamlineEffects.plain),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets('$name, ${brightness.name}: words 4.5:1, marks 3:1', (
        tester,
      ) async {
        await _pump(
          tester,
          width: 1440,
          brightness: brightness,
          effects: effects,
        );
        final report = await tester.runDesignCheck(
          DesignContrastCheck(
            label: 'Streamline $name ${brightness.name}',
            failUnder: const DesignContrastLevels(
              words: 4.5,
              largeWords: 3,
              icons: 3,
            ),
            pixelRatio: 2,
          ),
        );
        expect(report, hasNoDesignProblems);
      });
    }
  }
}
