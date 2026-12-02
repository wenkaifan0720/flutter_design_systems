// The other way in: an app that keeps its MaterialApp mounts TermHost in
// its builder, and Terminal works there as under TermApp: pages change as
// Terminal's do, a toast and a question work, and a text field's copy and
// paste menu has its words.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';

void main() {
  setUpAll(loadFaces);

  testWidgets('a pushed page plays Terminal\'s change', (tester) async {
    late Map<TargetPlatform, PageTransitionsBuilder> builders;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => TermHost(child: child!),
        home: Builder(
          builder: (context) {
            builders = Theme.of(context).pageTransitionsTheme.builders;
            return const Text('home');
          },
        ),
      ),
    );
    expect(builders, termPageTransitions);
  });

  testWidgets('a toast and a question work', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => TermHost(child: child!),
        home: Builder(
          builder: (context) => Column(
            children: [
              TermButton(
                label: const Text('save'),
                onPressed: () => showTermToast(context, message: 'saved'),
              ),
              TermButton(
                label: const Text('remove'),
                onPressed: () => showTermConfirmDialog(
                  context: context,
                  title: const Text('remove the book?'),
                  message: const Text('it goes for good'),
                  confirmLabel: 'yes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.textContaining('save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('saved'), findsOneWidget);
    await tester.tap(find.textContaining('remove'));
    await tester.pumpAndSettle();
    expect(find.textContaining('remove the book?'), findsOneWidget);
    await tester.tap(find.textContaining('yes').hitTestable().last);
    await tester.pumpAndSettle();
    expect(find.textContaining('remove the book?'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a text field\'s copy and paste menu has its words',
    (tester) async {
      final controller = TextEditingController(text: 'stoner');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => TermHost(child: child!),
          home: TermScreen(
            title: const Text('add'),
            body: TermTextField(labelText: 'title', controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final at =
          tester.getRect(find.byType(EditableText)).topLeft +
          const Offset(12, 8);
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
}
