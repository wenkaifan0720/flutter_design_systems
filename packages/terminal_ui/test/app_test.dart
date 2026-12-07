// TermApp, an app on Terminal alone, as CupertinoApp is Cupertino's: no
// Material in the app's code. Its pages change as Terminal's do, it follows
// the brightness asked for or the platform's, it lays out right to left in
// a right-to-left language, a text field's copy and paste menu has its
// words, and a question and a toast work, under a Navigator or a Router.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';

TermThemeData _theme(WidgetTester tester, Finder at) =>
    TermTheme.of(tester.element(at));

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (settings) => TermPageRoute<void>(
      settings: settings,
      builder: (context) => const _Home(),
    ),
  );

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) async {}
}

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => TermScreen(
    title: const Text('books'),
    body: Column(
      children: [
        const TermListTile(title: Text('stoner')),
        TermButton(
          label: const Text('save'),
          onPressed: () => showTermToast(context, message: 'saved'),
        ),
        TermButton(
          label: const Text('remove'),
          onPressed: () async {
            final yes = await showTermConfirmDialog(
              context: context,
              title: const Text('remove the book?'),
              message: const Text('it goes for good'),
              confirmLabel: 'yes',
            );
            if (yes ?? false) {
              if (context.mounted) {
                showTermToast(context, message: 'removed');
              }
            }
          },
        ),
      ],
    ),
  );
}

Future<void> _pressAndAnswer(WidgetTester tester) async {
  await tester.tap(find.textContaining('save'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.text('saved'), findsOneWidget);

  await tester.tap(find.textContaining('remove').first);
  await tester.pumpAndSettle();
  expect(find.textContaining('remove the book?'), findsOneWidget);
  await tester.tap(find.textContaining('yes').hitTestable().last);
  await tester.pumpAndSettle();
  expect(find.textContaining('remove the book?'), findsNothing);
  expect(find.text('removed'), findsOneWidget);
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadFaces);

  testWidgets('home and every page pushed by name change as Terminal does', (
    tester,
  ) async {
    await tester.pumpWidget(
      TermApp(
        home: const Text('home'),
        routes: {'/book': (context) => const Text('stoner')},
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('home'))),
      isA<TermPageRoute<dynamic>>(),
    );
    Navigator.of(tester.element(find.text('home'))).pushNamed('/book');
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('stoner')));
    expect(route, isA<TermPageRoute<dynamic>>());
    expect(route!.settings.name, '/book');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast and a question work under TermApp alone', (
    tester,
  ) async {
    await tester.pumpWidget(const TermApp(home: _Home()));
    await _pressAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TermApp.router shows the router\'s pages, Terminal over them', (
    tester,
  ) async {
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      TermApp.router(
        routerConfig: RouterConfig<Object>(routerDelegate: delegate),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('stoner'), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.text('stoner'))),
      isA<TermPageRoute<dynamic>>(),
    );
    await _pressAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('night and day: the brightness asked for, else the platform\'s', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const TermApp(home: Text('home')));
    expect(_theme(tester, find.text('home')).brightness, Brightness.dark);
    expect(
      _theme(tester, find.text('home')).background,
      TermThemeData.dark().background,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).brightness, Brightness.light);

    await tester.pumpWidget(
      const TermApp(brightness: Brightness.dark, home: Text('home')),
    );
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).brightness, Brightness.dark);

    // A theme of the app's own by day and by night.
    final day = TermThemeData.light(accent: const Color(0xFF0A7D4F));
    final night = TermThemeData.dark(accent: const Color(0xFF7FD4A8));
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        TermApp(
          theme: day,
          darkTheme: night,
          brightness: b,
          home: const Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _theme(tester, find.text('home')).accent,
        (b == Brightness.dark ? night : day).accent,
      );
    }
  });

  for (final language in ['ar', 'he']) {
    testWidgets('in $language the app reads right to left', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        TermApp(
          locale: Locale(language),
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
          home: const _Home(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.text('stoner'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(Localizations.localeOf(context).languageCode, language);
      // The row's title stands at the right.
      expect(tester.getTopRight(find.text('stoner')).dx, greaterThan(300));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ui_core\'s words and Terminal\'s follow the app\'s language', (
    tester,
  ) async {
    await tester.pumpWidget(
      const TermApp(
        locale: Locale('de'),
        supportedLocales: TermLocalizations.supportedLocales,
        home: Text('home'),
      ),
    );
    final context = tester.element(find.text('home'));
    expect(
      RawWidgetsLocalizations.of(context).backButtonTooltip,
      isNot(const DefaultRawWidgetsLocalizations().backButtonTooltip),
    );
    expect(
      TermLocalizations.of(context).paginationLabel,
      isNot(const DefaultTermLocalizations().paginationLabel),
    );
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      'a text field\'s copy and paste menu has its words ($language)',
      (tester) async {
        final controller = TextEditingController(text: 'stoner');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          TermApp(
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('ar')],
            home: TermScreen(
              title: const Text('add'),
              body: TermTextField(labelText: 'title', controller: controller),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final field = tester.getRect(find.byType(EditableText));
        final at = language == 'ar'
            ? field.topRight + const Offset(-12, 8)
            : field.topLeft + const Offset(12, 8);
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(at);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        // ui_core's word in the app's language; Terminal writes English in
        // lower case.
        final copy = RawWidgetsLocalizations.of(
          tester.element(find.byType(EditableText)),
        ).copyButtonLabel;
        expect(copy, language == 'en' ? 'Copy' : isNot('Copy'));
        expect(
          find.text(language == 'en' ? copy.toLowerCase() : copy),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
    );
  }

  testWidgets(
    "an app's own list takes Terminal's bar on a desktop, and only it",
    (tester) async {
      await tester.pumpWidget(
        TermApp(
          brightness: Brightness.dark,
          home: ListView(
            children: [for (var i = 0; i < 80; i++) Text('line $i')],
          ),
        ),
      );
      final bars = tester.widgetList<RawScrollbar>(
        find.byWidgetPredicate((widget) => widget is RawScrollbar),
      );
      expect(bars, hasLength(1));
      final bar = bars.single;
      // Flutter's own bar, not a subclass (Material's or Cupertino's).
      expect(bar.runtimeType, RawScrollbar);
      final context = tester.element(find.text('line 0'));
      expect(bar.thumbColor, TermTheme.of(context).dim);
      expect(bar.thickness, context.termGrid.cellWidth);
      expect(bar.radius, Radius.zero);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets(
    "on a phone an app's own list has no bar",
    (tester) async {
      await tester.pumpWidget(
        TermApp(
          home: ListView(
            children: [for (var i = 0; i < 80; i++) Text('line $i')],
          ),
        ),
      );
      expect(
        find.byWidgetPredicate((widget) => widget is RawScrollbar),
        findsNothing,
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
