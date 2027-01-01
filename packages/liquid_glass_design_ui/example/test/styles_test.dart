import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:liquid_glass_design_ui_example/styles.dart';

import 'support/bring.dart';

void main() {
  Future<void> open(
    WidgetTester t,
    Widget page, {
    Size size = const Size(402, 874),
  }) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(color: const Color(0xFF0088FF), builder: (context, _) => page),
    );
    await t.pump(const Duration(seconds: 1));
  }

  test('the gallery names every style the package has, from the loosest to the most rigid', () {
    expect(glassStyles.keys, ['Soap bubble', 'Default', 'Ice']);
    expect(glassStyles.values, [
      GlassStyle.soapBubble,
      GlassStyle.standard,
      GlassStyle.ice,
    ]);
    expect(glassStyleName(GlassStyle.soapBubble), 'Soap bubble');
    expect(
      glassStyleName(const GlassStyle(feel: GlassFeel(rigidity: 2))),
      'Default',
    );
  });

  test('a style is asked for by its name or the start of it, and no other', () {
    final names = glassStyles.keys;
    expect(glassStyleNamed('soap', names), 'Soap bubble');
    expect(glassStyleNamed('soap-bubble', names), 'Soap bubble');
    expect(glassStyleNamed('honey', names), isNull, reason: 'not a style');
    expect(glassStyleNamed('ice', names), 'Ice');
    expect(
      glassStyleNamed('glass', names),
      isNull,
      reason: 'no style starts so',
    );
    expect(glassStyleNamed('', names), isNull);
  });

  for (final size in const [Size(402, 874), Size(1366, 1024)]) {
    testWidgets('every style side by side, a style to use, at ${size.width}', (
      t,
    ) async {
      GlassStyle? used;
      await open(
        t,
        StylesPage(
          brightness: Brightness.light,
          onChosen: (style) => used = style,
          onClose: () {},
        ),
        size: size,
      );
      for (final name in glassStyles.keys) {
        await t.scrollUntilVisible(
          find.text(name),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(name), findsOneWidget);
      }
      expect(find.byType(GlassTabBar), findsNWidgets(glassStyles.length));
      expect(find.text('In use'), findsOneWidget, reason: 'Default, at first');
      await t.scrollUntilVisible(
        find.text('Ice'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await bring(t, find.text('Ice'));
      await t.pump();
      final ice = find
          .ancestor(of: find.text('Ice'), matching: find.byType(Row))
          .first;
      await t.tap(find.descendant(of: ice, matching: find.text('Use')));
      await t.pump(const Duration(seconds: 1));
      expect(used, GlassStyle.ice);
      expect(
        find.descendant(of: ice, matching: find.text('In use')),
        findsOneWidget,
      );
    });
  }

  testWidgets(
    'a drop follows a finger by its style, and keeps under it with Reduce Motion',
    (t) async {
      Future<double> pulled(bool calm) async {
        await open(
          t,
          MediaQuery(
            data: const MediaQueryData(size: Size(402, 874))
                .copyWith(disableAnimations: calm),
            child: const StylesPage(brightness: Brightness.light),
          ),
        );
        final drop = find
            .byWidgetPredicate(
              (w) => w is Semantics && w.properties.label == 'A drop to pull',
            )
            .first;
        final from = t.getCenter(drop);
        final g = await t.startGesture(from);
        for (var i = 0; i < 10; i++) {
          await g.moveBy(const Offset(4, 0));
          await t.pump(const Duration(milliseconds: 16));
        }
        final behind = t.getCenter(drop).dx - from.dx;
        await g.up();
        await t.pumpAndSettle();
        return behind;
      }

      expect(await pulled(true), closeTo(40, .01), reason: 'under the finger');
      expect(
        await pulled(false),
        lessThan(40),
        reason: 'Default follows a little behind',
      );
    },
  );

  testWidgets(
    "the catalogue's page settings choose the style of all its glass",
    (t) async {
      await open(
        t,
        const Catalogue(brightness: Brightness.light),
        size: const Size(1366, 1024),
      );
      expect(find.text('Glass style'), findsWidgets);
      final picker = find.byType(GlassMenuPicker<GlassStyle>).first;
      expect(
        t.widget<GlassMenuPicker<GlassStyle>>(picker).value,
        GlassStyle.standard,
      );
      expect(
        t.widget<GlassMenuPicker<GlassStyle>>(picker).options,
        glassStyles.values.toList(),
      );
      t.widget<GlassMenuPicker<GlassStyle>>(picker).onChanged!(GlassStyle.ice);
      await t.pump(const Duration(seconds: 1));
      expect(
        GlassScope.styleOf(t.element(find.text('Glass style').first)),
        GlassStyle.ice,
      );
    },
  );
}
