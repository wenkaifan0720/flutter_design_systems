// The other way in: an app that keeps its MaterialApp mounts CyberdeckHost
// in its builder, and Cyberdeck works there as under CyberdeckApp: pages
// change as Cyberdeck's do when the app's theme names them, a toast and a
// dialog work, and a text field's copy and paste menu has its words.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Finder _words(String text) =>
    find.textContaining(RegExp(RegExp.escape(text), caseSensitive: false));

void main() {
  testWidgets("a pushed page plays Cyberdeck's change", (tester) async {
    late Map<TargetPlatform, PageTransitionsBuilder> builders;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: cyberdeckPageTransitions,
          ),
        ),
        builder: (context, child) => CyberdeckHost(child: child!),
        home: Builder(
          builder: (context) {
            builders = Theme.of(context).pageTransitionsTheme.builders;
            return const Text('home');
          },
        ),
      ),
    );
    expect(builders, cyberdeckPageTransitions);
  });

  testWidgets('a toast and a dialog work', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => CyberdeckHost(child: child!),
        home: Builder(
          builder: (context) => Column(
            children: [
              CyberdeckButton(
                onPressed: () =>
                    showCyberdeckToast(context, const Text('Saved')),
                child: const Text('Save'),
              ),
              CyberdeckButton(
                onPressed: () => showCyberdeckDialog<void>(
                  context: context,
                  builder: (context) => CyberdeckDialog(
                    title: const Text('Remove the book?'),
                    actions: [
                      CyberdeckButton.primary(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Yes'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(_words('save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_words('saved'), findsOneWidget);
    await tester.tap(_words('remove'));
    await tester.pumpAndSettle();
    expect(_words('remove the book?'), findsWidgets);
    await tester.tap(_words('yes').hitTestable().last);
    await tester.pumpAndSettle();
    expect(_words('remove the book?'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "a text field's copy and paste menu has its words",
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = TextEditingController(text: 'stoner');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => CyberdeckHost(child: child!),
          home: CyberdeckScreen(
            topBar: const CyberdeckAppBar(title: Text('Add')),
            body: CyberdeckTextField(
              labelText: 'Title',
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final at =
          tester.getRect(find.byType(EditableText)).centerLeft +
          const Offset(12, 0);
      await tester.tapAt(at);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tapAt(at);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Copy'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  for (final b in Brightness.values) {
    testWidgets('CyberdeckHost paints its ground under a MaterialApp by '
        '${b.name}', (tester) async {
      tester.view.physicalSize = const Size(200, 200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            builder: (context, child) =>
                CyberdeckHost(brightness: b, child: child!),
            home: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final alpha = await tester.runAsync(() async {
        final image =
            await (key.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary)
                .toImage();
        final raw = await image.toByteData();
        image.dispose();
        return raw!.getUint8(100 * 200 * 4 + 100 * 4 + 3);
      });
      expect(alpha, 255);
    });
  }
}
