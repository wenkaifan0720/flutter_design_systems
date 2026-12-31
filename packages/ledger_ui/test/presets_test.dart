// Ledger's six presets (example/lib/presets): each builds by day and by night
// and differs from the book as it ships in more than colour; each is drawn on
// the same app at a phone's width and a desk's, and on a strip of parts
// (choices on and off, a field with an error, the acts, tabs, a tag, a notice);
// each style also takes colours not its own: the book's and a brand's teal.
// ignore_for_file: avoid_relative_lib_imports
library;

import 'dart:convert';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_parts.dart';

import '../example/lib/kit_gallery/quill/quill.dart';
import '../example/lib/presets/ledger_presets.dart';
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

/// Choices on and off, a field with an error, the acts, tabs, a tag and a
/// notice.
class PartsStrip extends StatelessWidget {
  /// The strip.
  const PartsStrip({super.key});

  @override
  Widget build(BuildContext context) => LedgerScreen(
    topBar: const SizedBox.shrink(),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LedgerCheckbox(
              value: true,
              label: const Text('Receipt'),
              onChanged: (_) {},
            ),
            LedgerCheckbox(
              value: false,
              label: const Text('Remind'),
              onChanged: (_) {},
            ),
            LedgerRadio<String>(
              value: 'monthly',
              groupValue: 'monthly',
              label: const Text('Monthly'),
              onChanged: (_) {},
            ),
            LedgerRadio<String>(
              value: 'weekly',
              groupValue: 'monthly',
              label: const Text('Weekly'),
              onChanged: (_) {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        LedgerTextField(
          labelText: 'Email',
          errorText: 'Enter an email address',
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            LedgerButton.filled(const Text('Move money'), onPressed: () {}),
            LedgerButton(const Text('Add money'), onPressed: () {}),
            LedgerButton.text(const Text('View all'), onPressed: () {}),
          ],
        ),
        const SizedBox(height: 16),
        LedgerTabs(
          tabs: const [Text('Overview'), Text('Entries'), Text('Notes')],
          selectedIndex: 1,
          onSelected: (_) {},
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const LedgerTag(Text('Pending')),
            LedgerChip(const Text('Groceries'), selected: true, onTap: () {}),
            LedgerChip(const Text('Travel'), onTap: () {}),
          ],
        ),
        const SizedBox(height: 16),
        LedgerBanner(
          title: const Text('Your October statement is ready'),
          actionLabel: const Text('Open'),
          onAction: () {},
        ),
      ],
    ),
  );
}

/// The parts that stand one fill inside another (a chosen segment in its
/// strip, a split button's halves, the composer's send in its box, a chosen
/// radio's dot in its ring): their corners concentric with the outer's.
class NestedStrip extends StatelessWidget {
  /// The strip.
  const NestedStrip({super.key});

  @override
  Widget build(BuildContext context) => LedgerScreen(
    topBar: const SizedBox.shrink(),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LedgerSegmentedControl<String>(
          options: const ['1M', '3M', '1Y', 'All'],
          value: '3M',
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        LedgerSplitButton(
          const Text('Export'),
          onPressed: () {},
          actions: [
            LedgerSplitAction(label: 'As CSV', onPressed: () {}),
            LedgerSplitAction(label: 'As PDF', onPressed: () {}),
          ],
        ),
        const SizedBox(height: 16),
        LedgerRadio<String>(
          value: 'monthly',
          groupValue: 'monthly',
          label: const Text('Monthly'),
          onChanged: (_) {},
        ),
        const SizedBox(height: 16),
        LedgerComposer(
          controller: _forThisTest(
            TextEditingController(text: 'Paid, thank you'),
          ),
          hintText: 'Write a reply',
          onSubmitted: () {},
        ),
      ],
    ),
  );
}

Future<void> _pumpStrip(
  WidgetTester t,
  LedgerThemeData theme, [
  Widget home = const PartsStrip(),
]) async {
  t.view.physicalSize = const Size(390 * 2, 600 * 2);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: ledgerPages,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => LedgerHost(
        currency: 'USD',
        theme: theme,
        darkTheme: theme,
        brightness: theme.brightness,
        child: child!,
      ),
      home: home,
    ),
  );
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

/// [made], disposed of when the test is over.
T _forThisTest<T extends ChangeNotifier>(T made) {
  addTearDown(made.dispose);
  return made;
}

