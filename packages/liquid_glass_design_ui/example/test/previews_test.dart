import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui_example/previews.dart';

import 'support/bring.dart';

// The page of things to hold, on a phone and on an iPad.
void main() {
  for (final (name, size, way, text) in [
    ('phone', const Size(402, 874), TextDirection.ltr, 1.0),
    ('rtl', const Size(402, 874), TextDirection.rtl, 1.0),
    ('large', const Size(402, 874), TextDirection.ltr, 2.0),
    ('iPad', const Size(834, 1194), TextDirection.ltr, 1.0),
    ('wide', const Size(1440, 900), TextDirection.ltr, 1.0),
  ]) {
    testWidgets('$name: a message, an album and a photo are lifted', (t) async {
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            padding: const EdgeInsets.only(top: 62, bottom: 34),
            viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
            textScaler: TextScaler.linear(text),
          ),
          child: Directionality(
            textDirection: way,
            child: const PreviewsPage(),
          ),
        ),
      );
      await t.pumpAndSettle();
      final screen = Offset.zero & size;
      Future<void> hold(Finder what) async {
        await t.longPressAt(t.getCenter(what));
        await t.pump(const Duration(milliseconds: 500));
        await t.pumpAndSettle();
        final menu = t.getRect(find.text('Share'));
        expect(screen.expandToInclude(menu), screen);
      }

      await hold(find.text('Jonas Weber'));
      expect(find.byType(SingleChildScrollView), findsWidgets);
      // Under a conversation as high as it gets the last rows are out of sight, until the menu is moved up.
      await t.drag(find.text('Share'), const Offset(0, -300));
      await t.pumpAndSettle();
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(find.text('Jonas Weber'), findsNothing);
      expect(find.text('Lena Fuchs'), findsOneWidget);
      await hold(find.text('Holidays'));
      await t.tap(find.text('Like'));
      await t.pumpAndSettle();
      final photo = find.byKey(const ValueKey(1));
      await t.scrollUntilVisible(
        photo,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await bring(t, photo);
      await t.pumpAndSettle();
      await hold(photo);
      expect(find.byType(AspectRatio), findsOneWidget);
      await t.tap(find.byType(AspectRatio));
      await t.pumpAndSettle();
      expect(find.text('Photo 2'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
