// The family's items for 0.1.1, as Cyberdeck answers them, one test to an
// item: the bar chart reads from the reading start, the date picker opens
// where it fits, a tooltip steps aside for its control's menu, the combobox
// list stands inside its panel's edge, readouts ellipsize, a dialog title's
// diamond keeps to its first line, a row takes an action, the phone bar
// leaves nothing behind on a pushed page, a picker says its value once, the
// night grid stays off the figures, the side column's header reads as a
// title, keyboard focus never reads as rest, a slider can show its value
// while held, the README is the release's, and a radio group takes a
// secondary per option.
import 'dart:convert';
import 'dart:io';

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.dark,
  TextDirection direction = TextDirection.ltr,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Directionality(
    textDirection: direction,
    child: CyberdeckHost(brightness: brightness, child: child),
  ),
);

void _view(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _tip = 'Task actions · ST-109';

Widget _menuWithTip() => CyberdeckMenu(
  semanticLabel: 'Task actions',
  items: [
    CyberdeckMenuItem(label: 'Mark done', onPressed: () {}),
    CyberdeckMenuItem(
      label: 'Delete',
      isDestructiveAction: true,
      onPressed: () {},
    ),
  ],
  anchorBuilder: (_, anchor) => CyberdeckTooltip(
    message: _tip,
    child: CyberdeckIconButton(
      icon: const Icon(LucideIcons.ellipsis),
      semanticLabel: _tip,
      onPressed: anchor.toggle,
    ),
  ),
);

bool _tipShown(WidgetTester tester) {
  final words = find.text(_tip);
  if (words.evaluate().isEmpty) return false;
  final fade = tester.widget<FadeTransition>(
    find.ancestor(of: words, matching: find.byType(FadeTransition)).first,
  );
  return fade.opacity.value > 0;
}

SemanticsData _heard(WidgetTester tester, Finder field) => tester
    .getSemantics(
      find
          .descendant(
            of: field,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && (w.properties.button ?? false),
            ),
          )
          .first,
    )
    .getSemanticsData();

