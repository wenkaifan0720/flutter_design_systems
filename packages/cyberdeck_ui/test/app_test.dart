// CyberdeckApp, an app on Cyberdeck alone, as CupertinoApp is Cupertino's:
// no Material in the app's code. Its pages change as Cyberdeck's do, it
// follows the brightness asked for or the platform's, in Cyberdeck's palette
// or the app's own, it lays out right to left in a right-to-left language, a
// text field's copy and paste menu has its words, and a dialog and a toast
// work, under a Navigator or a Router.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

CyberdeckThemeData _theme(WidgetTester tester, Finder at) =>
    CyberdeckTheme.of(tester.element(at));

Finder _words(String text) =>
    find.textContaining(RegExp(RegExp.escape(text), caseSensitive: false));

const _neon = RawNamedPalette(
  id: 'neon',
  label: 'Neon',
  swatches: [Color(0xFF00A86B), Color(0xFF5B3FC4), Color(0xFFC03A1F)],
  darkSwatches: [Color(0xFF7CFFB2), Color(0xFFB49BFF), Color(0xFFFF5A3D)],
);

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (settings) => CyberdeckPageRoute<void>(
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
  Widget build(BuildContext context) => CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: Text('Books')),
    body: Column(
      children: [
        const CyberdeckListTile(title: Text('Stoner')),
        CyberdeckButton(
          onPressed: () => showCyberdeckToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
        CyberdeckButton(
          onPressed: () async {
            final yes = await showCyberdeckDialog<bool>(
              context: context,
              builder: (context) => CyberdeckDialog(
                title: const Text('Remove the book?'),
                actions: [
                  CyberdeckButton.primary(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Yes'),
                  ),
                ],
              ),
            );
            if ((yes ?? false) && context.mounted) {
              showCyberdeckToast(context, const Text('Removed'));
            }
          },
          child: const Text('Remove'),
        ),
      ],
    ),
  );
}

Future<void> _pressAndAnswer(WidgetTester tester) async {
  await tester.tap(_words('save'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  expect(_words('saved'), findsOneWidget);

  await tester.tap(_words('remove').first);
  await tester.pumpAndSettle();
  expect(_words('remove the book?'), findsWidgets);
  await tester.tap(_words('yes').hitTestable().last);
  await tester.pumpAndSettle();
  expect(_words('remove the book?'), findsNothing);
  expect(_words('removed'), findsOneWidget);
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('home and every page pushed by name change as Cyberdeck does', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        home: const Text('home'),
        routes: {'/book': (context) => const Text('stoner')},
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('home'))),
      isA<CyberdeckPageRoute<dynamic>>(),
    );
    Navigator.of(tester.element(find.text('home'))).pushNamed('/book');
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('stoner')));
    expect(route, isA<CyberdeckPageRoute<dynamic>>());
    expect(route!.settings.name, '/book');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast and a dialog work under CyberdeckApp alone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const CyberdeckApp(home: _Home()));
    await _pressAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("CyberdeckApp.router shows the router's pages, Cyberdeck over "
      'them', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      CyberdeckApp.router(
        routerConfig: RouterConfig<Object>(routerDelegate: delegate),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Stoner'), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.text('Stoner'))),
      isA<CyberdeckPageRoute<dynamic>>(),
    );
    await _pressAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("night and day: the brightness asked for, else the platform's", (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const CyberdeckApp(home: Text('home')));
    expect(
      _theme(tester, find.text('home')).colors.background,
      CyberdeckColors.night.background,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(
      _theme(tester, find.text('home')).colors.brightness,
      Brightness.light,
    );

    await tester.pumpWidget(
      const CyberdeckApp(brightness: Brightness.dark, home: Text('home')),
    );
    await tester.pumpAndSettle();
    expect(
      _theme(tester, find.text('home')).colors.brightness,
      Brightness.dark,
    );

    // A theme of the app's own by day and by night, and a palette of its own.
    final day = CyberdeckThemeData.from(
      brightness: Brightness.light,
      fill: const Color(0xFF00A86B),
    );
    final night = CyberdeckThemeData.from(
      brightness: Brightness.dark,
      fill: const Color(0xFF7CFFB2),
    );
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        CyberdeckApp(
          theme: day,
          darkTheme: night,
          brightness: b,
          home: const Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _theme(tester, find.text('home')).colors.fill,
        (b == Brightness.dark ? night : day).colors.fill,
      );

      await tester.pumpWidget(
        CyberdeckApp(
          palette: _neon,
          brightness: b,
          effects: CyberdeckEffects.plain,
          home: const Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      final theme = _theme(tester, find.text('home'));
      expect(theme.colors.fill, _neon.swatchesFor(b).first);
      expect(theme.effects, CyberdeckEffects.plain);
    }
  });

  for (final language in ['ar', 'he']) {
    testWidgets('in $language the app reads right to left', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        CyberdeckApp(
          locale: Locale(language),
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
          home: const _Home(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Stoner'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(Localizations.localeOf(context).languageCode, language);
      // The row's title stands at the right.
      expect(tester.getTopRight(find.text('Stoner')).dx, greaterThan(300));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("ui_core's words follow the app's language", (tester) async {
    await tester.pumpWidget(
      const CyberdeckApp(
        locale: Locale('de'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        home: Text('home'),
      ),
    );
    final context = tester.element(find.text('home'));
    expect(
      RawWidgetsLocalizations.of(context).backButtonTooltip,
      isNot(const DefaultRawWidgetsLocalizations().backButtonTooltip),
    );
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      "a text field's copy and paste menu has its words ($language)",
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final controller = TextEditingController(text: 'stoner');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          CyberdeckApp(
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('ar')],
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
        final field = tester.getRect(find.byType(EditableText));
        final at = language == 'ar'
            ? field.centerRight + const Offset(-12, 0)
            : field.centerLeft + const Offset(12, 0);
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(at);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        // ui_core's word, in the app's language.
        final copy = RawWidgetsLocalizations.of(
          tester.element(find.byType(EditableText)),
        ).copyButtonLabel;
        expect(find.text(copy), findsOneWidget);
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
    "an app's own list takes Cyberdeck's bar on a desktop, and only it",
    (tester) async {
      await tester.pumpWidget(
        CyberdeckApp(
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
      expect(bar.thumbColor, CyberdeckTheme.of(context).colors.edge);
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
        CyberdeckApp(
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
