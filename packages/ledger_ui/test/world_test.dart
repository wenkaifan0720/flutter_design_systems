// ui_core's shared world checks (world_checks.dart, beside this file, as every look runs them): each everyday part
// mirrored in right to left; every gallery page at twice the text size with nothing overflowing, on a phone and on the
// desktop; the main gallery pages against Flutter's tap-target, label and text-contrast guidelines by day and by night,
// at ui_core's 40 floor (a finger's, on every platform); every single choice answering the keys as Flutter's
// RadioGroup does, and the checklist's marks reading as checkboxes. Reduced motion is on, so every page settles.
// The gallery is the example app; a test reads its pages from there.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:ledger_ui/ledger_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core_test/ui_core_test.dart' show DesignRadioGroupCheck;

import '../example/lib/gallery_pages.dart';
import '../example/lib/kit_gallery/wren.dart' show KitTx;
import 'world_checks.dart';
import 'tiers.dart';
import 'support/plain_page.dart';

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : ledgerFontFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

const Size _phone = Size(390, 844);
const Size _desktop = Size(1440, 900);

/// The gallery's everyday pages: the controls, the inputs, the choices, the rows, the dialog and the top bar.
const Set<String> _main = {
  'controls',
  'inputs',
  'selection',
  'structure',
  'commit',
  'top-bar',
};

/// The tallest a page is drawn: the guidelines read what stands in the view.
const double _tallest = 6000;

const List<LedgerNavItem> _tabs = [
  LedgerNavItem(Icon(LucideIcons.house), 'Home'),
  LedgerNavItem(Icon(LucideIcons.scrollText), 'Register'),
  LedgerNavItem(Icon(LucideIcons.settings), 'Settings'),
];

void _size(WidgetTester t, Size size) {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// [part] at the reading start of a page's padded column, reading [direction]; or the whole page when [page] is set.
Widget _app(TextDirection direction, Widget part, {bool page = false}) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, home) => Directionality(
        textDirection: direction,
        child: LedgerHost(currency: 'USD', child: home!),
      ),
      home: page
          ? part
          : Padding(
              padding: const EdgeInsets.all(24),
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: part,
              ),
            ),
    );

/// Grows the view down so the page's longest scroll stands in it whole.
Future<void> _fit(WidgetTester t, double width) async {
  var extent = 0.0;
  for (final s in t.stateList<ScrollableState>(find.byType(Scrollable))) {
    final p = s.position;
    if (p.axis == Axis.vertical && p.hasContentDimensions) {
      extent = math.max(extent, p.maxScrollExtent);
    }
  }
  if (extent <= 0) return;
  t.view.physicalSize = Size(
    width,
    math.min(_tallest, t.view.physicalSize.height + extent),
  );
  await t.pumpAndSettle();
}

/// A budget's whole dollars, as an app passes them.
/// A sum in the test's whole US dollars, as the app's own format callback
/// writes it: "$2,700".
String _dollars(num v) => NumberFormat.simpleCurrency(
  locale: 'en_US',
  name: 'USD',
  decimalDigits: 0,
).format(LedgerFormat.wholeDollars(v));

/// Flutter's tap-target guideline at ui_core's floor, the one Ledger stands on everywhere.
final _floorGuideline = MinimumTapTargetGuideline(
  size: RawTapTargets.fallback.touch,
  link: 'https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum',
);