void main() {
  setUpAll(_loadFonts);

  testWidgets('the bar chart puts the first bar at the reading start', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _app(
          const Center(
            child: SizedBox(
              width: 360,
              child: CyberdeckBarChart(
                semanticLabel: 'Hours',
                categories: ['M', 'T', 'W'],
                series: [
                  RawChartSeries(
                    label: 'Hours',
                    points: [
                      RawChartPoint(0, 4),
                      RawChartPoint(1, 1),
                      RawChartPoint(2, 1),
                    ],
                  ),
                ],
              ),
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      Rect? tallest;
      var width = 0.0;
      for (final element
          in find
              .descendant(
                of: find.byType(CyberdeckBarChart),
                matching: find.byType(CustomPaint),
              )
              .evaluate()) {
        final box = element.renderObject! as RenderCustomPaint;
        final canvas = TestRecordingCanvas();
        box.paint(TestRecordingPaintingContext(canvas), Offset.zero);
        for (final call in canvas.invocations) {
          if (call.invocation.memberName != #drawRect) continue;
          final rect = call.invocation.positionalArguments.first as Rect;
          if (rect.width > 28) continue;
          if (tallest == null || rect.height > tallest.height) {
            tallest = rect;
            width = box.size.width;
          }
        }
      }
      expect(tallest, isNotNull);
      if (direction == TextDirection.ltr) {
        expect(tallest!.center.dx, lessThan(width / 3), reason: 'ltr');
      } else {
        expect(tallest!.center.dx, greaterThan(width * 2 / 3), reason: 'rtl');
      }
    }
  });

  testWidgets("the date picker opens above a field near a phone's foot", (
    tester,
  ) async {
    _view(tester);
    await tester.pumpWidget(
      _app(
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 520),
              CyberdeckDatePicker(
                labelText: 'Due date',
                value: DateTime(2026, 11, 20),
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byIcon(LucideIcons.calendar));
    await tester.tap(find.byIcon(LucideIcons.calendar));
    await tester.pumpAndSettle();
    final calendar = tester.getRect(find.byType(CyberdeckCalendar));
    final label = tester.getRect(
      find.textContaining(RegExp('due date', caseSensitive: false)),
    );
    expect(calendar.top, greaterThanOrEqualTo(0));
    // Above the field and its label, never over the label.
    expect(calendar.bottom, lessThanOrEqualTo(field.top));
    expect(calendar.bottom, lessThanOrEqualTo(label.top));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a tooltip stays hidden over its control while its menu is open',
    (tester) async {
      _view(tester, const Size(1440, 900));
      await tester.pumpWidget(
        _app(
          Align(alignment: const Alignment(0.6, 0.9), child: _menuWithTip()),
        ),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(1, 1));
      addTearDown(mouse.removePointer);
      final at = tester.getCenter(find.byType(CyberdeckIconButton));
      await mouse.moveTo(at);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(_tipShown(tester), isTrue, reason: 'a hover shows it');
      await mouse.down(at);
      await tester.pump();
      await tester.pump();
      expect(_tipShown(tester), isFalse, reason: 'a press hides it');
      await mouse.up();
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      // Out and back over the key with the menu still open.
      await mouse.moveTo(const Offset(5, 5));
      await tester.pumpAndSettle();
      await mouse.moveTo(at);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsOneWidget);
      expect(
        _tipShown(tester),
        isFalse,
        reason: 'the open menu keeps it hidden',
      );
    },
  );

  testWidgets("the combobox's list stands inside its panel as Select's does", (
    tester,
  ) async {
    _view(tester);
    final gaps = <String, double>{};
    final offField = <String, double>{};
    for (final which in ['combobox', 'select']) {
      await tester.pumpWidget(
        _app(
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 60, 16, 16),
            child: Column(
              children: [
                if (which == 'combobox')
                  CyberdeckCombobox<String>(
                    labelText: 'Project',
                    options: const ['Open studio', 'Field guide'],
                    onSelected: (_) {},
                  )
                else
                  CyberdeckSelect<String>(
                    labelText: 'Project',
                    value: null,
                    items: const [
                      CyberdeckSelectItem(
                        value: 'Open studio',
                        label: 'Open studio',
                      ),
                      CyberdeckSelectItem(
                        value: 'Field guide',
                        label: 'Field guide',
                      ),
                    ],
                    onChanged: (_) {},
                  ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        which == 'combobox'
            ? find.byType(EditableText).first
            : find.byType(CyberdeckSelect<String>),
      );
      await tester.pumpAndSettle();
      final first = find.text('Open studio').last;
      final panel = find
          .ancestor(of: first, matching: find.byType(ClipPath))
          .first;
      gaps[which] = tester.getRect(first).top - tester.getRect(panel).top;
      final field = which == 'combobox'
          ? find.byType(CyberdeckCombobox<String>)
          : find.byType(CyberdeckSelect<String>);
      offField[which] =
          tester.getRect(panel).top - tester.getRect(field).bottom;
    }
    expect(gaps['combobox'], closeTo(gaps['select']!, 0.5));
    // The list stands off its field as Select's does: its edge never doubles
    // the field's.
    expect(offField['combobox'], closeTo(offField['select']!, 0.5));
    expect(offField['combobox'], greaterThanOrEqualTo(4));
  });

  testWidgets('status readouts ellipsize in a narrow column, heard in full', (
    tester,
  ) async {
    _view(tester, const Size(1440, 900));
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _app(
          const Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: 140,
              child: CyberdeckStatusStrip(
                items: [
                  CyberdeckReadout(
                    label: 'Hours this week',
                    value: '15 h 45 m',
                  ),
                  CyberdeckReadout(label: 'Entries', value: '12'),
                ],
              ),
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final key = find.descendant(
        of: find.textContaining(
          RegExp('hours this week', caseSensitive: false),
        ),
        matching: find.byType(RichText),
      );
      expect(
        tester.renderObject<RenderParagraph>(key).didExceedMaxLines,
        isTrue,
      );
      expect(
        find.bySemanticsLabel(RegExp('hours this week', caseSensitive: false)),
        findsOneWidget,
      );
    }
    handle.dispose();
  });

  testWidgets("a dialog title's diamond sits on its first line", (
    tester,
  ) async {
    _view(tester);
    final diamond = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter.runtimeType.toString() == '_DialogDiamondPainter',
    );
    Future<(Rect, Rect)> show(String title, TextDirection direction) async {
      await tester.pumpWidget(
        _app(
          Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: CyberdeckDialog(
                title: title,
                isDestructiveAction: true,
                actions: [
                  CyberdeckButton(
                    onPressed: () {},
                    child: const Text('Cancel'),
                  ),
                ],
              ),
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final words = find.textContaining(
        RegExp(title.substring(0, 4), caseSensitive: false),
      );
      return (tester.getRect(words), tester.getRect(diamond));
    }

    final (one, _) = await show('Sign out?', TextDirection.ltr);
    for (final (direction, title) in [
      (TextDirection.ltr, 'Sign out of Fieldwork Studio on this device?'),
      (TextDirection.rtl, 'هل تريد تسجيل الخروج من استوديو العمل الميداني؟'),
    ]) {
      final (words, mark) = await show(title, direction);
      expect(words.height, greaterThan(one.height * 1.5), reason: 'two lines');
      expect(mark.center.dy, greaterThan(words.top));
      expect(
        mark.center.dy,
        lessThan(words.top + one.height),
        reason: '$direction',
      );
    }
  });

  testWidgets("a row's action takes its own press and its own node", (
    tester,
  ) async {
    _view(tester);
    final handle = tester.ensureSemantics();
    const titles = ['ST-101 Proof the studio map', 'ST-102 Book the print run'];
    for (final brightness in Brightness.values) {
      var rowTaps = 0;
      var actionTaps = 0;
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              for (final title in titles)
                CyberdeckListTile(
                  title: Text(title),
                  subtitle: const Text('Open studio'),
                  selected: title == titles.last,
                  onTap: () => rowTaps++,
                  action: CyberdeckIconButton(
                    icon: const Icon(LucideIcons.ellipsis),
                    semanticLabel: 'Task actions · $title',
                    onPressed: () => actionTaps++,
                  ),
                ),
            ],
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      for (final title in titles) {
        await tester.tap(find.bySemanticsLabel('Task actions · $title'));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.text(title)).getSemanticsData().label,
          isNot(contains('Task actions')),
        );
      }
      expect((rowTaps, actionTaps), (0, 2));
      await tester.tap(find.text(titles.first));
      await tester.pumpAndSettle();
      expect((rowTaps, actionTaps), (1, 2));
    }
    handle.dispose();
  });

  testWidgets('a pushed page at 390 shows nothing of the stepped-away bar', (
    tester,
  ) async {
    _view(tester);
    final books = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      _app(
        CyberdeckScaffold.branches(
          navigatorKeys: [books, GlobalKey<NavigatorState>()],
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.libraryBig),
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
            (_) => const CyberdeckScreen(body: Text('Shelf')),
            (_) => const CyberdeckScreen(body: Text('Settings page')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    bool barShown() => tester
        .widget<Visibility>(
          find
              .ancestor(
                of: find.byIcon(LucideIcons.libraryBig),
                matching: find.byType(Visibility),
              )
              .first,
        )
        .visible;
    expect(barShown(), isTrue);
    books.currentState!.push(
      PageRouteBuilder<void>(
        pageBuilder: (_, _, _) => const CyberdeckScreen(body: Text('Detail')),
      ),
    );
    await tester.pumpAndSettle();
    expect(barShown(), isFalse);
    // CyberdeckScaffold.navigatorKeys' example: back to the place's first page.
    books.currentState!.popUntil((route) => route.isFirst);
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
    expect(find.text('Shelf'), findsOneWidget);
    expect(barShown(), isTrue);
  });

  testWidgets('a picker field says its value once, as its value', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final value in [null, DateTime(2026, 11, 12)]) {
      await tester.pumpWidget(
        _app(
          Column(
            children: [
              CyberdeckDatePicker(
                labelText: 'Date started',
                value: value,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                onChanged: (_) {},
              ),
              CyberdeckSelect<String>(
                labelText: 'Project',
                value: value == null ? null : 'Open studio',
                items: const [
                  CyberdeckSelectItem(
                    value: 'Open studio',
                    label: 'Open studio',
                  ),
                ],
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      // An empty select with no hint shows no words and says none, as
      // Material's DropdownMenu; an empty date field shows and says its hint.
      for (final (field, name, said) in [
        (find.byType(CyberdeckDatePicker), 'Date started', true),
        (find.byType(CyberdeckSelect<String>), 'Project', value != null),
      ]) {
        final heard = _heard(tester, field);
        expect(heard.label, name);
        expect(heard.value, said ? isNotEmpty : isEmpty);
      }
    }
    handle.dispose();
  });

  test('the night grid stays near the ground, off the figures', () {
    for (final palette in cyberdeckPalettes) {
      final c = cyberdeckPaletteColors(palette.id, Brightness.dark);
      final line = cyberdeckContrast(cyberdeckGridLineColor(c), c.ground);
      final node = cyberdeckContrast(cyberdeckGridNodeColor(c), c.ground);
      expect(line, greaterThan(1), reason: '${palette.id}: the line shows');
      expect(line, lessThan(1.15), reason: '${palette.id}: line');
      expect(node, greaterThan(line), reason: '${palette.id}: node over line');
      expect(node, lessThan(1.25), reason: '${palette.id}: node');
    }
  });

  testWidgets("the side column's header reads as a title, in capitals", (
    tester,
  ) async {
    _view(tester, const Size(1440, 600));
    await tester.pumpWidget(
      _app(
        CyberdeckScaffold(
          header: const Text('Shelf'),
          destinations: const [
            CyberdeckDestination(
              icon: Icon(LucideIcons.libraryBig),
              label: 'Books',
            ),
            CyberdeckDestination(icon: Icon(LucideIcons.plus), label: 'Add'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const CyberdeckScreen(body: Text('Books')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final header = find.text('SHELF');
    expect(header, findsOneWidget);
    final theme = CyberdeckTheme.of(tester.element(header));
    expect(
      DefaultTextStyle.of(tester.element(header)).style.fontSize,
      theme.textTheme.title.fontSize,
    );
  });

  test('keyboard focus never takes the ink controls carry at rest', () {
    for (final palette in cyberdeckPalettes) {
      for (final brightness in Brightness.values) {
        final c = cyberdeckPaletteColors(palette.id, brightness);
        final why = '${palette.id} ${brightness.name}';
        expect(
          cyberdeckInksApart(cyberdeckFocusInk(c), cyberdeckRailColor(c)),
          isTrue,
          reason: why,
        );
        expect(
          cyberdeckContrast(cyberdeckFocusInk(c), c.ground),
          greaterThanOrEqualTo(3),
          reason: why,
        );
      }
    }
  });

  testWidgets('a slider shows its label while held, and only then', (
    tester,
  ) async {
    _view(tester, const Size(390, 200));
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      var goal = 24.0;
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.fromLTRB(24, 90, 24, 24),
              child: CyberdeckSlider(
                value: goal,
                min: 1,
                max: 52,
                divisions: 51,
                semanticLabel: 'Goal',
                label: '${goal.round()} books',
                onChanged: (v) => setState(() => goal = v),
              ),
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('books'), findsNothing);
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(CyberdeckSlider)),
      );
      await drag.moveBy(Offset(direction == TextDirection.ltr ? 80 : -80, 0));
      await tester.pumpAndSettle();
      expect(goal, greaterThan(24));
      expect(find.text('${goal.round()} books'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('books')), findsNothing);
      await drag.up();
      await tester.pumpAndSettle();
      expect(find.textContaining('books'), findsNothing);
    }
    handle.dispose();
  });

  testWidgets('a meter warns at 0.7 and 0.9 unless told otherwise', (
    tester,
  ) async {
    Future<Color?> ink(double value, {double past = 0}) async {
      await tester.pumpWidget(
        _app(
          Center(
            child: past == 0
                ? CyberdeckMeter(value: value)
                : CyberdeckMeter(value: value, warningAt: past, dangerAt: past),
          ),
        ),
      );
      return tester
          .widget<CyberdeckProgressBar>(find.byType(CyberdeckProgressBar))
          .color;
    }

    final c = cyberdeckPaletteColors('acid', Brightness.dark);
    expect(await ink(0.5), c.fill);
    expect(await ink(0.75), c.warning);
    expect(await ink(0.95), c.danger);
    expect(await ink(0.95, past: 2), c.fill);
  });

  testWidgets('a segmented button takes its label from a form field', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Center(
          child: CyberdeckFormField(
            labelText: 'Status',
            child: CyberdeckSegmentedButton<String>(
              segments: const [
                CyberdeckSegment(value: 'open', label: 'Open'),
                CyberdeckSegment(value: 'done', label: 'Done'),
              ],
              value: 'open',
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining(RegExp('status', caseSensitive: false)),
      findsOneWidget,
    );
  });

  testWidgets('switch and checkbox rows take a Widget title, heard as a name', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            CyberdeckSwitchListTile(
              title: const Text('Sync to the cloud'),
              value: true,
              onChanged: (_) {},
            ),
            CyberdeckCheckboxListTile(
              title: const Text('Lent out'),
              value: false,
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Sync to the cloud')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Lent out')), findsOneWidget);
    handle.dispose();
  });

  testWidgets("a radio group shows each option's secondary after its words", (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    for (final direction in TextDirection.values) {
      String? chosen;
      await tester.pumpWidget(
        _app(
          Center(
            child: CyberdeckRadioGroup<String>(
              options: const ['Acid', 'Ice', 'Flare'],
              groupValue: 'Acid',
              labelOf: (p) => p,
              secondaryOf: (p) => p == 'Ice' ? null : Text('$p swatches'),
              semanticLabel: 'Palette',
              onChanged: (p) => chosen = p,
            ),
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Acid swatches'), findsOneWidget);
      expect(find.text('Ice swatches'), findsNothing);
      final words = tester.getRect(find.text('Flare'));
      final secondary = tester.getRect(find.text('Flare swatches'));
      if (direction == TextDirection.ltr) {
        expect(secondary.left, greaterThanOrEqualTo(words.right));
      } else {
        expect(secondary.right, lessThanOrEqualTo(words.left));
      }
      expect(find.bySemanticsLabel(RegExp('swatches')), findsNothing);
      await tester.tap(find.text('Flare'));
      await tester.pumpAndSettle();
      expect(chosen, 'Flare');
    }
    handle.dispose();
  });

  // The family's README installs with one line and shows no version: pub.dev
  // shows the release's beside it. Its first app is CyberdeckApp alone.
  test("the README is the release's: one line, CyberdeckApp, theme", () {
    final readme = File('README.md').readAsStringSync();
    for (final file in ['README.md', 'CHANGELOG.md', 'pubspec.yaml']) {
      expect(
        File(file).readAsStringSync(),
        isNot(contains('{{')),
        reason: file,
      );
    }
    expect(readme, contains('flutter pub add cyberdeck_ui\n'));
    expect(readme, contains('`CyberdeckApp` imports neither'));
    expect(readme, contains('(`flutter pub add lucide_icons_flutter`)'));
    final first = RegExp(r'```dart\n([\s\S]*?)```')
        .allMatches(readme)
        .map((m) => m.group(1)!)
        .firstWhere((b) => b.contains('runApp('));
    expect(first, contains('CyberdeckApp('));
    expect(first, isNot(contains('material')));
    for (final words in [
      '`context.cyberdeckTheme`',
      '`colors`',
      '`colors.brightness`',
      '`textTheme`',
      '`secondaryOf`',
    ]) {
      expect(readme, contains(words));
    }
    final example = File('example/lib/main.dart').readAsStringSync();
    expect(example, contains('CyberdeckRadioGroup<RawNamedPalette>('));
    expect(example, contains('secondaryOf:'));
  });

  test("the README's first app compiles", () async {
    final readme = File('README.md').readAsStringSync();
    final block = RegExp(r'```dart\n([\s\S]*?)```')
        .allMatches(readme)
        .map((m) => m.group(1)!)
        .firstWhere((b) => b.contains('runApp('));
    final dir = Directory('test/_readme_app')..createSync(recursive: true);
    addTearDown(() => dir.deleteSync(recursive: true));
    final source = File('${dir.path}/first_app.dart')..writeAsStringSync(block);
    final root = Platform.environment['FLUTTER_ROOT'];
    final dart = root == null ? 'dart' : '$root/bin/dart';
    final result = await Process.run(dart, ['analyze', source.path]);
    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
