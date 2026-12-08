// RetroDesktopApp alone, with no Material in the app's code: named routes change the look's way
// (RetroDesktopPageRoute), day or night follows the device or the app's choice, an Arabic locale reads right to left,
// a text field's copy and paste menu has its words, a dialog and a notice work, a router's pages show, and an app's
// own list scrolls with one bar, the look's. The MaterialApp + RetroDesktopHost path stays the other way in.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

void main() {
  testWidgets('named routes are the look\'s pages', (tester) async {
    await tester.pumpWidget(
      RetroDesktopApp(
        routes: {
          '/': (context) => RetroDesktopButton(
            const Text('Open notes'),
            onPressed: () => Navigator.of(context).pushNamed('/notes'),
          ),
          '/notes': (context) => const Text('Project notes'),
        },
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('Open notes'))),
      isA<RetroDesktopPageRoute<dynamic>>(),
    );
    await tester.tap(find.text('Open notes'));
    await tester.pumpAndSettle();
    final notes = ModalRoute.of(tester.element(find.text('Project notes')));
    expect(notes, isA<RetroDesktopPageRoute<dynamic>>());
    expect(notes!.settings.name, '/notes');
    expect(tester.takeException(), isNull);
  });

  testWidgets('day or night follows the device, or the app\'s choice', (
    tester,
  ) async {
    Brightness shown() =>
        RetroDesktopTheme.of(tester.element(find.text('Shelf'))).brightness;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const RetroDesktopApp(home: Text('Shelf')));
    expect(shown(), Brightness.dark);
    await tester.pumpWidget(
      const RetroDesktopApp(brightness: Brightness.light, home: Text('Shelf')),
    );
    expect(shown(), Brightness.light);
    final own = RetroDesktopThemeData.from(
      primary: const Color(0xFF00626F),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      RetroDesktopApp(
        darkTheme: own,
        brightness: Brightness.dark,
        home: const Text('Shelf'),
      ),
    );
    expect(
      RetroDesktopTheme.of(tester.element(find.text('Shelf'))).colors,
      own.colors,
    );
    // The desk's colour stands under the pages.
    expect(
      tester
          .widgetList<ColoredBox>(find.byType(ColoredBox))
          .any((b) => b.color == own.colors.desktop),
      isTrue,
    );
  });

  testWidgets('an Arabic locale reads right to left in its own words', (
    tester,
  ) async {
    await tester.pumpWidget(
      RetroDesktopApp(
        locale: const Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Text(
            RawWidgetsLocalizations.of(context).cancelButtonLabel,
            key: const ValueKey('cancel'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final at = tester.element(find.byKey(const ValueKey('cancel')));
    expect(Directionality.of(at), TextDirection.rtl);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('cancel'))).data,
      isNot('Cancel'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a text field\'s selection menu has its words',
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
    (tester) async {
      await tester.pumpWidget(
        const RetroDesktopApp(
          home: Center(
            child: SizedBox(
              width: 320,
              child: RetroDesktopTextField(
                labelText: 'Name',
                initialValue: 'Ada Lovelace',
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final field = find.byType(EditableText);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(RetroDesktopTextContextMenu), findsOneWidget);
      expect(find.text('Copy'), findsWidgets);
    },
  );

  testWidgets('a dialog and a notice work', (tester) async {
    await tester.pumpWidget(
      RetroDesktopApp(
        home: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RetroDesktopButton(
                const Text('Ask'),
                onPressed: () => showRetroDesktopDialog<void>(
                  context,
                  builder: (context) => RetroDesktopAlert(
                    title: const Text('Remove the book?'),
                    actions: [
                      RetroDesktopButton(
                        const Text('Keep'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
              ),
              RetroDesktopButton(
                const Text('Save'),
                onPressed: () =>
                    showRetroDesktopSnackBar(context, 'Saved the shelf'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Remove the book?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.text('Remove the book?'), findsNothing);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved the shelf'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(find.text('Saved the shelf'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a plain notice stays 5 s, one with an action 10 s', (
    tester,
  ) async {
    late BuildContext at;
    await tester.pumpWidget(
      RetroDesktopApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const Text('Shelf');
          },
        ),
      ),
    );
    showRetroDesktopSnackBar(at, 'Saved the shelf');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 4900));
    expect(
      find.text('Saved the shelf'),
      findsOneWidget,
      reason: 'at least 4 s',
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Saved the shelf'), findsNothing);
    showRetroDesktopSnackBar(
      at,
      'Removed Middlemarch',
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 9900));
    expect(
      find.text('Removed Middlemarch'),
      findsOneWidget,
      reason: 'at least 10 s with an action',
    );
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Removed Middlemarch'), findsNothing);
  });

  testWidgets('a router\'s pages show under the look', (tester) async {
    final delegate = _OnePage();
    addTearDown(delegate.dispose);
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
    );
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      RetroDesktopApp.router(
        routerConfig: RouterConfig<Object>(
          routerDelegate: delegate,
          routeInformationParser: _AnyRoute(),
          routeInformationProvider: provider,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final at = tester.element(find.text('Routed'));
    expect(RetroDesktopTheme.maybeOf(at), isNotNull);
    expect(ModalRoute.of(at), isNot(isA<PopupRoute<dynamic>>()));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'an app\'s own list scrolls with one bar, the look\'s',
    variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    (tester) async {
      await tester.pumpWidget(
        RetroDesktopApp(
          home: ListView(
            children: [for (var i = 0; i < 80; i++) Text('Book $i')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawScrollbar), findsOneWidget);
      // The glow and the stretch of other platforms stay out.
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    },
  );

  testWidgets('MaterialApp with RetroDesktopHost as its builder still works', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: retroDesktopPages,
        builder: (context, child) => RetroDesktopHost(child: child!),
        home: const Text('Shelf'),
      ),
    );
    final theme = RetroDesktopTheme.of(tester.element(find.text('Shelf')));
    expect(
      theme.colors,
      RetroDesktopThemeData.classic(theme.brightness).colors,
    );
    expect(tester.takeException(), isNull);
  });
}

class _AnyRoute extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture<Object>(routeInformation.uri.path);
}

class _OnePage extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    pages: const [RetroDesktopPage<void>(child: Text('Routed'))],
    onDidRemovePage: (_) {},
  );

  @override
  Future<bool> popRoute() => SynchronousFuture<bool>(false);

  @override
  Future<void> setNewRoutePath(Object configuration) =>
      SynchronousFuture<void>(null);
}
