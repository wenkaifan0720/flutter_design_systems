// The other way in: an app that keeps its MaterialApp mounts FrostedHost in
// its builder, and Frosted works there as under FrostedApp: pages change as
// Frosted's do (the app's theme names Frosted's push), a toast and a dialog work, a text field's copy and paste
// menu has its words, and a desktop's scroll views show Frosted's bar, never
// Material's.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  testWidgets("a pushed page plays Frosted's change", (tester) async {
    late Map<TargetPlatform, PageTransitionsBuilder> builders;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: frostedPageTransitions,
          ),
        ),
        builder: (context, child) => FrostedHost(child: child!),
        home: Builder(
          builder: (context) {
            builders = Theme.of(context).pageTransitionsTheme.builders;
            return const Text('home');
          },
        ),
      ),
    );
    expect(builders, frostedPageTransitions);
  });

  testWidgets('a toast and a dialog work', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FrostedHost(child: child!),
        home: Builder(
          builder: (context) => Column(
            children: [
              FrostedButton(
                onPressed: () =>
                    FrostedToast.show(context, const Text('Saved')),
                child: const Text('Save'),
              ),
              FrostedButton(
                onPressed: () => FrostedDialog.show(
                  context,
                  title: 'Remove the book?',
                  confirmLabel: 'Remove it',
                ),
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Saved'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 6));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Remove the book?'), findsOneWidget);
    await tester.tap(find.text('Remove it').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Remove the book?'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "a text field's copy and paste menu has its words",
    (tester) async {
      final controller = TextEditingController(text: 'Stoner');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => FrostedHost(child: child!),
          home: FrostedScaffold(
            topBar: const FrostedAppBar(title: Text('Add')),
            body: FrostedTextField(labelText: 'Title', controller: controller),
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

  testWidgets(
    "an app's own list takes Frosted's bar on a desktop, not Material's",
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => FrostedHost(child: child!),
          home: ListView(
            children: [for (var i = 0; i < 80; i++) Text('line $i')],
          ),
        ),
      );
      final bars = tester.widgetList<RawScrollbar>(
        find.byWidgetPredicate((widget) => widget is RawScrollbar),
      );
      expect(bars, hasLength(1));
      expect(bars.single.runtimeType, RawScrollbar);
    },
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
  );

  testWidgets("a scroll area shows its own bar alone under Material", (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final list = FrostedScrollArea(
      controller: controller,
      semanticLabel: 'Lines',
      alwaysShown: true,
      child: ListView(
        controller: controller,
        children: [for (var i = 0; i < 80; i++) Text('line $i')],
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => FrostedHost(child: child!),
        home: list,
      ),
    );
    await tester.pumpAndSettle();
    // The area paints its thumb itself; neither Frosted's behaviour nor
    // Material's adds a bar of its own.
    expect(find.byType(RawScrollArea), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is RawScrollbar),
      findsNothing,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}
