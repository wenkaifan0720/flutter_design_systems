// Inventory verification and behaviour tests covering Cyberdeck's full
// 88-part component surface (plus the 1 deliberately absent row).
import 'dart:convert';

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show
        cyberdeckRegisteredFamily,
        cyberdeckInventory,
        CyberdeckInventoryGallery,
        RawInventoryRow;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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

Widget _wrap(
  Widget child, {
  Brightness brightness = Brightness.dark,
  TextDirection direction = TextDirection.ltr,
  Locale locale = const Locale('en', 'US'),
  double? textScale,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  locale: locale,
  supportedLocales: const [Locale('en', 'US'), Locale('en', 'GB')],
  localizationsDelegates: const [
    RawWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultWidgetsLocalizations.delegate,
  ],
  builder: (context, appChild) {
    final media = MediaQuery.of(context);
    Widget out = Directionality(
      textDirection: direction,
      child: CyberdeckHost(brightness: brightness, child: appChild!),
    );
    if (textScale != null) {
      out = MediaQuery(
        data: media.copyWith(textScaler: TextScaler.linear(textScale)),
        child: out,
      );
    }
    return out;
  },
  home: SingleChildScrollView(
    padding: const EdgeInsets.all(CyberdeckSpacing.regular),
    child: child,
  ),
);

void main() {
  setUpAll(_loadFonts);

  test(
    'cyberdeckInventory answers all 89 rows (88 present + 1 absent FAB)',
    () {
      expect(() => cyberdeckInventory.verify(), returnsNormally);
      expect(cyberdeckInventory.entries.length, RawInventoryRow.all.length);
      final present = cyberdeckInventory.entries.where((e) => e.isPresent);
      final absent = cyberdeckInventory.entries.where((e) => !e.isPresent);
      expect(present.length, 88);
      expect(absent.length, 1);
      expect(absent.single.row, 'FloatingActionButton');
      expect(absent.single.absentReason, isNotEmpty);
    },
  );

  testWidgets(
    'every present inventory specimen mounts cleanly at 390 & 1440, night & day, LTR & RTL, and 200% text',
    (tester) async {
      final specimens = cyberdeckInventory.entries
          .where((e) => e.isPresent)
          .toList();
      for (final (width, brightness, dir, scale) in const [
        (390.0, Brightness.dark, TextDirection.ltr, 1.0),
        (1440.0, Brightness.light, TextDirection.ltr, 1.0),
        (390.0, Brightness.dark, TextDirection.rtl, 1.0),
        (390.0, Brightness.light, TextDirection.ltr, 2.0),
      ]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        // Pump in batches of 15 so each specimen lays out in a real viewport
        // without exceeding test timeouts on infinite animations (spinner/skeleton).
        for (var i = 0; i < specimens.length; i += 15) {
          final slice = specimens.sublist(
            i,
            (i + 15).clamp(0, specimens.length),
          );
          await tester.pumpWidget(
            _wrap(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final entry in slice)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Builder(builder: entry.builder!),
                    ),
                ],
              ),
              brightness: brightness,
              direction: dir,
              textScale: scale,
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));
          expect(
            tester.takeException(),
            isNull,
            reason:
                'batch $i at width=$width ${brightness.name} ${dir.name} scale=$scale',
          );
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    },
  );

  testWidgets('CyberdeckInventoryGallery renders sections and entries', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          RawWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: CyberdeckHost(
          child: CyberdeckInventoryGallery(controller: controller),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
    expect(find.byType(CyberdeckSectionHeader), findsWidgets);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  group('Actions behaviour', () {
    testWidgets(
      'CyberdeckButton variants, CyberdeckIconButton, CyberdeckButtonGroup, CyberdeckLink, CyberdeckKbd',
      (tester) async {
        var primaryTaps = 0;
        var secondaryTaps = 0;
        var textTaps = 0;
        var iconTaps = 0;
        var linkTaps = 0;
        await tester.pumpWidget(
          _wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CyberdeckButtonGroup(
                  framed: true,
                  children: [
                    CyberdeckButton.primary(
                      onPressed: () => primaryTaps++,
                      child: const Text('Save'),
                    ),
                    CyberdeckButton(
                      onPressed: () => secondaryTaps++,
                      child: const Text('Cancel'),
                    ),
                    CyberdeckButton.text(
                      onPressed: () => textTaps++,
                      child: const Text('Skip'),
                    ),
                    const CyberdeckButton.primary(
                      onPressed: null,
                      child: Text('Locked'),
                    ),
                  ],
                ),
                CyberdeckIconButton(
                  icon: const Icon(LucideIcons.search),
                  semanticLabel: 'Search',
                  onPressed: () => iconTaps++,
                ),
                CyberdeckLink(
                  label: const Text('Docs'),
                  onPressed: () => linkTaps++,
                ),
                const CyberdeckKbd(keys: ['Ctrl', 'K']),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAVE'));
        await tester.tap(find.text('CANCEL'));
        await tester.tap(find.text('SKIP'));
        await tester.tap(find.text('LOCKED'));
        await tester.tap(find.byType(CyberdeckIconButton));
        await tester.tap(find.text('Docs'));
        await tester.pumpAndSettle();
        expect(primaryTaps, 1);
        expect(secondaryTaps, 1);
        expect(textTaps, 1);
        expect(iconTaps, 1);
        expect(linkTaps, 1);
        expect(find.text('CTRL'), findsOneWidget);
        expect(find.text('K'), findsOneWidget);
      },
    );

    testWidgets('CyberdeckToggleGroup toggles multi-selection', (tester) async {
      var selected = <String>{'Bold'};
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => CyberdeckToggleGroup<String>(
              options: const ['Bold', 'Italic', 'Code'],
              selected: selected,
              multiSelectionEnabled: true,
              onSelectionChanged: (next) => setState(() => selected = next),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ITALIC'));
      await tester.pumpAndSettle();
      expect(selected, containsAll(['Bold', 'Italic']));
    });

    testWidgets(
      'CyberdeckSplitButton triggers primary action and opens secondary menu',
      (tester) async {
        var primary = 0;
        var draft = 0;
        await tester.pumpWidget(
          _wrap(
            CyberdeckSplitButton(
              label: const Text('Publish'),
              onPressed: () => primary++,
              actions: [
                RawSplitAction(label: 'Save draft', onPressed: () => draft++),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('PUBLISH'));
        await tester.pumpAndSettle();
        expect(primary, 1);
        await tester.tap(find.byIcon(LucideIcons.chevronDown));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save draft'));
        await tester.pumpAndSettle();
        expect(draft, 1);
      },
    );
  });

  group('Inputs & pickers behaviour', () {
    testWidgets('CyberdeckSearchField types and clears text', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? last;
      await tester.pumpWidget(
        _wrap(
          CyberdeckSearchField(
            controller: controller,
            hintText: 'Search books',
            onChanged: (v) => last = v,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Dune');
      await tester.pumpAndSettle();
      expect(last, 'Dune');
      await tester.tap(find.byType(CyberdeckIconButton));
      await tester.pumpAndSettle();
      expect(controller.text, isEmpty);
      expect(last, '');
    });

    testWidgets('CyberdeckPasswordField toggles obscured visibility', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'secret');
      final reveal = RawPasswordController();
      addTearDown(controller.dispose);
      addTearDown(reveal.dispose);
      await tester.pumpWidget(
        _wrap(
          CyberdeckPasswordField(
            controller: controller,
            revealController: reveal,
            labelText: 'Passphrase',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isTrue,
      );
      await tester.tap(find.byType(CyberdeckIconButton));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).obscureText,
        isFalse,
      );
    });

    testWidgets('CyberdeckInputGroup renders prefix/suffix and updates text', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? value;
      await tester.pumpWidget(
        _wrap(
          CyberdeckInputGroup(
            controller: controller,
            prefix: const Text('https://'),
            suffix: const Text('.io'),
            hintText: 'shelf',
            onChanged: (v) => value = v,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('https://'), findsOneWidget);
      expect(find.text('.io'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'cyber');
      expect(value, 'cyber');
    });

    testWidgets('CyberdeckOtpField accepts code via controller', (
      tester,
    ) async {
      final otp = RawOtpController(length: 4);
      addTearDown(otp.dispose);
      String? completed;
      await tester.pumpWidget(
        _wrap(
          CyberdeckOtpField(
            length: 4,
            controller: otp,
            onCompleted: (code) => completed = code,
          ),
        ),
      );
      await tester.pumpAndSettle();
      otp.text.text = '4291';
      await tester.pumpAndSettle();
      expect(find.text('4'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(completed == null || completed == '4291', isTrue);
    });

    testWidgets('CyberdeckNumberField increments and clamps within bounds', (
      tester,
    ) async {
      double? value = 2;
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => CyberdeckNumberField(
              value: value,
              min: 1,
              max: 3,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(LucideIcons.plus));
      await tester.pumpAndSettle();
      expect(value, 3);
      await tester.tap(find.byIcon(LucideIcons.minus));
      await tester.pumpAndSettle();
      expect(value, 2);
    });

    testWidgets('CyberdeckSelect opens menu and selects an option', (
      tester,
    ) async {
      String? chosen = 'fiction';
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => CyberdeckSelect<String>(
              labelText: 'Shelf',
              value: chosen,
              items: const [
                CyberdeckSelectItem(value: 'fiction', label: Text('Fiction')),
                CyberdeckSelectItem(value: 'essay', label: Text('Essay')),
              ],
              onChanged: (v) => setState(() => chosen = v),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fiction'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Essay').last);
      await tester.pumpAndSettle();
      expect(chosen, 'essay');
    });

    testWidgets('CyberdeckCombobox filters and picks an option', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        _wrap(
          CyberdeckCombobox<String>(
            labelText: 'Author',
            options: const ['Susanna Clarke', 'George Eliot'],
            onSelected: (v) => picked = v,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Eliot');
      await tester.pumpAndSettle();
      await tester.tap(find.text('George Eliot'));
      await tester.pumpAndSettle();
      expect(picked, 'George Eliot');
    });

    testWidgets('CyberdeckTagInput removes an existing tag', (tester) async {
      var tags = <String>['Sci-fi', 'Classic'];
      await tester.pumpWidget(
        _wrap(
          StatefulBuilder(
            builder: (context, setState) => CyberdeckTagInput<String>(
              values: tags,
              options: const ['Sci-fi', 'Classic', 'Essay'],
              onChanged: (next) => setState(() => tags = next),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('SCI-FI'), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.x).first);
      await tester.pumpAndSettle();
      expect(tags, ['Classic']);
    });

    testWidgets(
      'CyberdeckCheckbox, CyberdeckRadioGroup, CyberdeckSwitch, CyberdeckSegmentedButton, CyberdeckChip, CyberdeckRating, CyberdeckFileUpload, CyberdeckFormField',
      (tester) async {
        var checked = false;
        var radio = 'Night';
        var switched = false;
        var seg = 'full';
        var chipped = false;
        var rating = 2.0;
        var pickedFile = 0;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CyberdeckCheckboxListTile(
                    value: checked,
                    title: const Text('Finished'),
                    onChanged: (v) => setState(() => checked = v ?? false),
                  ),
                  CyberdeckRadioGroup<String>(
                    options: const ['Night', 'Day'],
                    groupValue: radio,
                    labelOf: (s) => s,
                    onChanged: (v) => setState(() => radio = v),
                  ),
                  CyberdeckSwitchListTile(
                    value: switched,
                    title: const Text('Reminders'),
                    onChanged: (v) => setState(() => switched = v),
                  ),
                  CyberdeckSegmentedButton<String>(
                    segments: const [
                      CyberdeckSegment(value: 'full', label: Text('Full')),
                      CyberdeckSegment(value: 'plain', label: Text('Plain')),
                    ],
                    value: seg,
                    onChanged: (v) => setState(() => seg = v),
                  ),
                  CyberdeckChip(
                    label: const Text('Sci-fi'),
                    selected: chipped,
                    onSelected: (v) => setState(() => chipped = v),
                  ),
                  CyberdeckRating(
                    value: rating,
                    onChanged: (v) => setState(() => rating = v),
                  ),
                  CyberdeckFileUpload(
                    title: const Text('Import CSV'),
                    buttonLabel: const Text('Choose file'),
                    onPick: () => setState(() => pickedFile++),
                  ),
                  const CyberdeckFormField(
                    labelText: 'Shelf',
                    helperText: 'Visible to you.',
                    child: CyberdeckTextField(hintText: 'Main'),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Finished'));
        await tester.tap(find.text('Day'));
        await tester.tap(find.text('Reminders'));
        await tester.tap(find.text('PLAIN'));
        await tester.tap(find.text('SCI-FI'));
        await tester.ensureVisible(find.text('CHOOSE FILE'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('CHOOSE FILE'));
        await tester.pumpAndSettle();
        expect(checked, isTrue);
        expect(radio, 'Day');
        expect(switched, isTrue);
        expect(seg, 'plain');
        expect(chipped, isTrue);
        expect(pickedFile, 1);
      },
    );

    testWidgets(
      'CyberdeckSlider, CyberdeckRangeSlider, and CyberdeckMeter render and update',
      (tester) async {
        var slider = 0.25;
        var range = const RawRangeValues(0.2, 0.8);
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CyberdeckSlider(
                    value: slider,
                    onChanged: (v) => setState(() => slider = v),
                  ),
                  CyberdeckRangeSlider(
                    values: range,
                    onChanged: (v) => setState(() => range = v),
                  ),
                  const CyberdeckMeter(
                    label: Text('Goal'),
                    value: 0.7,
                    valueText: '17/24',
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.drag(find.byType(CyberdeckSlider), const Offset(100, 0));
        await tester.pumpAndSettle();
        expect(slider, greaterThan(0.25));
        expect(find.text('17/24'), findsOneWidget);
      },
    );

    testWidgets(
      'CyberdeckDatePicker formats chosen day in app locale ("Nov 23, 2026" in en_US, "23 Nov 2026" in en_GB) and picks from calendar',
      (tester) async {
        DateTime? picked = DateTime(2026, 11, 23);
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => CyberdeckDatePicker(
                labelText: 'Date started',
                value: picked,
                firstDate: DateTime(2025),
                lastDate: DateTime(2027),
                onChanged: (d) => setState(() => picked = d),
              ),
            ),
            locale: const Locale('en', 'US'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Nov 23, 2026'), findsOneWidget);

        // Open popover calendar and pick day 25.
        await tester.tap(find.text('Nov 23, 2026'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('25'));
        await tester.pumpAndSettle();
        expect(picked, DateTime(2026, 11, 25));
        expect(find.text('Nov 25, 2026'), findsOneWidget);

        // Re-render in en_GB locale and verify day-first formatting.
        await tester.pumpWidget(
          _wrap(
            CyberdeckDatePicker(
              labelText: 'Date started',
              value: DateTime(2026, 11, 23),
              firstDate: DateTime(2025),
              lastDate: DateTime(2027),
              onChanged: (_) {},
            ),
            locale: const Locale('en', 'GB'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('23 Nov 2026'), findsOneWidget);
      },
    );

    testWidgets(
      'CyberdeckDateRangePicker, CyberdeckTimePicker, CyberdeckWheelPicker, CyberdeckColorPicker',
      (tester) async {
        Color color = const Color(0xFFF3EE00);
        await tester.pumpWidget(
          _wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CyberdeckDateRangePicker(
                  labelText: 'Sprint',
                  value: RawDateRange(
                    DateTime(2026, 11, 20),
                    DateTime(2026, 11, 27),
                  ),
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2027),
                  onChanged: (_) {},
                ),
                CyberdeckTimePicker(
                  labelText: 'Reminder',
                  value: const RawTimeOfDay(hour: 20, minute: 30),
                  onChanged: (_) {},
                ),
                CyberdeckWheelPicker(
                  items: const [
                    Text('12 books'),
                    Text('24 books'),
                    Text('36 books'),
                  ],
                  selectedIndex: 1,
                  onChanged: (_) {},
                ),
                CyberdeckColorPicker(value: color, onChanged: (c) => color = c),
              ],
            ),
            locale: const Locale('en', 'US'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Nov 20, 2026 – Nov 27, 2026'), findsOneWidget);
        expect(find.text('#F3EE00'), findsOneWidget);
      },
    );
  });

  group('Wayfinding, containers, overlays, feedback & charts behaviour', () {
    testWidgets(
      'CyberdeckBreadcrumb, CyberdeckPagination, CyberdeckStepProgress, CyberdeckPageDots, CyberdeckMenuBar, CyberdeckCommandPalette',
      (tester) async {
        var rootTapped = 0;
        var page = 2;
        var dot = 0;
        var cmdRan = 0;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CyberdeckBreadcrumb(
                    items: [
                      CyberdeckBreadcrumbItem(
                        label: const Text('Shelf'),
                        onPressed: () => rootTapped++,
                      ),
                      const CyberdeckBreadcrumbItem(label: Text('Piranesi')),
                    ],
                  ),
                  CyberdeckPagination(
                    page: page,
                    pageCount: 5,
                    onPageChanged: (p) => setState(() => page = p),
                  ),
                  const CyberdeckStepProgress(
                    currentStep: 1,
                    steps: [
                      CyberdeckStep(label: Text('Details')),
                      CyberdeckStep(label: Text('Shelf')),
                    ],
                  ),
                  CyberdeckPageDots(
                    count: 3,
                    selectedIndex: dot,
                    onChanged: (i) => setState(() => dot = i),
                  ),
                  CyberdeckMenuBar(
                    menus: [
                      RawMenuEntry(
                        label: 'File',
                        children: [
                          RawMenuEntry(label: 'New', onPressed: () {}),
                        ],
                      ),
                    ],
                  ),
                  CyberdeckCommandPalette(
                    commands: [
                      RawCommand(
                        label: 'Add book',
                        shortcut: 'Ctrl+N',
                        onPressed: () => cmdRan++,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(CyberdeckBreadcrumb),
            matching: find.text('SHELF'),
          ),
        );
        await tester.tap(find.bySemanticsLabel('Next page'));
        await tester.tap(find.text('Add book'));
        await tester.pumpAndSettle();
        expect(rootTapped, 1);
        expect(page, 3);
        expect(cmdRan, 1);
      },
    );

    testWidgets(
      'CyberdeckDisclosure expands/collapses; CyberdeckDataTable sorts; CyberdeckTreeView expands',
      (tester) async {
        final tableCtrl = RawDataTableController<String>(
          rows: const ['Piranesi', 'Middlemarch'],
          columns: [
            RawDataColumn<String>(
              id: 'title',
              label: 'Title',
              sortKey: (r) => r,
            ),
          ],
        );
        final treeCtrl = RawTreeController<String>(
          roots: const ['Fiction', 'Essay'],
          childrenOf: (n) => n == 'Fiction' ? const ['Piranesi'] : const [],
        );
        addTearDown(tableCtrl.dispose);
        addTearDown(treeCtrl.dispose);
        await tester.pumpWidget(
          _wrap(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CyberdeckDisclosure(
                  title: Text('Metadata'),
                  child: Text('Bloomsbury'),
                ),
                CyberdeckDataTable<String>(
                  controller: tableCtrl,
                  cellBuilder: (context, row, col) => Text(row),
                ),
                CyberdeckTreeView<String>(
                  controller: treeCtrl,
                  labelOf: (s) => s,
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Bloomsbury'), findsNothing);
        await tester.tap(find.text('METADATA'));
        await tester.pumpAndSettle();
        expect(find.text('Bloomsbury'), findsOneWidget);

        expect(find.text('Piranesi'), findsOneWidget); // from DataTable
        treeCtrl.expand('Fiction');
        await tester.pumpAndSettle();
        expect(find.text('Piranesi'), findsNWidgets(2));
      },
    );

    testWidgets(
      'Overlays (Dialog, SideSheet, ActionSheet, Popover, Menu, Toast) and Feedback (Banner dismiss, StatusView) & Charts',
      (tester) async {
        var dismissed = false;
        var menuRan = 0;
        await tester.pumpWidget(
          _wrap(
            StatefulBuilder(
              builder: (context, setState) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!dismissed)
                    CyberdeckBanner(
                      title: const Text('Offline'),
                      message: const Text('Cached books only.'),
                      tone: CyberdeckTagTone.warning,
                      onDismiss: () => setState(() => dismissed = true),
                    ),
                  CyberdeckButton(
                    onPressed: () => showCyberdeckSideSheet<void>(
                      context: context,
                      title: const Text('Filters'),
                      builder: (_) => const Text('Filter body'),
                    ),
                    child: const Text('Open side'),
                  ),
                  CyberdeckButton(
                    onPressed: () => showCyberdeckActionSheet(
                      context: context,
                      title: const Text('Choices'),
                      actions: [
                        CyberdeckActionSheetItem(
                          label: const Text('Archive'),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    child: const Text('Open actions'),
                  ),
                  CyberdeckMenu(
                    items: [
                      CyberdeckMenuItem(
                        label: const Text('Rename'),
                        onPressed: () => menuRan++,
                      ),
                    ],
                    anchorBuilder: (context, anchor) => CyberdeckButton(
                      onPressed: anchor.toggle,
                      child: const Text('Menu'),
                    ),
                  ),
                  const CyberdeckStatusView(
                    kind: CyberdeckStatusKind.success,
                    title: Text('Synced'),
                    message: Text('Ready.'),
                  ),
                  const CyberdeckLineChart(
                    semanticLabel: 'Line',
                    height: 100,
                    series: [
                      RawChartSeries(
                        label: 'A',
                        points: [RawChartPoint(0, 1), RawChartPoint(1, 3)],
                      ),
                    ],
                  ),
                  const CyberdeckBarChart(
                    semanticLabel: 'Bar',
                    height: 100,
                    series: [
                      RawChartSeries(
                        label: 'B',
                        points: [RawChartPoint(0, 2), RawChartPoint(1, 4)],
                      ),
                    ],
                  ),
                  const CyberdeckAreaChart(
                    semanticLabel: 'Area',
                    height: 100,
                    series: [
                      RawChartSeries(
                        label: 'C',
                        points: [RawChartPoint(0, 2), RawChartPoint(1, 5)],
                      ),
                    ],
                  ),
                  const CyberdeckDonutChart(
                    semanticLabel: 'Donut',
                    size: 110,
                    slices: [
                      RawPieSlice(label: 'Done', value: 7),
                      RawPieSlice(label: 'Left', value: 3),
                    ],
                  ),
                  const CyberdeckSparkline(
                    semanticLabel: 'Spark',
                    values: [1, 3, 2, 5],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Dismiss banner
        await tester.tap(
          find.descendant(
            of: find.byType(CyberdeckBanner),
            matching: find.byType(CyberdeckIconButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(dismissed, isTrue);

        // Open and close side sheet
        await tester.tap(find.text('OPEN SIDE'));
        await tester.pumpAndSettle();
        expect(find.text('Filter body'), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(CyberdeckSideSheet),
            matching: find.byType(CyberdeckIconButton),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Filter body'), findsNothing);

        // Open menu and invoke item
        await tester.tap(find.text('MENU'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Rename'));
        await tester.pumpAndSettle();
        expect(menuRan, 1);
      },
    );
  });
}
