import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/find.dart';

// The page with a find bar, on a phone, on an iPad, in a wide window and on a Mac.
void main() {
  const mac = TargetPlatform.macOS, iOS = TargetPlatform.iOS;
  for (final (name, size, safe, keyboard, way, text, platform) in [
    ('phone', const Size(402, 874), 34.0, 336.0, TextDirection.ltr, 1.0, iOS),
    ('rtl', const Size(402, 874), 34.0, 336.0, TextDirection.rtl, 1.0, iOS),
    ('large', const Size(402, 874), 34.0, 336.0, TextDirection.ltr, 3.0, iOS),
    ('iPad', const Size(834, 1194), 20.0, 400.0, TextDirection.ltr, 1.0, iOS),
    ('wide', const Size(1440, 900), 0.0, 0.0, TextDirection.ltr, 1.0, iOS),
    ('Mac', const Size(1440, 900), 0.0, 0.0, TextDirection.ltr, 1.0, mac),
  ]) {
    testWidgets('$name: it finds on the page and replaces in the notes', (
      t,
    ) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      Widget page(double high) => MediaQuery(
        data: MediaQueryData(
          size: size,
          viewPadding: EdgeInsets.only(bottom: safe),
          padding: EdgeInsets.only(bottom: high > 0 ? 0 : safe),
          viewInsets: EdgeInsets.only(bottom: high),
          textScaler: TextScaler.linear(text),
        ),
        child: Shortcuts(
          shortcuts: WidgetsApp.defaultShortcuts,
          child: Actions(
            actions: WidgetsApp.defaultActions,
            child: Directionality(
              textDirection: way,
              child: const FocusScope(autofocus: true, child: FindPage()),
            ),
          ),
        ),
      );
      Future<void> rest() async {
        for (var i = 0; i < 24; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      final field = find.byWidgetPredicate(
        (w) => w is EditableText && w.focusNode.debugLabel == 'GlassFindBar',
      );
      final notes = find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(EditableText),
      );
      await t.pumpWidget(page(0));
      await rest();
      await t.tap(find.bySemanticsLabel('Find on page'));
      await t.pumpWidget(page(keyboard));
      await rest();
      // It stands where the page's toolbar was.
      expect(find.byType(GlassToolbar), findsNothing);
      await t.enterText(field, 'trail');
      await rest();
      if (text == 1) expect(find.text('1 of 9'), findsOneWidget);
      // The one before the first is the last, in the notes.
      await t.tap(find.bySemanticsLabel('Previous Result'));
      await rest();
      expect(t.getRect(notes).top, lessThan(size.height - keyboard - 60));
      if (platform == mac) {
        await t.tap(find.text('Replace'));
      } else {
        await t.tap(find.bySemanticsLabel('Search Options'));
        await rest();
        await t.tap(find.text('Find & Replace'));
      }
      await rest();
      await t.enterText(
        find.byWidgetPredicate(
          (w) =>
              w is EditableText &&
              w.focusNode.debugLabel == 'GlassFindBar replace',
        ),
        'path',
      );
      await t.tap(find.bySemanticsLabel('Replace').last);
      await rest();
      expect(
        t.widget<EditableText>(notes).controller.text,
        contains('the upper path.'),
      );
      await t.tap(
        find.bySemanticsLabel(platform == mac ? 'Done' : 'Close').last,
      );
      await t.pumpWidget(page(0));
      await rest();
      expect(field, findsNothing);
      expect(t.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(platform));
  }
}
