// A field's copy and paste menu under an app that gives ui_core's widgets words: it opens without a throw and reads
// in the app's language where ui_core translates it, in English elsewhere, with no Material or Cupertino words in
// scope (5.0 gives none).
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() {
  for (final (locale, direction, copy) in const [
    (Locale('de'), TextDirection.ltr, 'Kopieren'),
    (Locale('ar'), TextDirection.rtl, 'نسخ'),
    (Locale('xx'), TextDirection.ltr, 'Copy'),
  ]) {
    testWidgets(
      'under an app in ${locale.languageCode}, a field\'s menu reads $copy',
      (tester) async {
        final text = TextEditingController(text: 'Morgan');
        addTearDown(text.dispose);
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            locale: locale,
            // An app in a language nobody here speaks keeps it, rather than falling back to the first one listed.
            localeResolutionCallback: (wanted, _) => wanted,
            supportedLocales: RawWidgetsLocalizations.supportedLocales,
            localizationsDelegates: RawWidgetsLocalizations.delegates,
            builder: (context, _) => Directionality(
              textDirection: direction,
              child: NeumorphicTheme(
                data: NeumorphicThemeData.porcelain(),
                child: Overlay.wrap(
                  child: Center(
                    child: SizedBox(
                      width: 320,
                      child: NeumorphicTextField(
                        labelText: 'Name',
                        controller: text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final editable = find.byType(EditableText);
        final field = tester.element(editable);
        expect(
          Localizations.of<MaterialLocalizations>(field, MaterialLocalizations),
          isNull,
          reason: 'no Material words in scope',
        );
        expect(
          Localizations.of<CupertinoLocalizations>(
            field,
            CupertinoLocalizations,
          ),
          isNull,
          reason: 'no Cupertino words in scope',
        );
        final word = direction == TextDirection.rtl
            ? tester.getTopRight(editable) + const Offset(-12, 8)
            : tester.getTopLeft(editable) + const Offset(12, 8);
        await tester.tapAt(word);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(word);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(
          text.selection.isCollapsed,
          isFalse,
          reason: 'the word is selected',
        );
        expect(find.text(copy), findsOneWidget, reason: 'its menu reads $copy');
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }
}
