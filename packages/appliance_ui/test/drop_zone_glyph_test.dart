// A drop zone with no glyph of its own shows the upload glyph beside its
// lamp, as its words say what goes in it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the upload glyph stands in the tray by default', (tester) async {
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: ApplianceDropZone(
            label: const Text('Attachments'),
            buttonLabel: 'Add files',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.upload), findsOneWidget);
  });

  testWidgets("a zone's own glyph stands in its place", (tester) async {
    await tester.pumpWidget(
      ApplianceApp(
        home: Center(
          child: ApplianceDropZone(
            icon: const Icon(LucideIcons.image),
            label: const Text('Photos'),
            buttonLabel: 'Add photos',
            onPressed: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.upload), findsNothing);
    expect(find.byIcon(LucideIcons.image), findsOneWidget);
  });
}
