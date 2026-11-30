// Wide desk layouts (1200+ list-detail Books, two-column Overview & Settings,
// readable-column Add, palettes full width, sections in reading order, one
// placeholder frame), unified locale dates across Shelf, Arabic RTL locale
// support with Arabic-Indic figures, bus taps only from start-aligned blocks,
// a selected row that keeps its height, and the switch toggle (halfway
// motion, grip contrast on every frame).
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:math' as math;

import 'package:cyberdeck_ui/cyberdeck_parts.dart'
    show cyberdeckContrast, cyberdeckRegisteredFamily;
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/shelf/shelf.dart';
import 'palettes.dart';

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

/// The bus taps painted by the start-edge bus node wrapping [label]: each
/// trace that reaches back past the block's own start edge to the bus.
List<Offset> _busTaps(WidgetTester tester, Finder label) {
  final node = find
      .ancestor(
        of: label,
        matching: find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_DeckBusTapBox',
        ),
      )
      .first;
  final box = tester.renderObject<RenderBox>(node);
  final taps = <Offset>[];
  expect(
    box,
    paints..everything((method, args) {
      if (method == #drawLine) {
        final from = args[0] as Offset;
        if (from.dx < -0.5 || from.dx > box.size.width + 0.5) taps.add(from);
      }
      return true;
    }),
  );
  return taps;
}

