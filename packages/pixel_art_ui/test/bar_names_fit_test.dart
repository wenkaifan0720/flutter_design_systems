// A phone's bar of five places, two with long names: each name keeps to one
// line, the bar sharing its width by the names where even shares can't hold
// the longest at the smallest pixel size.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  setUpAll(pixelLoadFonts);

  testWidgets('a bar keeps each place name on a line when the bar has room', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.reset);
    const names = ['Today', 'Tasks', 'Projects', 'Time', 'Settings'];
    await tester.pumpWidget(
      PixelApp(
        debugShowCheckedModeBanner: false,
        home: Align(
          alignment: Alignment.bottomCenter,
          child: PixelNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: [
              for (final name in names)
                PixelDestination(
                  icon: const PixelIcon(PixelIcons.home),
                  label: name,
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final line = tester.getSize(find.text('Today')).height;
    for (final name in names) {
      expect(
        tester.getSize(find.text(name)).height,
        line,
        reason: '$name keeps to one line',
      );
    }
  });

  testWidgets('names keep clear of each other, the longest cut for it', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const names = ['Hoy', 'Tareas', 'Proyectos', 'Horas', 'Asistente'];
    var cut = 0;
    for (final width in [430.0, 402.0, 390.0, 375.0, 360.0]) {
      tester.view.physicalSize = Size(width, 900);
      await tester.pumpWidget(
        PixelApp(
          debugShowCheckedModeBanner: false,
          home: MediaQuery.withClampedTextScaling(
            minScaleFactor: 1.5,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: PixelNavigationBar(
                selectedIndex: 0,
                onDestinationSelected: (_) {},
                destinations: [
                  for (final name in names)
                    PixelDestination(
                      icon: const PixelIcon(PixelIcons.home),
                      label: name,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Where each name's letters stand, on one line.
      final drawn = <Rect>[];
      for (final name in names) {
        final words = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(name), matching: find.byType(RichText)),
        );
        if (words.didExceedMaxLines) cut++;
        final line = words.getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: name.length),
        );
        expect(
          {for (final box in line) box.top},
          hasLength(1),
          reason: '$name at $width',
        );
        drawn.add(
          words.localToGlobal(Offset(line.first.left, 0)) &
              Size(line.last.right - line.first.left, 1),
        );
      }
      for (var i = 1; i < drawn.length; i++) {
        expect(
          drawn[i].left - drawn[i - 1].right,
          greaterThanOrEqualTo(6),
          reason: '${names[i - 1]} and ${names[i]} at $width',
        );
      }
    }
    expect(cut, isPositive);
  });

  testWidgets('glyphs stand alone where a word of a name would break', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 900);
    addTearDown(tester.view.reset);
    const names = ['Today', 'Tasks', 'Projects', 'Time', 'Settings'];
    Widget app(double pixel) {
      final theme = PixelThemeData.light().copyWith(pixelSize: pixel);
      return PixelApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: theme,
        home: Align(
          alignment: Alignment.bottomCenter,
          child: PixelNavigationBar(
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            destinations: [
              for (final name in names)
                PixelDestination(
                  icon: const PixelIcon(PixelIcons.home),
                  label: name,
                ),
            ],
          ),
        ),
      );
    }

    await tester.pumpWidget(app(3));
    await tester.pumpAndSettle();
    for (final (i, name) in names.indexed) {
      expect(find.text(name), findsNothing);
      expect(find.bySemanticsLabel('$name\nTab ${i + 1} of 5'), findsOneWidget);
    }
    await tester.pumpWidget(app(2));
    await tester.pumpAndSettle();
    for (final name in names) {
      expect(find.text(name), findsOneWidget);
    }
  });
}