void main() {
  setUpAll(_loadFonts);

  // Colours not a preset's own: the book's, and a brand's teal.
  final others = <String, LedgerThemeData Function(Brightness)>{
    'bank': bankBookColors,
    'teal': (b) => LedgerThemeData.from(
      paper: const Color(0xFFF2F5F4),
      text: const Color(0xFF14211F),
      accent: const Color(0xFF0E7F6B),
      brightness: b,
    ),
  };

  test('every preset builds by day and by night, each its own in more than '
      'colour', () {
    expect(ledgerPresets, hasLength(6));
    expect(ledgerPresets.map((p) => p.id).toSet(), hasLength(6));
    for (final b in Brightness.values) {
      final own = ledgerPresets.first.theme(b);
      expect(own, bankBookColors(b));
      for (final preset in ledgerPresets.skip(1)) {
        final theme = preset.theme(b);
        expect(theme.brightness, b, reason: preset.name);
        expect(theme.copyWith(), theme, reason: preset.name);
        expect(LedgerThemeData.lerp(own, theme, 1), theme, reason: preset.name);
        // Shape, marks and type (or size) apart from the book's own.
        expect(theme.shapeScheme, isNot(own.shapeScheme), reason: preset.name);
        expect(theme.marks, isNot(own.marks), reason: preset.name);
        expect(
          theme.typeface != own.typeface ||
              theme.density != own.density ||
              theme.button.fontFamily != own.button.fontFamily,
          isTrue,
          reason: preset.name,
        );
      }
    }
  });

  test("a preset's palettes begin with its own colours, each its own", () {
    for (final preset in ledgerPresets) {
      if (preset.palettes.isEmpty) continue;
      for (final b in Brightness.values) {
        final themes = [
          for (final palette in preset.palettes)
            ledgerPresetPalette(palette.id, b),
        ];
        expect(themes.first, preset.colors(b), reason: preset.name);
        expect(themes.toSet(), hasLength(themes.length), reason: preset.name);
      }
    }
  });

  test('each style keeps the colours it is laid on', () {
    for (final preset in ledgerPresets) {
      for (final MapEntry(key: name, value: colorsOf) in others.entries) {
        for (final b in Brightness.values) {
          final colors = colorsOf(b);
          final theme = preset.style(colors);
          for (final (role, a, z) in [
            ('background', theme.background, colors.background),
            ('textPrimary', theme.textPrimary, colors.textPrimary),
            ('accent', theme.accent, colors.accent),
          ]) {
            expect(a, z, reason: '${preset.id} in $name: $role');
          }
        }
      }
    }
  });

  test("each preset's corners keep within the book's ranges", () {
    for (final preset in ledgerPresets) {
      final scheme = preset.theme(Brightness.light).shapeScheme;
      expect(
        LedgerThemeData.shapeRanges.describe(scheme),
        isEmpty,
        reason: preset.name,
      );
    }
  });

  testWidgets('the presets differ in control height and choice size, each '
      'keeping the 40 floor', (t) async {
    // The tallest decoration drawn inside [of]: its face, not its target.
    double face(Finder of) => find
        .descendant(of: of, matching: find.byWidgetPredicate((_) => true))
        .evaluate()
        .map((e) => e.renderObject)
        .whereType<RenderDecoratedBox>()
        .map((r) => r.size.height)
        .reduce((a, b) => a > b ? a : b);
    final heights = <String, double>{}, choices = <String, double>{};
    for (final preset in ledgerPresets) {
      await t.pumpWidget(const SizedBox());
      await _pumpStrip(t, preset.theme(Brightness.light));
      expect(t.takeException(), isNull, reason: preset.id);
      heights[preset.id] = face(find.byType(LedgerButton).first);
      final checkbox = find.byType(LedgerCheckbox).first;
      choices[preset.id] = face(checkbox);
      expect(t.getSize(checkbox).height, greaterThanOrEqualTo(40));
      expect(
        t.getSize(find.byWidgetPredicate((w) => w is LedgerRadio).first).height,
        greaterThanOrEqualTo(40),
      );
    }
    debugPrint('control heights $heights, choices $choices');
    expect(heights.values.toSet().length, greaterThanOrEqualTo(4));
    expect(choices.values.toSet().length, greaterThanOrEqualTo(4));
  });

  group('an app style', () {
    // Any box drawn inside [of] [size] across.
    bool sized(WidgetTester t, Finder of, Size size) => find
        .descendant(of: of, matching: find.byWidgetPredicate((_) => true))
        .evaluate()
        .any((e) {
          final box = e.renderObject;
          return box is RenderBox && box.hasSize && box.size == size;
        });
    // The decorations drawn inside [of].
    Iterable<Decoration> faces(Finder of) => find
        .descendant(of: of, matching: find.byWidgetPredicate((_) => true))
        .evaluate()
        .map(
          (e) => switch (e.widget) {
            DecoratedBox(:final decoration) => decoration,
            Container(:final decoration?) => decoration,
            _ => null,
          },
        )
        .whereType<Decoration>();
    bool cut(Decoration d) => switch (d) {
      BoxDecoration(:final borderRadius?) =>
        borderRadius.resolve(TextDirection.ltr) ==
            const BorderRadius.all(Radius.circular(12)),
      ShapeDecoration(:final RoundedRectangleBorder shape) =>
        shape.borderRadius.resolve(TextDirection.ltr) ==
            const BorderRadius.all(Radius.circular(12)),
      _ => false,
    };
    bool ruled(Decoration d) => switch (d) {
      BoxDecoration(:final Border border) => border.top.width == 2,
      ShapeDecoration(:final OutlinedBorder shape) => shape.side.width == 2,
      _ => false,
    };

    for (final b in Brightness.values) {
      testWidgets('choices 28, controls 40, 12 corners, a 2 px rule by '
          '${b.name}', (t) async {
        await _pumpStrip(t, appStyle(bankBookColors(b)));
        expect(t.takeException(), isNull);
        for (final choice in [
          find.byType(LedgerCheckbox).first,
          find.byWidgetPredicate((w) => w is LedgerRadio).first,
        ]) {
          expect(sized(t, choice, const Size.square(28)), isTrue);
          // The touch floor of 40 holds round a smaller box.
          expect(t.getSize(choice).height, greaterThanOrEqualTo(40));
        }
        for (final (name, control) in [
          ('filled', find.byType(LedgerButton).at(0)),
          ('outlined', find.byType(LedgerButton).at(1)),
          ('chip', find.byType(LedgerChip).first),
        ]) {
          expect(t.getSize(control).height, 40, reason: name);
          expect(faces(control).any(cut), isTrue, reason: name);
          expect(faces(control).any(ruled), isTrue, reason: name);
        }
        final field = find.byType(LedgerTextField);
        expect(faces(field).any(cut), isTrue);
        expect(faces(field).any(ruled), isTrue);
        // The text button keeps no rule.
        expect(faces(find.byType(LedgerButton).at(2)).any(ruled), isFalse);
      });

      testWidgets('an app style: parts by ${b.name}', (t) async {
        await _pumpStrip(t, appStyle(bankBookColors(b)));
        expect(t.takeException(), isNull);
        await _pumpStrip(t, appStyle(bankBookColors(b)), const NestedStrip());
      });
    }
  });

  group('every preset builds', () {
    for (final preset in ledgerPresets) {
      for (final width in const [402.0, 1440.0]) {
        for (final brightness in Brightness.values) {
          testWidgets(
            '${preset.name} at ${width.toInt()} by ${brightness.name}',
            (t) async {
              t.view.physicalSize = Size(width, width < 600 ? 874 : 900) * 2;
              t.view.devicePixelRatio = 2;
              addTearDown(t.view.reset);
              await t.pumpWidget(
                QuillApp(
                  initialAppearance: brightness == Brightness.dark
                      ? QuillAppearance.dark
                      : QuillAppearance.light,
                  theme: preset.theme,
                ),
              );
              await t.pump();
              await t.pump(const Duration(seconds: 1));
              expect(t.takeException(), isNull);
            },
          );
        }
      }
      for (final brightness in Brightness.values) {
        testWidgets('${preset.name}: parts by ${brightness.name}', (t) async {
          await _pumpStrip(t, preset.theme(brightness));
          expect(t.takeException(), isNull);
        });
        testWidgets('${preset.name}: nested corners by ${brightness.name}', (
          t,
        ) async {
          await _pumpStrip(t, preset.theme(brightness), const NestedStrip());
          expect(t.takeException(), isNull);
        });
        for (final MapEntry(key: palette, value: colorsOf) in others.entries) {
          if (preset.id == 'bank') continue;
          testWidgets('${preset.name} in $palette by ${brightness.name}', (
            t,
          ) async {
            await _pumpStrip(t, preset.style(colorsOf(brightness)));
            expect(t.takeException(), isNull);
          });
        }
      }
    }
  });
}
