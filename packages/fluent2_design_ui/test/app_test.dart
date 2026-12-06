// Fluent2App, an app on Fluent 2 alone, as CupertinoApp is Cupertino's: no
// Material in the app's code. Its pages change as Fluent 2's do, it follows
// the brightness asked for or the platform's, it lays out right to left in a
// right-to-left language, a text field's copy and paste menu has its words,
// a desktop's scroll views show Fluent's thin bar and no other, and a dialog
// and a toast work, under a Navigator or a Router.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'gallery_support.dart' show loadFluent2TestFonts;

Fluent2ThemeData _theme(WidgetTester tester, Finder at) =>
    Fluent2Theme.of(tester.element(at));

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (settings) => Fluent2PageRoute<void>(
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
  Widget build(BuildContext context) => Fluent2Scaffold(
    topBar: const Fluent2AppBar(title: Text('Books')),
    body: Column(
      children: [
        const Fluent2ListItem(title: Text('Stoner')),
        Fluent2Button(
          onPressed: () => showFluent2Toast(context, 'Saved'),
          child: const Text('Save'),
        ),
        Fluent2Button(
          onPressed: () async {
            final yes = await Fluent2Dialog.confirm(
              context,
              title: 'Remove the book?',
              message: 'It goes for good.',
              confirmLabel: 'Remove it',
              danger: true,
            );
            if ((yes ?? false) && context.mounted) {
              showFluent2Toast(context, 'Removed');
            }
          },
          child: const Text('Remove'),
        ),
      ],
    ),
  );
}

Future<void> _saveAndAnswer(WidgetTester tester) async {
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
  expect(find.text('Removed'), findsOneWidget);
  await tester.pumpAndSettle(const Duration(seconds: 6));
}

void main() {
  setUpAll(loadFluent2TestFonts);

  testWidgets('home and every page pushed by name change as Fluent 2 does', (
    tester,
  ) async {
    await tester.pumpWidget(
      Fluent2App(
        home: const Text('home'),
        routes: {'/book': (context) => const Text('Stoner')},
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('home'))),
      isA<Fluent2PageRoute<dynamic>>(),
    );
    Navigator.of(tester.element(find.text('home'))).pushNamed('/book');
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('Stoner')));
    expect(route, isA<Fluent2PageRoute<dynamic>>());
    expect(route!.settings.name, '/book');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast and a dialog work under Fluent2App alone', (
    tester,
  ) async {
    await tester.pumpWidget(const Fluent2App(home: _Home()));
    await _saveAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "Fluent2App.router shows the router's pages, Fluent 2 over them",
    (tester) async {
      final delegate = _Delegate();
      addTearDown(delegate.dispose);
      await tester.pumpWidget(
        Fluent2App.router(
          routerConfig: RouterConfig<Object>(routerDelegate: delegate),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Stoner'), findsOneWidget);
      expect(
        ModalRoute.of(tester.element(find.text('Stoner'))),
        isA<Fluent2PageRoute<dynamic>>(),
      );
      await _saveAndAnswer(tester);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets("night and day: the brightness asked for, else the platform's", (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const Fluent2App(home: Text('home')));
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isTrue);
    expect(
      _theme(tester, find.text('home')).background,
      Fluent2ThemeData.lapis(Brightness.dark).background,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isFalse);

    await tester.pumpWidget(
      const Fluent2App(brightness: Brightness.dark, home: Text('home')),
    );
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isTrue);

    // A theme of the app's own by day and by night.
    final day = Fluent2ThemeData.from(brand: const Color(0xFF8A3FFC));
    final night = Fluent2ThemeData.from(
      brand: const Color(0xFF8A3FFC),
      brightness: Brightness.dark,
    );
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        Fluent2App(
          light: day,
          dark: night,
          brightness: b,
          home: const Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _theme(tester, find.text('home')).colors.brandBackground,
        (b == Brightness.dark ? night : day).colors.brandBackground,
      );
    }
  });

  for (final language in ['ar', 'he']) {
    testWidgets('in $language the app reads right to left', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Fluent2App(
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

  testWidgets("ui_core's words and Fluent 2's follow the app's language", (
    tester,
  ) async {
    await tester.pumpWidget(
      const Fluent2App(
        locale: Locale('de'),
        supportedLocales: [Locale('en'), Locale('de')],
        home: Text('home'),
      ),
    );
    final context = tester.element(find.text('home'));
    expect(
      RawWidgetsLocalizations.of(context).cancelButtonLabel,
      isNot(const DefaultRawWidgetsLocalizations().cancelButtonLabel),
    );
    expect(Fluent2Localizations.of(context), isNotNull);
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      "a text field's copy and paste menu has its words ($language)",
      (tester) async {
        final controller = TextEditingController(text: 'Stoner');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          Fluent2App(
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('ar')],
            home: Fluent2Scaffold(
              topBar: const Fluent2AppBar(title: Text('Add')),
              body: Fluent2TextField(
                semanticLabel: 'Title',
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
        // Material's own word in the app's language, which the package
        // carries: Arabic's in Arabic.
        expect(find.text(language == 'ar' ? 'نسخ' : 'Copy'), findsOneWidget);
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
    "an app's own list takes Fluent's thin bar on a desktop, and only it",
    (tester) async {
      await tester.pumpWidget(
        Fluent2App(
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
      expect(
        bar.thumbColor,
        Fluent2Theme.of(context).colors.neutralStrokeAccessible,
      );
      expect(bar.thickness, 6);
      expect(bar.radius, const Radius.circular(3));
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
        Fluent2App(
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

  testWidgets("a scroll area shows its own bar alone", (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final list = Fluent2ScrollArea(
      controller: controller,
      semanticLabel: 'Lines',
      thumbVisibility: true,
      child: ListView(
        controller: controller,
        children: [for (var i = 0; i < 80; i++) Text('line $i')],
      ),
    );
    await tester.pumpWidget(Fluent2App(home: list));
    await tester.pumpAndSettle();
    // The area paints its thumb itself; neither Fluent's behaviour nor
    // Material's adds a bar of its own.
    expect(find.byType(RawScrollArea), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is RawScrollbar),
      findsNothing,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}
