// Law & host verification:
// - MaterialApp, CupertinoApp, and WidgetsApp hosts all mount and run Cyberdeck.
// - 0.8.8 modal bottom sheet on RawBottomSheetRoute stands on the shell's
//   navigation bar only and covers a page's footer (and reaches the screen's
//   foot on a pushed page with the bar gone); opens a centered CyberdeckDialog
//   on tablet/desktop (>= 600 px).
// - Published corners API (RawCorners, RawShapeLimits.cornerFreedom: perCorner)
//   and Overview's vertically symmetric card + button corner overrides.
// - Shelf Add Book & Book Detail unified locale-formatted dates.
// - Keyboard-only focus pips, slider press focus, & 40 dp minimum touch floor.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/')
          ? family
          : cyberdeckRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Widget _samplePage(VoidCallback onSave) => CyberdeckScaffold(
  destinations: const [
    CyberdeckDestination(icon: Icon(LucideIcons.library), label: 'Books'),
    CyberdeckDestination(icon: Icon(LucideIcons.settings), label: 'Settings'),
  ],
  selectedIndex: 0,
  onDestinationSelected: (_) {},
  body: CyberdeckScreen(
    topBar: const CyberdeckAppBar(title: 'Host check'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CyberdeckTextField(labelText: 'Title', hintText: 'Piranesi'),
        const SizedBox(height: CyberdeckSpacing.medium),
        CyberdeckDatePicker(
          labelText: 'Date',
          value: DateTime(2026, 11, 23),
          firstDate: DateTime(2025),
          lastDate: DateTime(2027),
          onChanged: (_) {},
        ),
        const SizedBox(height: CyberdeckSpacing.medium),
        CyberdeckButton.primary(onPressed: onSave, child: const Text('Save')),
      ],
    ),
  ),
);

