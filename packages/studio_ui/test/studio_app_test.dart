// StudioApp, the app on Studio alone (Addendum A): no Material in sight, a
// route takes Studio's page change, the theme follows the brightness, a
// right-to-left language lays out, a text field's selection menu speaks its
// words, a dialog and a toast work, and the MaterialApp with StudioHost path
// still holds.
import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

class _Page extends StatelessWidget {
  const _Page(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => StudioScreen(
    topBar: StudioAppBar(title: Text(title)),
    body: StudioButton(
      const Text('Open'),
      onPressed: () => Navigator.of(context).pushNamed('/take'),
    ),
  );
}

void main() {
  setUpAll(studioLoadFonts);

  testWidgets('a bare Text under StudioApp takes the theme\'s words', (
    tester,
  ) async {
    await tester.pumpWidget(
      const StudioApp(
        brightness: Brightness.dark,
        home: Center(child: Text('Room tone')),
      ),
    );
    await tester.pumpAndSettle();
    final style = DefaultTextStyle.of(tester.element(find.text('Room tone')));
    final body = StudioThemeData.dark().textTheme.body;
    expect(style.style.color, body.color);
    expect(style.style.fontFamily, body.fontFamily);
    expect(style.style.fontSize, body.fontSize);
    expect(
      IconTheme.of(tester.element(find.text('Room tone'))).color,
      StudioThemeData.dark().colors.legend,
    );
  });

  testWidgets('an app runs under StudioApp alone', (tester) async {
    await tester.pumpWidget(const StudioApp(home: _Page('Episodes')));
    expect(find.text('Episodes'), findsOneWidget);
    expect(find.byType(WidgetsApp), findsOneWidget);
    expect(find.byType(StudioToaster), findsOneWidget);
    final context = tester.element(find.byType(_Page));
    expect(StudioTheme.of(context).colors.brightness, Brightness.light);
    // Every part's words are there: the shared ones and Studio's own.
    expect(StudioLocalizations.of(context), isNotNull);
    expect(RawWidgetsLocalizations.of(context), isNotNull);
  });

  testWidgets('a named route takes Studio\'s page change', (tester) async {
    await tester.pumpWidget(
      StudioApp(
        home: const _Page('Episodes'),
        routes: {'/take': (context) => const _Page('Take')},
      ),
    );
    await tester.tap(find.widgetWithText(StudioButton, 'Open'));
    await tester.pumpAndSettle();
    final take = find.byWidgetPredicate((w) => w is _Page && w.title == 'Take');
    expect(take, findsOneWidget);
    final route = ModalRoute.of(tester.element(take))!;
    expect(route, isA<StudioPageRoute<dynamic>>());
    expect(
      (route as StudioPageRoute).transitionDuration,
      const StudioPageTransitionsBuilder().transitionDuration,
    );
  });

  testWidgets('the theme follows the brightness asked, else the platform\'s', (
    tester,
  ) async {
    Brightness shown() =>
        StudioTheme.of(tester.element(find.byType(_Page))).colors.brightness;
    await tester.pumpWidget(
      const StudioApp(brightness: Brightness.dark, home: _Page('Episodes')),
    );
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const StudioApp(home: _Page('Episodes')));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);
    final dark = StudioThemeData.from(
      indicator: const Color(0xFF2CD4C0),
      finish: const Color(0xFF7FA8AC),
      brightness: Brightness.dark,
    );
    await tester.pumpWidget(
      StudioApp(darkTheme: dark, home: const _Page('Episodes')),
    );
    await tester.pumpAndSettle();
    expect(
      StudioTheme.of(tester.element(find.byType(_Page))).colors.indicator,
      dark.colors.indicator,
    );
  });

  testWidgets('a right-to-left language lays out from the right', (
    tester,
  ) async {
    await tester.pumpWidget(
      const StudioApp(
        locale: Locale('ar'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: _Page('Episodes'),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(_Page));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a text field\'s selection menu speaks its words', (
    tester,
  ) async {
    final text = TextEditingController(text: 'Room tone');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      StudioApp(
        home: StudioScreen(
          body: StudioTextField(controller: text, labelText: 'Title'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final state = tester.state<EditableTextState>(find.byType(EditableText));
    await tester.tap(find.byType(EditableText));
    await tester.pump();
    text.selection = const TextSelection(baseOffset: 0, extentOffset: 4);
    state.showToolbar();
    await tester.pumpAndSettle();
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Cut'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a dialog and a toast work', (tester) async {
    await tester.pumpWidget(
      StudioApp(
        home: Builder(
          builder: (context) => StudioScreen(
            body: Column(
              children: [
                StudioButton(
                  const Text('Ask'),
                  onPressed: () => showStudioDialog<void>(
                    context: context,
                    builder: (context) => StudioDialog(
                      title: const Text('Discard this take?'),
                      actions: [
                        StudioButton(
                          const Text('Keep'),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                ),
                StudioButton(
                  const Text('Tell'),
                  onPressed: () => showStudioToast(context, 'Saved'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ask'));
    await tester.pumpAndSettle();
    expect(find.text('Discard this take?'), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.text('Discard this take?'), findsNothing);
    await tester.tap(find.text('Tell'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 12));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('StudioApp.router takes a router config', (tester) async {
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    final provider = PlatformRouteInformationProvider(
      initialRouteInformation: RouteInformation(uri: Uri.parse('/')),
    );
    addTearDown(provider.dispose);
    await tester.pumpWidget(
      StudioApp.router(
        routerConfig: RouterConfig<Object>(
          routeInformationProvider: provider,
          routeInformationParser: _Parser(),
          routerDelegate: delegate,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Routed'), findsOneWidget);
  });

  testWidgets('MaterialApp with StudioHost in its builder still works', (
    tester,
  ) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: studioPages,
        builder: (context, child) => StudioHost(child: child!),
        home: const _Page('Episodes'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Episodes'), findsOneWidget);
    expect(find.byType(StudioToaster), findsOneWidget);
  });
}

class _Parser extends RouteInformationParser<Object> {
  @override
  Future<Object> parseRouteInformation(RouteInformation routeInformation) =>
      SynchronousFuture<Object>(routeInformation.uri.path);
}

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    pages: const [StudioPage<void>(child: _Page('Routed'))],
    onDidRemovePage: (_) {},
  );

  @override
  Future<bool> popRoute() => SynchronousFuture<bool>(false);

  @override
  Future<void> setNewRoutePath(Object configuration) =>
      SynchronousFuture<void>(null);
}
