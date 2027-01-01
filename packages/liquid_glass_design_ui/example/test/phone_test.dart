// At a phone's size the page presents as an iPhone, whatever it runs on: a mouse resting on a part marks nothing and opens no hover card.
// Wider it keeps its platform, and the card opens under the pointer.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:liquid_glass_design_ui_example/main.dart' show PhoneAsIPhone;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'support/bring.dart';

void main() {
  for (final (size, phone) in const [
    (Size(402, 874), true),
    (Size(1440, 900), false),
  ]) {
    testWidgets(
      'in a Mac browser ${size.width.round()} wide, the page presents as ${phone ? 'an iPhone' : 'a Mac'}',
      (t) async {
        t.view
          ..physicalSize = size * 2
          ..devicePixelRatio = 2;
        addTearDown(t.view.reset);
        await t.runAsync(() async {
          await loadGlass();
          await (FontLoader('Plex')
                ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
                ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
              .load();
        });
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF0088FF),
            builder: (context, _) => const PhoneAsIPhone(child: Catalogue()),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final name = find.text('Hurricane Ridge', skipOffstage: false).first;
        expect(
          RawPlatformScope.of(t.element(name)),
          phone ? TargetPlatform.iOS : TargetPlatform.macOS,
        );

        await t.scrollUntilVisible(
          name,
          400,
          scrollable: find.byType(Scrollable).first,
        );
        await bring(t, name);
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(name));
        await t.pump(const Duration(seconds: 2));
        await t.pump(const Duration(milliseconds: 500));
        await t.pump(const Duration(milliseconds: 500));
        expect(
          find.text('1,598 m. The road is open from dawn to dusk.'),
          phone ? findsNothing : findsOneWidget,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  }
}
