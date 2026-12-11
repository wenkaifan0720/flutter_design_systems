// The Commands row at the foot of Today's sidebar writes the palette's keys
// as the platform does, as Material's menus write a shortcut.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:pixel_art_ui_example/main.dart';

Future<void> _pumpToday(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(1024, 768)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    const Gallery(query: {'s': 'today', 'form': 'desktop'}),
  );
  await tester.pump();
}

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets(
    'on macOS and iOS the Commands row reads ⌘ K',
    (tester) async {
      await _pumpToday(tester);
      expect(find.text('⌘ K'), findsOneWidget);
      expect(find.textContaining('Ctrl'), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.iOS,
    }),
  );

  testWidgets(
    'elsewhere the Commands row reads Ctrl+K',
    (tester) async {
      await _pumpToday(tester);
      expect(find.text('Ctrl+K'), findsOneWidget);
      expect(find.textContaining('⌘'), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.fuchsia,
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );
}
