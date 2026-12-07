// LedgerApp, an app on Ledger alone, as CupertinoApp is Cupertino's: no
// Material in the app's code. Its pages are laid down as Ledger's are, it
// follows the brightness asked for or the platform's, it lays out right to
// left in a right-to-left language, a text field's copy and paste menu has
// its words, a desktop's scroll views show Ledger's hairline bar and no
// other, and a dialog and a toast work, under a Navigator or a Router.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart';

LedgerThemeData _theme(WidgetTester tester, Finder at) =>
    LedgerTheme.of(tester.element(at));

class _Delegate extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => Navigator(
    onGenerateRoute: (settings) => LedgerPageRoute<void>(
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
  Widget build(BuildContext context) => LedgerScreen(
    topBar: const LedgerTopBar(title: Text('Accounts')),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LedgerRows(
          children: [
            LedgerRow(title: Text('Checking'), value: LedgerAmount(6248.30)),
          ],
        ),
        LedgerButton.filled(
          const Text('Save'),
          onPressed: () => LedgerToast.show(context, 'Saved'),
        ),
        LedgerButton.ink(
          const Text('Close account'),
          onPressed: () async {
            final yes = await LedgerDialog.show(
              context,
              title: 'Close the account?',
              body: 'Its history stays in your records.',
              type: LedgerDialogType.destructive,
              confirmLabel: 'Close it',
            );
            if ((yes ?? false) && context.mounted) {
              LedgerToast.show(context, 'Closed');
            }
          },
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
  await tester.pumpAndSettle(const Duration(seconds: 5));
  expect(find.text('Saved'), findsNothing);

  await tester.tap(find.text('Close account'));
  await tester.pumpAndSettle();
  expect(find.text('Close the account?'), findsOneWidget);
  await tester.tap(find.text('Close it').hitTestable());
  await tester.pumpAndSettle();
  expect(find.text('Close the account?'), findsNothing);
  expect(find.text('Closed'), findsOneWidget);
  await tester.pumpAndSettle(const Duration(seconds: 5));
}

void main() {
  testWidgets('home and every page pushed by name are laid down as Ledger\'s', (
    tester,
  ) async {
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: const Text('home'),
        routes: {'/account': (context) => const Text('Checking')},
      ),
    );
    expect(
      ModalRoute.of(tester.element(find.text('home'))),
      isA<LedgerPageRoute<dynamic>>(),
    );
    Navigator.of(tester.element(find.text('home'))).pushNamed('/account');
    await tester.pumpAndSettle();
    final route = ModalRoute.of(tester.element(find.text('Checking')));
    expect(route, isA<LedgerPageRoute<dynamic>>());
    expect(route!.settings.name, '/account');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a toast and a dialog work under LedgerApp alone', (
    tester,
  ) async {
    await tester.pumpWidget(const LedgerApp(currency: 'USD', home: _Home()));
    await _saveAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets("LedgerApp.router shows the router's pages, Ledger over them", (
    tester,
  ) async {
    final delegate = _Delegate();
    addTearDown(delegate.dispose);
    await tester.pumpWidget(
      LedgerApp.router(
        currency: 'USD',
        routerConfig: RouterConfig<Object>(routerDelegate: delegate),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Checking'), findsOneWidget);
    expect(
      ModalRoute.of(tester.element(find.text('Checking'))),
      isA<LedgerPageRoute<dynamic>>(),
    );
    await _saveAndAnswer(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    "day and lamplight: the brightness asked for, else the platform's",
    (tester) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(
        const LedgerApp(currency: 'USD', home: Text('home')),
      );
      await tester.pumpAndSettle();
      expect(_theme(tester, find.text('home')).isDark, isTrue);
      expect(
        _theme(tester, find.text('home')).background,
        LedgerThemeData.dark().background,
      );

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pumpAndSettle();
      expect(_theme(tester, find.text('home')).isDark, isFalse);

      await tester.pumpWidget(
        const LedgerApp(
          currency: 'USD',
          brightness: Brightness.dark,
          home: Text('home'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_theme(tester, find.text('home')).isDark, isTrue);

      // A book of the app's own by day and by lamplight.
      final day = LedgerThemeData.from(
        paper: const Color(0xFFECE2C8),
        text: const Color(0xFF182640),
        accent: const Color(0xFF1F4E86),
      );
      final night = LedgerThemeData.from(
        paper: const Color(0xFFECE2C8),
        text: const Color(0xFF182640),
        accent: const Color(0xFF1F4E86),
        brightness: Brightness.dark,
      );
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          LedgerApp(
            currency: 'USD',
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
    },
  );

  testWidgets('the currency and the density reach every page', (tester) async {
    await tester.pumpWidget(
      const LedgerApp(
        currency: 'EUR',
        density: LedgerDensity.compact,
        home: Text('home'),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.text('home'));
    expect(LedgerTheme.of(context).density, LedgerDensity.compact);
    expect(LedgerFormat.money(context, 12), contains('€'));
  });

  for (final language in ['ar', 'he']) {
    testWidgets('in $language the app reads right to left', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
          locale: Locale(language),
          supportedLocales: const [Locale('en'), Locale('ar'), Locale('he')],
          home: const _Home(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.text('Checking'));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(Localizations.localeOf(context).languageCode, language);
      // The row's title stands at the right.
      expect(tester.getTopRight(find.text('Checking')).dx, greaterThan(300));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("ui_core's words follow the app's language", (tester) async {
    await tester.pumpWidget(
      const LedgerApp(
        currency: 'EUR',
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
  });

  for (final language in ['en', 'ar']) {
    testWidgets(
      "a text field's copy and paste menu has its words ($language)",
      (tester) async {
        final controller = TextEditingController(text: 'Groceries');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          LedgerApp(
            currency: 'USD',
            locale: Locale(language),
            supportedLocales: const [Locale('en'), Locale('ar')],
            home: LedgerScreen(
              topBar: const LedgerTopBar(title: Text('Note')),
              body: LedgerTextField(labelText: 'Memo', controller: controller),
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
        // The platform menu's own word in the app's language, which the
        // package carries: Arabic's in Arabic.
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
    "an app's own list takes Ledger's hairline bar on a desktop, and only it",
    (tester) async {
      await tester.pumpWidget(
        LedgerApp(
          currency: 'USD',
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
      expect(bar.thumbColor, LedgerTheme.of(context).textFaint);
      expect(bar.thickness, LedgerScrollBehavior.thickness);
      expect(
        bar.radius,
        const Radius.circular(LedgerScrollBehavior.thickness / 2),
      );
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
        LedgerApp(
          currency: 'USD',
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

  testWidgets('a scroll area shows its own bar alone', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      LedgerApp(
        currency: 'USD',
        home: LedgerScrollArea(
          controller: controller,
          semanticLabel: 'Lines',
          child: ListView(
            controller: controller,
            children: [for (var i = 0; i < 80; i++) Text('line $i')],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // The area paints its thumb itself; neither Ledger's behaviour nor
    // Material's adds a bar of its own.
    expect(find.byType(RawScrollArea), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) => widget is RawScrollbar),
      findsNothing,
    );
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
}