void main() {
  setUpAll(_loadFonts);

  group('Desk wide layouts (>= 1200)', () {
    testWidgets(
      'Books at 1440 shows list and detail side by side, keeps selection on row, and supports Update progress and Delete from the pane',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.books,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        // List and detail stand side by side; no Back button on wide desk.
        final listFrame = find.byType(CyberdeckDataFrame).first;
        final updateBtn = find.text('UPDATE PROGRESS');
        expect(updateBtn, findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is CyberdeckIconButton && w.semanticLabel == 'Back',
          ),
          findsNothing,
        );
        final listRect = tester.getRect(listFrame);
        final updateRect = tester.getRect(updateBtn);
        expect(
          listRect.right,
          lessThan(updateRect.left),
          reason: 'detail pane must sit beside the book list at 1440',
        );

        // First sorted book row is selected initially.
        final selectedInitial = tester
            .widgetList<CyberdeckListTile>(
              find.descendant(
                of: listFrame,
                matching: find.byType(CyberdeckListTile),
              ),
            )
            .where((t) => t.selected)
            .toList();
        expect(selectedInitial.length, 1);

        // Tap Piranesi row: keeps selection on Piranesi and shows its detail.
        await tester.tap(
          find.descendant(of: listFrame, matching: find.text('Piranesi')),
        );
        await tester.pumpAndSettle();

        final piranesiTile = tester.widget<CyberdeckListTile>(
          find.ancestor(
            of: find.descendant(of: listFrame, matching: find.text('Piranesi')),
            matching: find.byType(CyberdeckListTile),
          ),
        );
        expect(piranesiTile.selected, isTrue);
        expect(find.text('Oct 2, 2026'), findsOneWidget);

        // Switch to The Left Hand of Darkness and run Update progress from the pane.
        await tester.tap(
          find.descendant(
            of: listFrame,
            matching: find.text('The Left Hand of Darkness'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('PAGE 188 OF 304'), findsOneWidget);
        expect(find.text('Nov 3, 2026'), findsOneWidget);

        await tester.tap(find.text('UPDATE PROGRESS'));
        await tester.pumpAndSettle();
        expect(find.byType(CyberdeckDialog), findsOneWidget);
        await tester.tap(find.text('+25 PAGES'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('SAVE'));
        await tester.pumpAndSettle();
        expect(find.text('PAGE 213 OF 304'), findsOneWidget);

        // Delete from the detail pane removes the book without popping the Books branch,
        // selects another remaining book, and Undo restores it.
        await tester.tap(
          find.byWidgetPredicate(
            (w) => w is CyberdeckIconButton && w.semanticLabel == 'Delete book',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(CyberdeckDialog), findsOneWidget);
        await tester.tap(find.widgetWithText(CyberdeckButton, 'DELETE'));
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: listFrame,
            matching: find.text('The Left Hand of Darkness'),
          ),
          findsNothing,
        );
        expect(find.text('UPDATE PROGRESS'), findsOneWidget);
        expect(find.text('UNDO'), findsOneWidget);

        await tester.tap(find.text('UNDO'));
        await tester.pumpAndSettle();
        expect(
          find.descendant(
            of: listFrame,
            matching: find.text('The Left Hand of Darkness'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Books below 1200 (768 and 390) keeps list standalone and pushes BookPage on tap',
      (tester) async {
        addTearDown(tester.view.reset);
        for (final size in const [Size(768, 1024), Size(390, 844)]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(
            ShelfApp(
              key: ValueKey('books_${size.width.toInt()}'),
              initialPlace: ShelfPlace.books,
              initialBrightness: Brightness.dark,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('UPDATE PROGRESS'), findsNothing);

          await tester.tap(find.text('Piranesi'));
          await tester.pumpAndSettle();
          expect(find.text('UPDATE PROGRESS'), findsOneWidget);
          expect(find.text('Oct 2, 2026'), findsOneWidget);
          expect(
            find.byWidgetPredicate(
              (w) => w is CyberdeckIconButton && w.semanticLabel == 'Back',
            ),
            findsOneWidget,
          );
        }
      },
    );

    testWidgets(
      'Overview at 1440 lays out sections in two columns aligned to the page title',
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

        final titleRect = tester.getRect(find.text('CYBERDECK'));
        final sec1 = tester.getRect(
          find.ancestor(
            of: find.text('THREE MOVES'),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        final sec2 = tester.getRect(
          find.ancestor(
            of: find.text('CORNER OVERRIDES'),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        expect(
          (sec1.top - sec2.top).abs(),
          lessThanOrEqualTo(4.0),
          reason: '01 Three moves and 02 Corner overrides share the same top row at 1440',
        );
        expect(
          sec1.right,
          lessThan(sec2.left),
          reason:
              'Overview sections must sit in two side-by-side columns at 1440',
        );
        expect(sec2.right - sec1.left, greaterThan(950));
        expect((sec1.left - (titleRect.left - 14)).abs(), lessThan(20));
      },
    );

    testWidgets(
      'Settings at 1440 lays out Appearance | Effects in two columns aligned to the page title',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.settings,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        final sec1 = tester.getRect(
          find.ancestor(
            of: find.text('APPEARANCE'),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        final sec2 = tester.getRect(
          find.ancestor(
            of: find.text('EFFECTS'),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        expect(
          (sec1.top - sec2.top).abs(),
          lessThanOrEqualTo(4.0),
          reason: 'Appearance and Effects start on the same top line at 1440',
        );
        expect(sec1.right, lessThan(sec2.left));
        expect(sec2.right - sec1.left, greaterThan(950));
      },
    );

    testWidgets(
      'Overview at 1440 runs the palettes full width beneath both columns, all six chips on one row',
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

        Rect header(String title) => tester.getRect(
          find.ancestor(
            of: find.text(title),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        final moves = header('THREE MOVES');
        final corners = header('CORNER OVERRIDES');
        final palettes = header('SIX PALETTES');
        expect((palettes.left - moves.left).abs(), lessThan(1.0));
        expect(
          (palettes.right - corners.right).abs(),
          lessThan(1.0),
          reason: 'Six palettes spans both columns at 1440',
        );
        final chips = find.byType(CyberdeckChip);
        expect(chips, findsNWidgets(shelfPalettes.length));
        final tops = {
          for (var i = 0; i < shelfPalettes.length; i++)
            tester.getRect(chips.at(i)).top.round(),
        };
        expect(tops, hasLength(1), reason: 'no palette chip wraps alone');
      },
    );

    testWidgets(
      'Settings at 1440 reads its sections in order: Reading beside Shelf data on a second row',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.settings,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        Rect header(String title) => tester.getRect(
          find.ancestor(
            of: find.text(title),
            matching: find.byType(CyberdeckSectionHeader),
          ),
        );
        final appearance = header('APPEARANCE');
        final effects = header('EFFECTS');
        final reading = header('READING');
        final shelfData = header('SHELF DATA');
        expect(
          (reading.top - shelfData.top).abs(),
          lessThanOrEqualTo(4.0),
          reason: '03 Reading and 04 Shelf data share the second row',
        );
        expect((reading.left - appearance.left).abs(), lessThan(1.0));
        expect((shelfData.left - effects.left).abs(), lessThan(1.0));
        expect(
          reading.top,
          greaterThan(effects.bottom),
          reason: 'section 04 never stands above section 03',
        );
      },
    );

    testWidgets(
      'Books at 1440 with nothing to select fills the detail column with one placeholder and shows the query it ran',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.books,
            initialScene: ShelfScene.empty,
            initialBrightness: Brightness.light,
          ),
        );
        await tester.pumpAndSettle();

        final placeholder = find.ancestor(
          of: find.text('NO BOOK SELECTED'),
          matching: find.byType(CyberdeckEmptyState),
        );
        expect(placeholder, findsOneWidget);
        expect(
          find.ancestor(of: placeholder, matching: find.byType(CyberdeckCard)),
          findsNothing,
          reason: 'the dashed placeholder is its own frame, not a box in a box',
        );
        final pane = tester.getRect(placeholder);
        final list = tester.getRect(find.byType(CyberdeckTabBar));
        final bar = tester.getRect(find.byType(CyberdeckAppBar));
        expect(pane.left, greaterThan(list.right));
        expect(
          (pane.right - bar.right).abs(),
          lessThan(48.0),
          reason: 'the placeholder runs to the end of the detail column',
        );
        expect(
          find.descendant(
            of: find.byType(CyberdeckTextField),
            matching: find.text('Solaris'),
          ),
          findsOneWidget,
          reason: 'the empty result shows the query that produced it',
        );
        EditableText field() => tester.widget<EditableText>(
          find.descendant(
            of: find.byType(CyberdeckTextField),
            matching: find.byType(EditableText),
          ),
        );
        expect(
          field().focusNode.hasFocus,
          isFalse,
          reason: 'a search that already ran shows its query without a caret',
        );

        // Opening search by hand still puts the caret in the field.
        await tester.pumpWidget(
          const ShelfApp(
            key: ValueKey('books_search_open'),
            initialPlace: ShelfPlace.books,
            initialBrightness: Brightness.light,
          ),
        );
        await tester.pumpAndSettle();
        final semantics = tester.ensureSemantics();
        await tester.tap(find.bySemanticsLabel('Search books'));
        await tester.pumpAndSettle();
        expect(field().focusNode.hasFocus, isTrue);
        semantics.dispose();
      },
    );

    testWidgets(
      'bus taps leave only from start-aligned blocks at 1440: no stub from the second column, LTR and RTL',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        for (final (dir, start, second) in const [
          (TextDirection.ltr, 'THREE MOVES', 'CORNER OVERRIDES'),
          (TextDirection.rtl, 'ثلاث ركائز', 'تخصيص الزوايا'),
        ]) {
          await tester.pumpWidget(
            ShelfApp(
              key: ValueKey('bus_${dir.name}'),
              initialPlace: ShelfPlace.overview,
              initialBrightness: Brightness.dark,
              initialDirection: dir,
            ),
          );
          await tester.pumpAndSettle();
          expect(
            _busTaps(tester, find.text(start)),
            isNotEmpty,
            reason: '${dir.name}: the start column plugs into the bus',
          );
          expect(
            _busTaps(tester, find.text(second)),
            isEmpty,
            reason:
                '${dir.name}: a second-column header paints no floating stub',
          );
        }

        await tester.pumpWidget(
          const ShelfApp(
            key: ValueKey('bus_settings'),
            initialPlace: ShelfPlace.settings,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(_busTaps(tester, find.text('APPEARANCE')), isNotEmpty);
        expect(_busTaps(tester, find.text('EFFECTS')), isEmpty);
      },
    );

    testWidgets(
      'Add book at 1440 keeps its readable form column with keys at column end',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.add,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();

        final fieldRect = tester.getRect(find.byType(CyberdeckTextField).first);
        final saveRect = tester.getRect(find.text('SAVE BOOK'));
        expect(fieldRect.width, lessThanOrEqualTo(760));
        expect((saveRect.right - fieldRect.right).abs(), lessThan(32));
      },
    );
  });

  group('Unified locale date format across Shelf', () {
    testWidgets(
      'Book detail dates match Add Book locale format (en and en_GB)',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.books,
            initialScene: ShelfScene.book,
            initialBrightness: Brightness.dark,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Nov 3, 2026'), findsOneWidget);
        expect(find.text('3 Nov 2026'), findsNothing);

        // Regional English (en_GB) uses day-first in both Book detail and Add Book.
        await tester.pumpWidget(
          const ShelfApp(
            key: ValueKey('book_en_gb'),
            initialPlace: ShelfPlace.books,
            initialScene: ShelfScene.book,
            initialBrightness: Brightness.dark,
            initialLocale: Locale('en', 'GB'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('3 Nov 2026'), findsOneWidget);

        await tester.pumpWidget(
          const ShelfApp(
            key: ValueKey('add_en_gb'),
            initialPlace: ShelfPlace.add,
            initialBrightness: Brightness.dark,
            initialLocale: Locale('en', 'GB'),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('26 Nov 2026'), findsOneWidget);
        expect(find.text('10 Dec 2026'), findsOneWidget);
      },
    );
  });

  group('0.8.8 slider press focus and selected-row tag contrast', () {
    testWidgets(
      'pressing CyberdeckSlider track takes focus unshown so arrow keys move the slider',
      (tester) async {
        var value = 20.0;
        await tester.pumpWidget(
          MaterialApp(
            home: CyberdeckHost(
              brightness: Brightness.dark,
              child: Center(
                child: SizedBox(
                  width: 300,
                  child: StatefulBuilder(
                    builder: (context, setState) => CyberdeckSlider(
                      value: value,
                      min: 0,
                      max: 60,
                      divisions: 60,
                      semanticLabel: 'Yearly goal',
                      onChanged: (v) => setState(() => value = v),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CyberdeckSlider));
        await tester.pumpAndSettle();
        final afterTap = value;
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(value, greaterThan(afterTap));
      },
    );

    testWidgets(
      'CyberdeckTag inside a selected CyberdeckListTile keeps >= 4.5:1 contrast across all 6 palettes',
      (tester) async {
        for (final p in cyberdeckPalettes) {
          for (final b in Brightness.values) {
            final theme = cyberdeckPreset(p.id, b);
            await tester.pumpWidget(
              MaterialApp(
                home: CyberdeckTheme(
                  data: theme,
                  child: CyberdeckListTile(
                    title: const Text('Piranesi'),
                    selected: true,
                    trailing: const CyberdeckTag(
                      label: 'Reading 62%',
                      tone: CyberdeckTagTone.info,
                    ),
                    onTap: () {},
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final tagText = DefaultTextStyle.of(
              tester.element(find.text('READING 62%')),
            ).style.color!;
            expect(
              cyberdeckContrast(tagText, theme.colors.fill),
              greaterThanOrEqualTo(4.5),
              reason: '${p.id} ${b.name} tag on selected row',
            );
          }
        }
      },
    );
  });

  group('Arabic RTL locale in Shelf example', () {
    testWidgets(
      'RTL mode renders translated Arabic strings in RTL and mirrors Books list-detail at 1440',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          const ShelfApp(
            initialPlace: ShelfPlace.overview,
            initialBrightness: Brightness.dark,
            initialDirection: TextDirection.rtl,
          ),
        );
        await tester.pumpAndSettle();

        // Must render Arabic, not English reversed in RTL.
        expect(find.text('THE CUT IS THE MATERIAL'), findsNothing);
        expect(find.text('OPEN THE SHELF'), findsNothing);
        expect(find.text('القطع هو المادة'), findsOneWidget);

        // Books RTL at 1440 puts the list on the right (start) and detail on the left (end).
        await tester.pumpWidget(
          const ShelfApp(
            key: ValueKey('rtl_books_1440'),
            initialPlace: ShelfPlace.books,
            initialBrightness: Brightness.dark,
            initialDirection: TextDirection.rtl,
          ),
        );
        await tester.pumpAndSettle();

        final listRect = tester.getRect(find.byType(CyberdeckDataFrame).first);
        final updateRect = tester.getRect(find.text('تحديث التقدّم'));
        expect(
          listRect.left,
          greaterThan(updateRect.right),
          reason: 'In RTL 1440 Books, the list pane stands to the right of the detail pane',
        );
      },
    );
  });

  group('A selected row keeps its height', () {
    testWidgets(
      'selecting a row moves no other row: one height selected or not, phone and desk, day and night',
      (tester) async {
        for (final width in const [390.0, 1440.0]) {
          for (final b in Brightness.values) {
            tester.view.physicalSize = Size(width, 900);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            List<double> heights(int? selected) => [
              for (var i = 0; i < 3; i++)
                tester.getSize(find.byType(CyberdeckListTile).at(i)).height,
            ];
            List<double>? baseline;
            for (final selected in const [null, 0, 1, 2]) {
              await tester.pumpWidget(
                MaterialApp(
                  key: ValueKey('rows_${width}_${b.name}_$selected'),
                  home: CyberdeckHost(
                    brightness: b,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: CyberdeckDataFrame(
                        trailingWidth: 108,
                        children: [
                          for (var i = 0; i < 3; i++)
                            CyberdeckListTile(
                              index: '0${i + 1}',
                              title: Text('Book ${i + 1}'),
                              subtitle: const Text('Author'),
                              selected: selected == i,
                              trailing: const CyberdeckTag(
                                label: 'Reading 62%',
                                tone: CyberdeckTagTone.info,
                              ),
                              onTap: () {},
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              await tester.pumpAndSettle();
              final now = heights(selected);
              baseline ??= now;
              expect(
                now,
                baseline,
                reason: '${width.round()} ${b.name}: row $selected selected',
              );
            }
          }
        }
      },
    );
  });

  group('Arabic figures in Shelf', () {
    testWidgets(
      'every figure is in Arabic-Indic digits with the Arabic percent sign, and no readout stays English',
      (tester) async {
        final ascii = RegExp('[0-9%]');
        for (final (place, width) in const [
          (ShelfPlace.books, 1440.0),
          (ShelfPlace.books, 390.0),
          (ShelfPlace.overview, 1440.0),
          (ShelfPlace.overview, 390.0),
          (ShelfPlace.settings, 1440.0),
          (ShelfPlace.settings, 390.0),
          (ShelfPlace.add, 1440.0),
        ]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ShelfApp(
              key: ValueKey('ar_${place.name}_$width'),
              initialPlace: place,
              initialBrightness: Brightness.dark,
              initialDirection: TextDirection.rtl,
            ),
          );
          await tester.pumpAndSettle();
          final texts = [
            for (final e in find.byType(RichText).evaluate())
              (e.widget as RichText).text.toPlainText(),
          ];
          final latin = [
            for (final t in texts)
              // An identifier stays as written, as an ISBN would.
              if (ascii.hasMatch(t.replaceAll('SH-0042', ''))) t,
          ];
          expect(
            latin,
            isEmpty,
            reason:
                '${place.name} at ${width.round()}: ASCII figures in Arabic',
          );
          expect(texts.where((t) => t.contains('DECK')), isEmpty);
          if (place == ShelfPlace.books) {
            expect(
              texts.where((t) => t.contains('\u{66A}')),
              isNotEmpty,
              reason: 'percentages carry the Arabic percent sign',
            );
          }
        }
      },
    );
  });

  group('Switch mid-toggle halfway motion', () {
    testWidgets(
      'the switch grip keeps >= 3:1 on its thumb on every frame of a toggle, all six palettes by day and night',
      (tester) async {
        double gripContrast() {
          final thumb = find.byWidgetPredicate(
            (w) =>
                w is SizedBox &&
                w.width == CyberdeckMetrics.switchThumb.width &&
                w.height == CyberdeckMetrics.switchThumb.height,
          );
          final face = tester.widget<DecoratedBox>(
            find
                .descendant(of: thumb, matching: find.byType(DecoratedBox))
                .first,
          );
          final thumbInk = (face.decoration as ShapeDecoration).color!;
          final grip = tester.renderObject(
            find
                .descendant(of: thumb, matching: find.byType(CustomPaint))
                .first,
          );
          final marks = <Color>[];
          expect(
            grip,
            paints..everything((method, args) {
              if (method == #drawRect) marks.add((args[1] as Paint).color);
              return true;
            }),
          );
          expect(marks, hasLength(3));
          return marks
              .map((m) => cyberdeckContrast(m, thumbInk))
              .reduce(math.min);
        }

        for (final p in cyberdeckPalettes) {
          for (final b in Brightness.values) {
            var value = false;
            late StateSetter setLocal;
            await tester.pumpWidget(
              MaterialApp(
                key: ValueKey('grip_${p.id}_${b.name}'),
                home: CyberdeckHost(
                  theme: cyberdeckPreset(p.id, Brightness.light),
                  darkTheme: cyberdeckPreset(p.id, Brightness.dark),
                  brightness: b,
                  child: Center(
                    child: StatefulBuilder(
                      builder: (context, setState) {
                        setLocal = setState;
                        return CyberdeckSwitch(
                          value: value,
                          semanticLabel: 'Reminders',
                          onChanged: (v) => setState(() => value = v),
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            for (final target in const [true, false]) {
              setLocal(() => value = target);
              await tester.pump();
              for (var frame = 0; frame <= 4; frame++) {
                expect(
                  gripContrast(),
                  greaterThanOrEqualTo(3.0),
                  reason:
                      '${p.id} ${b.name} toggling to $target, frame $frame/4',
                );
                await tester.pump(CyberdeckMotion.toggle ~/ 4);
              }
              await tester.pumpAndSettle();
            }
          }
        }
      },
    );

    testWidgets('toggling CyberdeckSwitch advances thumb halfway at toggle/2', (
      tester,
    ) async {
      var value = false;
      late StateSetter setLocal;
      await tester.pumpWidget(
        MaterialApp(
          home: CyberdeckHost(
            brightness: Brightness.dark,
            child: Center(
              child: StatefulBuilder(
                builder: (context, setState) {
                  setLocal = setState;
                  return CyberdeckSwitch(
                    value: value,
                    semanticLabel: 'Reminders',
                    onChanged: (v) => setState(() => value = v),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      double thumbCenterX() {
        final thumb = find.byWidgetPredicate(
          (w) =>
              w is SizedBox &&
              w.width == CyberdeckMetrics.switchThumb.width &&
              w.height == CyberdeckMetrics.switchThumb.height,
        );
        return tester.getCenter(thumb).dx;
      }

      final startX = thumbCenterX();
      setLocal(() => value = true);
      await tester.pump();
      await tester.pump(CyberdeckMotion.toggle ~/ 2);
      final midX = thumbCenterX();
      await tester.pumpAndSettle();
      final endX = thumbCenterX();

      expect(endX, greaterThan(startX + 18));
      expect(
        midX,
        closeTo((startX + endX) / 2, 2.5),
        reason: 'Thumb at half toggle duration must sit halfway between start and end',
      );
    });
  });
}
