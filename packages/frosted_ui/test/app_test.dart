// FrostedApp, an app on Frosted alone, as CupertinoApp is Cupertino's: no
// Material in the app's code. Its pages change as Frosted's do, it follows
// the brightness asked for or the platform's, it lays out right to left in a
// right-to-left language, a text field's copy and paste menu has its words,
// a desktop's scroll views show Frosted's thin bar and no other, and a dialog
// and a toast work, under a Navigator or a Router.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart';

FrostedThemeData _theme(WidgetTester tester, Finder at) =>
    FrostedTheme.of(tester.element(at));

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (settings) => FrostedPageRoute<void>(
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
  Widget build(BuildContext context) => FrostedScaffold(
    topBar: const FrostedAppBar(title: Text('Books')),
    body: Column(
      children: [
        const FrostedListTile(title: Text('Stoner')),
        FrostedButton(
          onPressed: () => FrostedToast.show(context, const Text('Saved')),
          child: const Text('Save'),
        ),
        FrostedButton(
          onPressed: () async {
            final yes = await FrostedDialog.show(
              context,
              title: 'Remove the book?',
              message: 'It goes for good.',
              confirmLabel: 'Remove it',
              isDestructiveAction: true,
            );
            if ((yes ?? false) && context.mounted) {
              FrostedToast.show(context, const Text('Removed'));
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
  testWidgets('home and every page pushed by name change as Frosted does', (
    tester,
  ) async {
    await tester.pumpWidget(
      FrostedApp(
        home: const Text('home'),
        routes: {'/book': (context) => const Text('Stoner')},
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('home'))),
      isA<FrostedPageRoute<dynamic>>(),
    );
    Navigator.of(tester.element(find.text('home'))).pushNamed('/book');
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('Stoner')));
    expect(route, isA<FrostedPageRoute<dynamic>>());
    expect(route!.settings.name, '/book');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast and a dialog work under FrostedApp alone', (
    tester,
  ) async {
    await tester.pumpWidget(const FrostedApp(home: _Home()));
    await _saveAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("FrostedApp.router shows the router's pages, Frosted over them", (
    tester,
  ) async {
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      FrostedApp.router(
        routerConfig: RouterConfig<Object>(routerDelegate: delegate),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Stoner'), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.text('Stoner'))),
      isA<FrostedPageRoute<dynamic>>(),
    );
    await _saveAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("night and day: the brightness asked for, else the platform's", (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const FrostedApp(home: Text('home')));
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isTrue);
    expect(
      _theme(tester, find.text('home')).colorScheme.background,
      FrostedThemeData.opal(Brightness.dark).colorScheme.background,
    );

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isFalse);

    await tester.pumpWidget(
      const FrostedApp(brightness: Brightness.dark, home: Text('home')),
    );
    await tester.pumpAndSettle();
    expect(_theme(tester, find.text('home')).isDark, isTrue);

    // A theme of the app's own by day and by night.
    final day = FrostedThemeData.from(accent: const Color(0xFF8A3FFC));
    final night = FrostedThemeData.from(
      accent: const Color(0xFF8A3FFC),
      brightness: Brightness.dark,
    );
    for (final b in Brightness.values) {
      await tester.pumpWidget(
        FrostedApp(
          theme: day,
          darkTheme: night,
          brightness: b,
          home: const Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _theme(tester, find.text('home')).colorScheme.accent,
        (b == Brightness.dark ? night : day).colorScheme.accent,
      );
    }
  });

  for (final language in ['ar', 'he']) {
    testWidgets('in $language the app reads right to left', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        FrostedApp(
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

  testWidgets("ui_core's words and Frosted's follow the app's language", (
    tester,
  ) async {
    await tester.pumpWidget(
      const FrostedApp(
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
    expect(FrostedLocalizations.of(context), isNotNull);
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      "a text field's copy and paste menu has its words ($language)",
      (tester) async {
        final controller = TextEditingController(text: 'Stoner');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          FrostedApp(
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('ar')],
            home: FrostedScaffold(
              topBar: const FrostedAppBar(title: Text('Add')),
              body: FrostedTextField(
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
    "an app's own list takes Frosted's thin bar on a desktop, and only it",
    (tester) async {
      await tester.pumpWidget(
        FrostedApp(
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
        FrostedTheme.of(context).colorScheme.textTertiary
            .withValues(alpha: .45),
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
        FrostedApp(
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
    final list = FrostedScrollArea(
      controller: controller,
      semanticLabel: 'Lines',
      alwaysShown: true,
      child: ListView(
        controller: controller,
        children: [for (var i = 0; i < 80; i++) Text('line $i')],
      ),
    );
    await tester.pumpWidget(FrostedApp(home: list));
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