void main() {
  setUpAll(_loadFonts);
  setUpAll(_stillMotion);
  tearDownAll(_movingMotion);

  group('each everyday part mirrors in right to left', () {
    testWidgets('a button', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerButton(
            const Text('Add money'),
            icon: const Icon(LucideIcons.plus),
            onPressed: () {},
          ),
        ),
        parts: [
          find.byType(LedgerButton),
          find.byIcon(LucideIcons.plus),
          find.text('Add money'),
        ],
      );
    });

    testWidgets('a chip', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerChip(const Text('Groceries'), count: 12, onTap: () {}),
        ),
        parts: [find.text('Groceries'), find.text('12')],
      );
    });

    testWidgets('a segmented control', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerSegmentedControl(
            options: const ['1M', '3M', '1Y', 'All'],
            value: '1Y',
            onChanged: (_) {},
          ),
        ),
        parts: [find.text('1M'), find.text('1Y'), find.text('All')],
      );
    });

    testWidgets('a switch', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerSwitch(value: true, semanticLabel: 'Bills', onChanged: (_) {}),
        ),
        parts: [find.byType(LedgerSwitch)],
      );
    });

    testWidgets('a checkbox and a radio', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LedgerCheckbox(
                value: true,
                label: const Text('Email me a receipt'),
                onChanged: (_) {},
              ),
              LedgerRadio<int>(
                value: 1,
                groupValue: 1,
                label: const Text('By lamplight'),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
        parts: [
          find.byIcon(LucideIcons.check),
          find.text('Email me a receipt'),
          find.text('By lamplight'),
        ],
      );
    });

    testWidgets('a field', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          const LedgerTextField(
            labelText: 'Amount',
            prefix: r'$',
            hintText: '0.00',
          ),
        ),
        // The label is set in the small capitals. The sum typed after its sign reads left to right (README).
        parts: [find.text('AMOUNT')],
      );
      expect(
        t.getRect(find.text(r'$')).right,
        lessThan(t.getRect(find.text('0.00')).left),
        reason: r'$ before 0.00',
      );
    });

    testWidgets('a setting row', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerSettingRow(
            icon: const Icon(LucideIcons.gauge),
            title: const Text('Monthly limit'),
            value: const Text(r'$2,000'),
            onTap: () {},
          ),
        ),
        parts: [
          find.byIcon(LucideIcons.gauge),
          find.text('Monthly limit'),
          find.text(r'$2,000'),
        ],
      );
    });

    testWidgets('tabs', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerTabs(
            tabs: const [Text('Overview'), Text('Entries'), Text('Notes')],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
        parts: [find.text('Overview'), find.text('Notes')],
      );
    });

    testWidgets('a stepper', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerStepper(
            value: 250,
            labelText: 'Monthly budget',
            format: _dollars,
            onChanged: (_) {},
          ),
        ),
        parts: [find.byIcon(LucideIcons.minus), find.byIcon(LucideIcons.plus)],
      );
    });

    testWidgets('a dialog', (t) async {
      _size(t, _desktop);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          Center(
            child: LedgerDialog(
              title: const Text('Delete this entry?'),
              type: LedgerDialogType.destructive,
              confirmLabel: const Text('Delete'),
              onConfirmPressed: () {},
              onCancelPressed: () {},
            ),
          ),
          page: true,
        ),
        parts: [
          find.text('Delete this entry?'),
          find.text('Cancel'),
          find.text('Delete'),
        ],
      );
    });

    testWidgets('a sheet', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerSheetShell(
            title: const Text('Add money'),
            onClose: () {},
            children: const [Text('From checking')],
          ),
          page: true,
        ),
        parts: [
          find.text('Add money'),
          find.byIcon(LucideIcons.x),
          find.text('From checking'),
        ],
      );
    });

    testWidgets('the tab bar', (t) async {
      _size(t, _phone);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerAppShell(
            destinations: _tabs,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            body: const SizedBox.expand(),
          ),
          page: true,
        ),
        parts: [
          find.text('Home'),
          find.text('Register'),
          find.text('Settings'),
        ],
      );
    });

    testWidgets('the side bar', (t) async {
      _size(t, _desktop);
      await expectMirrorsInRtl(
        t,
        (d) => _app(
          d,
          LedgerAppShell(
            destinations: _tabs,
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            brand: const Text('Quill'),
            body: const SizedBox.expand(),
          ),
          page: true,
        ),
        parts: [
          find.byType(LedgerSideBar),
          find.text('Home'),
          find.text('Settings'),
        ],
      );
    });
  });

  // Each page's everyday case is a phone or the desktop, by day or by night, turning over the pages; the other is the
  // sweep's (tiers.dart).
  group('every gallery page at text scale 2.0', () {
    for (final (i, page) in galleryPages.indexed) {
      for (final size in const [_phone, _desktop]) {
        testWidgets(
          '${page.id} at ${size.width.round()}',
          tags: sweepUnless(size == turn(const [_phone, _desktop], i)),
          (t) async {
            _size(t, size);
            await expectNoOverflowAtTextScale(t, page.build(Brightness.light));
          },
        );
      }
    }
  });

  group('one choice answers the keys as a radio group does', () {
    // Sibling LedgerRadios grouped at the owner of their choice, Month turned
    // off, each on the node its caller gives it.
    const periods = ['Week', 'Month', 'Quarter', 'Year'];
    for (final direction in TextDirection.values) {
      for (final initial in <String?>['Quarter', null, 'Month']) {
        testWidgets(
          'LedgerRadio siblings, ${direction.name}, chosen $initial',
          (t) async {
            _size(t, _phone);
            final before = FocusNode();
            final nodes = {for (final p in periods) p: FocusNode()};
            addTearDown(before.dispose);
            for (final node in nodes.values) {
              addTearDown(node.dispose);
            }
            var chosen = initial;
            await t.pumpWidget(
              _app(
                direction,
                StatefulBuilder(
                  builder: (context, setState) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Focus(focusNode: before, child: const Text('Before')),
                      RadioGroup<String>(
                        key: const ValueKey('radios'),
                        groupValue: chosen,
                        onChanged: (p) => setState(() => chosen = p),
                        child: RawRadioGroupTraversal<String>(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final p in periods)
                                LedgerRadio<String>(
                                  key: ValueKey(p),
                                  value: p,
                                  label: Text(p),
                                  focusNode: nodes[p],
                                  enabled: p != 'Month',
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Focus(child: Text('After')),
                    ],
                  ),
                ),
              ),
            );
            await t.pumpAndSettle();
            for (final p in periods) {
              expect(
                t
                    .widget<LedgerRadio<String>>(find.byKey(ValueKey(p)))
                    .focusNode,
                same(nodes[p]),
              );
            }
            nodes['Week']!.requestFocus();
            await t.pump();
            expect(FocusManager.instance.primaryFocus, same(nodes['Week']));
            (await const DesignRadioGroupCheck(label: 'Ledger').check(
              t.element(find.byKey(const ValueKey('radios'))),
              before: before,
              sendKeyEvent: t.sendKeyEvent,
              pump: t.pump,
            )).verify();
          },
        );
      }

      testWidgets('a segmented control, ${direction.name}', (t) async {
        _size(t, _phone);
        final before = FocusNode();
        addTearDown(before.dispose);
        var chosen = 'Quarter';
        await t.pumpWidget(
          _app(
            direction,
            StatefulBuilder(
              builder: (context, setState) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Focus(focusNode: before, child: const Text('Before')),
                  LedgerSegmentedControl<String>(
                    key: const ValueKey('radios'),
                    options: periods,
                    value: chosen,
                    onChanged: (p) => setState(() => chosen = p),
                  ),
                  const Focus(child: Text('After')),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        (await const DesignRadioGroupCheck(label: 'Ledger').check(
          t.element(find.byKey(const ValueKey('radios'))),
          before: before,
          sendKeyEvent: t.sendKeyEvent,
          pump: t.pump,
        )).verify();
      });
    }

    // A toggle group of one choice: a row of radio pills, Month turned off,
    // chosen Quarter, nothing, Week and the turned-off Month, both ways.
    for (final direction in TextDirection.values) {
      for (final initial in <String?>['Quarter', null, 'Week', 'Month']) {
        testWidgets('a toggle group of one choice, ${direction.name}, '
            'chosen $initial', (t) async {
          _size(t, _phone);
          final before = FocusNode();
          addTearDown(before.dispose);
          var chosen = initial;
          await t.pumpWidget(
            _app(
              direction,
              StatefulBuilder(
                builder: (context, setState) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Focus(focusNode: before, child: const Text('Before')),
                    LedgerToggleGroup<String>(
                      key: const ValueKey('radios'),
                      semanticLabel: 'Period',
                      options: periods,
                      labelOf: (p) => p,
                      selected: {?chosen},
                      isEnabled: (p) => p != 'Month',
                      onSelectionChanged: (next) =>
                          setState(() => chosen = next.first),
                    ),
                    const Focus(child: Text('After')),
                  ],
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          (await const DesignRadioGroupCheck(label: 'Ledger').check(
            t.element(find.byKey(const ValueKey('radios'))),
            before: before,
            sendKeyEvent: t.sendKeyEvent,
            pump: t.pump,
          )).verify();
        });
      }
    }

    // Every single choice the gallery draws, its radios and its segments,
    // from the focusable a Tab leaves to land in it.
    testWidgets('every single choice in the gallery', (t) async {
      final problems = <String>[];
      final seen = <String>[];
      bool single(Widget w) =>
          w is RadioGroup ||
          (w is RawSegmentedButton && !w.multiSelectionEnabled);
      for (final page in galleryPages) {
        Future<void> open() async {
          _size(t, const Size(1440, _tallest));
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(page.build(Brightness.light));
          await t.pumpAndSettle();
        }

        await open();
        final count = find.byWidgetPredicate(single).evaluate().length;
        for (var i = 0; i < count; i++) {
          await open();
          final group = find.byWidgetPredicate(single).at(i);
          final name = '${page.id} #$i (${t.widget(group).runtimeType})';
          FocusNode? before;
          for (var tab = 0; tab < 400; tab++) {
            final from = FocusManager.instance.primaryFocus;
            await t.sendKeyEvent(LogicalKeyboardKey.tab);
            await t.pump();
            final at = FocusManager.instance.primaryFocus?.context;
            if (at != null &&
                find
                    .descendant(
                      of: group,
                      matching: find.byElementPredicate((e) => e == at),
                    )
                    .evaluate()
                    .isNotEmpty) {
              before = from;
              break;
            }
          }
          if (before == null) {
            problems.add('$name: no Tab reaches it');
            continue;
          }
          seen.add(name);
          final report = await const DesignRadioGroupCheck(label: 'Ledger')
              .check(
                t.element(group),
                before: before,
                sendKeyEvent: t.sendKeyEvent,
                pump: t.pumpAndSettle,
              );
          problems.addAll([for (final p in report.problems) '$name: $p']);
        }
      }
      await t.pumpWidget(const SizedBox());
      expect(problems, isEmpty, reason: 'checked: ${seen.join(', ')}');
    });

    // A checklist's mark is a checkbox to a screen reader, never a button.
    testWidgets("the selection page's checklist reads as checkboxes", (
      t,
    ) async {
      _size(t, const Size(1440, _tallest));
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        galleryPages
            .firstWhere((p) => p.id == 'selection')
            .build(Brightness.light),
      );
      await t.pumpAndSettle();
      final marks = t.widgetList<LedgerCheck>(find.byType(LedgerCheck));
      expect(
        [for (final m in marks) m.semanticLabel],
        containsAll(const [
          'Order the cotton paper',
          'Mix the walnut ink',
          'Reconcile October',
          'Post the invoices',
        ]),
      );
      var read = 0;
      for (final element in find.byType(LedgerCheck).evaluate()) {
        final mark = element.widget as LedgerCheck;
        if (mark.onChanged == null) continue;
        expect(
          t.getSemantics(find.byElementPredicate((e) => e == element)),
          isSemantics(
            label: mark.semanticLabel,
            hasCheckedState: true,
            isChecked: mark.value,
            isButton: false,
            hasTapAction: true,
          ),
          reason: mark.semanticLabel,
        );
        read++;
      }
      expect(read, greaterThanOrEqualTo(5));
      semantics.dispose();
    });

    testWidgets("the collections table's rows read as checkboxes", (t) async {
      _size(t, const Size(1440, _tallest));
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        galleryPages
            .firstWhere((p) => p.id == 'collections')
            .build(Brightness.light),
      );
      await t.pumpAndSettle();
      final table = find.byType(LedgerDataTable<KitTx>);
      expect(table, findsOneWidget);
      final rows = t.widget<LedgerDataTable<KitTx>>(table).controller.rows;
      expect(rows, hasLength(8));
      // Each selectable row is one node: a checkbox (no button) that a press
      // or Space ticks.
      for (final tx in rows) {
        expect(
          t.getSemantics(
            find.descendant(of: table, matching: find.text(tx.title)).first,
          ),
          isSemantics(
            hasCheckedState: true,
            isChecked: false,
            isButton: false,
            hasTapAction: true,
          ),
          reason: tx.title,
        );
      }
      semantics.dispose();
    });
  });

  group('the main gallery pages meet the guidelines at the 40 floor', () {
    for (final (i, page)
        in galleryPages.where((p) => _main.contains(p.id)).indexed) {
      for (final brightness in Brightness.values) {
        final everyday = brightness == turn(Brightness.values, i);
        Future<void> open(WidgetTester t) async {
          _size(t, _phone);
          await t.pumpWidget(page.build(brightness));
          await t.pumpAndSettle();
          await _fit(t, _phone.width);
        }

        testWidgets(
          '${page.id} ${brightness.name}',
          tags: sweepUnless(everyday),
          (t) async {
            await open(t);
            final semantics = t.ensureSemantics();
            await expectLater(t, meetsGuideline(_floorGuideline));
            await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
            semantics.dispose();
          },
        );
      }
    }
  });
}

/// Reduced motion on, as a reader who asked for it has it: every Ledger change lands at once, so a page settles.
void _stillMotion() =>
    TestWidgetsFlutterBinding.ensureInitialized()
        .platformDispatcher
        .accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      disableAnimations: true,
    );

/// The platform's own motion back.
void _movingMotion() => TestWidgetsFlutterBinding.instance.platformDispatcher
    .clearAccessibilityFeaturesTestValue();
