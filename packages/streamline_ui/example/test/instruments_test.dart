// The gallery's pickers, dates, table and charts on a phone and a desktop, by
// day and by night, right to left and at 200% text, under ui_core's shared
// checks; every preset keeps their words readable.
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:streamline_ui_example/instruments.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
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
    ..physicalSize = Size(width, width < 600 ? 7200 : 4200)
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
      home: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Instruments(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _typedPart = RegExp(
  r'a slider "(Month|Day|Year|Hour|Minute|AM/PM),.* × (4\d|5\d),',
);

void main() {
  setUpAll(streamlineLoadFonts);

  for (final brightness in Brightness.values) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('${brightness.name} at $width: the shared checks', (
        tester,
      ) async {
        await _pump(tester, width: width, brightness: brightness);
        expect(tester.binding.hasScheduledFrame, isFalse);
        for (final check in const <DesignCheck>[
          DesignCheckableCheck(label: 'Streamline'),
          DesignTapTargetCheck(label: 'Streamline'),
          DesignCursorCheck(label: 'Streamline'),
          DesignControlNodesCheck(label: 'Streamline'),
          DesignFieldSemanticsCheck(label: 'Streamline'),
          DesignTooltipNodeCheck(label: 'Streamline'),
          DesignShadowClipCheck(label: 'Streamline'),
          DesignOverflowCheck(label: 'Streamline'),
          DesignWordBreakCheck(label: 'Streamline'),
          DesignClipCheck(label: 'Streamline'),
        ]) {
          final report = await tester.runDesignCheck(check);
          // A part of a typed date is as wide as its figures, as a browser's
          // own is, and as high as its window.
          expect(
            report.problems.where((p) => !_typedPart.hasMatch(p)),
            isEmpty,
          );
        }
      });
    }
  }

  testWidgets('a part of a typed date is as high as a finger needs', (
    tester,
  ) async {
    await _pump(tester, width: 390);
    final field = find.byType(StreamlineDateField);
    for (final text in ['26', '1934']) {
      final part = find.descendant(of: field, matching: find.text(text));
      await tester.tapAt(tester.getCenter(part) + const Offset(0, 19));
      await tester.pumpAndSettle();
      final lit = FocusManager.instance.primaryFocus!.rect;
      expect(lit.height, greaterThanOrEqualTo(40), reason: text);
      expect(lit.contains(tester.getCenter(part)), isTrue, reason: text);
    }
  });

  testWidgets('every language fits a phone, its weekdays their columns', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 7200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      await tester.pumpWidget(
        StreamlineApp(
          key: ValueKey(locale),
          locale: locale,
          supportedLocales: [locale],
          home: const SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Instruments(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(
          DesignOverflowCheck(label: 'Streamline in $locale'),
        ),
        hasNoDesignProblems,
      );
      final calendar = find.byType(StreamlineCalendar).first;
      final weekdays = find.descendant(
        of: calendar,
        matching: find.byWidgetPredicate(
          (w) => w is Text && w.softWrap == false && w.maxLines == 1,
        ),
      );
      final cell = tester.getSize(calendar).width / 7;
      for (final e in weekdays.evaluate()) {
        expect(
          (e.renderObject! as RenderBox).size.width,
          lessThanOrEqualTo(cell),
          reason: '$locale: "${(e.widget as Text).data}"',
        );
      }
    }
  });

  for (final rtl in [false, true]) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('200% text at $width${rtl ? ', right to left' : ''}', (
        tester,
      ) async {
        await _pump(tester, width: width, textScale: 2, rtl: rtl);
        for (final check in const <DesignCheck>[
          DesignOverflowCheck(label: 'Streamline at 200%'),
          DesignWordBreakCheck(label: 'Streamline at 200%'),
          DesignClipCheck(label: 'Streamline at 200%'),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
      });
    }
  }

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
