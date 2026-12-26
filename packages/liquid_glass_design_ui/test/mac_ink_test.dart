import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// On a Mac the words of a page, a card and a control are macOS's label, 85 % of black or white, and all of it with more contrast. On glass, and
// on an iPhone and an iPad, they are black or white (doc/provenance.md).
void main() {
  SceneBinding.instance;

  Future<void> show(
    WidgetTester t,
    Widget page, {
    required bool mac,
    bool dark = false,
    bool contrast = false,
  }) async {
    const view = Size(900, 700);
    await ready(t, size: view);
    final app = GlassApp(
      key: UniqueKey(),
      debugShowCheckedModeBanner: false,
      brightness: dark ? Brightness.dark : Brightness.light,
      home: Center(child: page),
    );
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: view,
          platformBrightness: dark ? Brightness.dark : Brightness.light,
          highContrast: contrast,
        ),
        child: mac
            ? GlassSizes.desktop(child: app)
            : GlassSizes.touch(child: app),
      ),
    );
    await t.pumpAndSettle();
  }

  // The colour [words] show in: their own, or that of the style round them. A part may lay them out a second time, hidden, for their width.
  Color? ink(WidgetTester t, String words) {
    final shown = find
        .text(words)
        .evaluate()
        .firstWhere(
          (e) => e.findAncestorWidgetOfExactType<Visibility>()?.visible ?? true,
        );
    return (shown.renderObject! as RenderParagraph).text.style!.color;
  }

  final section = GlassListSection(
    header: const Text('Heading'),
    children: [
      GlassListRow(title: const Text('Words'), onTap: () {}),
      const GlassListRow(title: Text('Others')),
    ],
  );
  final offGlass = <String, Widget>{
    'a page': const Text('Words'),
    'a tone on a page': const DefaultGlassTextTone(
      tone: GlassTextTone.primary,
      child: Text('Words'),
    ),
    'a card': const GlassCard(child: Text('Words')),
    'a row': section,
    'segments': GlassSegmentedControl<int>(
      value: 1,
      onChanged: (_) {},
      children: const {0: Text('Words'), 1: Text('Others')},
    ),
    'toggles': GlassToggleGroup<int>(
      values: const {1},
      onChanged: (_) {},
      children: const {0: Text('Words'), 1: Text('Others')},
    ),
    'a chip': GlassChip(
      label: const Text('Words'),
      selected: false,
      onSelected: (_) {},
    ),
    'a tag': const GlassTag(label: Text('Words')),
    'an empty page': const GlassEmptyState(title: Text('Words')),
  };
  final onGlass = <String, Widget>{
    'a pane': const Glass(child: Text('Words')),
    'a tone on a pane': const Glass(
      child: DefaultGlassTextTone(
        tone: GlassTextTone.primary,
        child: Text('Words'),
      ),
    ),
    'a glass button': GlassButton(onPressed: () {}, child: const Text('Words')),
  };

  for (final dark in [false, true]) {
    final full = dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000),
        soft = dark ? const Color(0xD8FFFFFF) : const Color(0xD8000000),
        when = dark ? 'by night' : 'by day';

    for (final MapEntry(key: name, value: part) in offGlass.entries) {
      testWidgets('$when the words of $name are softer on a Mac alone', (
        t,
      ) async {
        await show(t, part, mac: true, dark: dark);
        expect(ink(t, 'Words'), soft);
        await show(t, part, mac: true, dark: dark, contrast: true);
        expect(ink(t, 'Words'), full, reason: 'more contrast');
        await show(t, part, mac: false, dark: dark);
        expect(ink(t, 'Words'), full, reason: 'an iPhone');
      });
    }

    for (final MapEntry(key: name, value: part) in onGlass.entries) {
      testWidgets('$when the words of $name are in full ink on a Mac too', (
        t,
      ) async {
        await show(t, part, mac: true, dark: dark);
        expect(ink(t, 'Words'), full);
      });
    }

    testWidgets(
      '$when the numbers of a row of pages, on glass, are in full ink on a Mac too',
      (t) async {
        final pages = GlassPagination(index: 0, count: 5, onChanged: (_) {});
        await show(t, pages, mac: true, dark: dark);
        expect(ink(t, '3'), full);
      },
    );

    testWidgets(
      '$when a Mac\'s table has its titles and its words in the softer ink',
      (t) async {
        final table = GlassTable(
          columns: [
            GlassTableColumn(label: const Text('Title'), onSort: (_, _) {}),
          ],
          rows: const [
            GlassTableRow(cells: [Text('Words')]),
          ],
        );
        await show(t, table, mac: true, dark: dark);
        expect((ink(t, 'Title'), ink(t, 'Words')), (soft, soft));
        await show(t, table, mac: true, dark: dark, contrast: true);
        expect((ink(t, 'Title'), ink(t, 'Words')), (full, full));
      },
    );

    testWidgets('$when a colour of the app\'s own stays as it is on glass', (
      t,
    ) async {
      const own = Color(0xFF7A3E9D);
      await show(
        t,
        const DefaultTextStyle(
          style: TextStyle(color: own),
          child: Glass(child: Text('Words')),
        ),
        mac: true,
        dark: dark,
      );
      expect(ink(t, 'Words'), own);
    });
  }
}