void main() {
  setUpAll(_loadFonts);

  group('All three Flutter app hosts', () {
    testWidgets('MaterialApp hosts CyberdeckHost cleanly', (tester) async {
      var saved = 0;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => CyberdeckHost(child: child!),
          home: _samplePage(() => saved++),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Nov 23, 2026'), findsOneWidget);
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();
      expect(saved, 1);
    });

    testWidgets('CupertinoApp hosts CyberdeckHost cleanly', (tester) async {
      var saved = 0;
      await tester.pumpWidget(
        CupertinoApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => CyberdeckHost(child: child!),
          home: _samplePage(() => saved++),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Nov 23, 2026'), findsOneWidget);
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();
      expect(saved, 1);
    });

    testWidgets('WidgetsApp hosts CyberdeckHost cleanly', (tester) async {
      var saved = 0;
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0A0A0D),
          debugShowCheckedModeBanner: false,
          builder: (context, child) => CyberdeckHost(child: child!),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: _samplePage(() => saved++),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Nov 23, 2026'), findsOneWidget);
      await tester.tap(find.text('SAVE'));
      await tester.pumpAndSettle();
      expect(saved, 1);
    });
  });

  group('0.8.8 modal bottom sheet on RawBottomSheetRoute', () {
    testWidgets(
      'phone (390) bottom sheet stands flush on the shell bottom bar with zero inner bottom inset',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        double? innerBottomPadding;
        var tab = 0;
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [RawWidgetsLocalizations.delegate],
            builder: (context, child) => CyberdeckHost(child: child!),
            home: StatefulBuilder(
              builder: (context, setState) => CyberdeckScaffold.branches(
                destinations: const [
                  CyberdeckDestination(
                    icon: Icon(LucideIcons.library),
                    label: 'Books',
                  ),
                  CyberdeckDestination(
                    icon: Icon(LucideIcons.settings),
                    label: 'Settings',
                  ),
                ],
                selectedIndex: tab,
                onDestinationSelected: (i) => setState(() => tab = i),
                branches: [
                  (branchContext) => CyberdeckScreen(
                    topBar: const CyberdeckAppBar(title: 'Books'),
                    body: CyberdeckButton.primary(
                      onPressed: () => showCyberdeckBottomSheet<void>(
                        context: branchContext,
                        title: 'Sort books',
                        builder: (sheetCtx) {
                          innerBottomPadding = MediaQuery.paddingOf(sheetCtx)
                              .bottom;
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Text('Sort choices'),
                          );
                        },
                      ),
                      child: const Text('Sort'),
                    ),
                  ),
                  (branchContext) => const CyberdeckScreen(
                    topBar: CyberdeckAppBar(title: 'Settings'),
                    body: Text('Settings body'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('SORT'));
        await tester.pumpAndSettle();

        expect(find.byType(CyberdeckSheet), findsOneWidget);
        expect(find.byType(CyberdeckDialog), findsNothing);
        expect(innerBottomPadding, 0.0);

        final sheetRect = tester.getRect(find.byType(CyberdeckSheet));
        final barRect = tester.getRect(
          find
              .ancestor(
                of: find.text('SETTINGS'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        // Sheet bottom stands flush on the bottom bar (not covering the bar
        // and not floating above it).
        expect(sheetRect.bottom, lessThanOrEqualTo(barRect.top + 8.0));
        expect(sheetRect.bottom, greaterThan(650.0));

        // Close via the sheet's close button.
        await tester.tap(
          find.descendant(
            of: find.byType(CyberdeckSheet),
            matching: find.byType(CyberdeckIconButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CyberdeckSheet), findsNothing);
        expect(tab, 0);
      },
    );

    testWidgets(
      'desktop (1440) showCyberdeckBottomSheet presents a centered CyberdeckDialog',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.books,
            initialScene: ShelfScene.sort,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CyberdeckDialog), findsOneWidget);
        expect(find.byType(CyberdeckSheet), findsNothing);
        expect(find.text('SORT BOOKS'), findsOneWidget);
        final dialogRect = tester.getRect(find.byType(CyberdeckDialog));
        expect((dialogRect.center.dx - 720).abs(), lessThan(120));
      },
    );

    testWidgets(
      'phone (390) bottom sheet stands on the shell navigation bar only and covers a page footer',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        const footerKey = Key('page_footer_btn');
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [RawWidgetsLocalizations.delegate],
            builder: (context, child) => CyberdeckHost(child: child!),
            home: CyberdeckScaffold.branches(
              destinations: const [
                CyberdeckDestination(
                  icon: Icon(LucideIcons.plus),
                  label: 'Add',
                ),
                CyberdeckDestination(
                  icon: Icon(LucideIcons.settings),
                  label: 'Settings',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              branches: [
                (branchContext) => CyberdeckScreen(
                  topBar: const CyberdeckAppBar(title: 'Add book'),
                  footer: CyberdeckButton.primary(
                    key: footerKey,
                    onPressed: () {},
                    child: const Text('Save book'),
                  ),
                  body: CyberdeckButton.primary(
                    onPressed: () => showCyberdeckBottomSheet<void>(
                      context: branchContext,
                      title: 'Choose shelf',
                      builder: (_) => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('Fiction · Essays · Poetry'),
                      ),
                    ),
                    child: const Text('Open sheet'),
                  ),
                ),
                (_) => const CyberdeckScreen(
                  topBar: CyberdeckAppBar(title: 'Settings'),
                  body: Text('Settings'),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final footerRect = tester.getRect(find.byKey(footerKey));
        final barRect = tester.getRect(
          find
              .ancestor(
                of: find.text('SETTINGS'),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );

        await tester.tap(find.text('OPEN SHEET'));
        await tester.pumpAndSettle();

        final sheetRect = tester.getRect(find.byType(CyberdeckSheet));
        // 0.8.8 rule: stands on the shell's navigation bar, covering the page's footer.
        expect(
          sheetRect.bottom,
          greaterThan(footerRect.top + 20.0),
          reason: '0.8.8 modal sheet must cover the page footer instead of stopping above it',
        );
        expect(
          (sheetRect.bottom - barRect.top).abs(),
          lessThanOrEqualTo(12.0),
          reason: '0.8.8 modal sheet must stand flush on the shell bottom bar',
        );
      },
    );

    testWidgets(
      'pushed phone page with bar hidden and a footer lets a modal bottom sheet reach the screen foot',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        const footerKey = Key('pushed_footer_btn');
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [RawWidgetsLocalizations.delegate],
            builder: (context, child) => CyberdeckHost(child: child!),
            home: CyberdeckScaffold.branches(
              destinations: const [
                CyberdeckDestination(
                  icon: Icon(LucideIcons.library),
                  label: 'Books',
                ),
                CyberdeckDestination(
                  icon: Icon(LucideIcons.settings),
                  label: 'Settings',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              branches: [
                (branchContext) => CyberdeckScreen(
                  topBar: const CyberdeckAppBar(title: 'Books'),
                  body: CyberdeckButton.primary(
                    onPressed: () => Navigator.of(branchContext).push(
                      PageRouteBuilder<void>(
                        pageBuilder: (pageContext, _, _) => CyberdeckScreen(
                          topBar: CyberdeckAppBar(
                            title: 'Edit book',
                            onBack: () => Navigator.of(pageContext).pop(),
                          ),
                          footer: CyberdeckButton.primary(
                            key: footerKey,
                            onPressed: () {},
                            child: const Text('Save'),
                          ),
                          body: CyberdeckButton.primary(
                            onPressed: () => showCyberdeckBottomSheet<void>(
                              context: pageContext,
                              title: 'Pick shelf',
                              builder: (_) => const Padding(
                                padding: EdgeInsets.symmetric(vertical: 20),
                                child: Text('Fiction'),
                              ),
                            ),
                            child: const Text('Pick'),
                          ),
                        ),
                      ),
                    ),
                    child: const Text('Open pushed'),
                  ),
                ),
                (_) => const CyberdeckScreen(
                  topBar: CyberdeckAppBar(title: 'Settings'),
                  body: Text('Settings'),
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('OPEN PUSHED'));
        await tester.pumpAndSettle();
        final footerRect = tester.getRect(find.byKey(footerKey));

        await tester.tap(find.text('PICK'));
        await tester.pumpAndSettle();

        final sheetRect = tester.getRect(find.byType(CyberdeckSheet));
        expect(
          sheetRect.bottom,
          greaterThan(footerRect.top + 20.0),
          reason: 'sheet covers pushed page footer',
        );
        expect(
          sheetRect.bottom,
          closeTo(844.0, 2.0),
          reason: 'with bar hidden, sheet stands on the screen foot',
        );
      },
    );
  });

  group('Published corners API & Overview symmetric override', () {
    test('shapeLimits enforces perCorner and clamps full to extraLarge', () {
      expect(
        CyberdeckThemeData.shapeLimits.cornerFreedom,
        RawCornerFreedom.perCorner,
      );
      final clamped = CyberdeckThemeData.shapeLimits.clampCorners(
        const RawCorners.all(RawCorner.full),
        base: const RawCorners.all(RawCorner.medium),
      );
      expect(clamped.topStart, RawCorner.extraLarge);
      expect(clamped.bottomEnd, RawCorner.extraLarge);
      expect(
        CyberdeckThemeData.night().shapeScheme.corners.style,
        RawCornerStyle.bevel,
      );
    });

    testWidgets(
      'Overview tile 02 shows a vertically symmetric override on both a card and a button, and never diagonal or one-corner',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.overview,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        final symmetricCards = tester
            .widgetList<CyberdeckCard>(find.byType(CyberdeckCard))
            .where((card) {
              final corners = card.style?.corners?.resolve(const {});
              if (corners == null) return false;
              return corners.topStart == corners.topEnd &&
                  corners.bottomStart == corners.bottomEnd &&
                  corners.topStart != corners.bottomStart;
            })
            .toList();
        final symmetricButtons = tester
            .widgetList<CyberdeckButton>(find.byType(CyberdeckButton))
            .where((btn) {
              final corners = btn.style?.corners?.resolve(const {});
              if (corners == null) return false;
              return corners.topStart == corners.topEnd &&
                  corners.bottomStart == corners.bottomEnd &&
                  corners.topStart != corners.bottomStart;
            })
            .toList();

        expect(symmetricCards, isNotEmpty);
        expect(symmetricButtons, isNotEmpty);

        // Zero diagonal or one-corner overrides on any card or button on Overview.
        for (final card in tester.widgetList<CyberdeckCard>(
          find.byType(CyberdeckCard),
        )) {
          final c = card.style?.corners?.resolve(const {});
          if (c == null) continue;
          expect(
            c.topStart,
            c.topEnd,
            reason: 'Overview card corners must be vertically symmetric',
          );
          expect(
            c.bottomStart,
            c.bottomEnd,
            reason: 'Overview card corners must be vertically symmetric',
          );
        }
        for (final btn in tester.widgetList<CyberdeckButton>(
          find.byType(CyberdeckButton),
        )) {
          final c = btn.style?.corners?.resolve(const {});
          if (c == null) continue;
          expect(
            c.topStart,
            c.topEnd,
            reason: 'Overview button corners must be vertically symmetric',
          );
          expect(
            c.bottomStart,
            c.bottomEnd,
            reason: 'Overview button corners must be vertically symmetric',
          );
        }
      },
    );
  });

  group('Locale dates, keyboard-only focus & 40 dp floor', () {
    testWidgets('Shelf Add Book formats dates using app locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        const ShelfApp(
          initialPlace: ShelfPlace.add,
          initialBrightness: Brightness.dark,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CyberdeckDatePicker), findsNWidgets(2));
      expect(find.text('Nov 26, 2026'), findsOneWidget);
      expect(find.text('Dec 10, 2026'), findsOneWidget);
    });

    testWidgets(
      'focus pips are keyboard-only and interactive controls meet the 40 dp floor',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            localizationsDelegates: const [RawWidgetsLocalizations.delegate],
            builder: (context, child) => CyberdeckHost(child: child!),
            home: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CyberdeckButton.primary(
                    onPressed: () {},
                    child: const Text('Go'),
                  ),
                  CyberdeckCheckbox(
                    value: false,
                    semanticLabel: 'Accept',
                    onChanged: (_) {},
                  ),
                  CyberdeckSwitch(
                    value: false,
                    semanticLabel: 'Notify',
                    onChanged: (_) {},
                  ),
                  CyberdeckChip(label: const Text('Tag'), onSelected: (_) {}),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap does NOT show focus pips.
        await tester.tap(find.text('GO'));
        await tester.pumpAndSettle();
        for (final pip in tester.widgetList<CyberdeckPips>(
          find.byType(CyberdeckPips),
        )) {
          expect(
            pip.shown,
            isFalse,
            reason: 'pointer tap must never show pips',
          );
        }

        // Keyboard Tab DOES show focus pips.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final shownPips = tester
            .widgetList<CyberdeckPips>(find.byType(CyberdeckPips))
            .where((p) => p.shown)
            .toList();
        expect(shownPips, isNotEmpty);

        // 40 dp touch floor on every control.
        for (final finder in [
          find.byType(CyberdeckButton),
          find.byType(CyberdeckCheckbox),
          find.byType(CyberdeckSwitch),
          find.byType(CyberdeckChip),
        ]) {
          final size = tester.getSize(finder);
          expect(size.width, greaterThanOrEqualTo(40));
          expect(size.height, greaterThanOrEqualTo(40));
        }
      },
    );
    testWidgets(
      'on a pointer desk at compact density, buttons and icon buttons keep the 40 dp floor',
      (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          final sem = tester.ensureSemantics();
          await tester.pumpWidget(
            MaterialApp(
              home: CyberdeckHost(
                theme: CyberdeckThemeData.day(density: RawDensity.compact),
                darkTheme: CyberdeckThemeData.night(
                  density: RawDensity.compact,
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CyberdeckButton.primary(
                        onPressed: () {},
                        child: const Text('OK'),
                      ),
                      CyberdeckButton(
                        onPressed: () {},
                        child: const Text('No'),
                      ),
                      CyberdeckIconButton(
                        icon: const Icon(LucideIcons.x),
                        semanticLabel: 'Close',
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          for (final kind in [
            find.byType(CyberdeckButton),
            find.byType(CyberdeckIconButton),
          ]) {
            for (var i = 0; i < kind.evaluate().length; i++) {
              final control = kind.at(i);
              final box = tester.getSize(control);
              final node = tester.getSemantics(control).rect;
              for (final (what, size) in [
                ('box', box),
                ('semantics', node.size),
              ]) {
                expect(
                  size.width,
                  greaterThanOrEqualTo(40),
                  reason: '${control.describeMatch(Plurality.one)} $what width',
                );
                expect(
                  size.height,
                  greaterThanOrEqualTo(40),
                  reason:
                      '${control.describeMatch(Plurality.one)} $what height',
                );
              }
            }
          }
          sem.dispose();
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      },
    );
  });
}
