// The list "On this page", as every design system has it.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/contents.dart';

void main() {
  testContents(
    app: (home) => RetroDesktopApp(home: home),
    contents: (page) => RetroDesktopContents(child: page),
    heading: (title) => RetroDesktopSectionHeader(Text(title)),
    pagePadding: 16,
  );

  for (final density in [
    RetroDesktopDensity.standard,
    RetroDesktopDensity.compact,
  ]) {
    testWidgets('the name of the list begins where its entries do, '
        '${density.share}', (tester) async {
      tester.view
        ..physicalSize = const Size(1280, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        RetroDesktopApp(
          theme: RetroDesktopThemeData.classic(Brightness.light)
              .copyWith(density: density),
          brightness: Brightness.light,
          home: const RetroDesktopContents(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  RetroDesktopSectionHeader(Text('Install')),
                  SizedBox(height: 1000),
                  RetroDesktopSectionHeader(Text('Print')),
                  SizedBox(height: 1000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // The last of each name: the headings on the page come first.
      expect(
        tester.getTopLeft(find.text('On this page')).dx,
        tester.getTopLeft(find.text('Install').last).dx,
      );
    });
  }
}
