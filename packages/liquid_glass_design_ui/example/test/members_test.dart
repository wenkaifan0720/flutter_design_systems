import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/members.dart';

// The page of members with an index of letters, on a phone, on an iPad and on a Mac.
void main() {
  const mac = TargetPlatform.macOS, iOS = TargetPlatform.iOS;
  for (final (name, size, way, text, platform) in [
    ('phone', const Size(402, 874), TextDirection.ltr, 1.0, iOS),
    ('rtl', const Size(402, 874), TextDirection.rtl, 1.0, iOS),
    ('large text', const Size(402, 874), TextDirection.ltr, 3.0, iOS),
    ('iPad', const Size(1032, 1376), TextDirection.ltr, 1.0, iOS),
    ('Mac', const Size(1440, 900), TextDirection.ltr, 1.0, mac),
  ]) {
    testWidgets('$name: a letter goes to its members, and a search finds one', (
      t,
    ) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(text)),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: Directionality(
                textDirection: way,
                child: const FocusScope(autofocus: true, child: MembersPage()),
              ),
            ),
          ),
        ),
      );
      Future<void> rest() async {
        for (var i = 0; i < 24; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }

      await rest();
      // The letters in the index keep their size, the heads don't.
      final mark = find.byWidgetPredicate(
        (w) =>
            w is Text && w.data == 'T' && w.textScaler == TextScaler.noScaling,
      );
      final person = find.textContaining('Tanaka', findRichText: true);
      expect(person, findsNothing);
      if (platform == mac) {
        expect(mark, findsNothing);
      } else {
        final side = t.getCenter(mark).dx;
        // An iPad's letters stand further in.
        expect(
          way == TextDirection.rtl ? side : size.width - side,
          size.shortestSide < 600 ? 7.5 : 15,
        );
        await t.tap(mark);
        await t.pump();
        expect(person.hitTestable(), findsWidgets);
        await t.tap(person.hitTestable().first);
        await rest();
        expect(find.text('Member since'), findsOneWidget);
        await t.tap(find.bySemanticsLabel('Members, Back'));
        await rest();
        expect(person.hitTestable(), findsWidgets);
      }
      await t.enterText(find.byType(EditableText), 'tanaka');
      await rest();
      expect(mark, findsNothing);
      expect(person, findsWidgets);
      await t.enterText(find.byType(EditableText), 'nobody');
      await rest();
      expect(find.byType(GlassEmptyState), findsOneWidget);
      expect(t.takeException(), isNull);
    }, variant: TargetPlatformVariant.only(platform));
  }
}
