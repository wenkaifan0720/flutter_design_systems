import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/fields.dart';

import 'support/bring.dart';

void main() {
  testWidgets(
    'the places screen searches in its bar, and its commands choose a stay',
    (t) async {
      t.view
        ..physicalSize = const Size(804, 1748)
        ..devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.runAsync(loadGlass);
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          builder: (context, _) => FieldsPage(
            brightness: Brightness.light,
            kind: GlassKind.regular,
            onClose: () {},
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      // Down the page by its scroll position: a drag would turn the wheels on the way.
      final page = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      while (find.byType(GlassBarSearch).evaluate().isEmpty &&
          page.pixels < page.maxScrollExtent) {
        page.jumpTo(page.pixels + 300);
        await t.pump();
      }
      await bring(t, find.byType(GlassBarSearch));
      await t.pumpAndSettle();
      await t.tap(
        find
            .descendant(
              of: find.byType(GlassNavigationBar),
              matching: find.bySemanticsLabel('Search'),
            )
            .first,
      );
      await t.pumpAndSettle();
      await t.enterText(
        find.descendant(
          of: find.byType(GlassBarSearch),
          matching: find.byType(EditableText),
        ),
        'ky',
      );
      await t.pumpAndSettle();
      // The page stays built under the results; only the results can be touched.
      expect(
        find
            .descendant(
              of: find.byType(GlassBarSearch),
              matching: find.text('Kyoto'),
            )
            .hitTestable(),
        findsOneWidget,
      );
      expect(
        find
            .descendant(
              of: find.byType(GlassBarSearch),
              matching: find.text('Lisbon'),
            )
            .hitTestable(),
        findsNothing,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      await t.tap(find.text('Commands'));
      await t.pumpAndSettle();
      expect(find.byType(GlassCommandPalette), findsOneWidget);
      await t.enterText(
        find.descendant(
          of: find.byType(GlassCommandPalette),
          matching: find.byType(EditableText),
        ),
        'lisbon',
      );
      await t.pump();
      await t.testTextInput.receiveAction(TextInputAction.go);
      await t.pumpAndSettle();
      expect(find.byType(GlassCommandPalette), findsNothing);
      final lisbon = find.ancestor(
        of: find
            .descendant(
              of: find.byType(GlassBarSearch),
              matching: find.text('Lisbon'),
            )
            .first,
        matching: find.byType(GlassListRow),
      );
      expect(
        t.widget<GlassListRow>(lisbon).accessory,
        GlassRowAccessory.checkmark,
      );
    },
  );
  testWidgets(
    "the commands open with the system's own key, and show it",
    (t) async {
      t.view
        ..physicalSize = const Size(804, 1748)
        ..devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.runAsync(loadGlass);
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          builder: (context, _) => FieldsPage(
            brightness: Brightness.light,
            kind: GlassKind.regular,
            onClose: () {},
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      final page = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      while (find.byType(GlassBarSearch).evaluate().isEmpty &&
          page.pixels < page.maxScrollExtent) {
        page.jumpTo(page.pixels + 300);
        await t.pump();
      }
      await bring(t, find.byType(GlassBarSearch));
      await t.pumpAndSettle();
      await t.tap(
        find
            .descendant(
              of: find.byType(GlassNavigationBar),
              matching: find.bySemanticsLabel('Search'),
            )
            .first,
      );
      await t.pumpAndSettle();
      final apple = defaultTargetPlatform == TargetPlatform.macOS;
      for (final own in [false, true]) {
        final held = own == apple
            ? LogicalKeyboardKey.metaLeft
            : LogicalKeyboardKey.controlLeft;
        await t.sendKeyDownEvent(held);
        await t.sendKeyEvent(LogicalKeyboardKey.keyK);
        await t.sendKeyUpEvent(held);
        await t.pumpAndSettle();
        expect(
          find.byType(GlassCommandPalette),
          own ? findsOneWidget : findsNothing,
        );
      }
      expect(
        find.descendant(
          of: find.byType(GlassCommandPalette),
          matching: find.textContaining('Ctrl', findRichText: true),
        ),
        // A Mac's sign for Command is drawn.
        apple ? findsNothing : findsWidgets,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );
  testWidgets(
    'a file chosen goes up to done under the drop place, and the steps move on',
    (t) async {
      t.view
        ..physicalSize = const Size(804, 1748)
        ..devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.runAsync(loadGlass);
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          builder: (context, _) => FieldsPage(
            brightness: Brightness.light,
            kind: GlassKind.regular,
            onClose: () {},
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      final page = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      Future<void> reach(Finder part) async {
        while (part.evaluate().isEmpty && page.pixels < page.maxScrollExtent) {
          page.jumpTo(page.pixels + 300);
          await t.pump();
        }
        await bring(t, part);
        // The spinner near the progress never settles.
        await t.pump(const Duration(seconds: 1));
      }

      await reach(find.byType(GlassStepProgress));
      expect(
        t.widget<GlassStepProgress>(find.byType(GlassStepProgress)).index,
        2,
      );
      await t.tap(find.text('Next'));
      await t.pump(const Duration(seconds: 1));
      expect(
        t.widget<GlassStepProgress>(find.byType(GlassStepProgress)).index,
        3,
      );

      await reach(find.byType(GlassFileDrop));
      await t.tap(find.text('Drop files here'));
      await t.pump();
      expect(find.text('harbour-2.jpg'), findsOneWidget);
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 120));
      }
      final rows = t.widgetList<GlassUploadRow>(find.byType(GlassUploadRow));
      expect(
        rows.map((row) => row.progress),
        everyElement(1.0),
        reason: 'every file there, and the timer stopped',
      );
      await reach(find.byType(GlassCarousel));
      expect(find.text('Cosmic cliffs'), findsOneWidget);
    },
  );
}
