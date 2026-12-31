// An avatar and a media window show a picture an app hands them as an
// ImageProvider (a network or an asset image); with none, an avatar shows
// the initials and a media window its floor and placeholder.
import 'dart:typed_data';

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

// A one-pixel transparent PNG.
final Uint8List _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

Future<void> _show(WidgetTester tester, Widget part) async {
  await tester.pumpWidget(
    ApplianceApp(
      brightness: Brightness.light,
      home: Center(child: SizedBox(width: 240, child: part)),
    ),
  );
  await tester.pump();
}

ImageProvider _shown(WidgetTester tester, Type part) => tester
    .widget<Image>(
      find.descendant(of: find.byType(part), matching: find.byType(Image)),
    )
    .image;

void main() {
  setUpAll(applianceLoadFonts);
  // An image that hasn't arrived by the end of a test stays in the cache.
  tearDown(
    () => PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages(),
  );

  testWidgets('an avatar shows the image it is given', (tester) async {
    final semantics = tester.ensureSemantics();
    final picture = MemoryImage(_png);
    await _show(tester, ApplianceAvatar(name: 'Ada Brook', image: picture));
    expect(_shown(tester, ApplianceAvatar), same(picture));
    expect(
      tester.getSemantics(find.byType(ApplianceAvatar)),
      isSemantics(label: 'Ada Brook', isImage: true),
    );
    semantics.dispose();

    await _show(tester, const ApplianceAvatar(name: 'Ada Brook'));
    expect(find.text('AB'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a media window shows the image it is given', (tester) async {
    final picture = MemoryImage(_png);
    await _show(
      tester,
      ApplianceMedia(image: picture, semanticLabel: 'A cream kettle'),
    );
    expect(_shown(tester, ApplianceMedia), same(picture));
  });

  testWidgets('a media window with no image shows its placeholder', (
    tester,
  ) async {
    await _show(
      tester,
      const ApplianceMedia(
        semanticLabel: 'A cream kettle',
        placeholder: Icon(LucideIcons.cookingPot),
      ),
    );
    expect(find.byIcon(LucideIcons.cookingPot), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
