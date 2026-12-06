import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

void main() {
  testWidgets('CyberdeckHost renders screen, button, and locale date picker', (
    tester,
  ) async {
    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: (context, child) => CyberdeckHost(child: child!),
        home: CyberdeckScreen(
          topBar: const CyberdeckAppBar(title: Text('Deck')),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CyberdeckDatePicker(
                labelText: 'Started',
                value: DateTime(2026, 11, 23),
                firstDate: DateTime(2025),
                lastDate: DateTime(2027),
                onChanged: (_) {},
              ),
              const SizedBox(height: CyberdeckSpacing.medium),
              CyberdeckButton.primary(
                onPressed: () => tapped++,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nov 23, 2026'), findsOneWidget);
    await tester.tap(find.text('SAVE'));
    await tester.pumpAndSettle();
    expect(tapped, 1);
  });
}
