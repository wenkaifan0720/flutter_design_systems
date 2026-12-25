import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/bars.dart';

void main() {
  // The bars screen, opened over an app of the given size in points.
  Future<void> open(WidgetTester t, Size size) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    late BuildContext app;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, child) => GlassHost(child: child!),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Builder(
          builder: (context) {
            app = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    openBars(app, Brightness.light, false);
    await t.pumpAndSettle();
  }

  String firstCaption(WidgetTester t) =>
      t.widget<Text>(find.textContaining('seen on a walk').first).data!;

  testWidgets(
    'the split button shuffles the places and sorts them from its menu; past six they take pages',
    (t) async {
      final semantics = t.ensureSemantics();
      await open(t, const Size(440, 956));
      expect(firstCaption(t), 'Place 1, seen on a walk');
      final split = find.byType(GlassSplitButton);
      await t.tap(
        find.descendant(
          of: split,
          matching: find.bySemanticsLabel('More options'),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Newest first'));
      await t.pumpAndSettle();
      expect(firstCaption(t), 'Place 6, seen on a walk');
      expect(find.byType(GlassPagination), findsNothing);
      await t.tap(find.bySemanticsLabel('Add a place'));
      await t.pumpAndSettle();
      final list = t
          .state<ScrollableState>(find.byType(Scrollable).first)
          .position;
      list.jumpTo(list.maxScrollExtent);
      await t.pumpAndSettle();
      final pages = find.byType(GlassPagination);
      expect(pages, findsOneWidget);
      // On a phone, "1 of 2" between the steps.
      expect(
        find.descendant(of: pages, matching: find.textContaining('of')),
        findsOneWidget,
      );
      await t.tap(
        find.descendant(
          of: pages,
          matching: find.bySemanticsLabel('Next page'),
        ),
      );
      await t.pumpAndSettle();
      expect(firstCaption(t), 'Place 7, seen on a walk');
      semantics.dispose();
    },
  );

  testWidgets(
    'on an iPad a shelf chosen in the sidebar shows where it lies, and the path goes back',
    (t) async {
      await open(t, const Size(1210, 834));
      expect(find.byType(GlassBreadcrumb), findsNothing);
      await t.tap(find.text('Coast'));
      await t.pumpAndSettle();
      final path = find.byType(GlassBreadcrumb);
      expect(t.widget<GlassBreadcrumb>(path).items, [
        'Places',
        'Trips',
        'Coast',
      ]);
      await t.tap(find.descendant(of: path, matching: find.text('Places')));
      await t.pumpAndSettle();
      expect(find.byType(GlassBreadcrumb), findsNothing);
    },
  );

  testWidgets(
    'a place\'s words can be selected, with the glass edit menu at the selection',
    (t) async {
      await open(t, const Size(440, 956));
      await t.longPress(find.text('Place 1, seen on a walk'));
      await t.pumpAndSettle();
      expect(find.byType(GlassEditMenu), findsOneWidget);
    },
  );
}
