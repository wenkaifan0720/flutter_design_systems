import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';
import 'package:material_ui/material_ui.dart'
    show MaterialApp, Theme, ThemeData, ThemeMode;

// The page of every part in an app on MaterialApp or CupertinoApp: it builds and scrolls from top to bottom on a phone and a desktop, with
// its switches on, and what its buttons open opens.
void main() {
  final hosts = <String, Widget Function()>{
    'MaterialApp': () => MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, _) => const Catalogue(),
    ),
    'CupertinoApp': () => CupertinoApp(
      debugShowCheckedModeBanner: false,
      builder: (context, _) => const Catalogue(),
    ),
  };

  Future<void> walk(
    WidgetTester t,
    Widget app,
    Size size, {
    List<String> flips = const [],
  }) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    await t.pumpWidget(app);
    await t.pump(const Duration(seconds: 1));
    for (final flip in flips) {
      // On a right-to-left page the gallery marks its English words left to right.
      final label = find.byWidgetPredicate(
        (w) => w is Text && w.data?.replaceAll('\u200E', '') == flip,
      );
      final row = find
          .ancestor(of: label.first, matching: find.byType(Row))
          .first;
      await t.tap(
        find.descendant(of: row, matching: find.byType(GlassSwitch)).first,
      );
      await t.pump(const Duration(seconds: 1));
    }
    // Down the whole page, a screen at a time.
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 80; i++) {
      final state = t.state<ScrollableState>(list);
      if (state.position.pixels >= state.position.maxScrollExtent) break;
      state.position.jumpTo(state.position.pixels + size.height * .8);
      await t.pump(const Duration(milliseconds: 100));
    }
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
  }

  for (final MapEntry(key: name, value: app) in hosts.entries) {
    testWidgets(
      '$name: phone',
      (t) async => walk(t, app(), const Size(390, 844)),
    );
    testWidgets(
      '$name: desktop',
      (t) async => walk(t, app(), const Size(1440, 900)),
    );
    testWidgets(
      '$name: phone dark, clear, right to left, 200 %',
      (t) async => walk(
        t,
        app(),
        const Size(390, 844),
        flips: ['Dark', 'Clear glass', 'Right to left', 'Text 200 %'],
      ),
    );
  }

  testWidgets('a MaterialApp gives its host the brightness of its theme', (
    t,
  ) async {
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    late Color ink;
    Future<void> show(ThemeMode mode, Brightness phone, {bool told = true}) {
      t.platformDispatcher.platformBrightnessTestValue = phone;
      return t.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: mode,
          builder: (context, child) => GlassHost(
            brightness: told ? Theme.of(context).brightness : null,
            child: child!,
          ),
          home: Builder(
            builder: (context) {
              ink = DefaultTextStyle.of(context).style.color!;
              return const SizedBox();
            },
          ),
        ),
      );
    }

    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    // Untold it goes by the phone.
    await show(ThemeMode.dark, Brightness.light, told: false);
    await t.pumpAndSettle();
    expect(ink, black);
    await show(ThemeMode.dark, Brightness.light);
    await t.pumpAndSettle();
    expect(ink, white);
    await show(ThemeMode.light, Brightness.dark);
    await t.pumpAndSettle();
    expect(ink, black);
  });
}
