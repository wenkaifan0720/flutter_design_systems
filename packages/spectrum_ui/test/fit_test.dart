// Every part at the widths, text sizes and directions an app meets, read by the
// checks of ui_core_test, and every part that opens on small windows.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:spectrum_ui/src/parts/field.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'every_part.dart';

/// What stands under a field, read with it.
const _help = {
  'password field': ['At least twelve letters.'],
};

const _windows = [
  (Size(320, 568), 260.0),
  (Size(402, 874), 336.0),
  (Size(568, 320), 200.0),
];

Future<void> _show(
  WidgetTester tester,
  Widget child, {
  Size window = const Size(360, 800),
  double scale = 1,
  TextDirection direction = TextDirection.ltr,
  Brightness brightness = Brightness.dark,
}) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = window;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SpectrumApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      builder: (context, page) => MediaQuery.withClampedTextScaling(
        minScaleFactor: scale,
        maxScaleFactor: scale,
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: child,
    ),
  );
  // Some parts never stand still.
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _page(Widget child) => SingleChildScrollView(
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [child],
  ),
);

void main() {
  setUpAll(spectrumLoadFonts);

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets(
      'the $name fits',
      (tester) async {
        for (final (width, scale, direction) in const [
          (1000.0, 1.0, TextDirection.ltr),
          (320.0, 1.0, TextDirection.rtl),
          (320.0, 2.0, TextDirection.ltr),
          (402.0, 1.5, TextDirection.rtl),
        ]) {
          await _show(
            tester,
            _page(build()),
            window: Size(width, 900),
            scale: scale,
            direction: direction,
            brightness: scale == 1 ? Brightness.light : Brightness.dark,
          );
          final label = '$name, $width wide, text $scale, ${direction.name}';
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverflowCheck(label: label),
            DesignWordBreakCheck(label: label),
            // A date's segments are one target, and a crumb's folder stands out
            // to the edge of the words.
            if (!const {
              'date field',
              'time field',
              'date picker',
              'date range picker',
              'month range picker',
              'time range picker',
              'breadcrumbs',
              // A press anywhere in its field writes, not only on its entry.
              'tag input',
            }.contains(name))
              DesignTapTargetCheck(
                label: label,
                // The line round a field.
                tolerance: 2.5,
                // The smallest control of Spectrum's own touch sizes.
                floor: debugDefaultTargetPlatformOverride == TargetPlatform.iOS
                    ? const Size(32, 32)
                    : null,
              ),
            DesignControlNodesCheck(label: label),
            DesignCheckableCheck(label: label),
            DesignTextFieldNameCheck(label: label),
            DesignFieldSemanticsCheck(label: label),
            if (_help[name] case final words?)
              DesignFieldWordsCheck(label: label, words: words),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
        }
        await tester.pumpWidget(const SizedBox());
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  for (final MapEntry(key: name, value: build) in everyPart.entries) {
    testWidgets('the $name is drawn whole, its words in their middle', (
      tester,
    ) async {
      const faces = {SpectrumSurface};
      for (final (scale, direction) in const [
        (1.0, TextDirection.ltr),
        (1.5, TextDirection.rtl),
      ]) {
        await _show(
          tester,
          _page(build()),
          window: const Size(402, 900),
          scale: scale,
          direction: direction,
        );
        final label = '$name, text $scale, ${direction.name}';
        for (final check in [
          // A ruler's numbers stand under its marks.
          // A wrapped command keeps its icon on its first line.
          if (!const {
            'ruler',
            'command palette',
            // Its preview is one plain colour, which reads as a letter's box.
            'chosen card',
          }.contains(name))
            DesignLabelCheck(label: label, faces: faces, tolerance: 1.1),
          // The face of a link is its words.
          if (!const {
            'links',
            'breadcrumbs',
            'section header and labeled value',
            'chat',
            'chosen card',
          }.contains(name))
            DesignFaceInsetCheck(label: label, faces: faces),
          DesignClipCheck(label: label, faces: faces),
          DesignShadowClipCheck(label: label),
          DesignBlurCheck(label: label, mostOnWeb: 0),
          DesignTooltipNodeCheck(label: label),
          if (const {
            'slider',
            'range slider',
            'reorderable list',
            'split view',
          }.contains(name))
            DesignDragCursorCheck(label: label),
        ]) {
          expect(await tester.runDesignCheck(check), hasNoDesignProblems);
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final MapEntry(key: name, value: open) in everyOpened.entries) {
    testWidgets('the $name stands whole on small windows', (tester) async {
      for (final (window, keyboard) in _windows) {
        for (final scale in const [1.0, 1.5, 2.0]) {
          late BuildContext page;
          await _show(
            tester,
            Builder(
              builder: (context) {
                page = context;
                return const SizedBox.expand();
              },
            ),
            window: window,
            scale: scale,
          );
          open(page);
          await tester.pumpAndSettle();
          final label = '$name on $window, text $scale';
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverlayCheck(label: label),
            DesignOverflowCheck(label: label),
            DesignWordBreakCheck(label: label),
            if (find.byType(EditableText).evaluate().isNotEmpty)
              DesignKeyboardCheck(label: label, height: keyboard),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
          if (name == 'side sheet') {
            expect(
              tester.getSize(find.byType(SpectrumSideSheet)).width,
              lessThanOrEqualTo(window.width - 56),
              reason: label,
            );
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final (name, field) in [
    ('a day', everyPart['date picker']!),
    ('a span of days', everyPart['date range picker']!),
    (
      'a day and a time',
      () => SpectrumDatePicker(
        showTime: true,
        labelText: 'Meeting',
        value: DateTime(2026, 6, 18, 14, 30),
        firstDate: DateTime(2020),
        lastDate: DateTime(2032),
        onChanged: any,
      ),
    ),
  ]) {
    testWidgets('the calendar for $name opens whole on small windows', (
      tester,
    ) async {
      for (final (window, _) in _windows) {
        for (final scale in const [1.0, 2.0]) {
          await _show(tester, _page(field()), window: window, scale: scale);
          await tester.tap(find.byType(SpectrumIcon).first);
          await tester.pumpAndSettle();
          final label = '$name on $window, text $scale';
          expect(find.text('18'), findsWidgets, reason: label);
          expect(tester.takeException(), isNull, reason: label);
          for (final check in [
            DesignOverlayCheck(label: label),
            DesignOverflowCheck(label: label),
          ]) {
            expect(await tester.runDesignCheck(check), hasNoDesignProblems);
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('numbers are in the reader\'s digits', (tester) async {
    await tester.pumpWidget(
      SpectrumApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        home: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SpectrumStepProgress(
                steps: ['A', 'B', 'C'],
                currentStep: 0,
              ),
              const SpectrumPagination(page: 0, pageCount: 5, onChanged: any),
              SpectrumAvatarGroup(
                max: 1,
                children: [
                  for (final who in ['A', 'B', 'C'])
                    SpectrumAvatar(initials: who),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('٣'), findsNWidgets(2));
    expect(find.text('+٢'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a sheet on a phone is as wide as the window and stands on its foot',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(402, 874);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        SpectrumApp(
          home: Builder(
            builder: (context) => SpectrumScaffold(
              destinations: places,
              selectedIndex: 0,
              onDestinationSelected: any,
              body: Center(
                child: SpectrumButton(
                  onPressed: () => showSpectrumBottomSheet<void>(
                    context: context,
                    title: const Text('Filters'),
                    builder: (_) => const Text('Done tasks'),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final sheet = tester.getRect(
        find
            .descendant(
              of: find.byType(SpectrumSheet),
              matching: find.byType(SpectrumSurface),
            )
            .first,
      );
      expect((sheet.left, sheet.right), (0, 402));
      expect(sheet.bottom, greaterThanOrEqualTo(874));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the field of an open command list stays where it opened', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SpectrumApp(
        home: Builder(
          builder: (context) => Center(
            child: SpectrumButton(
              onPressed: () => showSpectrumCommandPalette(
                context,
                commands: [
                  for (final name in ['Today', 'Tasks', 'Projects', 'Time'])
                    SpectrumCommand(label: name, onPressed: none),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final field = find.byType(EditableText);
    final at = tester.getTopLeft(field);
    for (final typed in ['pro', 'none of them', '']) {
      await tester.enterText(field, typed);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(field), at, reason: 'typed "$typed"');
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('segments keep their names on one line where there is room', (
    tester,
  ) async {
    await tester.pumpWidget(
      SpectrumApp(
        home: Center(
          child: SizedBox(
            width: 380,
            child: SpectrumSegmentedControl<int>(
              segments: const [
                SpectrumSegment(value: 0, label: 'Follow system'),
                SpectrumSegment(value: 1, label: '100%'),
                SpectrumSegment(value: 2, label: '150%'),
                SpectrumSegment(value: 3, label: '200%'),
              ],
              value: 1,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    // An equal share would break the long one in two.
    final one = tester.getSize(find.text('100%'));
    final long = tester.getSize(find.text('Follow system'));
    expect(long.width + 32, greaterThan(380 / 4));
    expect(long.height, one.height);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('twice as large, words keep the room round them', (tester) async {
    Future<Size> size(String name, Type of, double scale) async {
      await _show(tester, Center(child: everyPart[name]!()), scale: scale);
      final found = tester.getSize(find.byType(of).first);
      await tester.pumpWidget(const SizedBox());
      return found;
    }

    for (final name in [
      'text field',
      'picker',
      'number field',
      'combo box',
      'date field',
      'time field',
      'date picker',
    ]) {
      final box = name == 'picker' ? SpectrumSurface : SpectrumFieldBox;
      final once = await size(name, box, 1);
      final twice = await size(name, box, 2);
      // 14 a line at first, and 28 then, at the scale of a finger or more.
      expect(twice.height - once.height, greaterThan(16), reason: name);
    }
    for (final icon in [
      SpectrumButton.icon(
        onPressed: () {},
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add',
      ),
      SpectrumActionButton.icon(
        onPressed: () {},
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add',
      ),
      SpectrumFloatingActionButton(
        onPressed: () {},
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add',
      ),
    ]) {
      await _show(tester, Center(child: icon), scale: 2);
      final box = tester.getSize(find.byType(SpectrumSurface).first);
      expect(box.width, box.height, reason: '${icon.runtimeType}');
      final sign = tester.getSize(find.byType(SpectrumIcon).first);
      expect(box.width - sign.width, greaterThan(12));
      await tester.pumpWidget(const SizedBox());
    }
  });
}
